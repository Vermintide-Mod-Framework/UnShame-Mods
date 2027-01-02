-- The level's flow starts each of these terror events by its name with Force Terror Event.

local count_breed = TerrorEventUtils.count_breed
local count_event_breed = TerrorEventUtils.count_event_breed

-- These settings tune the final event and the overtime event
local CONFIG = {
	-- A wait ends once fewer than this many of the event's enemies are alive
	clan_rats_left = 14,
	slaves_left = 10,
	marauders_left = 3,
	berzerkers_left = 2,
	raiders_left = 2,
	fanatics_left = 4,
	chaos_warriors_left = 1,

	-- A wait ends after at most this many seconds
	wave_wait = 20,
	monster_wait = 25,

	-- These delays are in seconds
	step_delay = 5, -- between spawning a wave and waiting for it
	spice_delay = { 4, 7 }, -- between a wave's wait and the next wave
	-- The monster event starts 6 s after the portal starts opening. These delays make the second disablers come at
	-- 60 s and the monsters at 120 s.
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

-- The statistics of the Seal the Deal challenges in achievements.lua, named <mod>_<level>_<id>
local SEAL_THE_DEAL = {
	"example_levels_sealed_gates_seal_the_deal_champion",
	"example_levels_sealed_gates_seal_the_deal_legend",
	"example_levels_sealed_gates_seal_the_deal_cataclysm",
}

return {
	terror_events = {
		start_patrol = {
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
		-- Starts when both barrels at a gate are in place. Sends a horde from spawners around the players.
		gate_a = {
			{
				"ambush_horde",
				composition_type = "event_medium",
			},
		},
		gate_b = {
			{
				"ambush_horde",
				composition_type = "event_medium",
			},
		},
		-- Starts when the first barrel at a gate is in place. Spawns two shielded Chaos warriors near the players.
		first_barrel = {
			{
				"spawn",
				breed_name = "chaos_bulwark",
			},
			{
				"spawn",
				breed_name = "chaos_bulwark",
			},
		},
		-- Starts when gate A collapses. Spawns a vortex sorcerer at each vortex squad spawner.
		vortex_squad = {
			{
				"spawn_at_raw",
				spawner_id = "vortex_squad_1",
				breed_name = "chaos_vortex_sorcerer",
			},
			{
				"spawn_at_raw",
				spawner_id = "vortex_squad_2",
				breed_name = "chaos_vortex_sorcerer",
			},
			{
				"spawn_at_raw",
				spawner_id = "vortex_squad_3",
				breed_name = "chaos_vortex_sorcerer",
			},
			{
				"spawn_at_raw",
				spawner_id = "vortex_squad_4",
				breed_name = "chaos_vortex_sorcerer",
			},
		},
		-- Starts when gate B collapses. Spawns a ratling gunner at each firing squad spawner.
		firing_squad = {
			{
				"spawn_at_raw",
				spawner_id = "firing_squad_1",
				breed_name = "skaven_ratling_gunner",
			},
			{
				"spawn_at_raw",
				spawner_id = "firing_squad_2",
				breed_name = "skaven_ratling_gunner",
			},
			{
				"spawn_at_raw",
				spawner_id = "firing_squad_3",
				breed_name = "skaven_ratling_gunner",
			},
			{
				"spawn_at_raw",
				spawner_id = "firing_squad_4",
				breed_name = "skaven_ratling_gunner",
			},
			{
				"spawn_at_raw",
				spawner_id = "firing_squad_5",
				breed_name = "skaven_ratling_gunner",
			},
			{
				"spawn_at_raw",
				spawner_id = "firing_squad_6",
				breed_name = "skaven_ratling_gunner",
			},
		},
		-- The flow starts seal_the_deal_start when the first gate collapses and seal_the_deal_end when the second does
		seal_the_deal_start = {
			{
				"set_time_challenge",
				time_challenge_name = SEAL_THE_DEAL[1],
			},
			{
				"set_time_challenge",
				time_challenge_name = SEAL_THE_DEAL[2],
			},
			{
				"set_time_challenge",
				time_challenge_name = SEAL_THE_DEAL[3],
			},
		},
		seal_the_deal_end = {
			{
				"has_completed_time_challenge",
				time_challenge_name = SEAL_THE_DEAL[1],
			},
			{
				"has_completed_time_challenge",
				time_challenge_name = SEAL_THE_DEAL[2],
			},
			{
				"has_completed_time_challenge",
				time_challenge_name = SEAL_THE_DEAL[3],
			},
		},
		-- Starts when a player enters one of the ambush triggers. Sends a big spice wave from spawners near the players.
		-- Then the flow turns all the ambush triggers off for 60 s.
		ambush = {
			{
				"event_horde",
				composition_type = "event_extra_spice_large",
			},
		},
		-- The flow starts these final waves 17 s after the second gate collapses, and again each time they end
		end_event = {
			{
				"set_master_event_running",
				name = "ending",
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
				flow_event_name = "end_event_done",
			},
		},
		-- barrel_pickup starts one of these at random when a player takes a barrel from its spawner
		barrel_berzerkers = {
			{
				"event_horde",
				composition_type = "chaos_berzerkers_small",
			},
		},
		barrel_plague_monks = {
			{
				"event_horde",
				composition_type = "plague_monks_small",
			},
		},
		-- Sends extra Chaos elites when the portal takes too long. The flow starts this 240 s after the bar starts, and
		-- again each time it ends.
		overtime_event = {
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
				flow_event_name = "overtime_event_done",
			},
		},
		-- The flow starts these final specials and monsters 13 s after the second gate collapses. Before each later
		-- monster, the event waits CONFIG.step_delay, then up to CONFIG.monster_wait for fewer than two monsters alive.
		end_ogre_event = {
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
		-- Picks berzerkers or plague monks with even odds
		barrel_pickup = {
			"barrel_berzerkers",
			1,
			"barrel_plague_monks",
			1,
		},
	},
}
