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

test("the lobby browser's mission filter lists the levels the map shows", function ()
	local owner = helpers.level_mod("my_mod", "123")
	local hidden = helpers.definition()

	hidden.hidden = true
	owner.levels:add("my_level", helpers.definition())
	owner.levels:add("my_hidden_level", hidden)

	expect_equal(LevelSettings["123_my_level"].unlockable, true)
	expect_equal(LevelSettings["123_my_hidden_level"].unlockable, false)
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
