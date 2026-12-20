local helpers = dofile(game.mod_folder .. "/tests/helpers.lua")

-- Makes the lookups part and gives it to the registry. The game's lookups start with one entry each.
local function lookups_part()
	local GameTables = require("scripts/mods/custom_content/parts/GameTables")
	local Lookups = require("scripts/mods/custom_content/parts/Lookups")
	local lookups = Lookups.new(GameTables.new().network_lookups)

	NetworkLookup.level_keys = { "inn_level", inn_level = 1 }
	NetworkLookup.mission_ids = { "inn_level", inn_level = 1 }
	NetworkLookup.mission_names = { "game_mission", game_mission = 1 }

	require("scripts/mods/custom_content/registry"):set_parts({ lookups })
	lookups:save_base_lengths()

	return lookups
end

test("a level's key and names go after the game's entries in the network lookups", function ()
	local lookups = lookups_part()
	local definition = helpers.definition({
		missions = { my_mission = {} },
		achievements = { { id = "a", name = "a" } },
		game_tables = { buff_templates = { my_buff = {} } },
		network_names = { locations = { "my_place" } },
	})

	definition.level_settings.locations = { "my_location" }
	helpers.level_mod("my_mod", "123").levels:add("my_level", definition)
	require("scripts/mods/custom_content/registry"):register_all()
	lookups:use_current_order()

	expect_equal(NetworkLookup.level_keys, { "inn_level", "123_my_level", inn_level = 1, ["123_my_level"] = 2 })
	expect_equal(NetworkLookup.mission_ids[2], "123_my_level")
	expect_equal(NetworkLookup.mission_names[2], "my_mission")
	expect_equal(NetworkLookup.statistics[1], "my_mod_my_level_a")
	expect_equal(NetworkLookup.buff_templates[1], "my_buff")
	expect_equal({ NetworkLookup.locations[1], NetworkLookup.locations[2] }, { "my_location", "my_place" })
end)

test("a level's names are sorted, and names the game already has are left out", function ()
	local lookups = lookups_part()

	helpers.level_mod("my_mod", "123").levels:add("my_level", helpers.definition({
		missions = { b_mission = {}, game_mission = {}, a_mission = {} },
	}))
	require("scripts/mods/custom_content/registry"):register_all()
	lookups:use_current_order()

	expect_equal(NetworkLookup.mission_names, {
		"game_mission", "a_mission", "b_mission", game_mission = 1, a_mission = 2, b_mission = 3,
	})
end)

test("network names for a lookup levels can't add to log an error", function ()
	lookups_part()
	helpers.registered_level(helpers.level_mod(), "my_level", {
		network_names = { traits = { "a" }, no_such_lookup = { "b" }, dialogues = { "c" } },
	})

	table.sort(game.mod.errors)
	expect_equal(game.mod.errors, {
		"Level 'my_level' of mod 'my_mod' lists names for the network lookup 'dialogues'. Its lines are taken from its "
			.. "dialogue files instead.",
		"Level 'my_level' of mod 'my_mod' lists names for the network lookup 'no_such_lookup', which levels can't add to.",
		"Level 'my_level' of mod 'my_mod' lists names for the network lookup 'traits', which levels can't add to.",
	})
end)
