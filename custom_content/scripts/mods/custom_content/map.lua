local mod = get_mod("custom_content")

-- Shows the custom levels on the map. The area screen gets a Workshop Missions tile to the right of the area grid, like
-- the Campaign tile on the left. Its mission screen shows the levels in rows by group, four rows to a page.

local AREA_NAME = "workshop_levels"

local AREA_DEFINITIONS = "scripts/ui/views/start_game_view/windows/definitions/start_game_window_area_selection_console_v2_definitions"
local MISSION_DEFINITIONS = "scripts/ui/views/start_game_view/windows/definitions/start_game_window_mission_selection_console_definitions"

-- The area window places areas with these distances: the grid starts this far right of the Campaign tile, and each
-- area is 150 wide with 30 between them.
local AREA_GRID_GAP = 280
local AREA_STEP = 180

local LEVELS_PER_ROW = 4
local ROWS_PER_PAGE = 4

-- The mission window places levels this far apart, in both directions. A level picture is 180 wide, and a row's first
-- level is placed 50 left of where its label ends.
local LEVEL_SPACING = 190
local LEVEL_SIZE = 180
local LABEL_OVERLAP = 50

-- The space kept between the last level in a row and the mission panel.
local PANEL_GAP = 20

-- Row labels longer than this many lines are cut short.
local MAX_LABEL_LINES = 3

-- The pager sits under the bottom row.
local PAGER_Y = -320

-- The Mod Page button sits in the mission panel's top right corner, beside the mission's picture. It is the game's
-- "redirect" icon, a box with an arrow pointing out of it, which has a version for hover.
local MOD_PAGE_BUTTON_SIZE = { 42, 42 }
local MOD_PAGE_BUTTON_POSITION = { -20, -20, 10 }
local MOD_PAGE_ICON = "icon_redirect"
local MOD_PAGE_HOVER_ICON = "icon_redirect_hover"

-- The Challenges button sits under the Mod Page button, for a mission with achievements in Okri's Challenges, and
-- opens the book at them. It is the skull book of the book's own buttons, white line art like the Mod Page button's
-- icon, shrunk to its size, with the book's glowing version under the cursor. Left of it, how many of the mission's
-- achievements are complete, X/Y, which is part of the button. The button's width is set to the count's each time it
-- is drawn.
local CHALLENGES_ICON_SIZE = MOD_PAGE_BUTTON_SIZE
local CHALLENGES_COUNT_GAP = 8
local CHALLENGES_BUTTON_POSITION = { MOD_PAGE_BUTTON_POSITION[1], MOD_PAGE_BUTTON_POSITION[2] - MOD_PAGE_BUTTON_SIZE[2] - 10,
	10 }
local CHALLENGES_ICON = "achievement_button_icon_quests"
local CHALLENGES_HOVER_ICON = "achievement_button_icon_quests_glow"

local AREA_SETTINGS = {
	name = AREA_NAME,
	display_name = "custom_content_area_name",
	description_text = "custom_content_area_description",
	long_description_text = "custom_content_area_description",
	-- The line above the area's name, which says "Campaign" or "Side Quest" for the game's areas, is left empty.
	area_type = "custom_content_empty",
	-- vmb's default Workshop preview, made by tools/make_area_picture.py
	level_image = "level_image_custom_content_area",
	-- The area screen plays this when the area is hovered or picked. It is Bogenhafen's, which the Carousel, Celebrate
	-- and Dwarf Fest areas use too.
	menu_sound_event = "Play_hud_menu_area_bogenhafen",
	sort_order = 1000,
	acts = {},
	-- The area screen's grid leaves this area out, because this mod adds its own tile for it.
	exclude_from_area_selection = true,
}

for _, text_id in ipairs({ "custom_content_area_name", "custom_content_area_description", "custom_content_empty" }) do
	mod._add_text(text_id, mod)
end

