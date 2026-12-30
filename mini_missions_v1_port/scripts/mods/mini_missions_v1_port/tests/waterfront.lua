-- Waterfront's in-game tests. The mod adds this suite to the Developer Tools test runner when that mod is loaded. Run it
-- with /test waterfront.

local mod = get_mod("mini_missions_v1_port")
local wins = mod:dofile("scripts/mods/mini_missions_v1_port/tests/wins")
local endings = mod:dofile("scripts/mods/mini_missions_v1_port/tests/endings")
local spawner_tests = mod:dofile("scripts/mods/mini_missions_v1_port/tests/spawners")

-- Enemies other than rats come from the hidden spawners and from the spawners that elite squads and Chaos waves use.
local CHAOS_SPAWNER_IDS = {
	docks_shipyard_event = true,
}

-- The terror events that time Coordinated Assault. The level's flow starts one when the first area collapses and the
-- other when the second does.
local ASSAULT_START = "waterfront_coordinated_assault_start"
local ASSAULT_END = "waterfront_coordinated_assault_end"
-- The challenge's statistics that count on Legend, which the suites run on
local ASSAULT_STATISTICS = {
	"mini_missions_v1_port_waterfront_coordinated_assault_champion",
	"mini_missions_v1_port_waterfront_coordinated_assault_legend",
}
local ASSAULT_TIME = 45 -- seconds

-- The level events that collapse the two areas
local COLLAPSES = {
	"docks_shipyard_collapse",
	"docks_warehouse_collapse",
}
-- The boat's trip, as the level's flow names it for clients
local BOAT_TRIP = "docks_ferry-clientcall"
-- How fast the test plays the trip. The level plays it at 0.5, which takes 4 minutes.
local BOAT_TRIP_SPEED = 5
-- How long the boat's end area may take to turn on. The trip takes 24 s at that speed.
local BOAT_TIMEOUT = 40 -- seconds

-- How far from the player the patrol's rat is spawned
local PATROL_DISTANCE = 10 -- m
-- How long the game may take to let enemies target the player
local TARGET_TIMEOUT = 10 -- seconds

-- Has the game run a terror event of the level, which the suite's flags otherwise keep off
local function run_terror_event(t, event_name)
	t.on_main_thread(function ()
		script_data.only_allowed_terror_event = event_name

		Managers.state.conflict:start_terror_event(event_name)
	end)
	t.wait(0.5)
	t.on_main_thread(function ()
		script_data.only_allowed_terror_event = nil
	end)
end

