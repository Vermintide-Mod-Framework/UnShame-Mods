-- Wheat and Chaff's terror events, as a level's terror events file: it returns the events and the random event chunks.
-- The events are Vermintide 1's, from its terror_event_blueprints.lua. Those that Grimalackt's Onslaught changes are
-- Onslaught's, on every difficulty. Vermintide 2 has every step they use, and the horde Vermintide 1 calls large is
-- Vermintide 2's event_large. The flow also names farm_event_brutal and farm_event_shit, which exist nowhere, but
-- nothing reaches those nodes.
-- The events turn off the pacing's hordes with control_hordes. Vermintide 1's control_pacing would turn off the specials
-- too in Vermintide 2. The pacing turns its hordes back on when it changes state, so each wave turns them off again.
-- Specials also come during the rat ogre event, which Vermintide 1 paused them for.
-- The mod loads this file for its level. In editor test runs, the Content's terror_events_wheat_and_chaff.lua returns it.

local count_breed = TerrorEventUtils.count_breed
local count_event_breed = TerrorEventUtils.count_event_breed

local terror_events = {
	-- Onslaught's
	farm_event_larger = {
		{
			"set_master_event_running",
			name = "farm"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin_larger",
			composition_type = "event_large"
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin_larger",
			composition_type = "storm_vermin_small"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		}
	},
	-- Onslaught's
	farm_event_larger_vermin = {
		{
			"set_master_event_running",
			name = "farm"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin_larger",
			composition_type = "storm_vermin_small"
		},
		{
			"event_horde",
			spawner_id = "farm_larger_third",
			composition_type = "storm_vermin_small"
		},
		{
			"event_horde",
			spawner_id = "farm_larger_third",
			composition_type = "storm_vermin_small"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		}
	},
	-- Onslaught's
	farm_event_larger_second = {
		{
			"set_master_event_running",
			name = "farm"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin_larger",
			composition_type = "event_large"
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin_larger",
			composition_type = "storm_vermin_small"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		}
	},
	-- Onslaught's
	farm_event_larger_second_vermin = {
		{
			"set_master_event_running",
			name = "farm"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "farm_vermin_larger_second",
			composition_type = "storm_vermin_small"
		},
		{
			"event_horde",
			spawner_id = "farm_larger_third",
			composition_type = "storm_vermin_small"
		},
		{
			"event_horde",
			spawner_id = "farm_larger_third",
			composition_type = "storm_vermin_small"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		}
	},
	-- Onslaught's
	farm_event_larger_third = {
		{
			"set_master_event_running",
			name = "farm"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin_larger",
			composition_type = "event_large"
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin_larger",
			composition_type = "storm_vermin_small"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		}
	},
	-- Onslaught's
	farm_event_larger_third_vermin = {
		{
			"set_master_event_running",
			name = "farm"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "farm_larger_third",
			composition_type = "storm_vermin_small"
		},
		{
			"event_horde",
			spawner_id = "farm_larger_third",
			composition_type = "storm_vermin_small"
		},
		{
			"event_horde",
			spawner_id = "farm_larger_third",
			composition_type = "storm_vermin_small"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		}
	},
	-- Onslaught's
	farm_event_ogre = {
		{
			"set_master_event_running",
			name = "farm"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"disable_kick"
		},
		{
			"delay",
			duration = {
				5,
				40
			}
		},
		{
			"spawn",
			{
				1
			},
			breed_name = "skaven_rat_ogre"
		},
		{
			"spawn",
			{
				1
			},
			breed_name = "skaven_rat_ogre"
		},
		{
			"spawn",
			{
				1
			},
			breed_name = "skaven_rat_ogre"
		},
		{
			"continue_when",
			duration = 60,
			condition = function (t)
				return count_breed("skaven_rat_ogre") < 1 and count_breed("skaven_slave") < 12
			end
		}
	},
	farm_event = {
		{
			"enable_bots_in_carry_event"
		},
		{
			"set_master_event_running",
			name = "farm"
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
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
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 10
		},
		{
			"continue_when",
			duration = 100,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"delay",
			duration = 25
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"disable_kick"
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 100,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"delay",
			duration = 25
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 100,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 10
		},
		{
			"continue_when",
			duration = 100,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"delay",
			duration = 25
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"delay",
			duration = 25
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"delay",
			duration = 25
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"delay",
			duration = 25
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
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
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"delay",
			duration = 25
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_medium"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 8 and count_event_breed("skaven_slave") < 12 and count_event_breed("skaven_storm_vermin_commander") < 2 and count_event_breed("skaven_rat_ogre") == 0
			end
		},
		{
			"control_hordes",
			enable = false
		},
		{
			"event_horde",
			limit_spawners = 5,
			spawner_id = "farm_vermin",
			composition_type = "event_extra_spice_large"
		},
		{
			"delay",
			duration = 5
		},
		{
			"flow_event",
			flow_event_name = "farm_event_ended"
		}
	},
	-- The mod starts one of these when a player takes a sack from its spawner. They come from spawners near the players.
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

local weighted_random_terror_events = {
	farm_larger_events = {
		"farm_event_larger",
		1,
		"farm_event_larger_vermin",
		0.5
	},
	farm_larger_2ndevents = {
		"farm_event_larger_second",
		1,
		"farm_event_larger_second_vermin",
		0.5
	},
	farm_larger_3rdevents = {
		"farm_event_larger_third",
		1,
		"farm_event_larger_third_vermin",
		0.5
	},
}

return {
	terror_events = terror_events,
	weighted_random_terror_events = weighted_random_terror_events,
}
