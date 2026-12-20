-- Pre Release Test's terror events. The level's flow starts one by its name with Force Terror Event.

local count_breed = TerrorEventUtils.count_breed
local count_event_breed = TerrorEventUtils.count_event_breed

-- The final event's settings, as Waterfront's
local CONFIG = {
	-- How many of the event's enemies may still be alive when a wait ends
	clan_rats_left = 14,
	slaves_left = 10,
	marauders_left = 3,
	berzerkers_left = 2,
	raiders_left = 2,
	fanatics_left = 4,
	chaos_warriors_left = 1,

	-- The longest a wait holds, in seconds
	wave_wait = 20,
	monster_wait = 25,

	-- Delays, in seconds
	step_delay = 5, -- between spawning a wave and waiting for it
	spice_delay = { 4, 7 }, -- between a wave's wait and the next wave
	-- The monster event starts 6 s after the portal starts opening. These delays bring the second disablers at 60 s
	-- and the monsters at 120 s, halfway when players stay within the fence.
	second_disablers_delay = 54, -- between the first and the second disablers
	monsters_delay = 60, -- between the second disablers and the monsters
}

-- Each disabler is one of these, at random
local DISABLERS = {
	"skaven_gutter_runner",
	"skaven_pack_master",
	"chaos_corruptor_sorcerer",
}

-- The final event's monsters are these, at random
local END_MONSTERS = {
	"skaven_rat_ogre",
	"skaven_stormfiend",
	"chaos_troll",
	"chaos_spawn",
}

local function count_monsters()
	local count = 0

	for _, breed_name in ipairs(END_MONSTERS) do
		count = count + count_breed(breed_name)
	end

	return count
end

local function rats_left()
	return count_event_breed("skaven_clan_rat") < CONFIG.clan_rats_left and
		count_event_breed("skaven_slave") < CONFIG.slaves_left
end

local function chaos_left()
	return count_event_breed("chaos_marauder") < CONFIG.marauders_left and
		count_event_breed("chaos_berzerker") < CONFIG.berzerkers_left and
		count_event_breed("chaos_raider") < CONFIG.raiders_left
end

local function overtime_left()
	return count_event_breed("chaos_berzerker") < CONFIG.berzerkers_left and
		count_event_breed("chaos_fanatic") < CONFIG.fanatics_left and
		count_event_breed("chaos_warrior") < CONFIG.chaos_warriors_left
end

