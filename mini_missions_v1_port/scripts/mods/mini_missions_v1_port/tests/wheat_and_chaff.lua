-- Wheat and Chaff's in-game tests. The mod adds this suite to the Developer Tools test runner when that mod is loaded.
-- Run it with /test wheat_and_chaff.

local mod = get_mod("mini_missions_v1_port")
local endings = mod:dofile("scripts/mods/mini_missions_v1_port/tests/endings")
local spawner_tests = mod:dofile("scripts/mods/mini_missions_v1_port/tests/spawners")
local sack_tests = mod:dofile("scripts/mods/mini_missions_v1_port/tests/sacks")

-- The spawners the level's terror events name. Their hordes have stormvermin.
local EVENT_SPAWNER_IDS = {
	farm_larger_third = true,
	farm_vermin = true,
	farm_vermin_larger = true,
	farm_vermin_larger_second = true,
}

-- Fills the coach with the six sacks, on which the level's flow starts the escape
local function deliver_the_sacks(t, coach)
	return endings.fill_sockets(t, coach, {
		spawner_template = "sack_spawner",
		actor = "c_sack_socket",
		height = 0,
		count = 6,
	})
end

-- Adds the suite to the Developer Tools runner. level is Wheat and Chaff as mod.levels has it.
return function (test_runner, level)
	local scenarios = {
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
		{
			name = "Special Delivery counts six deliveries without a drop",
			run = sack_tests.special_delivery(level),
		},
	}

	sack_tests.add_ambush_scenarios(scenarios)
	sack_tests.add_skill_scenarios(scenarios)

	-- The coach stays full, so this is the last one
	scenarios[#scenarios + 1] = {
		name = "closing the full coach with the player inside completes the level after the countdown",
		run = endings.coach_completes_level(deliver_the_sacks),
	}

	test_runner.add_suite({
		name = "wheat_and_chaff",
		level = level.key,
		-- /test all skips this suite so it doesn't load the level.
		not_in_all = true,
		scenarios = scenarios,
	})
end
