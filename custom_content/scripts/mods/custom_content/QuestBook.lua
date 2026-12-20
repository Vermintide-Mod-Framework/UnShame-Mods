local mod = get_mod("custom_content")

-- The book's categories (managers/achievements/achievements_outline.lua). The game reads this same table whenever the
-- book opens.
local outline = require("scripts/managers/achievements/achievements_outline")

local level_groups = require("scripts/mods/custom_content/level_groups")

-- The category's name: "Custom Missions", as the map's area is named
local CATEGORY_NAME = "custom_content_area_name"

-- The book needs an icon for every entry's template, so one that names none gets one of the game's plain trophies
-- (gui_achievement_icons_atlas). Its entry shows the level's map picture instead.
local DEFAULT_ICON = "achievement_trophy_01"

-- The game masks only atlas textures. Each level picture is added as an atlas texture of one picture, so the book's
-- list cuts it off when it's scrolled out.
local function add_book_icon(book, level_image)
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

-- The achievement manager of a level keeps its own lists of the templates (achievement_manager.lua): all of them for
-- the platform, made when it is created, and the ones with display_completion_ui that aren't complete, made when the
-- level starts. It checks one of each list each frame, and crashes on a template that is gone. So the custom templates
-- are taken out of its lists when they are taken out, and put in, as it would put them, when they are added while it
-- runs, as after a mod reload.

-- Removes the custom templates from one of the manager's lists and returns the new length.
local function remove_custom_templates(book, list)
	for i = #list, 1, -1 do
		if book.achievements[list[i].id] then
			table.remove(list, i)
		end
	end

	return #list
end

local function remove_from_achievement_manager(book)
	local manager = Managers.state and Managers.state.achievement

	if not manager then
		return
	end

	manager._template_count = remove_custom_templates(book, manager._templates)
	manager._incompleted_template_count = remove_custom_templates(book, manager._incompleted_achievements)

	if (manager._curr_template_idx or 1) > manager._template_count then
		manager._curr_template_idx = 1
	end

	if (manager._incompleted_template_curr_idx or 1) > manager._incompleted_template_count then
		manager._incompleted_template_curr_idx = 1
	end

	for id in pairs(book.achievements) do
		manager._achievement_data[id] = nil
	end
end

local function add_to_achievement_manager(book)
	local manager = Managers.state and Managers.state.achievement

	if not manager then
		return
	end

	for id in pairs(book.achievements) do
		local template = AchievementTemplates.achievements[id]

		-- A custom template has no platform id, so the manager lists it only where it lists every template.
		if manager.platform == "debug" then
			manager._template_count = manager._template_count + 1
			manager._templates[manager._template_count] = template
		end

		if manager._enabled and template.display_completion_ui and not manager:_achievement_completed(id) then
			manager._incompleted_template_count = manager._incompleted_template_count + 1
			manager._incompleted_achievements[manager._incompleted_template_count] = template
		end
	end
end

