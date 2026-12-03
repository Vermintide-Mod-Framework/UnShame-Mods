local mod = get_mod("custom_levels")

-- Shows a custom mission's achievements in the mission panel. The panel's grid of loot counters gets an Achievements
-- counter with how many of them are complete. While it is hovered, the description's box shows the list of
-- achievements in place of the description. Achievements that are hidden and not complete are neither counted nor
-- listed.

-- The names of this file's widgets among the window's loot objective widgets, which the window draws.
local WIDGET_NAME_PREFIX = "custom_levels_achievements"
local COUNTER_NAME = "custom_levels_achievements_counter"
local ENTRY_NAME_PREFIX = "custom_levels_achievements_entry_"
local SCROLLBAR_NAME = "custom_levels_achievements_scrollbar"

-- The counter is drawn like the game's loot counters (create_loot_widget in the mission window's definitions): an
-- icon in an 80 by 90 slot, and the title and the count to its right.
local SLOT_SIZE = { 80, 90 }
local SLOT_TEXT_GAP = 15
local SLOT_TEXT_WIDTH = 150

-- The quest book's achievement symbol, and the frame it lights up with.
local ICON = "achievement_symbol_book"
local ICON_GLOW = "achievement_symbol_book_glow_1"
local ICON_SIZE = { 63, 58 }

-- In the list, each achievement has a line with its name, and its description under it.
local ROW_HEIGHT = 30
local ENTRY_GAP = 10
local DESCRIPTION_FONT_SIZE = 20

-- The check mark is the completed difficulty's (start_game_window_mission_selection_console_definitions.lua).
local CHECKMARK_SIZE = { 27.75, 23.25 }
local CHECKMARK_OFFSET = { 0, (ROW_HEIGHT - CHECKMARK_SIZE[2]) / 2, 2 }
local TEXT_OFFSET_X = 35

-- A list that doesn't fit has the game's thin scrollbar on the right of the box, as wide as the item customization
-- window's. The lines always leave room for it.
local SCROLLBAR_WIDTH = 6
local SCROLLBAR_GAP = 10

local HOVER_SOUND = "play_gui_lobby_button_02_mission_act_hover"

-- The size of the description's box, which the list is drawn in
local list_size

-- The width of a name or a description in the list
local function text_width()
	return list_size[1] - TEXT_OFFSET_X - SCROLLBAR_GAP - SCROLLBAR_WIDTH
end

-- Adds the places of the list's first line and its scrollbar to the window's layout before the window builds it.
local function add_scenegraph(scenegraph_definition)
	list_size = scenegraph_definition.description_text.size

	scenegraph_definition.custom_levels_achievement = {
		parent = "description_text",
		horizontal_alignment = "center",
		vertical_alignment = "top",
		size = { list_size[1], ROW_HEIGHT },
		position = { 0, 0, 1 },
	}
	scenegraph_definition.custom_levels_achievement_scrollbar = {
		parent = "description_text",
		horizontal_alignment = "right",
		vertical_alignment = "top",
		size = { SCROLLBAR_WIDTH, list_size[2] },
		position = { 0, 0, 1 },
	}
end

-- The counter's title and count, with their shadows 1 pixel down and right, as the game's loot counters have.
local function slot_text_style(vertical_alignment, color, offset)
	return {
		font_size = 32,
		font_type = "hell_shark_header",
		horizontal_alignment = "left",
		vertical_alignment = vertical_alignment,
		area_size = { SLOT_TEXT_WIDTH, 300 },
		text_color = color,
		offset = offset,
	}
end

local function create_counter_widget(completed_count, count, offset)
	local all_completed = completed_count == count
	local text_x = SLOT_SIZE[1] + SLOT_TEXT_GAP
	local title_y = SLOT_SIZE[2] - 50
	local definition = {
		scenegraph_id = "loot_objective",
		element = {
			passes = {
				{
					pass_type = "hotspot",
					content_id = "hotspot",
					style_id = "hotspot",
				},
				{
					pass_type = "texture",
					style_id = "icon",
					texture_id = "icon",
				},
				{
					pass_type = "texture",
					style_id = "glow_icon",
					texture_id = "glow_icon",
					content_check_function = function (content)
						return content.hotspot.is_hover
					end,
				},
				{
					pass_type = "text",
					style_id = "text",
					text_id = "text",
				},
				{
					pass_type = "text",
					style_id = "text_shadow",
					text_id = "text",
				},
				{
					pass_type = "text",
					style_id = "counter_text",
					text_id = "counter_text",
				},
				{
					pass_type = "text",
					style_id = "counter_text_shadow",
					text_id = "counter_text",
				},
				{
					pass_type = "texture",
					style_id = "checkmark",
					texture_id = "checkmark",
					content_check_function = function (content)
						return content.all_completed
					end,
				},
			},
		},
		content = {
			hotspot = {},
			icon = ICON,
			glow_icon = ICON_GLOW,
			checkmark = "matchmaking_checkbox",
			all_completed = all_completed,
			text = Localize("achv_menu_achievements_category_title"),
			counter_text = completed_count .. "/" .. count,
		},
		style = {
			hotspot = {
				size = { text_x + SLOT_TEXT_WIDTH, SLOT_SIZE[2] },
				offset = { 0, 0, 0 },
			},
			icon = {
				horizontal_alignment = "left",
				vertical_alignment = "top",
				color = { 255, 255, 255, 255 },
				texture_size = ICON_SIZE,
				offset = { (SLOT_SIZE[1] - ICON_SIZE[1]) / 2, -(SLOT_SIZE[2] - ICON_SIZE[2]) / 2, 1 },
			},
			glow_icon = {
				horizontal_alignment = "left",
				vertical_alignment = "top",
				color = { 255, 255, 255, 255 },
				texture_size = ICON_SIZE,
				offset = { (SLOT_SIZE[1] - ICON_SIZE[1]) / 2, -(SLOT_SIZE[2] - ICON_SIZE[2]) / 2, 2 },
			},
			text = slot_text_style("bottom", Colors.get_table("font_title"), { text_x, title_y, 1 }),
			text_shadow = slot_text_style("bottom", Colors.get_table("black"), { text_x + 1, title_y - 1, 0 }),
			counter_text = slot_text_style("top",
				Colors.get_table(all_completed and "online_green" or "font_default"), { text_x, -40, 10 }),
			counter_text_shadow = slot_text_style("top", Colors.get_table("black"), { text_x + 1, -41, 0 }),
			checkmark = {
				color = Colors.get_table("online_green"),
				texture_size = CHECKMARK_SIZE,
				offset = { 68, 20, 5 },
			},
		},
		offset = { offset[1], offset[2], 0 },
	}

	return UIWidget.init(definition)
