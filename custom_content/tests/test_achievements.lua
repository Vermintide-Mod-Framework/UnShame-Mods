local helpers = dofile(game.mod_folder .. "/tests/helpers.lua")

local function build(declared)
	return require("scripts/mods/custom_content/registry/achievement_builder").build("my_mod", "my_level", declared)
end

test("an achievement counts in a statistic named after its mod, level and id", function ()
	local achievements = build({ { id = "no_deaths", name = "no_deaths_name" } })

	expect_equal(#achievements, 1, "number of achievements")
	expect_equal(achievements[1].statistic, "my_mod_my_level_no_deaths")
	expect_equal(achievements[1].goal, 1, "default goal")
	expect_equal(achievements[1].display_completion_ui, false)
end)

test("an achievement's parts count in statistics after a slash, and its goal is their number", function ()
	local achievement = build({
		{ id = "gates", name = "gates_name", requirements = { { id = "left", name = "l" }, { id = "right", name = "r" } } },
	})[1]

	expect_equal(achievement.goal, 2)
	expect_equal(achievement.requirements[1].statistic, "my_mod_my_level_gates/left")
	expect_equal(achievement.requirements[2].statistic, "my_mod_my_level_gates/right")
end)

test("a wrong achievement logs an error and the level gets none", function ()
	local wrong = {
		{ { id = "a", name = "a" }, { id = "a", name = "b" } },
		{ { id = "a" } },
		{ { id = "a", name = "a", goal = 0 } },
		{ { id = "a", name = "a", goal = 1.5 } },
		{ { id = "a", name = "a", goal = 2, requirements = { { id = "p", name = "p" } } } },
		{ { id = "a", name = "a", requirements = {} } },
		{ { id = "a", name = "a", requirements = { { id = "p" } } } },
		{ { id = "a", name = "a", requirements = { { id = "p", name = "p" }, { id = "p", name = "q" } } } },
		{ { id = "a", name = "a", reward = "hat" } },
		{ { id = "a", name = "a", reward = { display_name = "hat" } } },
		{ { id = "a", name = "a", reward = { inventory_icon = "hat_icon" } } },
		{ { id = "a", name = "a", reward = { display_name = "hat", inventory_icon = "i", description = 1 } } },
		{ { id = "a", name = "a", reward = { display_name = "hat", inventory_icon = "i", rarity = "shiny" } } },
	}

	for i, declared in ipairs(wrong) do
		game.mod.errors = {}

		expect_equal(build(declared), {}, "achievements of wrong declaration " .. i)
		expect_equal(#game.mod.errors, 1, "errors of wrong declaration " .. i)
	end
end)

test("an achievement is complete once its count reaches its goal", function ()
	local achievement = build({ { id = "ogres", name = "ogres", goal = 3 } })[1]
	local db = game.new_statistics_db({ player = { my_mod_my_level_ogres = 2 } })

	expect_equal(achievement:count(db, "player"), 2)
	expect_equal(achievement:is_completed(db, "player"), false)

	db.values.player.my_mod_my_level_ogres = 3

	expect_equal(achievement:is_completed(db, "player"), true)
end)

test("an achievement with parts counts its parts done", function ()
	local achievement = build({
		{ id = "gates", name = "gates", requirements = { { id = "left", name = "l" }, { id = "right", name = "r" } } },
	})[1]
	local db = game.new_statistics_db({ player = { ["my_mod_my_level_gates/left"] = 1 } })

	expect_equal(achievement:count(db, "player"), 1)
	expect_equal(achievement:is_completed(db, "player"), false)
	expect_equal(achievement:find_part("right").name, "r")
	expect_equal(achievement:find_part("middle"), nil)
end)

test("the host counts an achievement for every player", function ()
	local achievement = build({ { id = "a", name = "a" } })[1]

	game.host()
	NetworkLookup.statistics.my_mod_my_level_a = 7

	expect_equal(achievement:increment(), true)
	expect_equal(game.statistics_db.increments, { { "local", "my_mod_my_level_a" } })
	expect_equal(game.rpcs, { { "rpc_increment_stat", 7 } })
end)

test("a client doesn't count an achievement", function ()
	local achievement = build({ { id = "a", name = "a" } })[1]

	expect_equal(achievement:increment(), true)
	expect_equal(game.statistics_db.increments, {})
end)

test("counting a part the achievement doesn't have returns false", function ()
	local achievement = build({ { id = "gates", name = "g", requirements = { { id = "left", name = "l" } } } })[1]

	game.host()

	expect_equal(achievement:increment("right"), false)
	expect_equal(achievement:increment("left"), true)
	expect_equal(game.statistics_db.increments, { { "local", "my_mod_my_level_gates/left" } })
end)

test("the achievements part adds each achievement's and part's statistic", function ()
	local Achievements = require("scripts/mods/custom_content/registry_parts/Achievements")
	local record = {
		achievements = build({ { id = "gates", name = "g", requirements = { { id = "left", name = "l" } } } }),
	}

	Achievements.new():add_level(record)

	local player = StatisticsDefinitions.player

	expect(player.my_mod_my_level_gates, "the achievement's statistic")
	expect_equal(player["my_mod_my_level_gates/left"].database_name, "my_mod_my_level_gates/left")
end)

test("a timed achievement gets its time limit and the difficulties from its own up", function ()
	local Achievements = require("scripts/mods/custom_content/registry_parts/Achievements")
	local record = { achievements = build({ { id = "fast", name = "f", time_limit = 60, difficulty = "hard" } }) }

	Achievements.new():add_level(record)

	expect_equal(QuestSettings.my_mod_my_level_fast, 60)
	expect_equal(QuestSettings.allowed_difficulties.my_mod_my_level_fast, { hard = true, cataclysm = true })
end)

test("a level counts its achievements, and asks whether the local player completed one", function ()
	local owner = helpers.level_mod()
	local level = helpers.registered_level(owner, "my_level", { achievements = { { id = "a", name = "a" } } })

	game.host()
	level:increment_achievement("a")

	expect_equal(game.statistics_db.increments, { { "local", "my_mod_my_level_a" } })
	expect_equal(level:achievement_completed("a"), false)

	game.statistics_db.values["local"] = { my_mod_my_level_a = 1 }

	expect_equal(level:achievement_completed("a"), true)
end)

test("a level logs an error for an achievement or part it doesn't have", function ()
	local owner = helpers.level_mod()
	local level = helpers.registered_level(owner, "my_level", {
		achievements = { { id = "gates", name = "g", requirements = { { id = "left", name = "l" } } } },
	})

	level:increment_achievement("other")
	level:increment_achievement("gates", "right")
	level:achievement_completed("other")

	expect_equal(owner.errors, {
		"Level 'my_level' has no achievement 'other'.",
		"Achievement 'gates' of level 'my_level' has no part 'right'.",
		"Level 'my_level' has no achievement 'other'.",
	})
end)
