local mod = get_mod("custom_content")

-- Adds the levels that other mods declare to the game and the map, and keeps their network indices the same as the
-- host's.
--
-- This mod gives every mod mod.levels as VMF creates it, so it has to load before the mods that add levels.
--
-- Example: a mod adds a level.
--
--   local my_level = mod.levels:add("my_level", {
--     level_settings = {
--       display_name = "my_level_name",
--       level_name = "levels/my_level/world",
--     },
--     group = "my_group_name",
--   })
--
-- level_settings has the level's LevelSettings fields. The other fields are this mod's own.
--
-- add returns the level, whose key is the one the game knows it by: the mod's Workshop id and the given name, for
-- example "3846702734_my_level". mod.levels:get finds a level the mod added. The text ids are looked up
-- in the level mod's localization file. The levels are registered once all mods have loaded.
--
-- A level can have achievements. They are in Okri's Challenges, under Custom Missions, in the level's own part:
--
--   achievements = {
--     { id = "no_deaths", name = "my_achievement_name", desc = "my_achievement_description" },
--     { id = "kill_ogres", name = "...", desc = "...", goal = 10 },
--     { id = "fast", name = "...", desc = "...", display_completion_ui = true, icon = "achievement_trophy_02" },
--     { id = "gates", name = "...", desc = "...", requirements = {
--       { id = "left", name = "my_left_gate_name" },
--       { id = "right", name = "my_right_gate_name" },
--     } },
--   },
--
-- name, desc, icon, display_completion_ui and requirements are the fields of the game's own achievements. An
-- achievement is complete once it has been counted goal times (1 by default). With a goal above 1 the book shows its
-- progress. One with parts (requirements) is complete once each part has been counted, and the book lists its parts.
-- The icon is one of the game's achievement icons; without one, the book shows the level's map picture.
-- The host counts an achievement for every player with my_level:increment_achievement("no_deaths"), or a part with
-- my_level:increment_achievement("gates", "left"). In flow, use the game's Increment All Players Statistics node with
-- the statistic "<mod>_<level>_<id>", or "<mod>_<level>_<id>/<part id>" for a part. As with the game's own, a count is
-- kept only if the level is won. With display_completion_ui, an achievement counted to its goal during the level makes
-- the game tell each player who hasn't completed it to finish the level to complete it.
-- my_level:achievement_completed("no_deaths") says whether the player on this machine has completed it. For testing,
-- with the Developer Tools mod loaded, the chat command /achievement my_level no_deaths completes or clears it for the
-- local player.

local registry = require("scripts/mods/custom_content/registry")
local ModLevels = require("scripts/mods/custom_content/registry/ModLevels")
local GameTables = require("scripts/mods/custom_content/parts/GameTables")
local Texts = require("scripts/mods/custom_content/parts/Texts")
local Pictures = require("scripts/mods/custom_content/parts/Pictures")
local Statistics = require("scripts/mods/custom_content/parts/Statistics")
local Achievements = require("scripts/mods/custom_content/achievements/Achievements")
local Lookups = require("scripts/mods/custom_content/parts/Lookups")
local QuestBook = require("scripts/mods/custom_content/parts/QuestBook")
local Map = require("scripts/mods/custom_content/parts/Map")
local Progress = require("scripts/mods/custom_content/parts/Progress")

-- Every part is made here, while this mod loads, before the mods that add levels.
local game_tables = GameTables.new()
local statistics = Statistics.new()

registry:set_game_table_lookups(game_tables.network_lookups)

-- VMF creates each mod before running its script, so every mod gets mod.levels first. Custom Missions has to load
-- before the mods that add levels.
mod:hook_safe(VMFMod, "init", function (owner)
	owner.levels = ModLevels.new(owner)
end)

-- The parts add each level to the game in this order.
registry:set_parts({
	game_tables,
	Texts.new(),
	Pictures.new(),
	statistics,
	Achievements.new(statistics),
})

local lookups = Lookups.new()
local quest_book = QuestBook.new()
local map = Map.new(quest_book)
local progress = Progress.new()

require("scripts/mods/custom_content/hooks/lobby_hash")
require("scripts/mods/custom_content/hooks/missing")
require("scripts/mods/custom_content/hooks/ending")
require("scripts/mods/custom_content/hooks/level_packages")
require("scripts/mods/custom_content/hooks/reload")

mod.on_all_mods_loaded = function ()
	lookups:save_base_lengths()
	game_tables:set_up_hordes()
	registry:register_all()
	lookups:use_current_order()
	map:setup()
	quest_book:setup()
	progress:add_test_commands()
end

-- Menus can be opened while the mods reload, before the levels are added again.
mod.on_unload = function ()
	registry:unload()
	map:remove_area()
	quest_book:remove()

	-- The mod's files run again when it loads after a reload.
	for path in pairs(package.loaded) do
		if string.find(path, "scripts/mods/custom_content/", 1, true) == 1 then
			package.loaded[path] = nil
		end
	end
end
