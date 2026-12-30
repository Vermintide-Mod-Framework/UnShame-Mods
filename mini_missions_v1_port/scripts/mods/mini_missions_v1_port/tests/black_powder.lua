-- Black Powder's in-game tests. The mod adds this suite to the Developer Tools test runner when that mod is loaded. Run
-- it with /test black_powder.

local mod = get_mod("mini_missions_v1_port")
local wins = mod:dofile("scripts/mods/mini_missions_v1_port/tests/wins")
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

	barrels.add_skill_scenarios(scenarios)

	test_runner.add_suite({
		name = "black_powder",
		level = level.key,
		-- /test all skips this suite so it doesn't load the level.
		not_in_all = true,
		scenarios = scenarios,
	})
end
