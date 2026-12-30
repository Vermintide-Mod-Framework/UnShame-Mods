-- Checks of the levels' endings, which the levels' test suites share: the coach of Well Watch and Wheat and Chaff, and
-- the boat of Waterfront and Black Powder. Custom Missions completes the level once every player has been in an end area
-- for the portal end zones' countdown. The tests stop just before the level is won, so nothing is saved.

local endings = {}

-- The coach's flow turns its end area on when its door is closed
local COACH_UNIT = "levels/mini_missions_v1_port/units/prop_armoured_coach_01_enterable"
-- The flow event the door interaction sends the coach, which closes an open door and opens a closed one
local DOOR_EVENT = "lua_interaction_stopped_door_SUCCESS"
-- How long the coach's flow ignores the door after it moves
local DOOR_WAIT = 2 -- seconds
-- The mission the coach's "Level Finished" flow ends. The level's flow starts it through its mission unit, whose flow
-- ends the mission only once it was started with the unit.
local COACH_MISSION = "escape_wagon"

-- How far the level's completion may be from the countdown's end
local COUNTDOWN_MARGIN = 0.5 -- seconds
-- How long the player may take to be inside the end area after they are moved there
local ENTER_TIMEOUT = 3 -- seconds
-- How long the flow may take to start a mission
local MISSION_TIMEOUT = 5 -- seconds
-- How long a socket may take to count an item that is put in it
local DELIVERY_TIMEOUT = 5 -- seconds

local function game_time()
	return Managers.time:time("game")
end

local function level_game_mode()
	return Managers.state.game_mode:game_mode()
end

local function move_player_to(t, place)
	t.on_main_thread(function ()
		get_mod("dev_tools").test_runner.move_player(Managers.player:local_player().player_unit,
			Vector3(place[1], place[2], place[3]))
	end)
end

-- The level's first unit of the type
function endings.find_unit(t, unit_type)
	return t.on_main_thread(function ()
		local level = LevelHelper:current_level(Managers.world:world("level_world"))

		for _, unit in ipairs(Level.units(level)) do
			if Unit.is_a(unit, unit_type) then
				return unit
			end
		end
	end)
end

function endings.send_level_event(t, event_name)
	t.on_main_thread(function ()
		LevelHelper:flow_event(Managers.world:world("level_world"), event_name)
	end)
end

-- Checks that the level's flow starts the mission
function endings.expect_mission_starts(t, mission_name)
	local started = t.wait_until(function ()
		return Managers.state.entity:system("mission_system").active_missions[mission_name] ~= nil
	end, MISSION_TIMEOUT, "the mission " .. mission_name)

	return t.expect(started, "%s didn't start", mission_name)
end

-- Puts items from the level's spawners into a unit's sockets, one after another. Each item is moved into the trigger that
-- players throw it into, so the unit's flow and the level's get the same events as in play. Returns whether every item
-- was counted. settings has:
--   spawner_template   the template_name of the level's spawners that make the item
--   actor              the name of the trigger's actor
--   height             how far above the actor's position the item is put (m)
--   count              how many items
function endings.fill_sockets(t, unit, settings)
	local delivered = {}

	for i = 1, settings.count do
		local item = t.on_main_thread(function ()
			for _, spawner in pairs(Managers.state.entity:system("limited_item_track_system").spawners) do
				-- An item is true while a player carries it
				if spawner.template_name == settings.spawner_template and spawner.items[1] ~= true and
					not delivered[spawner.items[1] or false] then
					if not spawner.items[1] then
						spawner:spawn_item()
					end

					return spawner.items[1]
				end
			end
		end)

		if not t.expect(item, "no spawner has item %d", i) then
			return false
		end

		-- A moment for the new item to be ready
		t.wait(0.2)

		delivered[item] = true

		local filled_before = t.on_main_thread(function ()
			return ScriptUnit.extension(unit, "objective_socket_system").num_closed_sockets
		end)

		t.on_main_thread(function ()
			local item_actor = ScriptUnit.extension(item, "projectile_locomotion_system").physics_actor
			local place = Actor.position(Unit.actor(unit, settings.actor)) + Vector3(0, 0, settings.height)

			Actor.wake_up(item_actor)
			Actor.teleport_position(item_actor, place)
		end)

		local counted = t.wait_until(function ()
			return ScriptUnit.extension(unit, "objective_socket_system").num_closed_sockets > filled_before
		end, DELIVERY_TIMEOUT, "the item to be counted")

		if not t.expect(counted, "item %d wasn't counted", i) then
			return false
		end
	end

	return true
end