-- Returns the keys of the levels shown on the map.
local function visible_levels()
	local level_keys = {}

	for level_key, entry in pairs(mod._registered_levels) do
		if not entry.hidden then
			level_keys[#level_keys + 1] = level_key
		end
	end

	return level_keys
end

-- The material of the area's picture, which is in this mod's package, and the file that creates the renderer that draws
-- the map.
local AREA_IMAGE_MATERIAL = "materials/ui/level_images/custom_content_area"
local AREA_IMAGE_RENDERER_CREATOR = "ingame_ui"

-- Adds the area, with its picture, which renderers draw as they draw a level's own picture. Without levels to show,
-- picking it tells the player how to get some.
local function setup()
	AreaSettings[AREA_NAME] = AREA_SETTINGS

	local vmf = get_mod("VMF")

	vmf.custom_textures(mod, AREA_SETTINGS.level_image)
	vmf.inject_materials(mod, AREA_IMAGE_RENDERER_CREATOR, AREA_IMAGE_MATERIAL)
end

-- During a mod reload, this mod has no levels until every mod has loaded again, so the area is taken out until then.
local function remove_area()
	AreaSettings[AREA_NAME] = nil
end

-- Returns the lowest difficulty that every level was beaten on, or 0 without levels. The area tile's frame shows it,
-- as the other areas' frames do.
local function lowest_completed_difficulty(statistics_db, stats_id)
	local lowest = math.huge

	for _, level_key in ipairs(visible_levels()) do
		lowest = math.min(lowest, LevelUnlockUtils.completed_level_difficulty_index(statistics_db, stats_id, level_key))
	end

	return lowest == math.huge and 0 or lowest
end

-- Area screen

-- The area screen's black fade on the left starts at the left edge of its 1920 by 1080 frame. On a wider screen the
-- frame doesn't reach the screen's edge, and the custom area's 3D background shows left of the fade, cut off where the
-- fade starts. This black rectangle covers the screen from there to the left edge. The other areas' videos are black
-- outside the frame already.
local function create_left_cover()
	return UIWidget.init({
		scenegraph_id = "menu_root",
		element = {
			passes = {
				{ pass_type = "rect", style_id = "rect" },
			},
		},
		content = {},
		style = {
			-- The frame's size, moved left by its width, on the fade's layer
			rect = {
				color = { 255, 0, 0, 0 },
				offset = { -1920, 0, 3 },
			},
		},
		offset = { 0, 0, 0 },
	})
end

mod:hook_safe(StartGameWindowAreaSelectionConsoleV2, "_setup_area_widgets", function (self)
	if not AreaSettings[AREA_NAME] then
		return
	end

	local definitions = local_require(AREA_DEFINITIONS)
	local campaign_widget = self._area_widgets_by_name.main_campaign
	local widget = UIWidget.init(definitions.main_campaign_widget)
	local content = widget.content

	content.icon = AREA_SETTINGS.level_image
	content.locked = false
	content.area_name = AREA_NAME
	content.area_desc = AREA_SETTINGS.long_description_text
	content.frame = UIWidgetUtils.get_level_frame_by_difficulty_index(lowest_completed_difficulty(self.statistics_db,
		self._stats_id))

	local num_columns = definitions.grid_settings[1]

	widget.offset[1] = campaign_widget.offset[1] + AREA_GRID_GAP * 2 + AREA_STEP * (num_columns - 1)
	widget.offset[2] = campaign_widget.offset[2]

	local label = UIWidget.init(UIWidgets.create_simple_text(Localize(AREA_SETTINGS.display_name),
		"area_root_main_campaign", nil, nil, {
			font_size = 32,
			font_type = "hell_shark_header",
			horizontal_alignment = "center",
			vertical_alignment = "top",
			upper_case = true,
			use_shadow = true,
			text_color = Colors.get_color_table_with_alpha("font_title", 255),
			offset = { 0, 0, 2 },
		}))

	label.offset[1] = widget.offset[1]
	label.offset[2] = widget.offset[2] - 265

	local active_area_widgets = self._active_area_widgets

	active_area_widgets[#active_area_widgets + 1] = widget
	self._widgets[#self._widgets + 1] = label
	self._widgets[#self._widgets + 1] = create_left_cover()
	self._selection_grid[#self._selection_grid + 1] = { widget }
end)

-- The area has no video, so the video of the area picked before is removed. The area screen's black rectangles are
-- made clear instead, so that it shows the map's 3D background, as the mission screen does. The foreground one is
-- black until a video fades it out.
mod:hook_safe(StartGameWindowAreaSelectionConsoleV2, "_set_area_presentation_info", function (self, area_name)
	local widgets_by_name = self._widgets_by_name
	local is_custom_area = area_name == AREA_NAME

	widgets_by_name.background.style.rect.color[1] = is_custom_area and 0 or 255

	if is_custom_area then
		self:_destroy_video_widget()

		self._ui_animations.fade_in = nil
		widgets_by_name.foreground.style.rect.color[1] = 0
	end
end)

-- Without levels to show, picking the area opens a pop-up instead of the mission screen. It says to subscribe to a
-- mission mod on the Steam Workshop, turn it on and put it below this mod in the launcher. Open Workshop opens the
-- game's Workshop page in the Steam overlay, and Back does nothing more; the pop-up closes on either.
local WORKSHOP_URL = "https://steamcommunity.com/app/552500/workshop/"

mod:hook(StartGameWindowAreaSelectionConsoleV2, "_on_select_button_pressed", function (func, self, ...)
	if self._selected_area_name ~= AREA_NAME or #visible_levels() > 0 then
		return func(self, ...)
	end

	if not self._custom_content_popup_id then
		self._custom_content_popup_id = Managers.popup:queue_popup(mod:localize("custom_content_no_missions"),
			mod:localize("custom_content_no_missions_title"), "open_workshop", mod:localize("custom_content_open_workshop"), "back",
			Localize("menu_back"))
	end

	self:_play_sound("Play_hud_select")
end)

-- The area screen takes no input while the pop-up is open, so the tile isn't picked again behind it.
mod:hook(StartGameWindowAreaSelectionConsoleV2, "_handle_input", function (func, self, ...)
	if self._custom_content_popup_id then
		return
	end

	return func(self, ...)
end)

mod:hook_safe(StartGameWindowAreaSelectionConsoleV2, "update", function (self)
	local popup_id = self._custom_content_popup_id
	local result = popup_id and Managers.popup:query_result(popup_id)

	if not result then
		return
	end

	self._custom_content_popup_id = nil

	if result == "open_workshop" and rawget(_G, "Steam") then
		Steam.open_url(WORKSHOP_URL)
	end
end)

-- The pop-up goes when the area screen does.
mod:hook_safe(StartGameWindowAreaSelectionConsoleV2, "on_exit", function (self)
	if self._custom_content_popup_id then
		Managers.popup:cancel_popup(self._custom_content_popup_id)

		self._custom_content_popup_id = nil
	end
end)

-- Mission screen

local function is_custom_area(window)
	return window._parent:get_selected_area_name() == AREA_NAME
end

-- Returns the name of a level's group: the text the level names, or the name of the level's mod.
local function group_name(entry)
	return entry.group and Localize(entry.group) or entry.owner:get_readable_name()
end

-- Returns the pages of the mission screen. A page is a list of rows, and a row has a label and up to four level keys.
-- Each group starts a new row. A group's label is shown on its first row and again where it continues on a new page.
local function build_pages()
	local groups = {}
	local group_names = {}

	for _, level_key in ipairs(visible_levels()) do
		local name = group_name(mod._registered_levels[level_key])

		if not groups[name] then
			groups[name] = {}
			group_names[#group_names + 1] = name
		end

		local group = groups[name]
		group[#group + 1] = level_key
	end

	table.sort(group_names)

	local function sort_levels(a, b)
		local order_a = mod._registered_levels[a].group_order or 0
		local order_b = mod._registered_levels[b].group_order or 0

		if order_a ~= order_b then
			return order_a < order_b
		end

		return a < b
	end

	local pages = {}
	local page

	for _, name in ipairs(group_names) do
		local level_keys = groups[name]

		table.sort(level_keys, sort_levels)

		for first = 1, #level_keys, LEVELS_PER_ROW do
			local starts_page = not page or #page == ROWS_PER_PAGE

			if starts_page then
				page = {}
				pages[#pages + 1] = page
			end

			local row = {
				label = (first == 1 or starts_page) and name or "",
				level_keys = {},
			}

			for i = first, math.min(first + LEVELS_PER_ROW - 1, #level_keys) do
				row.level_keys[#row.level_keys + 1] = level_keys[i]
			end

			page[#page + 1] = row
		end
	end

	return pages
end

-- Returns the number of the page that shows a level, or nil.
local function find_page(pages, level_key)
	for page_index, page in ipairs(pages) do
		for _, row in ipairs(page) do
			if table.find(row.level_keys, level_key) then
				return page_index
			end
		end
	end
end

-- Returns where row labels can go, as x positions from where the rows start:
-- where the game starts a label, the furthest left a label may start (the left edge of the menu area), the furthest
-- right a label may end with four levels still fitting before the mission panel, and how far right of a label's end
-- its first level is placed.
local function label_limits(window)
	local definitions = local_require(MISSION_DEFINITIONS)
	local scenegraph = definitions.scenegraph_definition
	local info_window = scenegraph.info_window
	local label_node = scenegraph.act_text_root_node
	local rows_left = scenegraph.level_root_node.position[1]
	local panel_left = definitions.large_window_size[1] - info_window.size[1] + info_window.position[1]

	local label_start = label_node.position[1] - label_node.size[1] / 2 + window._act_widgets[1].style.text.offset[1]
	local leftmost_start = -(scenegraph.window.position[1] + rows_left)
	-- The game places an act's first level at the width of the act's label minus 50.
	local end_to_level = -label_start - LABEL_OVERLAP
	local last_first_level_x = panel_left - PANEL_GAP - rows_left - (LEVELS_PER_ROW - 1) * LEVEL_SPACING - LEVEL_SIZE / 2

	return label_start, leftmost_start, last_first_level_x - end_to_level, end_to_level
end

-- Sets each row label's text, where it starts and how wide its lines can be, and where the rows' levels start: right
-- after the label that ends furthest right, so that the columns line up on every page.
-- A label that doesn't fit on one line where the game starts it is moved left. If it still doesn't fit, it is split
-- into lines where the game starts it, and if that takes more than MAX_LABEL_LINES lines, the lines also start
-- further left. Labels longer than that are cut short.
local function layout_labels(window)
	local ui_renderer = window._ui_renderer
	local style = window._act_widgets[1].style.text
	local font, font_size = UIFontByResolution(style)
	local label_start, leftmost_start, last_end, end_to_level = label_limits(window)
	local furthest_end = label_start

	local function wrap(text, start)
		local lines = {}

		for _, line in ipairs(UIRenderer.word_wrap(ui_renderer, text, font[1], font_size, last_end - start)) do
			lines[#lines + 1] = line
		end

		return lines
	end

	for _, page in ipairs(window._custom_pages) do
		for _, row in ipairs(page) do
			-- The label is drawn in capitals, so it is measured in capitals.
			local text = Utf8.upper(row.label)
			local width = UIRenderer.text_size(ui_renderer, text, font[1], font_size)
			local start = label_start
			local label_end = last_end

			if label_start + width <= last_end then
				label_end = label_start + width
			elseif leftmost_start + width <= last_end then
				start = last_end - width
			else
				local lines = wrap(text, start)

				if #lines > MAX_LABEL_LINES then
					start = leftmost_start
					lines = wrap(text, start)
				end

				if #lines > MAX_LABEL_LINES then
					local last_line = lines[MAX_LABEL_LINES] .. " " .. lines[MAX_LABEL_LINES + 1]

					lines[MAX_LABEL_LINES] = UIRenderer.crop_text_width(ui_renderer, last_line, last_end - start, style)
				end

				text = table.concat(lines, "\n", 1, math.min(#lines, MAX_LABEL_LINES))
			end

			row.text = text
			row.label_offset = start - label_start
			row.label_width = last_end - start
			furthest_end = math.max(furthest_end, label_end)
		end
	end

	window._custom_first_level_x = furthest_end + end_to_level
end

local function first_level_on_page(window)
	return window._custom_pages[window._custom_page][1].level_keys[1]
end

local function update_pager(window)
	local widgets = window._custom_pager_widgets
	local page_index = window._custom_page
	local num_pages = #window._custom_pages

	widgets.page_text_left.content.text = tostring(page_index)
	widgets.page_text_right.content.text = tostring(num_pages)
	widgets.page_button_previous.content.hotspot.disable_button = page_index == 1
	widgets.page_button_next.content.hotspot.disable_button = page_index == num_pages

	-- The pager is centered under the columns.
	local pager_x = window._custom_first_level_x + LEVEL_SPACING * (LEVELS_PER_ROW - 1) / 2

	for _, widget in pairs(widgets) do
		widget.offset[1] = pager_x
	end
end

-- Places the levels of the current page, the same way the window places the levels of an act.
local function present_page(window)
	local page = window._custom_pages[window._custom_page]
	local statistics_db = window._statistics_db
	local stats_id = window._stats_id
	local node_widgets = window._node_widgets
	local assigned_widgets = {}
	local act_widgets = {}
	local navigation_grid = {}
	local first_level_x = window._custom_first_level_x

	for row_index, row in ipairs(page) do
		local row_y = (ROWS_PER_PAGE - 1 - row_index) * LEVEL_SPACING
		local act_widget = window._act_widgets[row_index]

		act_widget.offset[1] = row.label_offset
		act_widget.offset[2] = row_y
		act_widget.content.text = row.text

		-- The game's act labels are one line. These wrap at the label's width, which keeps the lines that
		-- layout_labels split the label into. The text pass only reads the width of area_size here; the height is
		-- the label's own.
		for _, text_style in pairs({ act_widget.style.text, act_widget.style.text_shadow }) do
			text_style.word_wrap = true
			text_style.area_size = { row.label_width, 50 }
		end
		act_widgets[#act_widgets + 1] = act_widget
		navigation_grid[row_index] = {}

		for column, level_key in ipairs(row.level_keys) do
			local level_settings = LevelSettings[level_key]
			local widget = node_widgets[#assigned_widgets + 1]
			local content = widget.content
			local completed_difficulty_index = LevelUnlockUtils.completed_level_difficulty_index(statistics_db, stats_id,
				level_key)

			content.text = Localize(level_settings.display_name)
			content.frame = UIWidgetUtils.get_level_frame_by_difficulty_index(completed_difficulty_index)
			content.locked = not LevelUnlockUtils.level_unlocked(statistics_db, stats_id, level_key)
			content.act_key = nil
			content.level_key = level_key
			content.icon = level_settings.level_image or "icons_placeholder"
			content.level_data = level_settings
			content.boss_level = level_settings.boss_level

			widget.offset[1] = first_level_x + (column - 1) * LEVEL_SPACING
			widget.offset[2] = row_y
			assigned_widgets[#assigned_widgets + 1] = widget
			navigation_grid[row_index][column] = level_key
		end
	end

	window._active_node_widgets = assigned_widgets
	window._active_act_widgets = act_widgets
	window._navigation_grid = navigation_grid

	update_pager(window)
end

local function change_page(window, page_index)
	window._custom_page = page_index

	present_page(window)
	window:_select_level(first_level_on_page(window))

	window._current_row = 1
	window._current_column = 1

	window:_play_sound("play_gui_equipment_inventory_next_click")
end

-- The game's mission window only shows the completed difficulty and "Completed With" for missions with loot
-- objectives. Custom missions show them without the loot counters.
mod:hook(StartGameWindowMissionSelectionConsole, "_setup_mission_data", function (func, self, level_settings, ...)
	if not mod._registered_levels[level_settings.level_id] or level_settings.loot_objectives then
		return func(self, level_settings, ...)
	end

	local widgets_by_name = self._widgets_by_name

	widgets_by_name.hero_tabs.content.visible = true
	widgets_by_name.heros_completed_text.content.visible = true
	table.clear(self._loot_object_widgets)

	-- The width of a loot counter in the game's window, which the difficulty is placed by.
	local entry_width = 175

	self:_sync_completed_difficulty(0, entry_width, level_settings)
	self:_sync_hero_completion(level_settings)
end)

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

-- The painting scraps counter's total comes from the level's scrap achievements, which the game only makes for its own
-- levels, so a custom level's counter has none and shows "x0" as complete. A custom level that spawns scraps gets the
-- total the game's levels show: the most scraps a level counts (QuestSettings.scrap_count_level).
mod:hook(StartGameWindowMissionSelectionConsole, "_calculate_paint_scrap_amount", function (func, self, level_settings)
	local custom = mod._registered_levels[level_settings.level_id]

	if not custom or not spawns_painting_scraps(level_settings) then
		return func(self, level_settings)
	end

	return QuestSettings.scrap_count_level[#QuestSettings.scrap_count_level]
end)

-- End screen

-- The victory screen shows the mission's picture and name, with its act's name above. For a level that isn't in an
-- act, the game skips this but still draws the screen with its placeholder texts. Custom missions are shown with
-- their group's name where the act's name goes. The rest is the game's start function.
-- The class is hooked by name, because the game only loads it with the end screens.
mod:hook("ActPresentationUI", "start", function (func, self, level_key, previous_completed_difficulty_index, ...)
	local entry = mod._registered_levels[level_key]

	if not entry then
		return func(self, level_key, previous_completed_difficulty_index, ...)
	end

	local level_settings = LevelSettings[level_key]
	local widgets_by_name = self._widgets_by_name

	self._presentation_aborted = nil

	widgets_by_name.level.content.icon = level_settings.level_image
	widgets_by_name.act_title.content.text = group_name(entry)
	widgets_by_name.level_title.content.text = Localize(level_settings.display_name)

	local first_time_completed, difficulty_index_completed = self:_setup_level(nil, level_key,
		previous_completed_difficulty_index)
	local animation_params = {
		wwise_world = self.wwise_world,
		level_key = level_key,
		widget = widgets_by_name.level,
		first_time = first_time_completed,
		previous_difficulty_index = previous_completed_difficulty_index,
		difficulty_index = difficulty_index_completed,
		render_settings = self.render_settings,
	}

	self.animation_params = animation_params

	self:start_presentation_animation(first_time_completed and "enter_first_time" or "enter", animation_params)

	self.active = true
end)

-- Adds the pager's places to the window's layout before the window builds it.
local function add_pager_scenegraph(scenegraph_definition)
	scenegraph_definition.custom_content_pager = {
		parent = "level_root_node",
		horizontal_alignment = "center",
		vertical_alignment = "center",
		size = { 334, 60 },
		position = { 0, PAGER_Y, 1 },
	}
	scenegraph_definition.custom_content_page_previous = {
		parent = "custom_content_pager",
		horizontal_alignment = "center",
		vertical_alignment = "center",
		size = { 0, 0 },
		position = { -80, 0, 1 },
	}
	scenegraph_definition.custom_content_page_next = {
		parent = "custom_content_pager",
		horizontal_alignment = "center",
		vertical_alignment = "center",
		size = { 0, 0 },
		position = { 80, 0, 1 },
	}
end

local function add_mod_page_button_scenegraph(scenegraph_definition)
	scenegraph_definition.custom_content_mod_page_button = {
		parent = "info_window",
		horizontal_alignment = "right",
		vertical_alignment = "top",
		size = MOD_PAGE_BUTTON_SIZE,
		position = MOD_PAGE_BUTTON_POSITION,
	}
	scenegraph_definition.custom_content_challenges_button = {
		parent = "info_window",
		horizontal_alignment = "right",
		vertical_alignment = "top",
		size = { CHALLENGES_ICON_SIZE[1], CHALLENGES_ICON_SIZE[2] },
		position = CHALLENGES_BUTTON_POSITION,
	}
end

-- The count's colour: the game's orange for hovered text under the cursor, otherwise green when all are complete, as
-- the mission panel's loot counters are, and white when not
local function challenges_count_color(content)
	if content.button_hotspot.is_hover then
		return "font_title"
	end

	return content.all_completed and "online_green" or "white"
end

-- Shows a count of complete achievements out of all, and makes the button as wide as the count and the icon, so that
-- the count is hovered and clicked with the icon
local function set_challenges_count(window, completed, total)
	local widget = window._custom_challenges_button
	local content = widget.content
	local style = widget.style

	content.count = string.format("%d/%d", completed, total)
	content.all_completed = completed == total
	style.count.text_color = Colors.get_color_table_with_alpha(challenges_count_color(content), 255)

	local count_width = UIUtils.get_text_width(window._ui_top_renderer, style.count, content.count)

	window._ui_scenegraph.custom_content_challenges_button.size[1] = CHALLENGES_ICON_SIZE[1] + CHALLENGES_COUNT_GAP +
		count_width
end

-- The Challenges button: the count, the skull book, its glowing version under the cursor, and "Okri's Challenges" as
-- its tooltip, like the Mod Page button's. Hidden while a gamepad is in use, as the Mod Page button is.
local function create_challenges_button()
	local count_style = {
		font_size = 22,
		font_type = "hell_shark",
		horizontal_alignment = "left",
		vertical_alignment = "center",
		localize = false,
		text_color = Colors.get_color_table_with_alpha("white", 255),
		offset = { 0, 0, 2 },
	}
	local count_shadow_style = table.clone(count_style)

	count_shadow_style.text_color = Colors.get_color_table_with_alpha("black", 255)
	count_shadow_style.offset = { 2, -2, 1 }

	return UIWidget.init({
		scenegraph_id = "custom_content_challenges_button",
		element = {
			passes = {
				{
					pass_type = "hotspot",
					content_id = "button_hotspot",
				},
				{
					pass_type = "text",
					style_id = "count",
					text_id = "count",
				},
				{
					pass_type = "text",
					style_id = "count_shadow",
					text_id = "count",
				},
				{
					pass_type = "texture",
					style_id = "icon",
					texture_id = "icon",
					content_check_function = function (content)
						return not content.button_hotspot.is_hover
					end,
				},
				{
					pass_type = "texture",
					style_id = "icon",
					texture_id = "hover_icon",
					content_check_function = function (content)
						return content.button_hotspot.is_hover
					end,
				},
				{
					pass_type = "tooltip_text",
					style_id = "tooltip_text",
					text_id = "tooltip_text",
					content_check_function = function (content)
						return content.button_hotspot.is_hover
					end,
				},
			},
		},
		content = {
			button_hotspot = {},
			count = "",
			all_completed = false,
			icon = CHALLENGES_ICON,
			hover_icon = CHALLENGES_HOVER_ICON,
			tooltip_text = Localize("achv_menu_title"),
			disable_with_gamepad = true,
		},
		style = {
			count = count_style,
			count_shadow = count_shadow_style,
			icon = {
				color = { 255, 255, 255, 255 },
				horizontal_alignment = "right",
				vertical_alignment = "center",
				texture_size = CHALLENGES_ICON_SIZE,
				offset = { 0, 0, 1 },
			},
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
	})
end

-- The Mod Page button: the icon, its hover version under the cursor, and "Mod Page" as its tooltip, in the style of
-- the versus lobby's tooltips. The game hides it while a gamepad is in use, as it does buttons made with
-- disable_with_gamepad.
local function create_mod_page_button()
	return UIWidget.init({
		scenegraph_id = "custom_content_mod_page_button",
		element = {
			passes = {
				{
					pass_type = "hotspot",
					content_id = "button_hotspot",
				},
				{
					pass_type = "texture",
					style_id = "icon",
					texture_id = "icon",
					content_check_function = function (content)
						return not content.button_hotspot.is_hover
					end,
				},
				{
					pass_type = "texture",
					style_id = "icon",
					texture_id = "hover_icon",
					content_check_function = function (content)
						return content.button_hotspot.is_hover
					end,
				},
				{
					pass_type = "tooltip_text",
					style_id = "tooltip_text",
					text_id = "tooltip_text",
					content_check_function = function (content)
						return content.button_hotspot.is_hover
					end,
				},
			},
		},
		content = {
			button_hotspot = {},
			icon = MOD_PAGE_ICON,
			hover_icon = MOD_PAGE_HOVER_ICON,
			tooltip_text = mod:localize("mod_page_button"),
			disable_with_gamepad = true,
		},
		style = {
			icon = {
				color = { 255, 255, 255, 255 },
				offset = { 0, 0, 1 },
			},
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
	})
end

-- The pager looks like the one in the cosmetics inventory: the page number, the number of pages and two arrows.
local function page_number_style(horizontal_alignment, offset_x)
	return {
		font_size = 26,
		font_type = "hell_shark",
		horizontal_alignment = horizontal_alignment,
		vertical_alignment = "center",
		localize = false,
		use_shadow = true,
		word_wrap = true,
		text_color = Colors.get_color_table_with_alpha("font_default", 255),
		offset = { offset_x, 0, 2 },
	}
end

local function create_pager_widgets()
	local definitions = {
		page_text_area = UIWidgets.create_simple_texture("tab_menu_bg_03", "custom_content_pager"),
		page_text_left = UIWidgets.create_simple_text("1", "custom_content_pager", nil, nil,
			page_number_style("right", -172)),
		page_text_center = UIWidgets.create_simple_text("/", "custom_content_pager", nil, nil,
			page_number_style("center", 0)),
		page_text_right = UIWidgets.create_simple_text("1", "custom_content_pager", nil, nil,
			page_number_style("left", 171)),
		page_button_previous = UIWidgets.create_arrow_button("custom_content_page_previous"),
		page_button_next = UIWidgets.create_arrow_button("custom_content_page_next", math.pi),
	}
	local widgets = {}

	for name, definition in pairs(definitions) do
		widgets[name] = UIWidget.init(definition)
	end

	return widgets
end

-- The pager's arrows have a hotspot, and the Mod Page button a button_hotspot.
local function is_pressed(widget)
	local hotspot = widget.content.button_hotspot or widget.content.hotspot

	if hotspot.on_release then
		hotspot.on_release = false

		return true
	end
end

local function shows_pager(window)
	return is_custom_area(window) and window._custom_pages and #window._custom_pages > 1
end

-- Returns the Workshop id of the mod of the custom mission the panel shows, which its key starts with, for the Mod
-- Page button.
local function mod_page_workshop_id(window)
	local level_key = window._selected_level_id

	if not is_custom_area(window) or not level_key or not mod._registered_levels[level_key] then
		return nil
	end

	return level_key:match("^(%d+)_")
end

-- Returns the key of the custom mission the panel shows when the book shows achievements of it, for the Challenges
-- button, with how many of them are complete and how many the book shows
local function challenges_level_key(window)
	local level_key = window._selected_level_id

	if not is_custom_area(window) or not level_key or not mod._registered_levels[level_key] then
		return nil
	end

	local completed, total = mod._quest_book.challenge_counts(level_key)

	if not total then
		return nil
	end

	return level_key, completed, total
end

mod:hook(StartGameWindowMissionSelectionConsole, "_create_ui_elements", function (func, self, ...)
	local scenegraph_definition = local_require(MISSION_DEFINITIONS).scenegraph_definition

	add_pager_scenegraph(scenegraph_definition)
	add_mod_page_button_scenegraph(scenegraph_definition)

	func(self, ...)

	self._custom_pager_widgets = create_pager_widgets()
	self._custom_mod_page_button = create_mod_page_button()
	self._custom_challenges_button = create_challenges_button()
end)

mod:hook(StartGameWindowMissionSelectionConsole, "_setup_levels_by_area", function (func, self, area_name, ...)
	if area_name ~= AREA_NAME then
		return func(self, area_name, ...)
	end

	self._is_dlc = false
	self._custom_pages = build_pages()

	layout_labels(self)
	self._custom_page = find_page(self._custom_pages, self._parent:get_selected_level_id()) or 1

	present_page(self)
	self:_update_level_option()
end)

-- The navigation grid was made with the page.
mod:hook(StartGameWindowMissionSelectionConsole, "_setup_grid_navigation", function (func, self, ...)
	if not is_custom_area(self) then
		return func(self, ...)
	end

	self._current_row, self._current_column = self:_find_level_location_in_grid(self._selected_level_id)
end)

mod:hook(StartGameWindowMissionSelectionConsole, "_get_first_level_id", function (func, self, ...)
	if not is_custom_area(self) then
		return func(self, ...)
	end

	return first_level_on_page(self)
end)

mod:hook(StartGameWindowMissionSelectionConsole, "_handle_input", function (func, self, dt, t, ...)
	local workshop_id = mod_page_workshop_id(self)

	if workshop_id then
		local button = self._custom_mod_page_button

		if UIUtils.is_button_hover_enter(button) then
			self:_play_sound("play_gui_lobby_button_01_difficulty_confirm_hover")
		end

		if is_pressed(button) then
			self:_play_sound("play_gui_lobby_button_01_difficulty_confirm_click")
			Steam.open_url("https://steamcommunity.com/sharedfiles/filedetails/?id=" .. workshop_id)
		end
	end

	local challenges_key = challenges_level_key(self)

	if challenges_key then
		local button = self._custom_challenges_button

		if UIUtils.is_button_hover_enter(button) then
			self:_play_sound("play_gui_lobby_button_01_difficulty_confirm_hover")
		end

		if is_pressed(button) then
			self:_play_sound("play_gui_lobby_button_01_difficulty_confirm_click")
			mod._quest_book.open(challenges_key)

			return
		end
	end

	if shows_pager(self) then
		local widgets = self._custom_pager_widgets
		local input_service = self._parent:window_input_service()
		local page_index = self._custom_page
		local num_pages = #self._custom_pages

		if UIUtils.is_button_hover_enter(widgets.page_button_next) or
			UIUtils.is_button_hover_enter(widgets.page_button_previous) then
			self:_play_sound("play_gui_inventory_next_hover")
		end

		local next_pressed = is_pressed(widgets.page_button_next) or input_service:get("trigger_cycle_next")
		local previous_pressed = is_pressed(widgets.page_button_previous) or input_service:get("trigger_cycle_previous")

		if next_pressed and page_index < num_pages then
			change_page(self, page_index + 1)

			return
		elseif previous_pressed and page_index > 1 then
			change_page(self, page_index - 1)

			return
		end
	end

	return func(self, dt, t, ...)
end)

mod:hook_safe(StartGameWindowMissionSelectionConsole, "_update_animations", function (self, dt)
	if shows_pager(self) then
		UIWidgetUtils.animate_arrow_button(self._custom_pager_widgets.page_button_next, dt)
		UIWidgetUtils.animate_arrow_button(self._custom_pager_widgets.page_button_previous, dt)
	end
end)

mod:hook_safe(StartGameWindowMissionSelectionConsole, "_draw", function (self, dt)
	local draws_pager = shows_pager(self)
	local draws_mod_page_button = mod_page_workshop_id(self) ~= nil
	local challenges_key, completed_challenges, challenges = challenges_level_key(self)
	local draws_challenges_button = challenges_key ~= nil

	if not draws_pager and not draws_mod_page_button and not draws_challenges_button then
		return
	end

	local ui_top_renderer = self._ui_top_renderer
	local input_service = self._parent:window_input_service()

	-- Before the pass, which places the button by its width
	if draws_challenges_button then
		set_challenges_count(self, completed_challenges, challenges)
	end

	UIRenderer.begin_pass(ui_top_renderer, self._ui_scenegraph, input_service, dt, nil, self._render_settings)

	if draws_pager then
		for _, widget in pairs(self._custom_pager_widgets) do
			UIRenderer.draw_widget(ui_top_renderer, widget)
		end
	end

	if draws_mod_page_button then
		UIRenderer.draw_widget(ui_top_renderer, self._custom_mod_page_button)
	end

	if draws_challenges_button then
		UIRenderer.draw_widget(ui_top_renderer, self._custom_challenges_button)
	end

	UIRenderer.end_pass(ui_top_renderer)
end)

return {
	setup = setup,
	remove_area = remove_area,
}
