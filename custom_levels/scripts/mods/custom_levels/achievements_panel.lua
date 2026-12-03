local mod = get_mod("custom_levels")

-- Lists a custom mission's achievements in the mission panel, under the description. Each one is a line with a
-- checkbox, ticked once it is complete, and its name, with its count when its goal is above 1. Hovering over a line
-- shows the achievement's description. Achievements that are hidden and not complete are left out. The description
-- gives up the bottom of its space to the list, and its text shrinks to fit.

local ROW_HEIGHT = 30

-- The space between the description and the list
local LIST_GAP = 10

local ROW_NAME_PREFIX = "custom_levels_achievement_"

-- The checkbox looks like the weave window's (start_game_window_weave_info_definitions.lua).
local CHECKBOX_SIZE = { 25, 25 }
local CHECKBOX_OFFSET = { 0, ROW_HEIGHT / 2 - CHECKBOX_SIZE[2] / 2 + 2, 3 }
local MARKER_SIZE = { 22, 16 }
local MARKER_OFFSET = { CHECKBOX_OFFSET[1] + 4, CHECKBOX_OFFSET[2] + MARKER_SIZE[2] / 2 - 1, CHECKBOX_OFFSET[3] + 2 }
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

local function text_style(color_name, offset_x, offset_y)
	return {
		font_size = 22,
		font_type = "hell_shark",
		horizontal_alignment = "left",
		vertical_alignment = "center",
		dynamic_font_size = true,
		word_wrap = false,
		text_color = Colors.get_color_table_with_alpha(color_name, 255),
		size = { description_size[1] - TEXT_OFFSET_X, ROW_HEIGHT },
		offset = { offset_x, offset_y, 3 },
	}
end

local function create_row_widget(text, description, completed)
	local frame_settings = UIFrameSettings.menu_frame_06
	local definition = {
		scenegraph_id = "custom_levels_achievement",
		element = {
			passes = {
				{
					pass_type = "hotspot",
					content_id = "hotspot",
				},
				{
					pass_type = "rect",
					style_id = "checkbox_background",
				},
				{
					pass_type = "texture_frame",
					style_id = "checkbox_frame",
					texture_id = "checkbox_frame",
				},
				{
					pass_type = "texture",
					style_id = "checkbox_marker",
					texture_id = "checkbox_marker",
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
			checkbox_frame = frame_settings.texture,
			checkbox_marker = "matchmaking_checkbox",
			completed = completed,
			text = text,
			description = description,
		},
		style = {
			checkbox_background = {
				size = CHECKBOX_SIZE,
				offset = CHECKBOX_OFFSET,
				color = { 255, 0, 0, 0 },
			},
			checkbox_frame = {
				size = CHECKBOX_SIZE,
				texture_size = frame_settings.texture_size,
				texture_sizes = frame_settings.texture_sizes,
				offset = { CHECKBOX_OFFSET[1], CHECKBOX_OFFSET[2], CHECKBOX_OFFSET[3] + 1 },
				color = { 255, 255, 255, 255 },
			},
			checkbox_marker = {
				size = MARKER_SIZE,
				offset = MARKER_OFFSET,
				color = Colors.get_color_table_with_alpha("white", 255),
			},
			text = text_style("font_default", TEXT_OFFSET_X, 0),
			text_shadow = text_style("black", TEXT_OFFSET_X + 2, -2),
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
