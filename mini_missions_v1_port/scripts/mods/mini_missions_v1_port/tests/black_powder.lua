-- Black Powder's in-game tests. The mod adds this suite to the Developer Tools test runner when that mod is loaded. Run
-- it with /test black_powder.

local mod = get_mod("mini_missions_v1_port")
local wins = mod:dofile("scripts/mods/mini_missions_v1_port/tests/wins")
local endings = mod:dofile("scripts/mods/mini_missions_v1_port/tests/endings")
local spawner_tests = mod:dofile("scripts/mods/mini_missions_v1_port/tests/spawners")
local carried_items = mod:dofile("scripts/mods/mini_missions_v1_port/tests/carried_items")

-- A dropped keg becomes an ordinary explosive barrel, so each scenario gets a new keg
local barrels = carried_items({
	name = "barrel",
	item_names = { "explosive_barrel_objective", "explosive_barrel" },
	spawner_template = "explosive_barrel_spawner",
	always_new = true,
})

-- The level's flow gives the event's id to these spawners too, though they start without an id
local EVENT_LEDGE = "units/spawners/spawner_invis_ledge_over_2_5"

-- How far from the player the Rat Ogre is spawned
local SPAWN_DISTANCE = 10 -- m
-- How long the Rat Ogre may take to die
local DEATH_TIMEOUT = 5 -- seconds

-- Spawns a Rat Ogre on the navmesh near the player and kills it. Returns whether it died.
local function kill_a_rat_ogre(t)
	local place = t.on_main_thread(function ()
		local nav_world = Managers.state.entity:system("ai_system"):nav_world()
		local center = Unit.world_position(Managers.player:local_player().player_unit, 0)
		local position = ConflictUtils.get_spawn_pos_on_circle(nav_world, center, SPAWN_DISTANCE, 2, 20)

		return position and { Vector3.x(position), Vector3.y(position), Vector3.z(position) }
	end)

	if not t.expect(place, "there is no navmesh near the player for a Rat Ogre") then
		return false
	end

	local rat_ogre = t.spawn_at("skaven_rat_ogre", place[1], place[2], place[3])

	if not t.expect(rat_ogre, "the Rat Ogre didn't spawn") then
		return false
	end

	t.on_main_thread(function ()
		ScriptUnit.extension(rat_ogre, "health_system"):die("forced")
	end)

	local died = t.wait_until(function ()
		return not HEALTH_ALIVE[rat_ogre]
	end, DEATH_TIMEOUT, "the Rat Ogre to die")

	-- The death is handled within the next frames
	t.wait(1)

	return t.expect(died, "the Rat Ogre didn't die")
end

-- Checks that a win counts High As A Kite while no Rat Ogre has been killed, and doesn't after one has. The suites run on
-- Legend, so a win counts for Champion and Legend.
local function high_as_a_kite(level)
	return function (t)
		-- The record starts over, as when the level starts
		t.on_main_thread(function ()
			mod.on_game_state_changed("enter", "StateIngame")
		end)

		local ids = wins.achievements_of_a_win(t, level)

		t.expect(ids == "high_as_a_kite_champion, high_as_a_kite_legend",
			"without a killed Rat Ogre a win on Legend counted: %s", ids == "" and "nothing" or ids)

		if not kill_a_rat_ogre(t) then
			return
		end

		ids = wins.achievements_of_a_win(t, level)

		t.expect(ids == "", "after a killed Rat Ogre a win counted: %s", ids)
	end
end

local is_hidden = spawner_tests.hidden_or_with_id({})

-- The hidden spawners, and those the event's hordes can come from. The flow gives the event's id to spawners near the
-- players, and nearly all of them start with an id of their own. The event's hordes have stormvermin.
local function hidden_or_for_the_event(spawner, spawner_system)
	return is_hidden(spawner, spawner_system) or (Unit.get_data(spawner, "terror_event_id") or "") ~= "" or
		Unit.is_a(spawner, EVENT_LEDGE)
end

local BOAT_UNIT = "units/props/ferry_lady_boat/prop_ferry_lady_boat"
-- How long the boat's end area may take to turn on. The level's flow waits 5 s after the eighth barrel.
local BOAT_TIMEOUT = 10 -- seconds

-- The trigger on the boat that the barrels are thrown into
local BOAT_TRIGGER = "c_socket_01"

-- The terror events the level's flow starts for new barrels, for every two barrels placed, and to stop the waves
local NEW_BARRELS_EVENT = "new_barrels_stormvermin"
local PLACED_BARRELS_EVENT = "two_barrels_placed"
local STOP_EVENT = "bridge_event_stop"
local DISABLERS = { "skaven_pack_master", "skaven_gutter_runner", "chaos_corruptor_sorcerer" }
-- How near a Rat Ogre counts as close. It's bigger than the others, and attacks from further away.
local RAT_OGRE_DISTANCE = 5 -- m
-- How long the Rat Ogre and the disablers may take to spawn
local SPAWN_TIMEOUT = 15 -- seconds

