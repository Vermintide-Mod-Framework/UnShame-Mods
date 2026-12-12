-- Waterfront's terror events, as a level's terror events file: it returns the events and the random event chunks (it
-- has none). The events are Vermintide 1's, from its terror_event_blueprints.lua; those that Grimalackt's Onslaught
-- changes (his onslaught.lua for Vermintide 1) are Onslaught's, on every difficulty. Vermintide 2 has every step they use.
-- The mod loads this file for its level. In editor test runs, the Content's terror_events_waterfront.lua returns it.

local count_breed = TerrorEventUtils.count_breed
local count_event_breed = TerrorEventUtils.count_event_breed

local terror_events = {
	-- Onslaught's
	docks_warehouse_event = {
		{
			"enable_bots_in_carry_event"
		},
		{
			"set_master_event_running",
			name = "docks_warehouse"
		},
		{
			"control_pacing",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "docks_warehouse_event",
			composition_type = "event_large"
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
			duration = 20,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 5 and count_event_breed("skaven_slave") < 5
			end
		},
		{
			"delay",
			duration = {
				4,
				7
			}
		},
		{
			"event_horde",
			spawner_id = "docks_warehouse_event",
			composition_type = "event_extra_spice_medium"
		},
		{
			"control_pacing",
			enable = true
		},
		{
			"flow_event",
			flow_event_name = "docks_warehouse_end"
		}
	},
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
	-- Onslaught's
	docks_warehouse_end_event = {
		{
			"set_master_event_running",
			name = "docks_warehouse"
		},
		{
			"control_pacing",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "docks_warehouse_event_end",
			composition_type = "event_large"
		},
		{
			"continue_when",
			duration = 15,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 5 and count_event_breed("skaven_slave") < 5
			end
		},
		{
			"delay",
			duration = {
				4,
				7
			}
		},
		{
			"event_horde",
			spawner_id = "docks_warehouse_event",
			composition_type = "event_extra_spice_medium"
		},
		{
			"control_pacing",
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
			"stop_master_event"
		}
	},
	-- Onslaught's
	docks_shipyard_event = {
		{
			"set_master_event_running",
			name = "docks_shipyard"
		},
		{
			"control_pacing",
			enable = false
		},
		{
			"event_horde",
			spawner_id = "docks_shipyard_event",
			composition_type = "event_large"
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
			duration = 20,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 5 and count_event_breed("skaven_slave") < 5
			end
		},
		{
			"delay",
			duration = {
				4,
				7
			}
		},
		{
			"event_horde",
			spawner_id = "docks_warehouse_event",
			composition_type = "event_extra_spice_medium"
		},
		{
			"control_pacing",
			enable = true
		},
		{
			"flow_event",
			flow_event_name = "docks_shipyard_end"
		}
	},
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
			"stop_master_event"
		}
	},
	-- Onslaught's
	docks_extra_spice_event = {
		{
			"event_horde",
			composition_type = "event_extra_spice_small"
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
	-- Onslaught's
	docks_end_event = {
		{
			"set_master_event_running",
			name = "docks_ending"
		},
		{
			"disable_kick"
		},
		{
			"control_pacing",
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
			duration = 5
		},
		{
			"continue_when",
			duration = 20,
			condition = function (t)
				return count_event_breed("skaven_clan_rat") < 5 and count_event_breed("skaven_slave") < 6
			end
		},
		{
			"delay",
			duration = {
				4,
				6
			}
		},
		{
			"control_pacing",
			enable = true
		},
		{
			"flow_event",
			flow_event_name = "docks_end_event_done"
		}
	},
	-- Onslaught's: four rat ogres, one at a time, instead of one
	docks_end_ogre_event = {
		{
			"control_pacing",
			enable = true
		},
		{
			"disable_kick"
		},
		{
			"spawn",
			{
				1
			},
			breed_name = "skaven_rat_ogre"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 25,
			condition = function (t)
				return count_breed("skaven_rat_ogre") < 2
			end
		},
		{
			"spawn",
			{
				1
			},
			breed_name = "skaven_rat_ogre"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 25,
			condition = function (t)
				return count_breed("skaven_rat_ogre") < 2
			end
		},
		{
			"spawn",
			{
				1
			},
			breed_name = "skaven_rat_ogre"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 25,
			condition = function (t)
				return count_breed("skaven_rat_ogre") < 2
			end
		},
		{
			"spawn",
			{
				1
			},
			breed_name = "skaven_rat_ogre"
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 25,
			condition = function (t)
				return count_breed("skaven_rat_ogre") < 2 and count_breed("skaven_slave") < 8
			end
		},
		{
			"delay",
			duration = {
				10,
				12
			}
		},
		{
			"flow_event",
			flow_event_name = "docks_end_event_done"
		}
	},
	-- Not Vermintide 1's: a patrol on each of the level's event routes, event_1 and event_2. The flow starts it when the
	-- level starts, when the first of the shipyard and the warehouse is done, and when the second is. Its formations are
	-- those of the game's own patrol event. The game makes event routes ready when the level starts, which a terror
	-- event's patrol needs.
	waterfront_boss_route_patrol = {
		{
			"spawn_patrol",
			patrol_template = "spline_patrol",
			formations = {
				"storm_vermin_shields_infront",
				"storm_vermin_two_column",
				"chaos_warrior_default",
			},
			splines = {
				"event_1",
			},
			spline_type = "event",
		},
		{
			"spawn_patrol",
			patrol_template = "spline_patrol",
			formations = {
				"storm_vermin_shields_infront",
				"storm_vermin_two_column",
				"chaos_warrior_default",
			},
			splines = {
				"event_2",
			},
			spline_type = "event",
		},
	},
}

return {
	terror_events = terror_events,
	weighted_random_terror_events = {},
}
