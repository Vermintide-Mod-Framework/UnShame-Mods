-- Black Powder's terror events, as a level's terror events file: it returns the events and the random event chunks.
-- The events are Vermintide 1's, from its terror_event_blueprints.lua, with changes to the specials bursts and the pacing.
-- The second Rat Ogre is from Grimalackt's Onslaught, on every difficulty. Vermintide 2 has every step they use.
-- The event turns off the pacing's hordes with control_hordes. Vermintide 1's control_pacing would turn off the specials
-- too in Vermintide 2. The pacing turns its hordes back on when it changes state, so each wave turns them off again.
-- The mod loads this file for its level. In editor test runs, the Content's terror_events_black_powder.lua returns it.

local count_breed = TerrorEventUtils.count_breed
local count_event_breed = TerrorEventUtils.count_event_breed

local terror_events = {
	-- Vermintide 1's specials bursts. Vermintide 1's spawn step ignored the amount after "spawn" and spawned one special.
	-- These spawn_special steps spawn the amount, picking one of its numbers at random.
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
	bridge_event_horde_a = {
		{
			"enable_bots_in_carry_event"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"set_master_event_running",
			name = "bridge"
		},
		{
			"flow_event",
			flow_event_name = "crescendo_start"
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 5 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "bridge_event_a",
			composition_type = "event_medium"
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_slave") < 4
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"flow_event",
			flow_event_name = "specials"
		},
		{
			"delay",
			duration = 3
		},
		{
			"flow_event",
			flow_event_name = "crescendo_pause"
		},
		{
			"delay",
			duration = 15
		},
		-- Onslaught's second Rat Ogre. The event counts its own two, so it doesn't wait for those of two_barrels_placed.
		{
			"spawn",
			breed_name = "skaven_rat_ogre",
			spawn_counter_category = "rat_ogres"
		},
		{
			"spawn",
			{
				1
			},
			breed_name = "skaven_rat_ogre",
			spawn_counter_category = "rat_ogres"
		},
		{
			"delay",
			duration = 20
		},
		{
			"disable_kick"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"continue_when_spawned_count",
			duration = 120,
			condition = function (counter)
				return counter.rat_ogres < 1
			end
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 2
		},
		{
			"flow_event",
			flow_event_name = "crescendo_pause"
		},
		{
			"delay",
			duration = 12
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 8
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 10
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "bridge_event_a",
			composition_type = "event_medium"
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "bridge_event_a",
			composition_type = "event_smaller"
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_slave") < 4
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 10
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 8
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 3
		},
		{
			"flow_event",
			flow_event_name = "crescendo_pause"
		},
		{
			"delay",
			duration = 20
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "bridge_event_a",
			composition_type = "event_medium"
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "bridge_event_a",
			composition_type = "event_smaller"
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_slave") < 4
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "bridge_event_a",
			composition_type = "event_medium"
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_slave") < 4
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 3
		},
		{
			"flow_event",
			flow_event_name = "crescendo_pause"
		},
		{
			"delay",
			duration = 16
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"flow_event",
			flow_event_name = "specials"
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 8
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "bridge_event_a",
			composition_type = "event_medium"
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "bridge_event_a",
			composition_type = "event_smaller"
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_slave") < 4
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "bridge_event_a",
			composition_type = "event_medium"
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_slave") < 4
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"flow_event",
			flow_event_name = "crescendo_pause"
		},
		{
			"delay",
			duration = 18
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"flow_event",
			flow_event_name = "specials"
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 8
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"flow_event",
			flow_event_name = "crescendo_pause"
		},
		{
			"delay",
			duration = 23
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "bridge_event_a",
			composition_type = "event_medium"
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 10
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "bridge_event_a",
			composition_type = "event_smaller"
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_slave") < 4
			end
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "bridge_event_a",
			composition_type = "event_medium"
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_slave") < 4
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_small"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 4,
			spawner_id = "bridge_event_a",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 90,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 4 and count_event_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 20
		}
	},
	-- The flow starts this each time the level puts out two new barrels: as the event starts, and once the boat has 2, 4
	-- and 6. They come from spawners near the players.
	new_barrels_stormvermin = {
		{
			"event_horde",
			composition_type = "storm_vermin_shields_small"
		}
	},
	-- The flow starts this each time the boat has two more barrels. Each disabler is picked at random.
	two_barrels_placed = {
		{
			"spawn",
			breed_name = "skaven_rat_ogre"
		},
		{
			"spawn_special",
			breed_name = {
				"skaven_pack_master",
				"skaven_gutter_runner",
				"chaos_corruptor_sorcerer"
			}
		},
		{
			"spawn_special",
			breed_name = {
				"skaven_pack_master",
				"skaven_gutter_runner",
				"chaos_corruptor_sorcerer"
			}
		}
	},
	-- The mod starts one of these when a player takes a barrel from its spawner. They come from spawners near the players.
	pickup_berzerkers = {
		{
			"event_horde",
			composition_type = "chaos_berzerkers_small"
		}
	},
	pickup_plague_monks = {
		{
			"event_horde",
			composition_type = "plague_monks_small"
		}
	},
}

-- The chunk the flow picks an event from, as in Vermintide 1's terror_event_blueprints.lua.
local weighted_random_terror_events = {
	generic_special_fun = {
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
