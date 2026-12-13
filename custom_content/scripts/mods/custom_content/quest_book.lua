local mod = get_mod("custom_content")

-- Puts the custom levels' achievements in the game's quest book (Okri's Challenges): a Custom Missions category, with a
-- part for each of the map's groups that has levels with achievements, as the book's Levels category has a part for each
-- of the game's campaigns. Each achievement is one of the game's achievement templates, named after its statistic, so
-- the book shows it as it shows the game's own: done once its count reaches its goal, with a progress bar when the
-- goal is above 1. A hidden one is left out until it is complete.

-- The book's categories (managers/achievements/achievements_outline.lua). The game reads this same table whenever the
-- book opens.
local outline = require("scripts/managers/achievements/achievements_outline")

-- The category's name: "Custom Missions", as the map's area is named
local CATEGORY_NAME = "custom_content_area_name"

-- The book needs an icon for every entry's template, so one that names none gets one of the game's plain trophies
-- (gui_achievement_icons_atlas). Its entry shows the level's map picture instead.
local DEFAULT_ICON = "achievement_trophy_01"

-- The category this mod added, the custom achievements and their levels' keys, by template id, the names of the level
-- pictures' book icons, and each level's icon, while they are in the book
local book = {
	category = nil,
	achievements = {},
	levels = {},
	icons = {},
	icons_by_level = {},
}

-- The book draws its list masked, so that what is scrolled out of it is cut off, and a picture is only masked when the
-- game knows its masked material: an atlas texture's. A level's picture is a texture of its own, which the game draws
-- unmasked, past the list's edge. So for the book, each level picture is also an atlas texture of one picture, named
-- <level_image>_book, drawn with the picture's material and, masked, with the masked material its material file has
-- beside it, <level_image>_masked (vmb writes both).
local function add_book_icon(level_image)
	local name = level_image .. "_book"

	UIAtlasHelper._ui_atlas_settings[name] = {
		texture_name = name,
		uv00 = { 0, 0 },
		uv11 = { 1, 1 },
		material_name = level_image,
		masked_material_name = level_image .. "_masked",
	}
	book.icons[name] = true

	return name
end

-- Takes the category, the templates and the book icons out, as a mod reload or a new setup needs
local function remove()
	for i = #outline.categories, 1, -1 do
		if outline.categories[i] == book.category then
			table.remove(outline.categories, i)
		end
	end

	for id in pairs(book.achievements) do
		AchievementTemplates.achievements[id] = nil
	end

	for name in pairs(book.icons) do
		UIAtlasHelper._ui_atlas_settings[name] = nil
	end

	book.category = nil
	book.achievements = {}
	book.levels = {}
	book.icons = {}
	book.icons_by_level = {}
end

-- The name of a level's group on the map: the text the level names, or the name of the level's mod
local function group_name(entry)
	return entry.group and Localize(entry.group) or entry.owner:get_readable_name()
end

-- The map's groups that have levels with achievements, in the map's order: each a name and its levels' keys, by name,
-- and the levels in a group by group_order
local function groups_with_achievements()
	local groups, by_name = {}, {}

	for level_key, entry in pairs(mod._registered_levels) do
		if not entry.hidden and entry.achievements and #entry.achievements > 0 then
			local name = group_name(entry)

			if not by_name[name] then
				by_name[name] = { name = name, level_keys = {} }
				groups[#groups + 1] = by_name[name]
			end

			local level_keys = by_name[name].level_keys

			level_keys[#level_keys + 1] = level_key
		end
	end

	table.sort(groups, function (a, b)
		return a.name < b.name
	end)

	for _, group in ipairs(groups) do
		table.sort(group.level_keys, function (a, b)
			local order_a = mod._registered_levels[a].group_order or 0
			local order_b = mod._registered_levels[b].group_order or 0

			if order_a ~= order_b then
				return order_a < order_b
			end

			return a < b
		end)
	end

	return groups
end

-- One of the game's achievement templates for a custom achievement. Its id is the achievement's statistic, which this
-- mod keeps for every custom achievement.
local function create_template(achievement)
	local statistic = achievement.statistic
	local goal = achievement.goal

	local function count(statistics_db, stats_id)
		return statistics_db:get_persistent_stat(stats_id, statistic) or 0
	end

	return {
		id = statistic,
		name = achievement.name,
		desc = achievement.desc or "custom_content_empty",
		icon = achievement.icon or DEFAULT_ICON,
		display_completion_ui = achievement.display_completion_ui,
		completed = function (statistics_db, stats_id)
			return count(statistics_db, stats_id) >= goal
		end,
		progress = goal > 1 and function (statistics_db, stats_id)
			return { math.min(count(statistics_db, stats_id), goal), goal }
		end or nil,
	}
end

-- Adds the category and the templates, once every mod has added its levels
local function setup()
	remove()

	local sub_categories = {}

	for i, group in ipairs(groups_with_achievements()) do
		for _, level_key in ipairs(group.level_keys) do
			local entry = mod._registered_levels[level_key]

			-- A level without a picture of its own shows one of the game's, which is an atlas texture already.
			local level_image = LevelSettings[level_key].level_image

			book.icons_by_level[level_key] = entry.level_image_material and add_book_icon(level_image) or level_image

			for _, achievement in ipairs(entry.achievements) do
				local template = create_template(achievement)

				AchievementTemplates.achievements[template.id] = template
				book.achievements[template.id] = achievement
				book.levels[template.id] = level_key
			end
		end

		-- The book looks a part's name up as a text id, and a group's name is a text already
		local text_id = "custom_content_book_group_" .. i

		mod._set_text(text_id, group.name)

		sub_categories[#sub_categories + 1] = {
			name = text_id,
			sorting = i,
			type = "achievements",
			level_keys = group.level_keys,
			entries = {},
		}
	end

	if #sub_categories == 0 then
		return
	end

	book.category = {
		name = CATEGORY_NAME,
		type = "achievements",
		present_progression = false,
		categories = sub_categories,
	}

	outline.categories[#outline.categories + 1] = book.category
end

-- Fills each group's part with its levels' achievements, in the map's order, but the hidden ones that the player on this
-- machine hasn't completed. Done whenever the book opens, as the game reads the outline then.
-- A level's achievements as the book shows them, to the player on this machine: each one but the hidden ones that
-- player hasn't completed, and whether it is complete
local function shown_achievements(level_key)
	local statistics_db = Managers.player:statistics_db()
	local player = Managers.player:local_player()
	local stats_id = player and player:stats_id()
	local shown = {}

	for _, achievement in ipairs(mod._registered_levels[level_key].achievements or {}) do
		local count = stats_id and statistics_db:get_persistent_stat(stats_id, achievement.statistic) or 0
		local completed = count >= achievement.goal

		if not achievement.hidden or completed then
			shown[#shown + 1] = { achievement = achievement, completed = completed }
		end
	end

	return shown
end

local function update_entries()
	if not book.category then
		return
	end

	for _, sub_category in ipairs(book.category.categories) do
		local entries = {}

		for _, level_key in ipairs(sub_category.level_keys) do
			for _, shown in ipairs(shown_achievements(level_key)) do
				entries[#entries + 1] = shown.achievement.statistic
			end
		end

		sub_category.entries = entries
	end
end

-- The part of the Custom Missions category to pick once the book has opened, when this mod opened it for a level's
-- group
local part_to_open

mod:hook("HeroViewStateAchievements", "on_enter", function (func, self, ...)
	update_entries()

	local result = func(self, ...)

	-- The book has opened on the Custom Missions category at its first part; this picks the level's group's.
	if part_to_open then
		self:_on_tab_list_pressed(part_to_open, true)

		part_to_open = nil
	end

	return result
end)

-- Where a level's map picture goes in an entry: over the icon frame's dark opening (achievement_left, 172 by 181, drawn
-- 50 pixels left of the entry), which is 127 by 128, its middle 91 pixels from the frame's left and 1 pixel above the
-- frame's middle. A map picture's octagon cuts its corners more than the opening does, so the picture is drawn 153
-- pixels wide, which closes the corners, and its sides go a little over the frame.
local LEVEL_PICTURE_SIZE = { 153, 153 }
local LEVEL_PICTURE_OFFSET = { -50 + 91 - 153 / 2, 1 }

-- The parts of an entry's widget that show its reward (achievement_widget_definition.lua): a custom achievement has none
local REWARD_STYLES = {
	"reward_background",
	"reward_swirl",
	"reward_icon",
	"reward_icon_background",
	"reward_hover",
	"reward_illusion_frame",
	-- The reward's item frame (item_frame), which the definition adds last, with UIWidgets.append_item_frame_pass
	"reward_frame",
}

-- A custom achievement's entry shows its level's map picture as its icon, unless it names one, and has no reward. The
-- entry's progress frame is drawn unless draw_bar is false, which the game leaves at true for an achievement without
-- progress, so it is turned off for one without a goal above 1. Where a claimed one says "Reward Claimed", a complete
-- one says "Completed".
mod:hook_safe("HeroViewStateAchievements", "_create_entries", function (self)
	for _, widget in ipairs(self._achievement_widgets or {}) do
		local content, style = widget.content, widget.style
		local achievement = book.achievements[content.achievement_id]

		if achievement then
			if not achievement.icon then
				content.icon = book.icons_by_level[book.levels[content.achievement_id]]
				style.icon.texture_size = LEVEL_PICTURE_SIZE
				style.icon.offset = { LEVEL_PICTURE_OFFSET[1], LEVEL_PICTURE_OFFSET[2], style.icon.offset[3] }
			end

			for _, style_id in ipairs(REWARD_STYLES) do
				if style[style_id] then
					style[style_id].color = { 0, 255, 255, 255 }
				end
			end

			if achievement.goal <= 1 then
				content.draw_bar = false
			end

			content.reward_item = nil
			content.claimed_text = mod:localize("custom_content_achievement_completed")
		end
	end
end)

-- A custom achievement has no reward, and the backend doesn't know it, so it is never claimed there. The book shows a
-- complete achievement that isn't claimed as waiting to be claimed, and claiming it would send the backend its id. So
-- a complete custom achievement counts as claimed, and the book shows it done.
mod:hook_safe("AchievementManager", "_setup_achievement_data", function (self, achievement_id)
	local data = book.achievements[achievement_id] and self._achievement_data[achievement_id]

	if data then
		data.claimed = data.completed
	end
end)

-- The index of the Custom Missions category among the book's achievement categories, and of the part in it of a
-- level's group
local function category_indices(level_key)
	if not book.category then
		return nil
	end

	local category_index, part_index

	for i, category in ipairs(outline.categories) do
		if category == book.category then
			category_index = i
		end
	end

	for i, part in ipairs(book.category.categories) do
		if table.contains(part.level_keys, level_key) then
			part_index = i
		end
	end

	return category_index, part_index
end

-- How many of a level's achievements the book shows to the player on this machine, and how many of them are complete:
-- nil when the book shows none of the level's
local function challenge_counts(level_key)
	local _, part_index = category_indices(level_key)

	if not part_index then
		return nil
	end

	local shown = shown_achievements(level_key)
	local completed = 0

	for _, entry in ipairs(shown) do
		completed = completed + (entry.completed and 1 or 0)
	end

	if #shown == 0 then
		return nil
	end

	return completed, #shown
end

-- Opens the book at the part with a level's achievements, as the game's own pop-ups open it at a tab
-- (common_popup_settings.lua)
local function open(level_key)
	local category_index, part_index = category_indices(level_key)

	if not part_index then
		return
	end

	part_to_open = part_index

	Managers.ui:handle_transition("hero_view_force", {
		menu_state_name = "achievements",
		use_fade = true,
		menu_sub_state_name = {
			{ layout_name = "achievements" },
			{ tab_index = category_index },
		},
	})
end

return {
	setup = setup,
	remove = remove,
	challenge_counts = challenge_counts,
	open = open,
}