end

-- The shadow is 1 pixel down and right, under the text, as the completed difficulty's is.
local function name_style(color_name, offset_x, offset_y, offset_z)
	return {
		font_size = 24,
		font_type = "hell_shark",
		horizontal_alignment = "left",
		vertical_alignment = "center",
		dynamic_font_size = true,
		word_wrap = false,
		text_color = Colors.get_color_table_with_alpha(color_name, 255),
		size = { text_width(), ROW_HEIGHT },
		offset = { offset_x, offset_y, offset_z },
	}
end

local function description_style(color_name, height, offset_x, offset_y, offset_z)
	return {
		font_size = DESCRIPTION_FONT_SIZE,
		font_type = "hell_shark",
		horizontal_alignment = "left",
		vertical_alignment = "top",
		localize = false,
		word_wrap = true,
		text_color = Colors.get_color_table_with_alpha(color_name, 255),
		size = { text_width(), height },
		offset = { offset_x, offset_y - height, offset_z },
	}
end

-- Returns an achievement's widget for the list, and how high it is. The description is under the name's line.
local function create_entry_widget(ui_renderer, name, description, completed)
	local description_height = 0

	if description ~= "" then
		description_height = UIUtils.get_text_height(ui_renderer, { text_width(), 0 },
			description_style("font_default", 0, 0, 0, 0), description)
	end

	local definition = {
		scenegraph_id = "custom_levels_achievement",
		element = {
			passes = {
				{
					pass_type = "texture",
					style_id = "checkmark",
					texture_id = "checkmark",
					content_check_function = function (content)
						return content.completed
					end,
				},
				{
					pass_type = "text",
					style_id = "text",
					text_id = "text",
				},
				{
					pass_type = "text",
					style_id = "text_shadow",
					text_id = "text",
				},
				{
					pass_type = "text",
					style_id = "description",
					text_id = "description",
				},
				{
					pass_type = "text",
					style_id = "description_shadow",
					text_id = "description",
				},
			},
		},
		content = {
			checkmark = "matchmaking_checkbox",
			completed = completed,
			text = name,
			description = description,
		},
		style = {
			checkmark = {
				size = CHECKMARK_SIZE,
				offset = CHECKMARK_OFFSET,
				color = Colors.get_color_table_with_alpha("online_green", 255),
			},
			text = name_style(completed and "online_green" or "font_default", TEXT_OFFSET_X, 0, 2),
			text_shadow = name_style("black", TEXT_OFFSET_X + 1, -1, 1),
			description = description_style("font_default", description_height, TEXT_OFFSET_X, 0, 2),
			description_shadow = description_style("black", description_height, TEXT_OFFSET_X + 1, -1, 1),
		},
		offset = { 0, 0, 0 },
	}

	return UIWidget.init(definition), ROW_HEIGHT + description_height
end

-- Puts the list's achievements that fit in the box, from the one it is scrolled to, among the drawn widgets, or the
-- description back in the box when the list is hidden.
local function update_list(window)
	local widgets = window._loot_object_widgets
	local entries = window._custom_levels_achievement_entries

	for name in pairs(widgets) do
		if string.find(name, ENTRY_NAME_PREFIX, 1, true) == 1 then
			widgets[name] = nil
		end
	end

	local list_open = window._custom_levels_achievement_list_open and #entries > 0

	window._widgets_by_name.description_text.content.text = list_open and "" or window._custom_levels_description

	local scrollbar = window._custom_levels_achievement_scrollbar

	widgets[SCROLLBAR_NAME] = list_open and scrollbar or nil

	if not list_open then
		return
	end

	-- The scrollbar's value goes from 0 with the list at its top to 1 at its bottom.
	if scrollbar then
		scrollbar.content.scroll_bar_info.value = (window._custom_levels_achievement_first - 1)
			/ (window._custom_levels_achievement_last_first - 1)
	end

	local top = 0

	for i = window._custom_levels_achievement_first, #entries do
		local entry = entries[i]

		if i > window._custom_levels_achievement_first and top + entry.height > list_size[2] then
			break
		end

		entry.widget.offset[2] = -top
		widgets[ENTRY_NAME_PREFIX .. i] = entry.widget
		top = top + entry.height + ENTRY_GAP
	end