-- Fills the boat with the eight barrels, on which the level's flow starts the escape. Checks that the flow starts the
-- Rat Ogre's event for every two barrels, the stormvermin's for the new barrels after the second, fourth and sixth, and
-- stops the waves once.
-- The test runner keeps terror events off, so no enemies come.
local function deliver_the_barrels(t)
	local started = {}
	local conflict = Managers.state.conflict

	conflict.start_terror_event = function (self, event_name, ...)
		started[event_name] = (started[event_name] or 0) + 1

		return ConflictDirector.start_terror_event(self, event_name, ...)
	end

	t.after(function ()
		conflict.start_terror_event = nil
	end)

	local escape_started = endings.fill_sockets(t, endings.find_unit(t, BOAT_UNIT), {
		spawner_template = "explosive_barrel_spawner",
		actor = BOAT_TRIGGER,
		-- The trigger is 1.4 m high, from the actor's position up
		height = 0.5,
		count = 8,
	}) and endings.expect_mission_starts(t, "bridge_escape")

	t.expect(started[PLACED_BARRELS_EVENT] == 4, "eight barrels started %s %d times instead of 4", PLACED_BARRELS_EVENT,
		started[PLACED_BARRELS_EVENT] or 0)
	t.expect(started[NEW_BARRELS_EVENT] == 3, "the new barrels started %s %d times instead of 3", NEW_BARRELS_EVENT,
		started[NEW_BARRELS_EVENT] or 0)
	t.expect(started[STOP_EVENT] == 1, "eight barrels started %s %d times instead of once", STOP_EVENT,
		started[STOP_EVENT] or 0)

	return escape_started
end

local function count_disablers()
	local count = 0

	for _, breed_name in ipairs(DISABLERS) do
		count = count + (Managers.state.conflict:count_units_by_breed(breed_name) or 0)
	end

	return count
end

-- Starts both events with the player by the boat. The stormvermin and the Rat Ogre have to come up to the player, and
-- two disablers have to spawn. The disablers are then taken away, so they don't drag the player off.
local function barrel_events_bring_enemies(t)
	barrels.let_events_through(t, { [NEW_BARRELS_EVENT] = true, [PLACED_BARRELS_EVENT] = true })

	local conflict = Managers.state.conflict
	local boat = endings.find_unit(t, BOAT_UNIT)
	local place = t.on_main_thread(function ()
		local nav_world = Managers.state.entity:system("ai_system"):nav_world()
		local position = ConflictUtils.get_spawn_pos_on_circle(nav_world, Actor.position(Unit.actor(boat, BOAT_TRIGGER)), 4, 4,
			30)

		if position then
			conflict:destroy_all_units()
			get_mod("dev_tools").test_runner.move_player(t.unit(), position)
		end

		return position ~= nil
	end)

	if not t.expect(place, "there is no navmesh by the boat") then
		return
	end

	t.wait(1)
	t.on_main_thread(function ()
		conflict:start_terror_event(NEW_BARRELS_EVENT)
	end)
	barrels.enemies_come_close(t, "skaven_storm_vermin_with_shield", "the boat")

	t.on_main_thread(function ()
		conflict:start_terror_event(PLACED_BARRELS_EVENT)
	end)

	local most_disablers = 0

	t.wait_until(function ()
		most_disablers = math.max(most_disablers, count_disablers())

		return most_disablers >= 2
	end, SPAWN_TIMEOUT, "the two disablers")
	t.expect(most_disablers == 2, "%d disablers spawned instead of 2", most_disablers)
	t.on_main_thread(function ()
		for _, breed_name in ipairs(DISABLERS) do
			for _, unit in ipairs(table.keys(conflict:spawned_units_by_breed(breed_name))) do
				conflict:destroy_unit(unit, BLACKBOARDS[unit], "test")
			end
		end
	end)

	barrels.enemies_come_close(t, "skaven_rat_ogre", "the boat", RAT_OGRE_DISTANCE)
end

-- Adds the suite to the Developer Tools runner. level is Black Powder as mod.levels has it.
return function (test_runner, level)
	local scenarios = {
		{
			name = "hidden spawners are on the navmesh",
			run = spawner_tests.hidden_spawners_on_navmesh,
		},
		{
			name = "clan rats from every spawner aren't killed",
			run = spawner_tests.enemies_survive_spawning("skaven_clan_rat", spawner_tests.any_spawner),
		},
		{
			name = "stormvermin from the hidden and the event's spawners aren't killed",
			run = spawner_tests.enemies_survive_spawning("skaven_storm_vermin_commander", hidden_or_for_the_event),
		},
		{
			name = "chaos warriors from the hidden spawners aren't killed",
			run = spawner_tests.enemies_survive_spawning("chaos_warrior", is_hidden),
		},
		{
			name = "High As A Kite counts a win without a killed Rat Ogre",
			run = high_as_a_kite(level),
		},
	}

	barrels.add_ambush_scenario(scenarios)
	scenarios[#scenarios + 1] = {
		name = "a chaos wave reaches the player at each barrel spawner",
		run = barrels.horde_at_each_spawner("event_chaos_extra_spice_small", "chaos_marauder"),
	}
	scenarios[#scenarios + 1] = {
		name = "barrel events bring shielded stormvermin, a Rat Ogre and two disablers",
		run = barrel_events_bring_enemies,
	}
	barrels.add_skill_scenarios(scenarios)

	-- The boat stays full, so this is the last one
	scenarios[#scenarios + 1] = {
		name = "being on the full boat completes the level after the countdown",
		run = endings.boat_completes_level(deliver_the_barrels, BOAT_TIMEOUT),
	}

	test_runner.add_suite({
		name = "black_powder",
		level = level.key,
		-- /test all skips this suite so it doesn't load the level.
		not_in_all = true,
		scenarios = scenarios,
	})
end
