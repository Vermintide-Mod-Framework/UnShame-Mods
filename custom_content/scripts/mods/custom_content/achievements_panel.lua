local mod = get_mod("custom_content")

-- Shows a custom mission's achievements in the mission panel. The panel's grid of loot counters gets an Achievements
-- counter with how many of them are complete. The description's box switches between the description and the list of
-- achievements on its own, and shows the list while the counter is hovered. Achievements that are hidden and not
-- complete are neither counted nor listed.

-- The names of this file's widgets among the window's loot objective widgets, which the window draws.
local WIDGET_NAME_PREFIX = "custom_content_achievements"
local COUNTER_NAME = "custom_content_achievements_counter"
local ENTRY_NAME_PREFIX = "custom_content_achievements_entry_"
local SCROLLBAR_NAME = "custom_content_achievements_scrollbar"
local MASK_NAME = "custom_content_achievements_mask"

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

-- The list is cut off at the box's edges, and fades out over this many pixels at an edge where more of it is past it.
local MASK_EDGE_HEIGHT = 10

-- The box shows the description for this many seconds, then the list. A list that fits shows for LIST_TIME, and one
-- that scrolls until it has scrolled to its end and waited there. A mission without a description always shows the
-- list.
local DESCRIPTION_TIME = 4
local LIST_TIME = 6

-- A list that doesn't fit scrolls on its own this long after it shows or the mouse wheel was last used, at this many
-- pixels a second, and waits this long at its end.
local AUTO_SCROLL_DELAY = 2
local AUTO_SCROLL_SPEED = 25
local AUTO_SCROLL_END_WAIT = 2

