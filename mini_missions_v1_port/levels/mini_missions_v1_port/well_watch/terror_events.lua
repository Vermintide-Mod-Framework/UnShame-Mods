-- Well Watch's terror events and random event chunks. The changes from Vermintide 1's are in the mod's AGENTS.md.

local count_event_breed = TerrorEventUtils.count_event_breed

local CONFIG = {
	-- How many of the event's enemies may still be alive when a wait ends
	clan_rats_left = 14,
	slaves_left = 10,
	marauders_left = 3,
	fanatics_left = 3,

	-- How long each wait holds at most, in seconds. The waits are for a well attack's slaves, a Chaos wave and the Rat
	-- Ogres.
	slave_wait = 30,
	chaos_wait = 20,
	rat_ogre_wait = 120,

	-- Each wave's wait: the longest it holds, in seconds, and how many stormvermin patrol leaders may still be alive
	waves = {
		start = { wait = 90, patrol_leaders_left = 4 },
		before_first_well_a = { wait = 40, patrol_leaders_left = 4 },
		after_first_well_a_end = { wait = 20, patrol_leaders_left = 4 },
		after_first_well_a = { wait = 70, patrol_leaders_left = 3 },
		before_first_well_b = { wait = 80, patrol_leaders_left = 4 },
		after_first_well_b = { wait = 90, patrol_leaders_left = 4 },
		before_second_well_a = { wait = 70, patrol_leaders_left = 4 },
		after_second_well_a_end = { wait = 20, patrol_leaders_left = 5 },
		after_second_well_a = { wait = 40, patrol_leaders_left = 4 },
		before_rat_ogres = { wait = 100, patrol_leaders_left = 3 },
		after_rat_ogres = { wait = 70, patrol_leaders_left = 4 },
		end_wait = { wait = 20, patrol_leaders_left = 5 },
	},

	-- Delays, in seconds
	step_delay = 5, -- between spawning a wave and waiting for it, and around the crescendo pauses
	pause_delay = 5, -- after each crescendo pause
	objective_delay = 3, -- before each well objective
	well_attack_delay = 10, -- between a well objective's start and its attack
	after_rat_ogres_delay = 7,
	specials_off_time = 40, -- how long courtyard_specials_off keeps the specials off
}

