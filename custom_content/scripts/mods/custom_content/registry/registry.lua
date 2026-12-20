local mod = get_mod("custom_content")

-- Keeps the levels that mods add with mod.levels and adds them to the game once all mods have loaded. Their pictures,
-- game table entries, statistics and achievements are added by their own modules.

local ModLevels = require("scripts/mods/custom_content/registry/ModLevels")
local RegisteredLevel = require("scripts/mods/custom_content/registry/RegisteredLevel")
local statistics = require("scripts/mods/custom_content/statistics")
local achievements = require("scripts/mods/custom_content/achievements/achievements")
local game_tables = require("scripts/mods/custom_content/game_tables")
local pictures = require("scripts/mods/custom_content/pictures")
local texts = require("scripts/mods/custom_content/texts")
local registered_levels = require("scripts/mods/custom_content/registered_levels")

local registry = {}

-- The records of the levels mods add, in the order they were added
local added_records = {}

-- Whether all mods have loaded, after which levels can't be added
local closed = false

-- Whether levels can no longer be added
function registry.is_closed()
	return closed
end

-- Makes the record of a level a mod adds, or logs what's wrong with its definition. The level's settings go in
-- LevelSettings at once: the game reads the starting level's settings while it boots, before all mods have loaded, and
-- a mod can make one of its levels the starting level.
function registry.add_level(level)
	local record, definition_error = RegisteredLevel.new(level, game_tables.lookups)

	if not record then
		mod:error("Mod '%s' declares level '%s' with %s", level.mod:get_name(), level.name, definition_error)
		return
	end

	added_records[#added_records + 1] = record
	LevelSettings[record.key] = record.settings
end

-- VMF creates each mod before running its script, so every mod gets mod.levels first. Custom Missions has to load
-- before the mods that add levels.
mod:hook_safe(VMFMod, "init", function (self)
	self.levels = ModLevels.new(self, registry)
end)

-- Adds a level's record to the game. Its key starts with its mod's Workshop id, so no game level or other mod's level
-- has it.
local function register(record)
	local owner, declared_key, declared, level_key = record.mod, record.name, record.definition, record.key
	local owner_name = owner:get_name()
	local settings = record.settings

	-- Mission templates are added to the game's (mission_templates.lua). Missions name the template they use.
	for name, template in pairs(declared.mission_templates or {}) do
		MissionTemplates[name] = template
	end

	-- Missions are added to the game's, named as the game names its own (settings/missions.lua). The game gets copies, so
	-- the level's own tables stay as its mod wrote them.
	for name, mission in pairs(declared.missions or {}) do
		local game_mission = table.shallow_copy(mission)

		game_mission.name = name
		Missions[name] = game_mission
	end

	texts.add_mod_texts(owner)
	pictures.add_level_pictures(record)

	-- Adds the level's terror events and random chunks.
	if declared.terror_events then
		TerrorEventBlueprints[level_key] = declared.terror_events

		-- The game rolls a random chunk with its loaded_probability_table, which it adds to its own chunks at load
		-- (terror_event_blueprints.lua). The game gets copies with the table added.
		local game_chunks = declared.weighted_random_terror_events and {}

		if game_chunks then
			for chunk_name, chunk in pairs(declared.weighted_random_terror_events) do
				-- Logs an error for a random chunk that names an event the level doesn't have.
				for i = 1, #chunk, 2 do
					if not declared.terror_events[chunk[i]] then
						mod:error("Level '%s' of mod '%s' has a random terror event chunk '%s' with an event it doesn't have: '%s'.",
							declared_key, owner_name, chunk_name, tostring(chunk[i]))
					end
				end

				local game_chunk = table.shallow_copy(chunk)

				game_chunk.loaded_probability_table = LoadedDice.create_from_mixed(chunk)
				game_chunks[chunk_name] = game_chunk
			end
		end

		WeightedRandomTerrorEvents[level_key] = game_chunks
	end

	game_tables.add_level_entries(record)

	-- The dialogue system reads these by the level's key when the level starts (dialogue_system.lua)
	if declared.dialogue then
		DialogueSettings.level_specific_load_files[level_key] = declared.dialogue.files
		DialogueSettings.blocked_auto_load_files[level_key] = declared.dialogue.block_auto_load_files or nil
	end

	LevelSettings[level_key] = settings
	registered_levels[level_key] = record
	statistics.add_level(level_key)
	achievements.add_to_game(record.achievements)
end

-- Sets up the hordes and registers the levels that mods added with mod.levels.
function registry.register_all()
	game_tables.set_up_hordes()
	closed = true

	for _, record in ipairs(added_records) do
		register(record)
	end
end

-- Gives the registered levels the game's pictures while the mods reload, as their own pictures are unloaded then.
function registry.unload()
	pictures.use_game_pictures()
end

return registry
