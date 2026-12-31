local achievement_builder = require("scripts/mods/custom_content/registry/achievement_builder")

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
	-- The lobby browser's mission filter lists only unlockable levels. It lists the levels the map shows.
	settings.unlockable = not definition.hidden

	return settings
end

-- The registry's record of a level that a mod added: its settings and achievements, worked out from its definition. A
-- record doesn't change.
local RegisteredLevel = {}

RegisteredLevel.__index = RegisteredLevel

-- Makes the record of a level from its definition as it is now, or returns nil and what's wrong with the definition.
function RegisteredLevel.new(level)
	local definition_error = find_definition_error(level.definition)

	if definition_error then
		return nil, definition_error
	end

	return setmetatable({
		name = level.name,
		key = level.key,
		mod = level.mod,
		definition = level.definition,
		-- What to call when a reward is claimed, by achievement id. The mod can still add to it.
		reward_functions = level.reward_functions,
		settings = build_level_settings(level.key, level.definition),
		achievements = achievement_builder.build(level.mod:get_name(), level.name, level.definition.achievements),
	}, RegisteredLevel)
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
