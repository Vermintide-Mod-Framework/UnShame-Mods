local mod = get_mod("custom_levels")

-- Lists a custom mission's achievements in the mission panel, under the description. Each one is a line with its name,
-- and its count when its goal is above 1. A complete one is green with a check mark in front, as the panel's completed
-- difficulty is. Hovering over a line shows the achievement's description. Achievements that are hidden and not
-- complete are left out. The description gives up the bottom of its space to the list, and its text shrinks to fit.

local ROW_HEIGHT = 30

-- The space between the description and the list
local LIST_GAP = 10

local ROW_NAME_PREFIX = "custom_levels_achievement_"

-- The check mark is the completed difficulty's (start_game_window_mission_selection_console_definitions.lua).
local CHECKMARK_SIZE = { 27.75, 23.25 }
local CHECKMARK_OFFSET = { 0, (ROW_HEIGHT - CHECKMARK_SIZE[2]) / 2, 2 }
local TEXT_OFFSET_X = 35

-- The description's own size, before the list takes part of it
local description_size

-- Adds the places for the shorter description and the list's lines to the window's layout before the window builds it.
local function add_scenegraph(scenegraph_definition)
	description_size = scenegraph_definition.description_text.size

	scenegraph_definition.custom_levels_description = {
		parent = "description_text",
		horizontal_alignment = "center",
		vertical_alignment = "top",
		size = { description_size[1], description_size[2] },
		position = { 0, 0, 0 },
	}
	scenegraph_definition.custom_levels_achievement = {
		parent = "description_text",
		horizontal_alignment = "center",
		vertical_alignment = "bottom",
		size = { description_size[1], ROW_HEIGHT },
		position = { 0, 0, 1 },
	}
end

-- The shadow is 1 pixel down and right, under the text, as the completed difficulty's is.
local function text_style(color_name, offset_x, offset_y, offset_z)
	return {
		font_size = 24,
		font_type = "hell_shark",
		horizontal_alignment = "left",
		vertical_alignment = "center",
		dynamic_font_size = true,
		word_wrap = false,
		text_color = Colors.get_color_table_with_alpha(color_name, 255),
		size = { description_size[1] - TEXT_OFFSET_X, ROW_HEIGHT },
		offset = { offset_x, offset_y, offset_z },
	}
end

local function create_row_widget(text, description, completed)
	local definition = {
		scenegraph_id = "custom_levels_achievement",
		element = {
			passes = {
				{
					pass_type = "hotspot",
					content_id = "hotspot",
				},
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
					pass_type = "tooltip_text",
					style_id = "tooltip_text",
					text_id = "description",
					content_check_function = function (content)
						return content.description ~= "" and content.hotspot.is_hover
					end,
				},
			},
		},
		content = {
			hotspot = {},
			checkmark = "matchmaking_checkbox",
			completed = completed,
			text = text,
			description = description,
		},
		style = {
			checkmark = {
				size = CHECKMARK_SIZE,
				offset = CHECKMARK_OFFSET,
				color = Colors.get_color_table_with_alpha("online_green", 255),
			},
			text = text_style(completed and "online_green" or "font_default", TEXT_OFFSET_X, 0, 2),
			text_shadow = text_style("black", TEXT_OFFSET_X + 1, -1, 1),
			-- As the versus lobby's tooltips
			tooltip_text = {
				font_size = 18,
				font_type = "hell_shark",
				horizontal_alignment = "left",
				vertical_alignment = "top",
				localize = false,
				max_width = 500,
				text_color = Colors.get_color_table_with_alpha("white", 255),
				offset = { 0, 0, 20 },
			},
		},
		offset = { 0, 0, 0 },
	}

	return UIWidget.init(definition)
end

-- Shows the achievements of the window's selected level, or none for a level that isn't a custom one. The window
-- draws the lines with its loot objectives.
local function show(window, level_key)
	local widgets = window._loot_object_widgets

	for name in pairs(widgets) do
		if string.find(name, ROW_NAME_PREFIX, 1, true) == 1 then
			widgets[name] = nil
		end
	end

	local entry = mod._registered_levels[level_key]
	local shown = {}

	for _, achievement in ipairs(entry and entry.achievements or {}) do
		local count = window._statistics_db:get_persistent_stat(window._stats_id, achievement.statistic)
		local completed = count >= achievement.goal

		if completed or not achievement.hidden then
			shown[#shown + 1] = { achievement = achievement, count = math.min(count, achievement.goal), completed = completed }
		end
	end

	for i, row in ipairs(shown) do
		local achievement = row.achievement
		local text = Localize(achievement.name)

		-- The quest book writes a count this way.
		if achievement.goal > 1 then
			text = text .. " (" .. row.count .. "/" .. achievement.goal .. ")"
		end

		local description = achievement.description and Localize(achievement.description) or ""
		local widget = create_row_widget(text, description, row.completed)

		widget.offset[2] = (#shown - i) * ROW_HEIGHT
		widgets[ROW_NAME_PREFIX .. i] = widget
	end

	local list_height = #shown > 0 and #shown * ROW_HEIGHT + LIST_GAP or 0

	window._ui_scenegraph.custom_levels_description.size[2] = description_size[2] - list_height
	window._widgets_by_name.description_text.scenegraph_id = #shown > 0 and "custom_levels_description"
		or "description_text"
end

return {
	add_scenegraph = add_scenegraph,
	show = show,
}
