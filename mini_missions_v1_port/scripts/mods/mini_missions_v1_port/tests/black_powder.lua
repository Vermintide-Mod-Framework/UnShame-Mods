-- Black Powder's in-game tests. The mod adds this suite to the Developer Tools test runner when that mod is loaded. Run
-- it with /test black_powder.

local mod = get_mod("mini_missions_v1_port")
local wins = mod:dofile("scripts/mods/mini_missions_v1_port/tests/wins")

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

-- Adds the suite to the Developer Tools runner. level is Black Powder as mod.levels has it.
return function (test_runner, level)
	test_runner.add_suite({
		name = "black_powder",
		level = level.key,
		-- /test all skips this suite so it doesn't load the level.
		not_in_all = true,
		scenarios = {
			{
				name = "High As A Kite counts a win without a killed Rat Ogre",
				run = high_as_a_kite(level),
			},
		},
	})
end