end

-- Returns the first achievement the list can be scrolled to: the one from which the rest of them fit in the box.
local function last_first_entry(entries)
	local last_first = #entries
	local used = entries[#entries].height

	for i = #entries - 1, 1, -1 do
		used = used + ENTRY_GAP + entries[i].height

		if used > list_size[2] then
			break
		end

		last_first = i
	end

	return last_first
end

-- Returns the grid position of the counter: the painting scraps' on a mission with loot objectives, since custom
-- missions have none, and otherwise under the completed difficulty, which is the grid's first entry.
local function counter_offset(window, level_key)
	if not LevelSettings[level_key].loot_objectives then
		return { 0, 0 }
	end

	local widgets = window._loot_object_widgets
	local painting_scraps = widgets.painting_scrap_counter

	if not painting_scraps then
		return nil
	end

	widgets.painting_scrap_counter = nil

	return painting_scraps.offset
end

-- Shows the counter for the achievements of the window's selected level. A level that isn't a custom one, or has none
-- to show, gets none. Called after the window has set up the panel for the level.
local function show(window, level_key)
	local widgets = window._loot_object_widgets

	for name in pairs(widgets) do
		if string.find(name, WIDGET_NAME_PREFIX, 1, true) == 1 then
			widgets[name] = nil
		end
	end

	local entry = level_key and mod._registered_levels[level_key]
	local entries = {}
	local completed_count = 0

	for _, achievement in ipairs(entry and entry.achievements or {}) do
		local count = window._statistics_db:get_persistent_stat(window._stats_id, achievement.statistic)
		local completed = count >= achievement.goal

		if completed or not achievement.hidden then
			local name = Localize(achievement.name)

			-- The quest book writes a count this way.
			if achievement.goal > 1 then
				name = name .. " (" .. math.min(count, achievement.goal) .. "/" .. achievement.goal .. ")"
			end

			local description = achievement.description and Localize(achievement.description) or ""
			local widget, height = create_entry_widget(window._ui_top_renderer, name, description, completed)

			entries[#entries + 1] = { widget = widget, height = height }
			completed_count = completed_count + (completed and 1 or 0)
		end
	end

	window._custom_levels_achievement_entries = entries
	window._custom_levels_achievement_list_open = false
	window._custom_levels_achievement_first = 1
	window._custom_levels_achievement_last_first = #entries > 0 and last_first_entry(entries) or 1
	window._custom_levels_description = window._widgets_by_name.description_text.content.text
	window._custom_levels_achievement_scrollbar = nil

	if window._custom_levels_achievement_last_first > 1 then
		local list_height = (#entries - 1) * ENTRY_GAP

		for _, list_entry in ipairs(entries) do
			list_height = list_height + list_entry.height
		end

		local scrollbar = UIWidget.init(UIWidgets.create_scrollbar("custom_levels_achievement_scrollbar",
			{ SCROLLBAR_WIDTH, list_size[2] }))

		-- The thumb is as long, compared with the bar, as the box is compared with the whole list.
		scrollbar.content.scroll_bar_info.bar_height_percentage = list_size[2] / list_height
		window._custom_levels_achievement_scrollbar = scrollbar
	end

	local offset = #entries > 0 and counter_offset(window, level_key)

	if offset then
		widgets[COUNTER_NAME] = create_counter_widget(completed_count, #entries, offset)
	end

	update_list(window)
end

-- Shows the list while the counter is hovered, and scrolls it with the mouse wheel.
local function handle_input(window, input_service)
	local counter = window._loot_object_widgets[COUNTER_NAME]

	if not counter then
		return
	end

	local hotspot = counter.content.hotspot
	local hovered = hotspot.is_hover or false

	if hotspot.on_hover_enter then
		window:_play_sound(HOVER_SOUND)
	end

	if hovered ~= window._custom_levels_achievement_list_open then
		window._custom_levels_achievement_list_open = hovered
		window._custom_levels_achievement_first = 1

		update_list(window)
	end

	if not hovered then
		return
	end

	local scroll = input_service:get("scroll_axis")[2]

	if scroll == 0 then
		return
	end

	local first = math.clamp(window._custom_levels_achievement_first - math.sign(scroll), 1,
		window._custom_levels_achievement_last_first)

	if first ~= window._custom_levels_achievement_first then
		window._custom_levels_achievement_first = first

		update_list(window)
	end
end

return {
	add_scenegraph = add_scenegraph,
	show = show,
	handle_input = handle_input,
}
