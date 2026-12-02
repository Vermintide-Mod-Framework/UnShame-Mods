-- Man the Ramparts' terror events, as a level's terror events file: it returns the events and the random event chunks.
-- The events are Vermintide 1's, from its terror_event_blueprints.lua; those that Grimalackt's Onslaught changes (his
-- onslaught.lua for Vermintide 1) are Onslaught's, on every difficulty. Vermintide 2 has every step they use.
-- The mod loads this file for its level. In editor test runs, the Content's terror_events_man_the_ramparts.lua returns
-- it.

local count_breed = TerrorEventUtils.count_breed
local count_event_breed = TerrorEventUtils.count_event_breed

local terror_events = {
	city_wall_running_event = {
		{
			"set_master_event_running",
			name = "wall"
		},
		{
			"delay",
			duration = {
				10,
				17
			}
		},
		{
			"event_horde",
			spawner_id = "city_wall_generic",
			composition_type = "event_generic_short_level_extra_spice"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 30,
			condition = function (t)
				return count_breed("skaven_clan_rat") < 5 and count_breed("skaven_storm_vermin_commander") < 2
			end
		},
		{
			"delay",
			duration = 5
		},
		{
			"flow_event",
			flow_event_name = "city_wall_rolling_event_restart"
		}
	},
	-- Onslaught's
	city_wall_a = {
		{
			"set_master_event_running",
			name = "wall"
		},
		{
			"event_horde",
			spawner_id = "city_wall_a",
			composition_type = "event_medium"
		},
		{
			"event_horde",
			spawner_id = "city_wall_a",
			composition_type = "event_generic_short_level_stormvermin"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			spawner_id = "city_wall_b",
			composition_type = "event_generic_short_level_extra_spice"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_breed("skaven_clan_rat") < 5 and count_breed("skaven_storm_vermin_commander") < 2
			end
		}
	},
	-- Onslaught's
	city_wall_b = {
		{
			"set_master_event_running",
			name = "wall"
		},
		{
			"event_horde",
			spawner_id = "city_wall_b",
			composition_type = "event_medium"
		},
		{
			"event_horde",
			spawner_id = "city_wall_b",
			composition_type = "event_generic_short_level_stormvermin"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			spawner_id = "city_wall_c",
			composition_type = "event_generic_short_level_extra_spice"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_breed("skaven_clan_rat") < 5 and count_breed("skaven_storm_vermin_commander") < 2
			end
		}
	},
	-- Onslaught's
	city_wall_c = {
		{
			"set_master_event_running",
			name = "wall"
		},
		{
			"disable_kick"
		},
		{
			"event_horde",
			spawner_id = "city_wall_c",
			composition_type = "event_medium"
		},
		{
			"event_horde",
			spawner_id = "city_wall_c",
			composition_type = "event_generic_short_level_stormvermin"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			spawner_id = "city_wall_d",
			composition_type = "event_generic_short_level_extra_spice"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_breed("skaven_clan_rat") < 5 and count_breed("skaven_storm_vermin_commander") < 2
			end
		}
	},
	-- Onslaught's
	city_wall_d = {
		{
			"set_master_event_running",
			name = "wall"
		},
		{
			"disable_kick"
		},
		{
			"event_horde",
			spawner_id = "city_wall_d",
			composition_type = "event_medium"
		},
		{
			"event_horde",
			spawner_id = "city_wall_d",
			composition_type = "event_generic_short_level_stormvermin"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			spawner_id = "city_wall_b",
			composition_type = "event_generic_short_level_extra_spice"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 80,
			condition = function (t)
				return count_breed("skaven_clan_rat") < 5 and count_breed("skaven_storm_vermin_commander") < 2
			end
		}
	},
	-- Onslaught's
	city_wall_end = {
		{
			"delay",
			duration = 20
		},
		{
			"disable_kick"
		},
		{
			"spawn",
			breed_name = "skaven_rat_ogre"
		},
		{
			"event_horde",
			spawner_id = "city_wall_end",
			composition_type = "event_medium"
		},
		{
			"event_horde",
			spawner_id = "city_wall_d",
			composition_type = "event_generic_short_level_stormvermin"
		},
		{
			"play_stinger",
			stinger_name = "enemy_horde_stinger"
		},
		{
			"event_horde",
			spawner_id = "city_wall_b",
			composition_type = "event_generic_short_level_extra_spice"
		},
		{
			"delay",
			duration = 20
		},
		{
			"stop_master_event"
		}
	},
	-- Onslaught's
	walls_gate_guards_a = {
		{
			"spawn_at_raw",
			spawner_id = "gateguard_a_1",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_a_2",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_a_3",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_a_4",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_a_5",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_a_6",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_b_1",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_b_2",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_b_3",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_b_4",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_b_5",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_b_6",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"delay",
			duration = {
				5,
				10
			}
		},
		{
			"spawn",
			breed_name = "skaven_rat_ogre"
		}
	},
	-- Onslaught's
	walls_gate_guards_b = {
		{
			"spawn_at_raw",
			spawner_id = "gateguard_a_1",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_a_2",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_a_3",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_a_4",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_a_5",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_a_6",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_b_1",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_b_2",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_b_3",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_b_4",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_b_5",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "gateguard_b_6",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"delay",
			duration = {
				5,
				10
			}
		},
		{
			"spawn",
			breed_name = "skaven_rat_ogre"
		}
	},
	walls_attachment_guards = {
		{
			"spawn_at_raw",
			spawner_id = "attachment_guard_a_1",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "attachment_guard_a_2",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "attachment_guard_b_1",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "attachment_guard_b_2",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "attachment_guard_c_1",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "attachment_guard_c_2",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "attachment_guard_d_1",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"spawn_at_raw",
			spawner_id = "attachment_guard_d_2",
			breed_name = "skaven_storm_vermin_commander"
		},
		{
			"delay",
			duration = 5
		}
	},
}

-- The chunks the flow picks an event from (Vermintide 1's, in its terror_event_blueprints.lua)
local weighted_random_terror_events = {
	city_wall_a = {
		"city_wall_a",
		1
	},
	city_wall_b = {
		"city_wall_b",
		1
	},
	city_wall_c = {
		"city_wall_c",
		1
	},
	city_wall_d = {
		"city_wall_d",
		1
	},
	city_wall_end = {
		"city_wall_end",
		1
	},
	walls_gate_guards = {
		"walls_gate_guards_a",
		1,
		"walls_gate_guards_b",
		1
	},
}

return {
	terror_events,
	weighted_random_terror_events,
}
