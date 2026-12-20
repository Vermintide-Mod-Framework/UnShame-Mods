local helpers = dofile(game.mod_folder .. "/tests/helpers.lua")

local function registry()
	return require("scripts/mods/custom_content/registry")
end

test("an added level gets its key, and its settings go in LevelSettings at once", function ()
	local owner = helpers.level_mod("my_mod", "123")
	local level = owner.levels:add("my_level", helpers.definition())

	expect_equal(level.key, "123_my_level")
	expect_equal(level.name, "my_level")
	expect_equal(LevelSettings["123_my_level"].level_id, "123_my_level")
	expect_equal(LevelSettings["123_my_level"].level_name, "levels/test/world")
	expect_equal(LevelSettings["123_my_level"].mechanism, "adventure", "a default setting")
	expect_equal(owner.levels:get("my_level"), level)
end)

test("a level's own settings win over the defaults", function ()
	local owner = helpers.level_mod("my_mod", "123")
	local definition = helpers.definition()

	definition.level_settings.mechanism = "deus"
	owner.levels:add("my_level", definition)

	expect_equal(LevelSettings["123_my_level"].mechanism, "deus")
end)

test("a level without the settings it needs is refused with an error", function ()
	local owner = helpers.level_mod("my_mod", "123")

	owner.levels:add("no_settings", {})
	owner.levels:add("no_name", { level_settings = { level_name = "levels/test/world" } })
	registry():register_all()

	expect_equal(game.mod.errors, {
		"Mod 'my_mod' declares level 'no_settings' with no level_settings table",
		"Mod 'my_mod' declares level 'no_name' with no 'display_name' in level_settings",
	})
	expect_equal(registry():find("123_no_settings"), nil)
	expect_equal(LevelSettings["123_no_name"], nil)
end)

test("a level added twice is refused", function ()
	local owner = helpers.level_mod()

	owner.levels:add("my_level", helpers.definition())

	expect_equal(owner.levels:add("my_level", helpers.definition()), nil)
	expect_equal(owner.errors, { "Level 'my_level' is added already." })
end)

test("a level added once all mods have loaded is refused", function ()
	local owner = helpers.level_mod()

	registry():register_all()

	expect_equal(owner.levels:add("my_level", helpers.definition()), nil)
	expect_equal(owner.errors, { "Level 'my_level' can't be added once all mods have loaded." })
end)

test("registering gives each level to the parts in order, then keeps its record", function ()
	local calls = {}
	local function part(name)
		return {
			add_level = function (_, record)
				calls[#calls + 1] = name .. " " .. record.key
			end,
		}
	end

	registry():set_parts({ part("first"), part("second") })

	local owner = helpers.level_mod("my_mod", "123")

	owner.levels:add("a", helpers.definition())
	owner.levels:add("b", helpers.definition())

	expect_equal(registry():find("123_a"), nil, "a record before registering")

	registry():register_all()

	expect_equal(calls, { "first 123_a", "second 123_a", "first 123_b", "second 123_b" })
	expect_equal(registry():find("123_a").name, "a")

	local keys = {}

	for level_key in registry():levels() do
		keys[#keys + 1] = level_key
	end

	table.sort(keys)
	expect_equal(keys, { "123_a", "123_b" })
end)

test("unloading calls the parts that have unload", function ()
	local unloaded = false

	registry():set_parts({
		{ add_level = function () end },
		{ add_level = function () end, unload = function () unloaded = true end },
	})
	registry():unload()

	expect(unloaded, "the part's unload was called")
end)

test("a level's network names come from its missions, achievements, locations and game tables", function ()
	local GameTables = require("scripts/mods/custom_content/parts/GameTables")

	registry():set_game_table_lookups(GameTables.new().network_lookups)

	local owner = helpers.level_mod("my_mod", "123")
	local definition = helpers.definition({
		missions = { my_mission = {} },
		achievements = { { id = "a", name = "a" } },
		game_tables = { buff_templates = { my_buff = {} } },
		network_names = { locations = { "my_place" } },
	})

	definition.level_settings.locations = { "my_location" }
	owner.levels:add("other", definition)
	registry():register_all()

	local names = registry():find("123_other").network_names

	expect_equal(names.mission_names, { "my_mission" })
	expect_equal(names.statistics, { "my_mod_other_a" })
	expect_equal(names.buff_templates, { "my_buff" })
	table.sort(names.locations)
	expect_equal(names.locations, { "my_location", "my_place" })
end)

test("network names for a lookup levels can't add to log an error", function ()
	local owner = helpers.level_mod()

	helpers.registered_level(owner, "my_level", {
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
