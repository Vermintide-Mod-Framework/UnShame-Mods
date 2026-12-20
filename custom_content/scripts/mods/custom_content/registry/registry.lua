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
	game_tables.add_level_entries(record)
	texts.add_mod_texts(record.mod)
	pictures.add_level_pictures(record)
	statistics.add_level(record.key)
	achievements.add_to_game(record.achievements)
	registered_levels[record.key] = record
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
