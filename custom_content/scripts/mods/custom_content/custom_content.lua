local mod = get_mod("custom_content")

-- Adds the levels that other mods add with mod.levels to the game and the map. It gives every mod mod.levels as VMF
-- creates it, so it has to load before the mods that add levels.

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
