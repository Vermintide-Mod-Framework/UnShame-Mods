-- Wheat and Chaff's in-game tests. The mod adds this suite to the Developer Tools test runner when that mod is loaded.
-- Run it with /test wheat_and_chaff.

local mod = get_mod("mini_missions_v1_port")
local spawner_tests = mod:dofile("scripts/mods/mini_missions_v1_port/tests/spawners")
local sack_tests = mod:dofile("scripts/mods/mini_missions_v1_port/tests/sacks")

-- The spawners the level's terror events name. Their hordes have stormvermin.
local EVENT_SPAWNER_IDS = {
	farm_larger_third = true,
	farm_vermin = true,
	farm_vermin_larger = true,
	farm_vermin_larger_second = true,
}

-- The careers whose skill drops a carried sack
local CAREERS_THAT_DROP_A_SACK = {
	"bw_adept",
	"bw_scholar",
	"bw_unchained",
	"dr_ironbreaker",
	"dr_ranger",
	"dr_slayer",
	"es_huntsman",
	"es_knight",
	"es_mercenary",
	"es_questingknight",
	"we_maidenguard",
	"we_shade",
	"we_waywatcher",
	"wh_bountyhunter",
	"wh_captain",
	"wh_priest",
	"wh_zealot",
}

-- The careers that can't use their skill while they carry a sack
local CAREERS_BLOCKED_BY_A_SACK = {
	"bw_necromancer",
	"dr_engineer",
	"we_thornsister",
}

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
			name = "Special Delivery counts a win without a drop",
			run = sack_tests.special_delivery(level),
		},
		{
			name = "a cancelled skill keeps the sack",
			run = sack_tests.cancelled_skill_keeps_sack("bw_adept"),
		},
	}

	for _, career_name in ipairs(CAREERS_THAT_DROP_A_SACK) do
		scenarios[#scenarios + 1] = {
			name = "the skill of " .. career_name .. " drops the sack",
			run = sack_tests.skill_drops_sack(career_name),
		}
	end

	for _, career_name in ipairs(CAREERS_BLOCKED_BY_A_SACK) do
		scenarios[#scenarios + 1] = {
			name = career_name .. " can't use their skill with a sack",
			run = sack_tests.skill_is_blocked_by_sack(career_name),
		}
	end

	test_runner.add_suite({
		name = "wheat_and_chaff",
		level = level.key,
		-- /test all skips this suite so it doesn't load the level.
		not_in_all = true,
		scenarios = scenarios,
	})
end