-- The map's groups that have levels with achievements, in the map's order: each a name and its levels' keys
local function groups_with_achievements(registry)
	local level_keys = {}

	for level_key, level in registry:levels() do
		if not level.definition.hidden and #level.achievements > 0 then
			level_keys[#level_keys + 1] = level_key
		end
	end

	return level_groups.in_map_order(registry, level_keys)
end

-- One of the game's achievement templates for a custom achievement. Its id is the achievement's statistic, which this
-- mod keeps for every custom achievement.
local function create_template(achievement)
	local goal = achievement.goal
	local parts = achievement.requirements

	return {
		id = achievement.statistic,
		name = achievement.name,
		desc = achievement.desc or "custom_content_empty",
		icon = achievement.icon or DEFAULT_ICON,
		display_completion_ui = achievement.display_completion_ui,
		completed = function (statistics_db, stats_id)
			return achievement:is_completed(statistics_db, stats_id)
		end,
		progress = goal > 1 and function (statistics_db, stats_id)
			return { math.min(achievement:count(statistics_db, stats_id), goal), goal }
		end or nil,
		-- The parts, by name, and whether each is done, which the book lists under the achievement
		requirements = parts and function (statistics_db, stats_id)
			local list = {}

			for i, part in ipairs(parts) do
				list[i] = {
					name = part.name,
					completed = (statistics_db:get_persistent_stat(stats_id, part.statistic) or 0) > 0,
				}
			end

			return list
		end or nil,
	}
end

-- Group names can be any length, so in Custom Missions a part's name stays on one line and shrinks to fit. Other
-- categories get the game's settings back.
local PART_NAME_STYLES = { "text", "text_hover", "text_selected", "text_shadow" }
local PART_NAME_MARGIN = 40

-- Copies a table and the tables in it. It leaves out each table's link to the table it is in ("parent"), which the
-- game adds when it draws a widget.
local function copy_without_parents(source)
	local copy = {}

	for key, value in pairs(source) do
		if key ~= "parent" then
			copy[key] = type(value) == "table" and copy_without_parents(value) or value
		end
	end

	return copy
end

-- A tab's list has 11 items for its category's parts (CATEGORY_LIST_LIMIT), and the game fills one for each part.
-- Custom Missions can have more parts, so its tab gets an item for each, copied from the first. The list is as tall as
-- its parts, and the book scrolls its tabs.
local function add_list_items(widget, count)
	local list_content = widget.content.list_content
	local item_styles = widget.style.list_style.item_styles

	if #list_content >= count then
		return
	end

	for index = #list_content + 1, count do
		list_content[index] = copy_without_parents(list_content[1])
		list_content[index].button_hotspot = {}
		item_styles[index] = copy_without_parents(item_styles[1])
	end

	-- The list's pass counts its items the first time it draws, so it has to count them again.
	local element = widget.element

	for i, pass in ipairs(element.passes) do
		if pass.pass_type == "list_pass" and pass.content_id == "list_content" then
			element.pass_data[i].num_list_elements = nil
		end
	end
end

-- A level's map picture goes in the dark octagon opening of an entry's icon frame. The picture is drawn larger than
-- the opening to fill its corners, and only the part inside the opening is shown.
local FRAME_OFFSET_X = -50
local FRAME_SIZE = { 172, 181 }
local OPENING = { left = 28, top = 26, width = 127, height = 128, corner = 26 }
local LEVEL_PICTURE_SIZE = { 153, 153 }
local LEVEL_PICTURE_OFFSET = {
	FRAME_OFFSET_X + OPENING.left + OPENING.width / 2 - LEVEL_PICTURE_SIZE[1] / 2,
	FRAME_SIZE[2] / 2 - OPENING.top - OPENING.height / 2,
}

-- Where the opening is in the picture: its left and top edges, from the picture's left and top
local OPENING_IN_PICTURE_LEFT = FRAME_OFFSET_X + OPENING.left - LEVEL_PICTURE_OFFSET[1]
local OPENING_IN_PICTURE_TOP = LEVEL_PICTURE_SIZE[2] / 2 - (FRAME_SIZE[2] / 2 - OPENING.top - LEVEL_PICTURE_OFFSET[2])

-- The styles that show an entry's reward. Custom achievements have none, so they're hidden.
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

-- The index of the Custom Missions category among the book's achievement categories, and of the part in it of a
-- level's group
local function category_indices(book, level_key)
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

-- Adds a Custom Missions category to Okri's Challenges, with a part for each map group that has achievements.
local QuestBook = {}

QuestBook.__index = QuestBook

-- Makes the book's category and hooks the book. The registry has the levels' records.
function QuestBook.new(registry)
	local self = setmetatable({
		_registry = registry,
		-- What this mod has added to the book.
		_book = {
			category = nil,
			achievements = {},
			levels = {},
			icons = {},
			icons_by_level = {},
		},
	}, QuestBook)
	local book = self._book

	mod:hook("HeroViewStateAchievements", "on_enter", function (func, self, params, ...)
		local tab_state = params and type(params.start_state) == "table" and params.start_state[2]
		local part_index = tab_state and tab_state.custom_content_part
		local result = func(self, params, ...)

		-- The book opens at the category's first part, so this switches to the level's part.
		if part_index then
			self:_on_tab_list_pressed(part_index, true)
		end

		return result
	end)

	mod:hook("HeroViewStateAchievements", "_populate_tab", function (func, self, widget, categories)
		add_list_items(widget, #categories)
		func(self, widget, categories)

		local fits_one_line = book.category ~= nil and categories == book.category.categories

		for _, item_style in ipairs(widget.style.list_style.item_styles) do
			for _, style_id in ipairs(PART_NAME_STYLES) do
				local style = item_style[style_id]

				if style then
					style.custom_content_font_size = style.custom_content_font_size or style.font_size
					style.font_size = style.custom_content_font_size
					style.word_wrap = not fits_one_line
					style.dynamic_font_size = fits_one_line
					style.area_size = fits_one_line and { item_style.size[1] - PART_NAME_MARGIN * 2, item_style.size[2] }
						or nil
				end
			end
		end
	end)

	-- Draws the map picture cut to the opening's octagon, as the entry's icon. The book's mask is the list's rectangle,
	-- so the picture is drawn as rectangles of it, one for each pixel of the corners' cut, each narrower and taller than
	-- the one before, which together cover the octagon. Each is a part of the picture, drawn where that part goes, with
	-- the picture's masked material where the style asks for it, so the list still cuts it off when it is scrolled.
	UIPasses.custom_content_level_picture = {
		init = function ()
			return nil
		end,
		draw = function (ui_renderer, pass_data, ui_scenegraph, pass_definition, ui_style, ui_content, position, size)
			local texture_size = ui_style.texture_size

			UIUtils.align_box_inplace(ui_style, position, size, texture_size)

			local picture = ui_content[pass_definition.texture_id]
			local width, height = texture_size[1], texture_size[2]
			local picture_top = position[2] + height

			for cut = 0, OPENING.corner do
				local left = OPENING_IN_PICTURE_LEFT + cut
				local right = OPENING_IN_PICTURE_LEFT + OPENING.width - cut
				local top = OPENING_IN_PICTURE_TOP + OPENING.corner - cut
				local bottom = OPENING_IN_PICTURE_TOP + OPENING.height - OPENING.corner + cut

				UIRenderer.draw_texture_uv(ui_renderer, picture,
					{ position[1] + left, picture_top - bottom, position[3] },
					{ right - left, bottom - top },
					{ { left / width, top / height }, { right / width, bottom / height } },
					ui_style.color, ui_style.masked)
			end
		end,
	}

	-- A custom achievement's entry shows its level's map picture as its icon, unless it names one, and hides the reward.
	-- A complete one says "Completed" in place of "Reward Claimed".
	mod:hook_safe("HeroViewStateAchievements", "_create_entries", function (self)
		for _, widget in ipairs(self._achievement_widgets or {}) do
			local content, style = widget.content, widget.style
			local achievement = book.achievements[content.achievement_id]

			if achievement then
				if not achievement.icon then
					content.icon = book.icons_by_level[book.levels[content.achievement_id]]
					style.icon.texture_size = LEVEL_PICTURE_SIZE
					style.icon.offset = { LEVEL_PICTURE_OFFSET[1], LEVEL_PICTURE_OFFSET[2], style.icon.offset[3] }

					-- Every entry's widget has the same list of passes, the definition's. This entry gets a list of its
					-- own, with its own icon pass, so no other entry's icon is drawn differently.
					local passes = {}

					for i, pass in ipairs(widget.element.passes) do
						if pass.pass_type == "texture" and pass.style_id == "icon" then
							pass = table.shallow_copy(pass)
							pass.pass_type = "custom_content_level_picture"
						end

						passes[i] = pass
					end

					widget.element.passes = passes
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

	-- A custom achievement has no reward, and the backend doesn't know it, so it is never claimed there. The book shows
	-- a complete achievement that isn't claimed as waiting to be claimed, and claiming it would send the backend its id.
	-- So a complete custom achievement counts as claimed, and the book shows it done.
	mod:hook_safe("AchievementManager", "_setup_achievement_data", function (self, achievement_id)
		local data = book.achievements[achievement_id] and self._achievement_data[achievement_id]

		if data then
			data.claimed = data.completed
		end
	end)

	return self
end

-- Takes the category, the templates and the book icons out, as a mod reload or a new setup needs
function QuestBook:remove()
	local book = self._book

	for i = #outline.categories, 1, -1 do
		if outline.categories[i] == book.category then
			table.remove(outline.categories, i)
		end
	end

	remove_from_achievement_manager(book)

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

-- Adds the category and the templates, once every mod has added its levels
function QuestBook:setup()
	self:remove()

	local registry = self._registry
	local book = self._book
	local sub_categories = {}

	for i, group in ipairs(groups_with_achievements(registry)) do
		local entries = {}

		for _, level_key in ipairs(group.level_keys) do
			local level = registry:find(level_key)

			-- A level without its own picture uses a game picture, which is already an atlas texture.
			local level_image = LevelSettings[level_key].level_image

			book.icons_by_level[level_key] = level.definition.level_image_material and add_book_icon(book, level_image)
				or level_image

			for _, achievement in ipairs(level.achievements) do
				local template = create_template(achievement)

				AchievementTemplates.achievements[template.id] = template
				book.achievements[template.id] = achievement
				book.levels[template.id] = level_key
				entries[#entries + 1] = template.id
			end
		end

		sub_categories[#sub_categories + 1] = {
			name = group.text_id,
			sorting = i,
			type = "achievements",
			level_keys = group.level_keys,
			entries = entries,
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

	add_to_achievement_manager(book)
end

-- How many of a level's achievements the player on this machine has completed, and how many it has: nil when the book
-- has none of the level's
function QuestBook:challenge_counts(level_key)
	local _, part_index = category_indices(self._book, level_key)
	local player = Managers.player:local_player()

	if not part_index or not player then
		return nil
	end

	local statistics_db = Managers.player:statistics_db()
	local achievements = self._registry:find(level_key).achievements
	local completed = 0

	for _, achievement in ipairs(achievements) do
		if achievement:is_completed(statistics_db, player:stats_id()) then
			completed = completed + 1
		end
	end

	return completed, #achievements
end

-- Opens the book at the part with a level's achievements, as the game's own pop-ups open it at a tab
-- (common_popup_settings.lua)
function QuestBook:open(level_key)
	local category_index, part_index = category_indices(self._book, level_key)

	if not part_index then
		return
	end

	-- The hero view passes menu_sub_state_name to the achievements view as start_state
	Managers.ui:handle_transition("hero_view_force", {
		menu_state_name = "achievements",
		use_fade = true,
		menu_sub_state_name = {
			{ layout_name = "achievements" },
			{ tab_index = category_index, custom_content_part = part_index },
		},
	})
end

return QuestBook