return {
	terror_events = {
		pre_release_test_start_patrol = {
        	{
        		"spawn_patrol",
        		patrol_template = "spline_patrol",
        		formations = {
        			"storm_vermin_two_column",
        			"storm_vermin_shields_infront",
        			"chaos_warrior_default"
        		},
        		splines = {
        			"event_1",
        			"event_2",
        		},
        	},
        },
		-- Starts when both barrels at a gate are in place. A horde from the spawn zones around the players.
		pre_release_test_gate_a = {
			{
				"ambush_horde",
				composition_type = "event_medium",
			},
		},
		pre_release_test_gate_b = {
			{
				"ambush_horde",
				composition_type = "event_medium",
			},
		},
		-- Starts when the first barrel at a gate is in place. Two shielded Chaos warriors near the players.
		pre_release_test_first_barrel = {
			{
				"spawn",
				breed_name = "chaos_bulwark",
			},
			{
				"spawn",
				breed_name = "chaos_bulwark",
			},
		},
		-- Starts when gate A collapses. A vortex sorcerer at each of the vortex squad spawners.
		pre_release_test_vortex_squad = {
			{
				"spawn_at_raw",
				spawner_id = "pre_release_test_vortex_squad_1",
				breed_name = "chaos_vortex_sorcerer",
			},
			{
				"spawn_at_raw",
				spawner_id = "pre_release_test_vortex_squad_2",
				breed_name = "chaos_vortex_sorcerer",
			},
			{
				"spawn_at_raw",
				spawner_id = "pre_release_test_vortex_squad_3",
				breed_name = "chaos_vortex_sorcerer",
			},
			{
				"spawn_at_raw",
				spawner_id = "pre_release_test_vortex_squad_4",
				breed_name = "chaos_vortex_sorcerer",
			},
		},
		-- Starts when gate B collapses. A ratling gunner at each of the firing squad spawners.
		pre_release_test_firing_squad = {
			{
				"spawn_at_raw",
				spawner_id = "pre_release_test_firing_squad_1",
				breed_name = "skaven_ratling_gunner",
			},
			{
				"spawn_at_raw",
				spawner_id = "pre_release_test_firing_squad_2",
				breed_name = "skaven_ratling_gunner",
			},
			{
				"spawn_at_raw",
				spawner_id = "pre_release_test_firing_squad_3",
				breed_name = "skaven_ratling_gunner",
			},
			{
				"spawn_at_raw",
				spawner_id = "pre_release_test_firing_squad_4",
				breed_name = "skaven_ratling_gunner",
			},
			{
				"spawn_at_raw",
				spawner_id = "pre_release_test_firing_squad_5",
				breed_name = "skaven_ratling_gunner",
			},
			{
				"spawn_at_raw",
				spawner_id = "pre_release_test_firing_squad_6",
				breed_name = "skaven_ratling_gunner",
			},
		},
		-- Starts when a player enters one of the ambush triggers. A big spice wave from spawners near the players.
		pre_release_test_ambush = {
			{
				"event_horde",
				composition_type = "event_extra_spice_large",
			},
		},
		-- The final event's waves, as Waterfront's ferry's. The flow starts this 17 s after the second gate collapses,
		-- and again each time it ends, until the level ends. Three waves: rats with stormvermin, rats with shields, and
		-- rats with a Chaos wave and berzerkers. Two disablers come 5 s into each wave, each one of DISABLERS, at random.
		-- The waves name no spawners, so the game sends them from spawners near the players.
		pre_release_test_end_event = {
			{
				"set_master_event_running",
				name = "pre_release_test_ending",
			},
			{
				"disable_kick",
			},
			{
				"control_hordes",
				enable = false,
			},
			{
				"play_stinger",
				stinger_name = "enemy_horde_stinger",
			},
			{
				"event_horde",
				composition_type = "event_medium",
			},
			{
				"event_horde",
				composition_type = "event_extra_spice_small",
			},
			{
				"delay",
				duration = CONFIG.step_delay,
			},
			{
				"spawn_special",
				breed_name = DISABLERS,
			},
			{
				"spawn_special",
				breed_name = DISABLERS,
			},
			{
				"continue_when",
				duration = CONFIG.wave_wait,
				condition = rats_left,
			},
			{
				"delay",
				duration = CONFIG.spice_delay,
			},
			{
				"control_hordes",
				enable = false,
			},
			{
				"event_horde",
				composition_type = "event_medium_shield",
			},
			{
				"event_horde",
				composition_type = "storm_vermin_shields_small",
			},
			{
				"delay",
				duration = CONFIG.step_delay,
			},
			{
				"spawn_special",
				breed_name = DISABLERS,
			},
			{
				"spawn_special",
				breed_name = DISABLERS,
			},
			{
				"continue_when",
				duration = CONFIG.wave_wait,
				condition = rats_left,
			},
			{
				"delay",
				duration = CONFIG.spice_delay,
			},
			{
				"control_hordes",
				enable = false,
			},
			{
				"play_stinger",
				stinger_name = "enemy_horde_stinger",
			},
			{
				"event_horde",
				composition_type = "event_small",
			},
			{
				"event_horde",
				composition_type = "event_small_chaos",
			},
			{
				"event_horde",
				composition_type = "chaos_berzerkers_small",
			},
			{
				"delay",
				duration = CONFIG.step_delay,
			},
			{
				"spawn_special",
				breed_name = DISABLERS,
			},
			{
				"spawn_special",
				breed_name = DISABLERS,
			},
			{
				"continue_when",
				duration = CONFIG.wave_wait,
				condition = function (t)
					return rats_left() and chaos_left()
				end,
			},
			{
				"delay",
				duration = CONFIG.spice_delay,
			},
			{
				"flow_event",
				flow_event_name = "pre_release_test_end_event_done",
			},
		},
		-- One of these starts at random when a player picks up a barrel from its spawner (pre_release_test_barrel_pickup
		-- below)
		pre_release_test_barrel_berzerkers = {
			{
				"event_horde",
				composition_type = "chaos_berzerkers_small",
			},
		},
		pre_release_test_barrel_fanatics = {
			{
				"event_horde",
				composition_type = "event_small_fanatics",
			},
		},
		-- Extra Chaos elites once the bar has run longer than its fastest fill. The flow starts this 240 s after the bar
		-- starts, and again each time it ends, until the level ends. Berzerkers, then fanatics, then Chaos warriors.
		pre_release_test_overtime_event = {
			{
				"event_horde",
				composition_type = "chaos_berzerkers_small",
			},
			{
				"delay",
				duration = CONFIG.step_delay,
			},
			{
				"continue_when",
				duration = CONFIG.wave_wait,
				condition = overtime_left,
			},
			{
				"event_horde",
				composition_type = "event_small_fanatics",
			},
			{
				"delay",
				duration = CONFIG.step_delay,
			},
			{
				"continue_when",
				duration = CONFIG.wave_wait,
				condition = overtime_left,
			},
			{
				"event_horde",
				composition_type = "chaos_warriors_small",
			},
			{
				"delay",
				duration = CONFIG.step_delay,
			},
			{
				"continue_when",
				duration = CONFIG.wave_wait,
				condition = overtime_left,
			},
			{
				"flow_event",
				flow_event_name = "pre_release_test_overtime_event_done",
			},
		},
		-- The final event's specials and three monsters, as Waterfront's ferry's. The flow starts it 13 s after the
		-- second gate collapses. Two or three disablers, then one or two more, then the monsters, one at a time. Each
		-- disabler is one of DISABLERS, at random. Each monster is one of END_MONSTERS, at random. The next monster
		-- comes when fewer than two are alive, or after CONFIG.monster_wait.
		pre_release_test_end_ogre_event = {
			{
				"control_hordes",
				enable = false,
			},
			{
				"disable_kick",
			},
			{
				"spawn_special",
				breed_name = DISABLERS,
			},
			{
				"spawn_special",
				breed_name = DISABLERS,
			},
			{
				"spawn_special",
				amount = { 0, 1 },
				breed_name = DISABLERS,
			},
			{
				"delay",
				duration = CONFIG.second_disablers_delay,
			},
			{
				"spawn_special",
				breed_name = DISABLERS,
			},
			{
				"spawn_special",
				amount = { 0, 1 },
				breed_name = DISABLERS,
			},
			{
				"delay",
				duration = CONFIG.monsters_delay,
			},
			{
				"spawn",
				breed_name = END_MONSTERS,
			},
			{
				"delay",
				duration = CONFIG.step_delay,
			},
			{
				"continue_when",
				duration = CONFIG.monster_wait,
				condition = function (t)
					return count_monsters() < 2
				end,
			},
			{
				"spawn",
				breed_name = END_MONSTERS,
			},
			{
				"delay",
				duration = CONFIG.step_delay,
			},
			{
				"continue_when",
				duration = CONFIG.monster_wait,
				condition = function (t)
					return count_monsters() < 2
				end,
			},
			{
				"spawn",
				breed_name = END_MONSTERS,
			},
		},
	},
	weighted_random_terror_events = {
		-- Example: starts one of the terror events in the list. The numbers are their weights.
		-- my_level_random_horde = {
		-- 	"my_level_courtyard_horde",
		-- 	1,
		-- 	"my_level_gate_horde",
		-- 	2,
		-- },
		-- Berzerkers or fanatics, even odds
		pre_release_test_barrel_pickup = {
			"pre_release_test_barrel_berzerkers",
			1,
			"pre_release_test_barrel_fanatics",
			1,
		},
	},
}