-- Stands in for the game mode manager's complete_level on the object itself, since the mod hooks it for the achievements
-- and a mod may hook a function only once. The stand-in does what the game's does except winning the game: it sends the
-- end areas their lua_level_completed_triggered event, once. Then it turns the end areas off, which stops the countdown,
-- and notes the time. Everything is put back after the scenario. Returns the list of completion times.
local function note_completions(t)
	local completions = {}

	t.on_main_thread(function ()
		Managers.state.game_mode.complete_level = function ()
			completions[#completions + 1] = game_time()

			if #completions == 1 then
				level_game_mode():trigger_end_level_area_events()
			end

			table.clear(level_game_mode()._end_level_areas)
		end
	end)

	t.after(function ()
		Managers.state.game_mode.complete_level = nil
		table.clear(level_game_mode()._end_level_areas)
	end)

	return completions
end

-- Waits until the level's flow has turned an end area on. Returns the unit it belongs to, or nil.
local function wait_for_end_area(t, seconds)
	t.wait_until(function ()
		return next(level_game_mode()._end_level_areas) ~= nil
	end, seconds, "an end area")

	return t.on_main_thread(function ()
		return (next(level_game_mode()._end_level_areas))
	end)
end

-- Whether every player is in an end area. The game reads the players' stored positions, which are stale while the tests
-- run, so Dev Tools makes them valid for the call.
local function players_are_in_end_area()
	local inside

	get_mod("dev_tools").utils.with_valid_positions(function ()
		inside = level_game_mode():update_end_level_areas()
	end)

	return inside
end

-- The middle of a unit's end area
local function middle_of_end_area(t, unit)
	return t.on_main_thread(function ()
		local area = level_game_mode()._end_level_areas[unit]
		local node = Unit.node(unit, area.object)
		local middle = Unit.world_position(unit, node) + Quaternion.rotate(Unit.world_rotation(unit, node), area.offset:unbox())

		return { Vector3.x(middle), Vector3.y(middle), Vector3.z(middle) }
	end)
end

-- Waits for the level to complete, and checks it came the countdown after the time
local function expect_completion_after_countdown(t, completions, since)
	local countdown = EndZoneSettings.end_zone_timer

	t.wait_until(function ()
		return #completions > 0
	end, countdown + 2, "the level's completion")

	if not t.expect(#completions > 0, "the level didn't complete") then
		return false
	end

	local took = completions[1] - since

	t.log("the level completed %.2f s after the countdown started", took)
	t.expect(math.abs(took - countdown) <= COUNTDOWN_MARGIN, "the level completed after %.2f s instead of %.1f s", took,
		countdown)

	return true
end

-- Where the player stands in the coach: the node its end area is around, just above the floor
local function inside_coach(t, coach)
	return t.on_main_thread(function ()
		local position = Unit.world_position(coach, Unit.node(coach, "c_trigger_volume"))

		return { Vector3.x(position), Vector3.y(position), Vector3.z(position) }
	end)
end

-- Closes or opens the coach's door, as the door interaction does, and waits until the coach's flow takes the door again
local function use_door(t, coach)
	t.on_main_thread(function ()
		Unit.flow_event(coach, DOOR_EVENT)
	end)
	t.wait(DOOR_WAIT)
end

-- Closes the door with the player inside, and returns when the end area turned on, or nil if it didn't
local function close_with_player_inside(t, coach)
	move_player_to(t, inside_coach(t, coach))
	t.wait(0.5)
	t.on_main_thread(function ()
		Unit.flow_event(coach, DOOR_EVENT)
	end)

	return wait_for_end_area(t, 2) and game_time() or nil
end

-- Finds the coach, and notes the level's completions from now on
local function at_the_coach(t)
	local coach = endings.find_unit(t, COACH_UNIT)

	if not coach then
		t.skip("the level has no end coach")
	end

	return coach, note_completions(t)
end

-- Checks that closing the coach's door with the player inside completes the level after the countdown, and ends the
-- escape's mission. start_escape(t, coach) has the level's flow start that mission, and returns false if it couldn't.
function endings.coach_completes_level(start_escape)
	return function (t)
		local start = { t.position() }
		local coach, completions = at_the_coach(t)

		if start_escape(t, coach) == false or not endings.expect_mission_starts(t, COACH_MISSION) then
			return
		end

		local closed_at = close_with_player_inside(t, coach)

		if not t.expect(closed_at, "closing the door with the player inside didn't turn the end area on") then
			return
		end

		if expect_completion_after_countdown(t, completions, closed_at) then
			t.wait(1)
			t.expect(#completions == 1, "the level completed %d times", #completions)

			local still_running = t.on_main_thread(function ()
				return Managers.state.entity:system("mission_system").active_missions[COACH_MISSION] ~= nil
			end)

			t.expect(not still_running, "the coach's flow didn't end %s", COACH_MISSION)
		end

		use_door(t, coach)
		move_player_to(t, start)
	end
end

-- Checks that leaving the closed coach stops the countdown, and going back in starts it over
function endings.leaving_coach_starts_over(t)
	local start = { t.position() }
	local coach, completions = at_the_coach(t)
	local closed_at = close_with_player_inside(t, coach)

	if not t.expect(closed_at, "closing the door with the player inside didn't turn the end area on") then
		return
	end

	t.wait(2)
	move_player_to(t, start)
	t.wait(2)
	t.expect(#completions == 0, "the level completed while the player was out of the coach")

	move_player_to(t, inside_coach(t, coach))

	expect_completion_after_countdown(t, completions, game_time())

	use_door(t, coach)
	move_player_to(t, start)
end

-- Checks that the level completes after the countdown once the player is on the boat. start_escape(t) has the level's flow
-- start the escape, and returns false if it couldn't. The flow then has to turn the boat's end area on within the
-- seconds.
function endings.boat_completes_level(start_escape, seconds)
	return function (t)
		local start = { t.position() }
		local completions = note_completions(t)

		if start_escape(t) == false then
			return
		end

		local boat = wait_for_end_area(t, seconds)

		if not t.expect(boat, "the boat's end area didn't turn on") then
			return
		end

		move_player_to(t, middle_of_end_area(t, boat))

		local inside = t.wait_until(players_are_in_end_area, ENTER_TIMEOUT, "the player to be in the end area")

		if t.expect(inside, "the player isn't in the end area on the boat") and
			expect_completion_after_countdown(t, completions, game_time()) then
			t.wait(1)
			t.expect(#completions == 1, "the level completed %d times", #completions)
		end

		move_player_to(t, start)
	end
end

return endings