-- Times Coordinated Assault with that many seconds between the two collapses. Returns the statistics it would count,
-- without counting them.
local function statistics_of_an_assault(t, seconds)
	local counted = {}

	t.on_main_thread(function ()
		Managers.player:statistics_db().increment_stat_and_sync_to_clients = function (_, statistic)
			counted[#counted + 1] = statistic
		end
	end)

	t.after(function ()
		-- Without this the statistics use their class's own function again
		Managers.player:statistics_db().increment_stat_and_sync_to_clients = nil
		script_data.only_allowed_terror_event = nil
	end)

	run_terror_event(t, ASSAULT_START)

	-- Moves the deadlines closer instead of waiting
	t.on_main_thread(function ()
		for _, statistic in ipairs(ASSAULT_STATISTICS) do
			local deadline = TerrorEventMixer.optional_data[statistic]

			if deadline then
				TerrorEventMixer.optional_data[statistic] = deadline - seconds
			end
		end
	end)

	run_terror_event(t, ASSAULT_END)

	return table.concat(counted, ", ")
end

-- Checks that Coordinated Assault counts when the second area falls within the time, and not after it
local function coordinated_assault(t)
	local counted = statistics_of_an_assault(t, ASSAULT_TIME - 5)

	t.expect(counted == table.concat(ASSAULT_STATISTICS, ", "), "in time the second collapse on Legend counted: %s",
		counted == "" and "nothing" or counted)

	counted = statistics_of_an_assault(t, ASSAULT_TIME)

	t.expect(counted == "", "after %d s the second collapse counted: %s", ASSAULT_TIME, counted)
end

-- Updates a patrol of one rat as the game does, up to where it notes its targets. A patrol with a broken path stops
-- there, so the rat doesn't need a route. went_for_player is whether the player hit the rat before. The units' stored
-- positions are stale while the tests run, so Dev Tools makes them valid for the call.
local function update_patrol(t, rat, group_type, went_for_player)
	t.on_main_thread(function ()
		BLACKBOARDS[rat].previous_attacker = went_for_player and Managers.player:local_player().player_unit or nil

		get_mod("dev_tools").utils.with_valid_positions(AIGroupTemplates.spline_patrol.update,
			Managers.world:world("level_world"), Managers.state.entity:system("ai_system"):nav_world(), {
				group_type = group_type,
				indexed_members = { rat },
				num_indexed_members = 1,
				patrol_path_broken = true,
				side = BLACKBOARDS[rat].side,
				target_units = {},
			}, Managers.time:time("game"), 0)
	end)
end

-- Checks that a win counts None the Wiser until a patrol has gone for a player. Roaming packs that walk a route don't
-- matter. The suites run on Legend, so a win counts for Champion and Legend.
local function none_the_wiser(level)
	return function (t)
		local function expect_a_win_counts(when)
			local ids = wins.achievements_of_a_win(t, level)

			t.expect(ids == "none_the_wiser_champion, none_the_wiser_legend", "%s a win on Legend counted: %s", when,
				ids == "" and "nothing" or ids)
		end

		local place = t.on_main_thread(function ()
			local nav_world = Managers.state.entity:system("ai_system"):nav_world()
			local center = Unit.world_position(Managers.player:local_player().player_unit, 0)
			local position = ConflictUtils.get_spawn_pos_on_circle(nav_world, center, PATROL_DISTANCE, 2, 20)

			return position and { Vector3.x(position), Vector3.y(position), Vector3.z(position) }
		end)

		if not t.expect(place, "there is no navmesh near the player for a patrol") then
			return
		end

		local rat = t.spawn_at("skaven_clan_rat", place[1], place[2], place[3])

		if not t.expect(rat, "the patrol's rat didn't spawn") then
			return
		end

		-- Enemies can't target a player for the first seconds after they spawn
		local can_be_targeted = t.wait_until(function ()
			local player_unit = Managers.player:local_player().player_unit

			return BLACKBOARDS[rat].side.VALID_ENEMY_TARGETS_PLAYERS_AND_BOTS[player_unit]
		end, TARGET_TIMEOUT, "the player to be a valid target")

		if not t.expect(can_be_targeted, "enemies can't target the player") then
			return
		end

		update_patrol(t, rat, "spline_patrol", false)
		expect_a_win_counts("with a patrol that saw nobody")

		update_patrol(t, rat, "roaming_patrol", true)
		expect_a_win_counts("after a roaming pack went for the player")

		update_patrol(t, rat, "spline_patrol", true)

		local ids = wins.achievements_of_a_win(t, level)

		t.expect(ids == "", "after a patrol went for the player a win counted: %s", ids)
	end
end

-- Collapses the two areas, which has the level's flow time Coordinated Assault and send the boat. The boat's trip is sped
-- up, and its monsters and waves are left out.
local function send_the_boat(t)
	local started = {}

	t.on_main_thread(function ()
		Managers.state.conflict.start_terror_event = function (_, event_name)
			started[event_name] = true
		end
	end)

	t.after(function ()
		-- Without this the conflict director uses its class's own function again
		Managers.state.conflict.start_terror_event = nil
	end)

	for _, event_name in ipairs(COLLAPSES) do
		endings.send_level_event(t, event_name)
		t.wait(1)
	end

	local trip
	local left = t.wait_until(function ()
		trip = Managers.state.networked_flow_state._playing_stories[BOAT_TRIP]

		return trip and trip.id ~= nil
	end, 20, "the boat to leave")

	t.expect(started[ASSAULT_START], "the first collapse didn't start %s", ASSAULT_START)
	t.expect(started[ASSAULT_END], "the second collapse didn't start %s", ASSAULT_END)

	if not t.expect(left, "the boat didn't leave after the two collapses") then
		return false
	end

	t.on_main_thread(function ()
		Storyteller.set_speed(World.storyteller(Managers.world:world("level_world")), trip.id, BOAT_TRIP_SPEED)
	end)

	return true
end

-- Adds the suite to the Developer Tools runner. level is Waterfront as mod.levels has it.
return function (test_runner, level)
	test_runner.add_suite({
		name = "waterfront",
		level = level.key,
		-- /test all skips this suite so it doesn't load the level.
		not_in_all = true,
		scenarios = {
			{
				name = "hidden spawners are on the navmesh",
				run = spawner_tests.hidden_spawners_on_navmesh,
			},
			{
				name = "clan rats from every spawner aren't killed",
				run = spawner_tests.enemies_survive_spawning("skaven_clan_rat", spawner_tests.any_spawner),
			},
			{
				name = "chaos warriors from the hidden and the chaos spawners aren't killed",
				run = spawner_tests.enemies_survive_spawning("chaos_warrior", spawner_tests.hidden_or_with_id(CHAOS_SPAWNER_IDS)),
			},
			{
				name = "Coordinated Assault counts a second collapse within 45 seconds",
				run = coordinated_assault,
			},
			{
				name = "None the Wiser counts a win until a patrol goes for a player",
				run = none_the_wiser(level),
			},
			-- The areas stay collapsed, so this is the last one
			{
				name = "being on the boat completes the level after the countdown",
				run = endings.boat_completes_level(send_the_boat, BOAT_TIMEOUT),
			},
		},
	})
end
