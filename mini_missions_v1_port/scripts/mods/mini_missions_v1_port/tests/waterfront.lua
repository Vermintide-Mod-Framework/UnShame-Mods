-- Waterfront's in-game tests. The mod adds this suite to the Developer Tools test runner when that mod is loaded. Run it
-- with /test waterfront.

local mod = get_mod("mini_missions_v1_port")
local spawner_tests = mod:dofile("scripts/mods/mini_missions_v1_port/tests/spawners")

-- Enemies other than rats come from the hidden spawners and from the spawners that elite squads and Chaos waves use.
local CHAOS_SPAWNER_IDS = {
	docks_shipyard_event = true,
}

-- Adds the suite to the Developer Tools runner. level_key is Waterfront's level key.
return function (test_runner, level_key)
	test_runner.add_suite({
		name = "waterfront",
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
				name = "chaos warriors from the hidden and the chaos spawners aren't killed",
				run = spawner_tests.enemies_survive_spawning("chaos_warrior", spawner_tests.hidden_or_with_id(CHAOS_SPAWNER_IDS)),
			},
		},
	})
end
