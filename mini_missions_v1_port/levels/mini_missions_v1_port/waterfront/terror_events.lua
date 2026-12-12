-- Waterfront's terror events, as a level's terror events file: it returns the events and the random event chunks (it
-- has none). The events are Vermintide 1's, from its terror_event_blueprints.lua; those that Grimalackt's Onslaught
-- changes (his onslaught.lua for Vermintide 1) are Onslaught's, on every difficulty. Vermintide 2 has every step they use.
-- The mod loads this file for its level. In editor test runs, the Content's terror_events_waterfront.lua returns it.

local count_breed = TerrorEventUtils.count_breed
local count_event_breed = TerrorEventUtils.count_event_breed

-- The factions in the order the patrols and monsters below list them
local FACTIONS = {
	"skaven",
	"chaos",
	"beastmen",
}

-- The factions of the conflict directors the game picked for the level: its starting director (the game's default
-- here) and those it added at random. A faction can only show up in the level's enemies through one of them.
local function picked_factions()
	local conflict_director = Managers.state.conflict
	local factions = {}

	local function add(director)
		for _, faction in ipairs(director and director.factions or {}) do
			factions[faction] = true
		end
	end

	add(ConflictDirectors[conflict_director.initial_conflict_settings])

	for _, director in ipairs(conflict_director.enemy_package_loader:random_director_list() or {}) do
		add(director)
	end

	return factions
end

-- The patrols of each faction: the game's own patrol formations, and its beastmen one. With none of the level's
-- factions having a patrol loaded, they are storm vermin.
local PATROL_FORMATIONS = {
	skaven = {
		"storm_vermin_shields_infront",
		"storm_vermin_two_column",
	},
	chaos = {
		"chaos_warrior_default",
	},
	beastmen = {
		"beastmen_standard",
	},
}
local FALLBACK_PATROL_FORMATIONS = PATROL_FORMATIONS.skaven

-- Whether every breed of a patrol formation, on every difficulty, is loaded for the level. Names that aren't breeds
-- are left out, as the game leaves them out when it spawns the formation.
local function formation_is_loaded(formation_name)
	local enemy_package_loader = Managers.level_transition_handler.enemy_package_loader
	local formation = PatrolFormationSettings[formation_name]

	if not formation then
		return false
	end

	for key, rows in pairs(formation) do
		if key ~= "settings" and type(rows) == "table" then
			for _, row in ipairs(rows) do
				for _, breed_name in ipairs(row) do
					if Breeds[breed_name] and not enemy_package_loader:is_breed_processed(breed_name) then
						return false
					end
				end
			end
		end
	end

	return true
end

-- Sends a patrol along an event route, as the game's spawn_patrol step does, with a formation of one of the level's
-- factions whose breeds are loaded
local function spawn_route_patrol(route)
	local factions = picked_factions()
	local formations = {}

	for _, faction in ipairs(FACTIONS) do
		if factions[faction] then
			for _, formation_name in ipairs(PATROL_FORMATIONS[faction]) do
				if formation_is_loaded(formation_name) then
					formations[#formations + 1] = formation_name
				end
			end
		end
	end

	if #formations == 0 then
		formations = FALLBACK_PATROL_FORMATIONS
	end

	local element = {
		patrol_template = "spline_patrol",
		formations = formations,
		splines = { route },
		spline_type = "event",
	}

	TerrorEventMixer.run_functions.spawn_patrol({ data = {} }, element, 0, 0)
end

-- The monsters the ferry's end event can send, of each faction, as the game's boss events of each faction send them.
-- The game always loads every monster, so the level's factions decide, not what is loaded.
local MONSTERS = {
	skaven = {
		"skaven_rat_ogre",
		"skaven_stormfiend",
	},
	chaos = {
		"chaos_troll",
		"chaos_spawn",
	},
	beastmen = {
		"beastmen_minotaur",
	},
}

-- Spawns one monster of the level's factions, at random, as the game's spawn step does. With none of the factions
-- picked, Vermintide 1's rat ogre.
local function spawn_end_monster()
	local factions = picked_factions()
	local monsters = {}

	for _, faction in ipairs(FACTIONS) do
		if factions[faction] then
			for _, breed_name in ipairs(MONSTERS[faction]) do
				monsters[#monsters + 1] = breed_name
			end
		end
	end

	if #monsters == 0 then
		monsters[1] = "skaven_rat_ogre"
	end

	TerrorEventMixer.run_functions.spawn({ data = {} }, { breed_name = monsters }, 0, 0)
end

local function count_monsters()
	local count = 0

	for _, faction in ipairs(FACTIONS) do
		for _, breed_name in ipairs(MONSTERS[faction]) do
			count = count + count_breed(breed_name)
		end
	end

	return count
end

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
	-- Onslaught's four monsters, one at a time, instead of Vermintide 1's one rat ogre. Each is a monster of the
	-- factions the level has loaded, at random (see spawn_end_monster).
	docks_end_ogre_event = {
		{
			"control_pacing",
			enable = true
		},
		{
			"disable_kick"
		},
		{
			"run_func",
			func = spawn_end_monster,
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 25,
			condition = function (t)
				return count_monsters() < 2
			end
		},
		{
			"run_func",
			func = spawn_end_monster,
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 25,
			condition = function (t)
				return count_monsters() < 2
			end
		},
		{
			"run_func",
			func = spawn_end_monster,
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 25,
			condition = function (t)
				return count_monsters() < 2
			end
		},
		{
			"run_func",
			func = spawn_end_monster,
		},
		{
			"delay",
			duration = 5
		},
		{
			"continue_when",
			duration = 25,
			condition = function (t)
				return count_monsters() < 2 and count_breed("skaven_slave") < 8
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
	-- Not Vermintide 1's: a patrol on each of the event routes event_1 and event_2, storm vermin, northlanders or
	-- beastmen as the level has them loaded (see spawn_route_patrol). The flow starts it when the level starts and when
	-- the first of the shipyard and the warehouse is done. The game makes event routes ready when the level starts,
	-- which a terror event's patrol needs.
	waterfront_boss_route_patrol = {
		{
			"run_func",
			func = function ()
				spawn_route_patrol("event_1")
				spawn_route_patrol("event_2")
			end,
		},
	},
	-- Not Vermintide 1's: the same, on the event routes event_3 and event_4. The flow starts it when the second of the
	-- shipyard and the warehouse is done.
	waterfront_second_area_patrol = {
		{
			"run_func",
			func = function ()
				spawn_route_patrol("event_3")
				spawn_route_patrol("event_4")
			end,
		},
	},
}

return {
	terror_events = terror_events,
	weighted_random_terror_events = {},
}
