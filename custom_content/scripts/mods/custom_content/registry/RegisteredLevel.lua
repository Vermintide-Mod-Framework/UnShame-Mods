local mod = get_mod("custom_content")

local achievement_builder = require("scripts/mods/custom_content/achievements/achievement_builder")

-- Loadout lookups. Levels never add to these.
local LOADOUT_LOOKUPS = {
	traits = true,
	properties = true,
	weapon_skins = true,
	cosmetics = true,
	hero_names = true,
	equipment_slots = true,
}

-- Returns the names of the lines in a level's dialogue files, sorted. The files are read as the dialogue system reads
-- them (tag_query_loader.lua), but only the lines' names are kept. A file that isn't loaded yet is skipped, such as a
-- game file whose lines the game's lookup already has.
local function read_dialogue_lines(dialogue)
	local names = {}
	local environment = {
		OP = {},
		CombiningOP = {},
		math = math,
		define_rule = function () end,
		add_dialogues = function (dialogues)
			for name in pairs(dialogues) do
				names[name] = true
			end
		end,
	}

	for _, file_name in ipairs(dialogue and dialogue.files or {}) do
		if Application.can_get("lua", file_name) then
			local file_function = dofile(file_name)

			setfenv(file_function, environment)
			file_function()
		end
	end

	local lines = table.keys(names)

	table.sort(lines)

	return lines
end

-- These defaults suit a level whose resources come with its mod, in the mod's own package or in its package field. So
-- the level loads no game packages unless it lists them.
local DEFAULT_SETTINGS = {
	-- The game gives its own levels this when it starts. The loading screen picks its music by it.
	mechanism = "adventure",
	packages = {},
	level_particle_effects = {},
	level_screen_effects = {},
	knocked_down_setting = "knocked_down",
	player_aux_bus_name = "environment_reverb_outside",
	source_aux_bus_name = "environment_reverb_outside_source",
	environment_state = "exterior",
	ambient_sound_event = "silent_default_world_sound",
	locations = {},
	level_image = "level_image_any",
	loading_ui_package_name = "loading_screen_1",
	description_text = "custom_content_empty",
}

-- The LevelSettings fields every level needs
local REQUIRED_SETTINGS = { "level_name", "display_name" }

-- Returns what's wrong with a level's definition, or nil if it has level_settings with the required fields.
local function find_definition_error(definition)
	local level_settings = definition.level_settings

	if type(level_settings) ~= "table" then
		return "no level_settings table"
	end

	for _, field in ipairs(REQUIRED_SETTINGS) do
		if level_settings[field] == nil then
			return string.format("no '%s' in level_settings", field)
		end
	end
end

-- Returns a level's LevelSettings: the defaults, then its level_settings.
local function build_level_settings(key, definition)
	local settings = table.clone(DEFAULT_SETTINGS)

	for field, value in pairs(definition.level_settings) do
		settings[field] = value
	end

	settings.level_id = key

	return settings
end

-- The registry's record of a level that a mod added: what's worked out from its definition, such as its settings,
-- achievements, network names and dialogue lines. A record doesn't change.
local RegisteredLevel = {}

RegisteredLevel.__index = RegisteredLevel

-- Makes the record of a level from its definition as it is now, or returns nil and what's wrong with the definition.
-- game_table_lookups maps each game_tables key to the network lookup its names go in.
function RegisteredLevel.new(level, game_table_lookups)
	local definition_error = find_definition_error(level.definition)

	if definition_error then
		return nil, definition_error
	end

	local self = setmetatable({
		name = level.name,
		key = level.key,
		mod = level.mod,
		definition = level.definition,
		settings = build_level_settings(level.key, level.definition),
	}, RegisteredLevel)

	self.achievements = achievement_builder.build(level.mod:get_name(), level.name, level.definition.achievements)
	self.network_names = self:_collect_network_names(game_table_lookups)
	-- The level's lines go in the dialogues lookup as one block (Lookups.lua)
	self.dialogue_lines = read_dialogue_lines(level.definition.dialogue)

	return self
end

-- Collects the names the level adds to each network lookup. It logs an error for a lookup that levels can't add to.
-- The names in its game_tables go in the lookup that game_table_lookups gives for each key.
function RegisteredLevel:_collect_network_names(game_table_lookups)
	local definition = self.definition
	local settings = self.settings
	local names = {}

	local function add(lookup_name, name)
		names[lookup_name] = names[lookup_name] or {}
		names[lookup_name][#names[lookup_name] + 1] = name
	end

	for lookup_name, list in pairs(definition.network_names or {}) do
		if lookup_name == "dialogues" then
			mod:error("Level '%s' of mod '%s' lists names for the network lookup 'dialogues'. Its lines are taken from its "
				.. "dialogue files instead.", self.name, self.mod:get_name())
		elseif LOADOUT_LOOKUPS[lookup_name] or type(rawget(NetworkLookup, lookup_name)) ~= "table" then
			mod:error("Level '%s' of mod '%s' lists names for the network lookup '%s', which levels can't add to.",
				self.name, self.mod:get_name(), lookup_name)
		else
			for _, name in ipairs(list) do
				add(lookup_name, name)
			end
		end
	end

	for name in pairs(definition.missions or {}) do
		add("mission_names", name)
	end

	for _, event in pairs(definition.terror_events or {}) do
		for _, element in ipairs(event) do
			if element.flow_event_name and not element.disable_network_send then
				add("terror_flow_events", element.flow_event_name)
			end
		end
	end

	for _, location in ipairs(settings.locations) do
		add("locations", location)
	end

	if settings.music_won_state then
		add("music_group_states", settings.music_won_state)
	end

	for _, achievement in ipairs(self.achievements) do
		add("statistics", achievement.statistic)

		for _, part in ipairs(achievement.requirements or {}) do
			add("statistics", part.statistic)
		end
	end

	for key, lookup_name in pairs(game_table_lookups) do
		for name in pairs((definition.game_tables or {})[key] or {}) do
			add(lookup_name, name)
		end
	end

	return names
end

-- Returns the level's achievement with this id, or nil.
function RegisteredLevel:find_achievement(id)
	for _, achievement in ipairs(self.achievements) do
		if achievement.id == id then
			return achievement
		end
	end
end

return RegisteredLevel
