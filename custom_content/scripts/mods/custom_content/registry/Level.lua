local mod = get_mod("custom_content")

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

-- A level that a mod added with mod.levels. It holds its name, key, mod and definition.
local Level = {}

Level.__index = Level

-- Makes a level. Its key, which the game knows it by, is its mod's Workshop id and its name.
function Level.new(owner, name, definition)
	return setmetatable({
		name = name,
		key = tostring(owner:get_internal_data("workshop_id")) .. "_" .. name,
		mod = owner,
		definition = definition,
	}, Level)
end

-- Returns what's wrong with the level's definition, or nil if it has level_settings with the required fields.
function Level:_validate()
	local level_settings = self.definition.level_settings

	if type(level_settings) ~= "table" then
		return "no level_settings table"
	end

	for _, field in ipairs(REQUIRED_SETTINGS) do
		if level_settings[field] == nil then
			return string.format("no '%s' in level_settings", field)
		end
	end
end

-- Returns the level's LevelSettings: the defaults, then its level_settings.
function Level:_build_level_settings()
	local settings = table.clone(DEFAULT_SETTINGS)

	for field, value in pairs(self.definition.level_settings) do
		settings[field] = value
	end

	settings.level_id = self.key

	return settings
end

-- Adds 1 to an achievement's count for every player in the game, or for one with parts (requirements), marks the part
-- of an id done. Only the host counts: on a client this does nothing.
function Level:increment_achievement(id, part_id)
	local record = mod._registered_levels[self.key]
	local achievement = record and record:find_achievement(id)

	if not achievement then
		self.mod:error("Level '%s' has no achievement '%s'.", self.name, tostring(id))
		return
	end

	local statistic = achievement.statistic

	if achievement.requirements then
		local part = record:find_achievement_part(achievement, part_id)

		if not part then
			self.mod:error("Achievement '%s' of level '%s' has no part '%s'.", id, self.name, tostring(part_id))
			return
		end

		statistic = part.statistic
	end

	local network_manager = Managers.state.network
	local player = Managers.player:local_player()

	if not (network_manager and network_manager.is_server and player) then
		return
	end

	-- As the game's Increment All Players Statistics flow node does
	Managers.player:statistics_db():increment_stat(player:stats_id(), statistic)
	network_manager.network_transmit:send_rpc_clients("rpc_increment_stat", NetworkLookup.statistics[statistic])
end

-- Whether the player on this machine has completed an achievement
function Level:achievement_completed(id)
	local record = mod._registered_levels[self.key]
	local achievement = record and record:find_achievement(id)

	if not achievement then
		self.mod:error("Level '%s' has no achievement '%s'.", self.name, tostring(id))
		return false
	end

	local player = Managers.player:local_player()

	if not player then
		return false
	end

	return mod._achievement_count(Managers.player:statistics_db(), player:stats_id(), achievement) >= achievement.goal
end

return Level