local terror_events = {
	generic_specials_fun_a = {
		{
			"spawn_special",
			amount = {
				2,
				3
			},
			breed_name = "skaven_poison_wind_globadier"
		}
	},
	generic_specials_fun_b = {
		{
			"spawn_special",
			amount = {
				1,
				2
			},
			breed_name = "skaven_ratling_gunner"
		}
	},
	courtyard_specials_off = {
		{
			"control_specials",
			enable = false
		},
		{
			"delay",
			duration = CONFIG.specials_off_time
		},
		{
			"control_specials",
			enable = true
		}
	},
	event_courtyard_extra_spice = {
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		}
	},
	courtyard_rolling_event = {
		{
			"enable_bots_in_carry_event"
		},
		{
			"set_master_event_running",
			name = "courtyard"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"flow_event",
			flow_event_name = "c_wave_01"
		},
		{
			"flow_event",
			flow_event_name = "courtyard_crescendo_starting"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "event_medium_chaos"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.waves.start.wait,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < CONFIG.clan_rats_left and
					count_event_breed("skaven_storm_vermin_commander") < CONFIG.waves.start.patrol_leaders_left and
					count_event_breed("chaos_marauder") < CONFIG.marauders_left and
					count_event_breed("chaos_fanatic") < CONFIG.fanatics_left
			end
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"flow_event",
			flow_event_name = "courtyard_crescendo_pause"
		},
		{
			"delay",
			duration = CONFIG.pause_delay
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.waves.before_first_well_a.wait,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < CONFIG.clan_rats_left and
					count_event_breed("skaven_storm_vermin_commander") < CONFIG.waves.before_first_well_a.patrol_leaders_left
			end
		},
		{
			"delay",
			duration = CONFIG.objective_delay
		},
		{
			"flow_event",
			flow_event_name = "courtyard_objective_a"
		},
		{
			"delay",
			duration = CONFIG.well_attack_delay
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			spawner_id = "courtyard_b",
			composition_type = "event_large"
		},
		{
			"event_horde",
			limit_spawners = 1,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "plague_monks_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"event_horde",
			spawner_id = "courtyard_b_ambush",
			composition_type = "event_smaller"
		},
		{
			"continue_when",
			duration = CONFIG.slave_wait,
			condition = function (t)
				return count_event_breed("skaven_slave") < CONFIG.slaves_left
			end
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "event_medium_chaos"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.chaos_wait,
			condition = function (t)
				return count_event_breed("chaos_marauder") < CONFIG.marauders_left and
					count_event_breed("chaos_fanatic") < CONFIG.fanatics_left
			end
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			spawner_id = "courtyard_c",
			composition_type = "event_large"
		},
		{
			"event_horde",
			limit_spawners = 1,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "storm_vermin_shields_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"event_horde",
			spawner_id = "courtyard_b_ambush",
			composition_type = "event_small"
		},
		{
			"flow_event",
			flow_event_name = "courtyard_crescendo_midway_specials"
		},
		{
			"continue_when",
			duration = CONFIG.slave_wait,
			condition = function (t)
				return count_event_breed("skaven_slave") < CONFIG.slaves_left
			end
		},
		{
			"flow_event",
			flow_event_name = "courtyard_objective_a_end"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.waves.after_first_well_a_end.wait,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < CONFIG.clan_rats_left and
					count_event_breed("skaven_storm_vermin_commander") < CONFIG.waves.after_first_well_a_end.patrol_leaders_left
			end
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "event_medium_chaos"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.waves.after_first_well_a.wait,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < CONFIG.clan_rats_left and
					count_event_breed("skaven_storm_vermin_commander") < CONFIG.waves.after_first_well_a.patrol_leaders_left and
					count_event_breed("chaos_marauder") < CONFIG.marauders_left and
					count_event_breed("chaos_fanatic") < CONFIG.fanatics_left
			end
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"flow_event",
			flow_event_name = "courtyard_crescendo_pause"
		},
		{
			"delay",
			duration = CONFIG.pause_delay
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "event_small_chaos"
		},
		{
			"flow_event",
			flow_event_name = "courtyard_crescendo_midway_specials"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.waves.before_first_well_b.wait,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < CONFIG.clan_rats_left and
					count_event_breed("skaven_storm_vermin_commander") < CONFIG.waves.before_first_well_b.patrol_leaders_left and
					count_event_breed("chaos_marauder") < CONFIG.marauders_left and
					count_event_breed("chaos_fanatic") < CONFIG.fanatics_left
			end
		},
		{
			"delay",
			duration = CONFIG.objective_delay
		},
		{
			"flow_event",
			flow_event_name = "courtyard_objective_b"
		},
		{
			"delay",
			duration = CONFIG.well_attack_delay
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			spawner_id = "courtyard_a",
			composition_type = "event_large"
		},
		{
			"event_horde",
			limit_spawners = 1,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "chaos_warriors_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"event_horde",
			spawner_id = "courtyard_b_ambush",
			composition_type = "event_smaller"
		},
		{
			"continue_when",
			duration = CONFIG.slave_wait,
			condition = function (t)
				return count_event_breed("skaven_slave") < CONFIG.slaves_left
			end
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			spawner_id = "courtyard_a",
			composition_type = "event_large"
		},
		{
			"event_horde",
			limit_spawners = 1,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "plague_monks_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"event_horde",
			spawner_id = "courtyard_b_ambush",
			composition_type = "event_small"
		},
		{
			"flow_event",
			flow_event_name = "courtyard_crescendo_midway_specials"
		},
		{
			"continue_when",
			duration = CONFIG.slave_wait,
			condition = function (t)
				return count_event_breed("skaven_slave") < CONFIG.slaves_left
			end
		},
		{
			"flow_event",
			flow_event_name = "courtyard_objective_b_end"
		},
		{
			"spawn",
			breed_name = {
				"skaven_rat_ogre",
				"skaven_stormfiend",
				"chaos_troll",
				"chaos_spawn"
			}
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "event_small_chaos"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.waves.after_first_well_b.wait,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < CONFIG.clan_rats_left and
					count_event_breed("skaven_storm_vermin_commander") < CONFIG.waves.after_first_well_b.patrol_leaders_left and
					count_event_breed("chaos_marauder") < CONFIG.marauders_left and
					count_event_breed("chaos_fanatic") < CONFIG.fanatics_left
			end
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"flow_event",
			flow_event_name = "courtyard_crescendo_pause"
		},
		{
			"delay",
			duration = CONFIG.pause_delay
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "event_small_chaos"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.waves.before_second_well_a.wait,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < CONFIG.clan_rats_left and
					count_event_breed("skaven_storm_vermin_commander") < CONFIG.waves.before_second_well_a.patrol_leaders_left and
					count_event_breed("chaos_marauder") < CONFIG.marauders_left and
					count_event_breed("chaos_fanatic") < CONFIG.fanatics_left
			end
		},
		{
			"delay",
			duration = CONFIG.objective_delay
		},
		{
			"flow_event",
			flow_event_name = "courtyard_objective_a"
		},
		{
			"delay",
			duration = CONFIG.well_attack_delay
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			spawner_id = "courtyard_b",
			composition_type = "event_large"
		},
		{
			"event_horde",
			limit_spawners = 1,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "storm_vermin_shields_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"event_horde",
			spawner_id = "courtyard_a_ambush",
			composition_type = "event_smaller"
		},
		{
			"continue_when",
			duration = CONFIG.slave_wait,
			condition = function (t)
				return count_event_breed("skaven_slave") < CONFIG.slaves_left
			end
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			spawner_id = "courtyard_c",
			composition_type = "event_large"
		},
		{
			"event_horde",
			limit_spawners = 1,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "chaos_warriors_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"event_horde",
			spawner_id = "courtyard_a_ambush",
			composition_type = "event_small"
		},
		{
			"flow_event",
			flow_event_name = "courtyard_crescendo_midway_specials"
		},
		{
			"continue_when",
			duration = CONFIG.slave_wait,
			condition = function (t)
				return count_event_breed("skaven_slave") < CONFIG.slaves_left
			end
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "event_medium_chaos"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.chaos_wait,
			condition = function (t)
				return count_event_breed("chaos_marauder") < CONFIG.marauders_left and
					count_event_breed("chaos_fanatic") < CONFIG.fanatics_left
			end
		},
		{
			"flow_event",
			flow_event_name = "courtyard_objective_a_end"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.waves.after_second_well_a_end.wait,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < CONFIG.clan_rats_left and
					count_event_breed("skaven_storm_vermin_commander") < CONFIG.waves.after_second_well_a_end.patrol_leaders_left
			end
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.waves.after_second_well_a.wait,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < CONFIG.clan_rats_left and
					count_event_breed("skaven_storm_vermin_commander") < CONFIG.waves.after_second_well_a.patrol_leaders_left
			end
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"flow_event",
			flow_event_name = "courtyard_crescendo_pause"
		},
		{
			"delay",
			duration = CONFIG.pause_delay
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "event_medium_chaos"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.waves.before_rat_ogres.wait,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < CONFIG.clan_rats_left and
					count_event_breed("skaven_storm_vermin_commander") < CONFIG.waves.before_rat_ogres.patrol_leaders_left and
					count_event_breed("chaos_marauder") < CONFIG.marauders_left and
					count_event_breed("chaos_fanatic") < CONFIG.fanatics_left
			end
		},
		{
			"spawn",
			breed_name = "skaven_rat_ogre"
		},
		{
			"spawn",
			breed_name = "skaven_rat_ogre"
		},
		{
			"spawn",
			breed_name = "skaven_rat_ogre"
		},
		{
			"continue_when",
			duration = CONFIG.rat_ogre_wait,
			condition = function (t)
				return count_event_breed("skaven_rat_ogre") < 1
			end
		},
		{
			"disable_kick"
		},
		{
			"delay",
			duration = CONFIG.after_rat_ogres_delay
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "event_small_chaos"
		},
		{
			"flow_event",
			flow_event_name = "courtyard_crescendo_close_to_ending"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.waves.after_rat_ogres.wait,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < CONFIG.clan_rats_left and
					count_event_breed("skaven_storm_vermin_commander") < CONFIG.waves.after_rat_ogres.patrol_leaders_left and
					count_event_breed("chaos_marauder") < CONFIG.marauders_left and
					count_event_breed("chaos_fanatic") < CONFIG.fanatics_left
			end
		},
		{
			"delay",
			duration = CONFIG.objective_delay
		},
		{
			"flow_event",
			flow_event_name = "courtyard_objective_b"
		},
		{
			"delay",
			duration = CONFIG.well_attack_delay
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			spawner_id = "courtyard_a",
			composition_type = "event_large"
		},
		{
			"event_horde",
			limit_spawners = 1,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "plague_monks_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"event_horde",
			spawner_id = "courtyard_b_ambush",
			composition_type = "event_smaller"
		},
		{
			"continue_when",
			duration = CONFIG.slave_wait,
			condition = function (t)
				return count_event_breed("skaven_slave") < CONFIG.slaves_left
			end
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			spawner_id = "courtyard_a",
			composition_type = "event_large"
		},
		{
			"event_horde",
			limit_spawners = 1,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "storm_vermin_shields_small"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"event_horde",
			spawner_id = "courtyard_b_ambush",
			composition_type = "event_small"
		},
		{
			"flow_event",
			flow_event_name = "courtyard_crescendo_midway_specials"
		},
		{
			"continue_when",
			duration = CONFIG.slave_wait,
			condition = function (t)
				return count_event_breed("skaven_slave") < CONFIG.slaves_left
			end
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_ids = {
				"courtyard_a_ambush",
				"courtyard_b_ambush"
			},
			composition_type = "event_medium_chaos"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.chaos_wait,
			condition = function (t)
				return count_event_breed("chaos_marauder") < CONFIG.marauders_left and
					count_event_breed("chaos_fanatic") < CONFIG.fanatics_left
			end
		},
		{
			"flow_event",
			flow_event_name = "courtyard_objective_b_end"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = CONFIG.step_delay
		},
		{
			"continue_when",
			duration = CONFIG.waves.end_wait.wait,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < CONFIG.clan_rats_left and
					count_event_breed("skaven_storm_vermin_commander") < CONFIG.waves.end_wait.patrol_leaders_left
			end
		},
		{
			"flow_event",
			flow_event_name = "courtyard_end"
		},
		{
			"stop_master_event"
		}
	}
}

-- The chunks the flow picks an event from, as in Vermintide 1's terror_event_blueprints.lua.
local weighted_random_terror_events = {
	courtyard_events = {
		"courtyard_rolling_event",
		1,
	},
	courtyard_special_fun = {
		"generic_specials_fun_a",
		1,
		"generic_specials_fun_b",
		1,
	},
}

return {
	terror_events = terror_events,
	weighted_random_terror_events = weighted_random_terror_events,
}
