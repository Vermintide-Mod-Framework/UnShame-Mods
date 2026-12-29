-- Wheat and Chaff's in-game tests. The mod adds this suite to the Developer Tools test runner when that mod is loaded.
-- Run it with /test wheat_and_chaff.

local mod = get_mod("mini_missions_v1_port")
local spawner_tests = mod:dofile("scripts/mods/mini_missions_v1_port/tests/spawners")

-- The spawners the level's terror events name. Their hordes have stormvermin.
local EVENT_SPAWNER_IDS = {
	farm_larger_third = true,
	farm_vermin = true,
	farm_vermin_larger = true,
	farm_vermin_larger_second = true,
}

-- Adds the suite to the Developer Tools runner. level_key is Wheat and Chaff's level key.
return function (test_runner, level_key)
	test_runner.add_suite({
		name = "wheat_and_chaff",
		level = level_key,
		-- /test all skips this suite so it doesn't load the level.
		not_in_all = true,
		scenarios = {
			{
				name = "hidden spawners are on the navmesh",
				run = spawner_tests.hidden_spawners_on_navmesh,
			},
			{
				name = "clan rats from every spawner aren't killed",
				run = spawner_tests.enemies_survive_spawning("skaven_clan_rat", spawner_tests.any_spawner),
			},
			{
				name = "stormvermin from the hidden and the events' spawners aren't killed",
				run = spawner_tests.enemies_survive_spawning("skaven_storm_vermin_commander",
					spawner_tests.hidden_or_with_id(EVENT_SPAWNER_IDS)),
			},
			{
				name = "chaos warriors from the hidden spawners aren't killed",
				run = spawner_tests.enemies_survive_spawning("chaos_warrior", spawner_tests.hidden_or_with_id({})),
			},
		},
	})
end