-- The mouse wheel moves the list this many pixels a notch. The list glides to where it is going: each second it
-- closes this many times the distance, for the part of a second that passed.
local WHEEL_STEP = 40
local GLIDE_SPEED = 10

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

	scenegraph_definition.custom_content_achievement = {
		parent = "description_text",
		horizontal_alignment = "center",
		vertical_alignment = "top",
		size = { list_size[1], ROW_HEIGHT },
		position = { 0, 0, 1 },
	}
	scenegraph_definition.custom_content_achievement_scrollbar = {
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

-- The shadow is 1 pixel down and right, under the text, as the completed difficulty's is. The list's text is drawn
-- with the masked font, so that it is cut off at the edges of the box.
local function name_style(color_name, offset_x, offset_y, offset_z)
	return {
		font_size = 24,
		font_type = "hell_shark_masked",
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
		font_type = "hell_shark_masked",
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
		scenegraph_id = "custom_content_achievement",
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
				masked = true,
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

-- The mask the list's masked text and check marks are drawn in, as the item customization window's
-- (create_scroll_mask in hero_window_item_customization_definitions.lua): the box, with a fading strip at an edge
-- where more of the list is past it.
local function create_mask_widget()
	local width = list_size[1]
	local white = { 255, 255, 255, 255 }

	return UIWidget.init({
		scenegraph_id = "description_text",
		element = {
			passes = {
				-- For whether the cursor is over the list
				{
					pass_type = "hotspot",
					content_id = "hotspot",
				},
				{
					pass_type = "texture",
					style_id = "mask",
					texture_id = "mask",
				},
				{
					pass_type = "texture",
					style_id = "top_edge",
					texture_id = "edge",
					content_check_function = function (content)
						return content.top_edge
					end,
				},
				{
					pass_type = "rotated_texture",
					style_id = "bottom_edge",
					texture_id = "edge",
					content_check_function = function (content)
						return content.bottom_edge
					end,
				},
			},
		},
		content = {
			hotspot = {},
			mask = "mask_rect",
			edge = "mask_rect_edge_fade",
			top_edge = false,
			bottom_edge = false,
		},
		style = {
			mask = {
				size = { width, list_size[2] },
				offset = { 0, 0, 0 },
				color = white,
			},
			top_edge = {
				size = { width, MASK_EDGE_HEIGHT },
				offset = { 0, list_size[2] - MASK_EDGE_HEIGHT, 0 },
				color = white,
			},
			bottom_edge = {
				size = { width, MASK_EDGE_HEIGHT },
				offset = { 0, 0, 0 },
				angle = math.pi,
				pivot = { width / 2, MASK_EDGE_HEIGHT / 2 },
				color = white,
			},
		},
		offset = { 0, 0, 0 },
	})
end

-- Puts the description in the box, or the list scrolled to where it is: its achievements that are at least partly in
-- the box, the mask that cuts them off at its edges, and the scrollbar.
local function update_list(window)
	local list = window._custom_content_achievement_list
	local widgets = window._loot_object_widgets

	for name in pairs(widgets) do
		if string.find(name, ENTRY_NAME_PREFIX, 1, true) == 1 then
			widgets[name] = nil
		end
	end

	window._widgets_by_name.description_text.content.text = list.open and "" or list.description
	widgets[MASK_NAME] = list.open and list.mask or nil
	widgets[SCROLLBAR_NAME] = list.open and list.scrollbar or nil

	if not list.open then
		return
	end

	-- Whole pixels, so that the text stays sharp
	local scroll = math.floor(list.scroll + 0.5)
	local mask = list.mask
	local top_edge = scroll > 0
	local bottom_edge = scroll < list.max_scroll
	local top_fade = top_edge and MASK_EDGE_HEIGHT or 0
	local bottom_fade = bottom_edge and MASK_EDGE_HEIGHT or 0

	mask.content.top_edge = top_edge
	mask.content.bottom_edge = bottom_edge
	mask.style.mask.size[2] = list_size[2] - top_fade - bottom_fade
	mask.style.mask.offset[2] = bottom_fade

	-- The scrollbar's value goes from 0 with the list at its top to 1 at its bottom. The value set here is kept, to tell
	-- when the scrollbar is dragged.
	if list.scrollbar then
		list.scrollbar_value = scroll / list.max_scroll
		list.scrollbar.content.scroll_bar_info.value = list.scrollbar_value
	end

	for i, entry in ipairs(list.entries) do
		local entry_top = entry.top - scroll

		if entry_top < list_size[2] and entry_top + entry.height > 0 then
			entry.widget.offset[2] = -entry_top
			widgets[ENTRY_NAME_PREFIX .. i] = entry.widget
		end
	end
end

-- The game's loot counters, in the order the window puts them in its grid
local LOOT_COUNTERS = { "tome_counter", "painting_scrap_counter", "grimoire_counter" }

-- The gap between the grid's two columns, after a counter's text (_setup_mission_data in the mission window)
local GRID_COLUMN_GAP = 25

-- Whether a level's pickups include painting scraps, on any difficulty
local function spawns_painting_scraps(level_settings)
	for _, settings in pairs(level_settings.pickup_settings or {}) do
		if type(settings) == "table" then
			for _, pickups in ipairs({ settings, settings.primary or {}, settings.secondary or {} }) do
				if (tonumber(pickups.painting_scrap) or 0) > 0 then
					return true
				end
			end
		end
	end

	return false
end

-- Returns the grid position of the counter. On a mission without loot objectives, it is under the completed
-- difficulty, which is the grid's first entry. On a mission with loot objectives that spawns painting scraps, it is
-- in the grid's next free place, after the loot counters and the completed difficulty. Otherwise it takes the
-- painting scraps' place, as such a mission has none.
local function counter_offset(window, level_key)
	local level_settings = LevelSettings[level_key]

	if not level_settings.loot_objectives then
		return { 0, 0 }
	end

	local widgets = window._loot_object_widgets

	if spawns_painting_scraps(level_settings) then
		-- The completed difficulty always has its place after the loot counters, even before it is shown.
		local place = 1

		for _, name in ipairs(LOOT_COUNTERS) do
			place = place + (widgets[name] and 1 or 0)
		end

		local column = place % 2
		local row = math.floor(place / 2)

		return { column * (SLOT_SIZE[1] + SLOT_TEXT_WIDTH + GRID_COLUMN_GAP), -(row - 1) * SLOT_SIZE[2] }
	end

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

	-- Each achievement's place in the list, from the list's top
	local list_height = 0

	for _, list_entry in ipairs(entries) do
		list_entry.top = list_height
		list_height = list_height + list_entry.height + ENTRY_GAP
	end

	list_height = math.max(list_height - ENTRY_GAP, 0)

	local description = window._widgets_by_name.description_text.content.text

	-- keeps_list: whether the box always shows the list, for a mission without a description. open: whether the box
	-- shows the list. time_left: how long the description, or a list that fits, shows before the box switches. scroll:
	-- how far down the list is scrolled, in pixels, gliding to target. scroll_wait: how long until the list scrolls on
	-- its own, or leaves its end.
	local list = {
		entries = entries,
		description = description,
		mask = create_mask_widget(),
		max_scroll = math.max(list_height - list_size[2], 0),
		keeps_list = description == "",
		hovered = false,
		open = description == "" and #entries > 0,
		time_left = DESCRIPTION_TIME,
		scroll = 0,
		target = 0,
		scroll_wait = AUTO_SCROLL_DELAY,
	}

	if list.max_scroll > 0 then
		local scrollbar = UIWidget.init(UIWidgets.create_scrollbar("custom_content_achievement_scrollbar",
			{ SCROLLBAR_WIDTH, list_size[2] }))

		-- The thumb is as long, compared with the bar, as the box is compared with the whole list.
		scrollbar.content.scroll_bar_info.bar_height_percentage = list_size[2] / list_height
		list.scrollbar = scrollbar
	end

	window._custom_content_achievement_list = list

	local offset = #entries > 0 and counter_offset(window, level_key)

	if offset then
		widgets[COUNTER_NAME] = create_counter_widget(completed_count, #entries, offset)
	end

	update_list(window)
end

local function show_list(window)
	local list = window._custom_content_achievement_list

	list.open = true
	list.time_left = LIST_TIME
	list.scroll = 0
	list.target = 0
	list.scroll_wait = AUTO_SCROLL_DELAY

	update_list(window)
end

local function show_description(window)
	local list = window._custom_content_achievement_list

	list.open = false
	list.time_left = DESCRIPTION_TIME

	update_list(window)
end

-- Scrolls a list that doesn't fit: by dragging the scrollbar, with the mouse wheel while the counter or the list is
-- hovered, and on its own. Once it has waited at its end, the description shows again, or the list goes back to its
-- top while it or the counter is hovered or when the mission has no description.
local function scroll_list(window, input_service, dt)
	local list = window._custom_content_achievement_list
	local wheel = list.hovered and input_service:get("scroll_axis")[2] or 0
	local scroll_bar_info = list.scrollbar.content.scroll_bar_info

	if scroll_bar_info.is_held or scroll_bar_info.value ~= list.scrollbar_value then
		-- The scrollbar is being dragged, and the list goes straight where it says.
		list.target = scroll_bar_info.value * list.max_scroll
		list.scroll = list.target
		list.scroll_wait = AUTO_SCROLL_DELAY

		update_list(window)

		return
	elseif wheel ~= 0 then
		list.target = math.clamp(list.target - math.sign(wheel) * WHEEL_STEP, 0, list.max_scroll)
		list.scroll_wait = AUTO_SCROLL_DELAY
	else
		list.scroll_wait = list.scroll_wait - dt

		if list.scroll_wait <= 0 then
			if list.target < list.max_scroll then
				list.target = math.min(list.target + AUTO_SCROLL_SPEED * dt, list.max_scroll)

				if list.target == list.max_scroll then
					list.scroll_wait = AUTO_SCROLL_END_WAIT
				end
			elseif list.hovered or list.keeps_list then
				list.target = 0
				list.scroll_wait = AUTO_SCROLL_DELAY
			else
				show_description(window)

				return
			end
		end
	end

	local scroll = list.scroll + (list.target - list.scroll) * math.min(dt * GLIDE_SPEED, 1)

	if math.abs(list.target - scroll) < 0.5 then
		scroll = list.target
	end

	if scroll ~= list.scroll then
		list.scroll = scroll

		update_list(window)
	end
end

-- Switches the box between the description and the list after a while, shows the list while the counter or the list
-- is hovered or when the mission has no description, and scrolls a list that doesn't fit. Called every frame.
local function handle_input(window, input_service, dt)
	local list = window._custom_content_achievement_list

	if not list or #list.entries == 0 then
		return
	end

	local counter = window._loot_object_widgets[COUNTER_NAME]
	local hotspot = counter and counter.content.hotspot

	-- The list stays while the cursor is over the counter, or over the list while it shows, so that it can be scrolled
	-- there.
	local hovered = hotspot and hotspot.is_hover or list.open and list.mask.content.hotspot.is_hover or false

	if hotspot and hotspot.on_hover_enter then
		window:_play_sound(HOVER_SOUND)
	end

	if hovered ~= list.hovered then
		list.hovered = hovered

		if hovered then
			if not list.open then
				show_list(window)
			end
		elseif not list.keeps_list then
			show_description(window)
		end
	end

	if list.max_scroll > 0 and list.open then
		scroll_list(window, input_service, dt)

		return
	end

	if hovered or list.keeps_list then
		return
	end

	list.time_left = list.time_left - dt

	if list.time_left <= 0 then
		if list.open then
			show_description(window)
		else
			show_list(window)
		end
	end
end

return {
	add_scenegraph = add_scenegraph,
	show = show,
	handle_input = handle_input,
	spawns_painting_scraps = spawns_painting_scraps,
}
