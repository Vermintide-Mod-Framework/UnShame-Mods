local helpers = dofile(game.mod_folder .. "/tests/helpers.lua")

test("a level's key is its mod's Workshop id and its name", function ()
	local level_keys = require("scripts/mods/custom_content/utils/level_keys")

	expect_equal(level_keys.make(game.new_mod("my_mod", "123"), "my_level"), "123_my_level")
end)

test("the Workshop id comes back out of a level key", function ()
	local level_keys = require("scripts/mods/custom_content/utils/level_keys")

	expect_equal(level_keys.workshop_id("123_my_level"), "123")
	expect_equal(level_keys.workshop_id("inn_level"), nil, "a game level's key")
end)

test("a Workshop page's address has the item's id", function ()
	local level_keys = require("scripts/mods/custom_content/utils/level_keys")

	expect_equal(level_keys.workshop_page("123"), "https://steamcommunity.com/sharedfiles/filedetails/?id=123")
end)

test("groups are in name order, and their levels in group_order, then key order", function ()
	local level_groups = require("scripts/mods/custom_content/utils/level_groups")
	local owner = helpers.level_mod("my_mod", "123")

	owner.levels:add("c", helpers.definition({ group = "b_group" }))
	owner.levels:add("b", helpers.definition({ group = "b_group", group_order = 1 }))
	owner.levels:add("a", helpers.definition({ group = "b_group", group_order = 1 }))
	owner.levels:add("d", helpers.definition({ group = "a_group" }))
	require("scripts/mods/custom_content/registry"):register_all()

	local groups = level_groups.in_map_order({ "123_a", "123_b", "123_c", "123_d" })

	expect_equal(#groups, 2, "number of groups")
	expect_equal(groups[1].name, "a_group")
	expect_equal(groups[1].level_keys, { "123_d" })
	expect_equal(groups[2].name, "b_group")
	expect_equal(groups[2].level_keys, { "123_c", "123_a", "123_b" })
end)

test("a level without a group is in its mod's group, named after the mod", function ()
	local level_groups = require("scripts/mods/custom_content/utils/level_groups")
	local owner = helpers.level_mod("my_mod", "123")

	owner.readable_name = "My Mod"
	helpers.registered_level(owner, "my_level")

	local groups = level_groups.in_map_order({ "123_my_level" })

	expect_equal(groups[1].name, "My Mod")
	expect_equal(groups[1].text_id, "custom_content_mod_name_my_mod")
end)
