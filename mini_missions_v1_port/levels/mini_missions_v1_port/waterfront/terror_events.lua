-- Waterfront's terror events. They start from Vermintide 1's events and Grimalackt's Onslaught changes to them, and the
-- mod's AGENTS.md lists what is changed from those. The level has no random event chunks.
-- The mod loads this file for its level. In editor test runs, the Content's terror_events_waterfront.lua returns it.

local count_breed = TerrorEventUtils.count_breed
local count_event_breed = TerrorEventUtils.count_event_breed

local CONFIG = {
	-- How many of the event's enemies may still be alive when a wait ends
	clan_rats_left = 14,
	slaves_left = 10,
	patrol_leaders_left = 4,
	marauders_left = 3,
	berzerkers_left = 2,
	raiders_left = 2,

	-- The longest a wait holds, in seconds
	wave_wait = 20,
	escape_wait = 15,
	monster_wait = 25,

	-- How many specials come before the ferry's monsters, as Well Watch's generic_specials_fun_a and _b
	globadiers_before_monsters = { 2, 3 },
	ratling_gunners_before_monsters = { 1, 2 },

	-- Delays, in seconds
	step_delay = 5, -- between spawning a wave and waiting for it
	spice_delay = { 4, 7 }, -- between a wave's wait and its spice wave
	-- The ferry's monster event starts 6 s into the trip of 240 s. These delays bring the ratling gunners at 60 s and
	-- the monsters at 120 s, halfway.
	ratling_gunners_delay = 54, -- between the globadiers and the ratling gunners
	monsters_delay = 60, -- between the ratling gunners and the monsters
}

-- Each patrol is one of these at random. They are the formations of the game's own patrol event.
local PATROL_FORMATIONS = {
	"storm_vermin_shields_infront",
	"storm_vermin_two_column",
	"chaos_warrior_default",
}

-- The ferry's monsters are these, at random. They are the four monsters of the game's default boss events.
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

local function spice_left()
	return count_event_breed("skaven_clan_rat") < CONFIG.clan_rats_left and
		count_event_breed("skaven_storm_vermin_commander") < CONFIG.patrol_leaders_left
end

local function chaos_left()
	return count_event_breed("chaos_marauder") < CONFIG.marauders_left and
		count_event_breed("chaos_berzerker") < CONFIG.berzerkers_left and
		count_event_breed("chaos_raider") < CONFIG.raiders_left
end

local function chaos_spice_left()
	return count_event_breed("chaos_marauder") < CONFIG.marauders_left and
		count_event_breed("chaos_raider") < CONFIG.raiders_left
end

-- The statistics of Coordinated Assault in achievements.lua, one for each difficulty, named <mod>_<level>_<id>
local COORDINATED_ASSAULT = {
	"mini_missions_v1_port_waterfront_coordinated_assault_champion",
	"mini_missions_v1_port_waterfront_coordinated_assault_legend",
	"mini_missions_v1_port_waterfront_coordinated_assault_cataclysm",
}

