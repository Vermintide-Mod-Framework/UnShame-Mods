local mod = get_mod("custom_content")

-- Adds the levels that other mods add with mod.levels to the game and the map. It gives every mod mod.levels as VMF
-- creates it, so it has to load before the mods that add levels.

local registry = require("scripts/mods/custom_content/registry")

local ModLevels = require("scripts/mods/custom_content/registry/ModLevels")
local GameTables = require("scripts/mods/custom_content/registry_parts/GameTables")
local Texts = require("scripts/mods/custom_content/registry_parts/Texts")
local Pictures = require("scripts/mods/custom_content/registry_parts/Pictures")
local Statistics = require("scripts/mods/custom_content/registry_parts/Statistics")
local Achievements = require("scripts/mods/custom_content/registry_parts/Achievements")
local Lookups = require("scripts/mods/custom_content/registry_parts/Lookups")
local QuestBook = require("scripts/mods/custom_content/features/QuestBook")
local Map = require("scripts/mods/custom_content/features/Map")
local Progress = require("scripts/mods/custom_content/features/Progress")

local game_tables = GameTables.new()
local lookups = Lookups.new()

mod:hook_safe(VMFMod, "init", function (owner)
	owner.levels = ModLevels.new(owner)
end)

-- The parts add each level to the game in this order.
registry:set_parts({
	game_tables,
	lookups,
	Texts.new(),
	Pictures.new(),
	Statistics.new(),
	Achievements.new(),
})

local quest_book = QuestBook.new()
local map = Map.new(quest_book)
local progress = Progress.new()

require("scripts/mods/custom_content/features/lobby_hash")
require("scripts/mods/custom_content/features/missing")
require("scripts/mods/custom_content/features/ending")
require("scripts/mods/custom_content/features/level_packages")
require("scripts/mods/custom_content/features/reload")

mod.on_all_mods_loaded = function ()
	lookups:save_base_lengths()
	registry:register_all()
	lookups:use_current_order()
	map:setup()
	quest_book:setup()
	progress:add_test_commands()

	-- After a mod reload the player is already in a level. When the game starts, there's no player yet.
	if Managers.state and Managers.state.network then
		quest_book:give_claimed_rewards()
	end
end

-- The game loads the player's statistics, which say what they claimed, as it enters StateIngame.
mod.on_game_state_changed = function (status, state_name)
	if status == "enter" and state_name == "StateIngame" then
		quest_book:give_claimed_rewards()
	end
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
