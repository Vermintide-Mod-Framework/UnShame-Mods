-- Well Watch's terror events, as a level's terror events file: it returns the events and the random event chunks.
-- The events are Vermintide 1's, from its terror_event_blueprints.lua. The main event, courtyard_rolling_event, keeps
-- Vermintide 1's well objectives, crescendo pauses, stingers and Rat Ogre, with these changes:
--   Between the well objectives, each half of a stretch (up to or from a crescendo pause or the Rat Ogres) comes as one
--   wave: that half's rat waves and Chaos waves. One wait then holds until they are cleared,
--   for at most the length of their waits added together.
--   Chaos waves come as in Vermintide 2's remakes of Vermintide 1's levels (Back to Ubersreik): one for every three of
--   Vermintide 1's rat waves, a medium one when the third is a big wave and a small one otherwise. They come from the
--   ambush spawners, which are all hidden: Chaos marauders and fanatics have no animations for climbing or coming
--   through windows, so the remakes give their Chaos waves hidden spawners of their own.
--   With each large horde comes an elite squad: plague monks, shielded stormvermin and Chaos warriors in turn. It comes
--   from one of the ambush spawners too: it came from the large horde's spawners, which include a roof window and high
--   ledges, and Chaos warriors from there were seen standing on a roof. The rat wave that comes with it is a big one, so
--   the well attacks have more clan rats.
--   When the second well objective ends, halfway through, a boss comes: one of Vermintide 2's four, picked at random.
--   The waves go on meanwhile.
--   Grimalackt's Onslaught's two extra Rat Ogres come with the event's one, on every difficulty.
--   The waits count only the event's own enemies, as Vermintide 2's events do. Roaming enemies the level spawned outside
--   the courtyard stood there for the rest of a game, and with every clan rat counted, each wait ran its full length.
--   More enemies may still be alive when the event goes on: 14 clan rats instead of 8, 10 slaves instead of 4, and two
--   more stormvermin patrol leaders.
--   The waits are shorter: 30 seconds instead of 90 for the well attacks' slaves, and 20 or 30 instead of 40 or 80 for
--   each rat wave. The wait for the Rat Ogres stays as it is. The delays before each well objective are 3 seconds
--   instead of 8, and the one after each crescendo pause is 5 instead of 15.
--   The event leaves the conflict director's pacing on, so that the specials director goes on spawning specials during
--   it: turning the pacing off also stops specials. Well Watch's director has no pacing hordes instead.
-- The hordes are Vermintide 2's, which have a size for each difficulty.
-- The mod loads this file for its level. In editor test runs, the Content's terror_events_well_watch.lua returns it.

local count_event_breed = TerrorEventUtils.count_event_breed

local CONFIG = {
	-- How many of the event's enemies may still be alive when a wait ends
	clan_rats_left = 14,
	slaves_left = 10,
	marauders_left = 3,
	fanatics_left = 3,

	-- The longest a wait holds, in seconds: for a well attack's slaves, a Chaos wave and the Rat Ogres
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
			"spawn",
			{
				2,
				3
			},
			breed_name = "skaven_poison_wind_globadier"
		}
	},
	generic_specials_fun_b = {
		{
			"spawn",
			{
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
			composition_type = "event_courtyard_extra_spice"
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
			composition_type = "event_courtyard_extra_spice"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_courtyard_extra_spice"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_courtyard_extra_big_spice"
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
			composition_type = "event_courtyard_extra_spice"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_courtyard_extra_spice"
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
			composition_type = "event_courtyard_extra_big_spice"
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
			composition_type = "event_courtyard_extra_big_spice"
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
			composition_type = "event_courtyard_extra_spice"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_courtyard_extra_big_spice"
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
			composition_type = "event_courtyard_extra_spice"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_courtyard_extra_spice"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_courtyard_extra_spice"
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
			composition_type = "event_courtyard_extra_big_spice"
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
			composition_type = "event_courtyard_extra_big_spice"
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
			composition_type = "event_courtyard_extra_spice"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_courtyard_extra_spice"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_courtyard_extra_big_spice"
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
			composition_type = "event_courtyard_extra_spice"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_courtyard_extra_big_spice"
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
			composition_type = "event_courtyard_extra_big_spice"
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
			composition_type = "event_courtyard_extra_big_spice"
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
			composition_type = "event_courtyard_extra_spice"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_courtyard_extra_big_spice"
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
			composition_type = "event_courtyard_extra_big_spice"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_courtyard_extra_spice"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_courtyard_extra_big_spice"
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
			composition_type = "event_courtyard_extra_spice"
		},
		{
			"event_horde",
			limit_spawners = 2,
			spawner_id = "courtyard_vermin",
			composition_type = "event_courtyard_extra_big_spice"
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
			composition_type = "event_courtyard_extra_big_spice"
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
			composition_type = "event_courtyard_extra_big_spice"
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
			composition_type = "event_courtyard_extra_spice"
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

-- The chunks the flow picks an event from (Vermintide 1's, in its terror_event_blueprints.lua)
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
	terror_events,
	weighted_random_terror_events,
}