-- The events keep the pacing's hordes off with control_hordes, which leaves the specials on. The pacing turns its
-- hordes back on when it changes state, so each wave turns them off again.
local terror_events = {
	-- The shipyard's waves. The flow starts this again each time it ends, until the shipyard falls. Three waves, each
	-- with an elite squad. The third also has a Chaos wave.
	docks_shipyard_event = {
		{
			"set_master_event_running",
			name = "docks_shipyard"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "docks_shipyard_event",
			composition_type = "event_large"
		},
		{
			"event_horde",
			spawner_id = "docks_shipyard_event",
			composition_type = "plague_monks_small"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.wave_wait,
			condition = rats_left
		},
		{
			"delay",
			duration = CONFIG.spice_delay
		},
		{
			"event_horde",
			spawner_id = "docks_shipyard_event",
			composition_type = "event_extra_spice_medium"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "docks_shipyard_event",
			composition_type = "event_large"
		},
		{
			"event_horde",
			spawner_id = "docks_shipyard_event",
			composition_type = "storm_vermin_shields_small"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.wave_wait,
			condition = rats_left
		},
		{
			"delay",
			duration = CONFIG.spice_delay
		},
		{
			"event_horde",
			spawner_id = "docks_shipyard_event",
			composition_type = "event_extra_spice_medium"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "docks_shipyard_event",
			composition_type = "event_large"
		},
		{
			"event_horde",
			spawner_id = "docks_shipyard_event",
			composition_type = "chaos_warriors_small"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.wave_wait,
			condition = rats_left
		},
		{
			"delay",
			duration = CONFIG.spice_delay
		},
		{
			"event_horde",
			spawner_id = "docks_shipyard_event",
			composition_type = "event_extra_spice_medium"
		},
		{
			"event_horde",
			spawner_id = "docks_shipyard_event",
			composition_type = "event_chaos_extra_spice_medium"
		},
		{
			"event_horde",
			spawner_id = "docks_shipyard_event",
			composition_type = "chaos_berzerkers_medium"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.wave_wait,
			condition = chaos_left
		},
		{
			"flow_event",
			flow_event_name = "docks_shipyard_end"
		}
	},
	-- The shipyard's spice waves, next to its waves. The flow starts this again each time it ends, until the shipyard
	-- falls. A stormvermin spice wave, then a Chaos raider one.
	docks_shipyard_extra_spice_event = {
		{
			"set_master_event_running",
			name = "docks_shipyard"
		},
		{
			"event_horde",
			spawner_id = "docks_shipyard_event",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.wave_wait,
			condition = spice_left
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"event_horde",
			spawner_id = "docks_shipyard_event",
			composition_type = "event_chaos_extra_spice_medium"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.wave_wait,
			condition = chaos_spice_left
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"flow_event",
			flow_event_name = "docks_shipyard_extra_spice_event_done"
		}
	},
	docks_shipyard_stop_event = {
		{
			"stop_event",
			stop_event_name = "docks_shipyard_event"
		},
		{
			"stop_event",
			stop_event_name = "docks_shipyard_extra_spice_event"
		},
		{
			"control_hordes",
			enable = true
		},
		{
			"stop_master_event"
		}
	},
	-- The warehouse's waves, as the shipyard's. The rat waves come from the warehouse's spawners. These are ledge and
	-- wall climbs and pipe runs, which only rats can do, so the elite squads and the Chaos wave name no spawners: the
	-- game then sends them from hidden spawners near the players.
	docks_warehouse_event = {
		{
			"enable_bots_in_carry_event"
		},
		{
			"set_master_event_running",
			name = "docks_warehouse"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "docks_warehouse_event",
			composition_type = "event_large"
		},
		{
			"event_horde",
			composition_type = "plague_monks_small"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.wave_wait,
			condition = rats_left
		},
		{
			"delay",
			duration = CONFIG.spice_delay
		},
		{
			"event_horde",
			spawner_id = "docks_warehouse_event",
			composition_type = "event_extra_spice_medium"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "docks_warehouse_event",
			composition_type = "event_large"
		},
		{
			"event_horde",
			composition_type = "storm_vermin_shields_small"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.wave_wait,
			condition = rats_left
		},
		{
			"delay",
			duration = CONFIG.spice_delay
		},
		{
			"event_horde",
			spawner_id = "docks_warehouse_event",
			composition_type = "event_extra_spice_medium"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "docks_warehouse_event",
			composition_type = "event_large"
		},
		{
			"event_horde",
			composition_type = "chaos_warriors_small"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.wave_wait,
			condition = rats_left
		},
		{
			"delay",
			duration = CONFIG.spice_delay
		},
		{
			"event_horde",
			spawner_id = "docks_warehouse_event",
			composition_type = "event_extra_spice_medium"
		},
		{
			"event_horde",
			composition_type = "event_chaos_extra_spice_medium"
		},
		{
			"event_horde",
			composition_type = "chaos_berzerkers_medium"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.wave_wait,
			condition = chaos_left
		},
		{
			"flow_event",
			flow_event_name = "docks_warehouse_end"
		}
	},
	-- This event is Vermintide 1's, but nothing in the flow starts it.
	docks_warehouse_extra_spice_event = {
		{
			"set_master_event_running",
			name = "docks_warehouse"
		},
		{
			"event_horde",
			spawner_id = "docks_warehouse_event",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 40,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 5 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"flow_event",
			flow_event_name = "docks_warehouse_extra_spice_event_done"
		}
	},
	-- The warehouse's escape, once the barrels are in: a big wave from the sewer gratings, then a spice wave and a Chaos
	-- wave.
	docks_warehouse_end_event = {
		{
			"set_master_event_running",
			name = "docks_warehouse"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "docks_warehouse_event_end",
			composition_type = "event_large"
		},
		{
			"continue_when",
			duration = CONFIG.escape_wait,
			condition = rats_left
		},
		{
			"delay",
			duration = CONFIG.spice_delay
		},
		{
			"event_horde",
			spawner_id = "docks_warehouse_event",
			composition_type = "event_extra_spice_medium"
		},
		{
			"event_horde",
			composition_type = "event_small_chaos"
		},
		{
			"event_horde",
			composition_type = "chaos_berzerkers_small"
		},
		{
			"control_hordes",
			enable = true
		},
		{
			"disable_bots_in_carry_event"
		},
		{
			"flow_event",
			flow_event_name = "docks_warehouse_end"
		}
	},
	docks_warehouse_stop_event = {
		{
			"stop_event",
			stop_event_name = "docks_warehouse_event"
		},
		{
			"stop_event",
			stop_event_name = "docks_warehouse_extra_spice_event"
		}
	},
	docks_warehouse_stop_end_event = {
		{
			"stop_event",
			stop_event_name = "docks_warehouse_end_event"
		},
		{
			"control_hordes",
			enable = true
		},
		-- Not Vermintide 1's: the stopped end event can't turn the bots' carry mode off anymore
		{
			"disable_bots_in_carry_event"
		},
		{
			"stop_master_event"
		}
	},
	-- The waves between the areas. This is Onslaught's event with large spice waves instead of small ones. The flow
	-- starts it again each time it ends, three times in a row, then again after an 18 s pause.
	docks_extra_spice_event = {
		{
			"event_horde",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 20,
			condition = function (t)
				return count_breed("skaven_clan_rat") < 20 and count_breed("skaven_storm_vermin_commander") < 4
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"flow_event",
			flow_event_name = "docks_extra_spice_event_done"
		}
	},
	-- The ferry's waves. The flow starts this 10 s after the ferry's trip starts, and again each time it ends until the
	-- level ends. That gives the players 20 s to regroup after the second area collapses. The first wave is rats with
	-- stormvermin, the second is rats with shields, and the third is rats with a Chaos wave and berzerkers. The waves
	-- name no spawners, so the game sends them from spawners near the players.
	docks_end_event = {
		{
			"set_master_event_running",
			name = "docks_ending"
		},
		{
			"disable_kick"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			composition_type = "event_medium"
		},
		{
			"event_horde",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.wave_wait,
			condition = rats_left
		},
		{
			"delay",
			duration = CONFIG.spice_delay
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			composition_type = "event_medium_shield"
		},
		{
			"event_horde",
			composition_type = "storm_vermin_shields_small"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.wave_wait,
			condition = rats_left
		},
		{
			"delay",
			duration = CONFIG.spice_delay
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			composition_type = "event_small"
		},
		{
			"event_horde",
			composition_type = "event_small_chaos"
		},
		{
			"event_horde",
			composition_type = "chaos_berzerkers_small"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.wave_wait,
			condition = function (t)
				return rats_left() and chaos_left()
			end
		},
		{
			"delay",
			duration = CONFIG.spice_delay
		},
		{
			"flow_event",
			flow_event_name = "docks_end_event_done"
		}
	},
	-- The ferry's specials and three monsters. The globadiers, then the ratling gunners, then the monsters, one at a time.
	-- Each monster is one of END_MONSTERS, at random. The next comes when fewer than two are alive, or after
	-- CONFIG.monster_wait, as in Onslaught.
	docks_end_ogre_event = {
		{
			"control_hordes",
			enable = false
		},
		{
			"disable_kick"
		},
		{
			"spawn_special",
			amount = CONFIG.globadiers_before_monsters,
			breed_name = "skaven_poison_wind_globadier"
		},
		{
			"delay",
			duration = CONFIG.ratling_gunners_delay
		},
		{
			"spawn_special",
			amount = CONFIG.ratling_gunners_before_monsters,
			breed_name = "skaven_ratling_gunner"
		},
		{
			"delay",
			duration = CONFIG.monsters_delay
		},
		{
			"spawn",
			breed_name = END_MONSTERS,
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.monster_wait,
			condition = function (t)
				return count_monsters() < 2
			end
		},
		{
			"spawn",
			breed_name = END_MONSTERS,
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.monster_wait,
			condition = function (t)
				return count_monsters() < 2
			end
		},
		{
			"spawn",
			breed_name = END_MONSTERS,
		}
	},
	-- Not Vermintide 1's. The flow starts this for each support broken in the shipyard and each barrel placed in the
	-- warehouse, and it sends one Chaos warrior. The horde names no spawners, so the warrior comes from a hidden spawner
	-- 10 to 35 m from the players and goes for them, as the elite squads do. It comes with no horde music.
	waterfront_objective_chaos_warrior = {
		{
			"event_horde",
			composition_type = "waterfront_chaos_warrior",
			horde_silent = true
		}
	},
	-- Not Vermintide 1's: a patrol on each of the event routes event_1 and event_2. The flow starts it when the level
	-- starts and when the first of the shipyard and the warehouse is done. The game makes event routes ready when the
	-- level starts, which a terror event's patrol needs.
	waterfront_boss_route_patrol = {
		{
			"spawn_patrol",
			patrol_template = "spline_patrol",
			spline_type = "event",
			formations = PATROL_FORMATIONS,
			splines = {
				"event_1"
			}
		},
		{
			"spawn_patrol",
			patrol_template = "spline_patrol",
			spline_type = "event",
			formations = PATROL_FORMATIONS,
			splines = {
				"event_2"
			}
		},
	},
	-- Not Vermintide 1's: the same, on the event routes event_3 and event_4. The flow starts it when the second of the
	-- shipyard and the warehouse is done.
	waterfront_second_area_patrol = {
		{
			"spawn_patrol",
			patrol_template = "spline_patrol",
			spline_type = "event",
			formations = PATROL_FORMATIONS,
			splines = {
				"event_3"
			}
		},
		{
			"spawn_patrol",
			patrol_template = "spline_patrol",
			spline_type = "event",
			formations = PATROL_FORMATIONS,
			splines = {
				"event_4"
			}
		},
	},
	-- Coordinated Assault, as the game's timed challenges. The flow starts this one when the first warehouse collapses,
	-- and the next when the second does, which counts the challenge if it's within the time limit.
	waterfront_coordinated_assault_start = {
		{
			"set_time_challenge",
			time_challenge_name = COORDINATED_ASSAULT[1],
		},
		{
			"set_time_challenge",
			time_challenge_name = COORDINATED_ASSAULT[2],
		},
		{
			"set_time_challenge",
			time_challenge_name = COORDINATED_ASSAULT[3],
		},
	},
	waterfront_coordinated_assault_end = {
		{
			"has_completed_time_challenge",
			time_challenge_name = COORDINATED_ASSAULT[1],
		},
		{
			"has_completed_time_challenge",
			time_challenge_name = COORDINATED_ASSAULT[2],
		},
		{
			"has_completed_time_challenge",
			time_challenge_name = COORDINATED_ASSAULT[3],
		},
	},
}

return {
	terror_events = terror_events,
	weighted_random_terror_events = {},
}
