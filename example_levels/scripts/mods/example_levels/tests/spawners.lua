-- Tests the spawners on Sealed Gates: the game doesn't kill enemies coming out of them, and a barrel taken from its
-- spawner brings enemies only the first time. Run it with /test sealed_gates.

-- BTSpawningAction.run looks this far above and below an enemy for the navmesh when the enemy finishes spawning
local ON_NAVMESH_DISTANCE = 0.5 -- m
-- If the navmesh isn't that close, the enemy falls, and the game looks this far below it for the navmesh to land on
local FALL_DISTANCE = 20 -- m
-- How long the spawned enemies are watched: long enough for a climb or a fall
local WATCH_TIME = 15 -- seconds

local function spawner_name(spawner)
	local position = Unit.local_position(spawner, 0)
	local id = Unit.get_data(spawner, "terror_event_id")

	return string.format("%s at (%.2f, %.2f, %.2f)", id ~= "" and id or "no id", Vector3.x(position), Vector3.y(position),
		Vector3.z(position))
end

-- Spawns the breed at each spawner that pick accepts. Fails for each enemy that never comes out or that the game kills.
local function enemies_survive_spawning(breed_name, pick)
	return function (t)
		local enemies = t.on_main_thread(function ()
			local spawner_system = Managers.state.entity:system("spawner_system")
			local side_id = Managers.state.conflict.default_enemy_side_id
			local spawners = {}
			local list = {}

			for _, spawner in ipairs(spawner_system._enabled_spawners) do
				spawners[spawner] = true
			end

			for spawner in pairs(spawner_system._disabled_spawners) do
				spawners[spawner] = true
			end

			for spawner in pairs(spawners) do
				if pick(spawner, spawner_system) then
					local entry = {
						name = spawner_name(spawner),
						hidden = Unit.get_data(spawner, "hidden") and true or false,
					}
					local extension = ScriptUnit.extension(spawner, "spawner_system")

					spawner_system._active_spawners[spawner] = extension
					extension:on_activate({ breed_name }, side_id, nil, {
						spawned_func = function (unit)
							entry.unit = unit

							-- The game removes enemies far from every player
							local blackboard = BLACKBOARDS[unit]

							if blackboard then
								blackboard.far_off_despawn_immunity = true
							end
						end,
					})
					list[#list + 1] = entry
				end
			end

			return list
		end)

		local killed = {}
		local nav_world = t.on_main_thread(function ()
			return Managers.state.entity:system("ai_system"):nav_world()
		end)

		t.watch(WATCH_TIME, function ()
			for _, entry in ipairs(enemies) do
				local unit = entry.unit

				if unit and not killed[entry] and Unit.alive(unit) then
					-- Keeps the last damage the enemy took, to log what killed it
					local health_extension = ScriptUnit.has_extension(unit, "health_system")
					local damages, length

					if health_extension and health_extension.recent_damages then
						damages, length = health_extension:recent_damages()
					end

					for i = 1, length or 0, DamageDataIndex.STRIDE do
						entry.damage_type = damages[i + DamageDataIndex.DAMAGE_TYPE - 1]
						entry.damage_source = damages[i + DamageDataIndex.DAMAGE_SOURCE_NAME - 1]
					end

					if not HEALTH_ALIVE[unit] then
						local position = Unit.local_position(unit, 0)
						local on_mesh = GwNavQueries.triangle_from_position(nav_world, position, ON_NAVMESH_DISTANCE, ON_NAVMESH_DISTANCE)
						local below, altitude = GwNavQueries.triangle_from_position(nav_world, position, 0, FALL_DISTANCE)

						killed[entry] = string.format("%s by %s, died at (%.2f, %.2f, %.2f), %s", tostring(entry.damage_type),
							tostring(entry.damage_source), Vector3.x(position), Vector3.y(position), Vector3.z(position),
							on_mesh and "on the navmesh" or below and string.format("navmesh %.1f m below", Vector3.z(position) - altitude)
							or "no navmesh within 20 m below")
					end
				end
			end
		end)

		local failed = 0

		for _, entry in ipairs(enemies) do
			local unit = entry.unit
			local kind = entry.hidden and "hidden" or "animated"

			if not unit then
				failed = failed + 1
				t.log("%s (%s): never came out", entry.name, kind)
				t.expect(false, "no %s came out of %s", breed_name, entry.name)
			elseif killed[entry] then
				failed = failed + 1
				t.log("%s (%s): killed, %s", entry.name, kind, killed[entry])
				t.expect(false, "the %s from %s was killed", breed_name, entry.name)
			end

			if unit then
				t.remove(unit)
			end
		end

		t.log("%d of %d spawners: the %s lived", #enemies - failed, #enemies, breed_name)
		t.expect(#enemies > 0, "no spawners")
	end
end

local function any_spawner()
	return true
end

-- The hidden spawners, which elites and specials come out of
local function hidden_spawner(spawner, spawner_system)
	return spawner_system:hidden_spawners_lookup()[spawner]
end

-- Returns a barrel that is still in its spawner, as the spawner's extension and the barrel's id in it.
local function barrel_in_spawner()
	local limited_item_system = Managers.state.entity:system("limited_item_track_system")

	for _, spawner in pairs(limited_item_system.spawners) do
		for id, item in pairs(spawner.items) do
			if type(item) ~= "boolean" and Unit.alive(item) then
				return spawner, id
			end
		end
	end
end

-- How far from a barrel the player stands to pick it up. The game reaches things up to 2.5 m from the camera.
local PICKUP_DISTANCE = 1.2 -- m
-- How high above its origin the player looks at a barrel
local BARREL_MIDDLE_HEIGHT = 0.4 -- m
-- The enemies of the terror events that barrel_pickup picks from: barrel_berzerkers and barrel_fanatics
local BARREL_EVENT_BREEDS = { "chaos_berzerker", "chaos_fanatic" }
-- How long the test waits for the enemies of a barrel pickup to come, and watches that none come after the second
local ENEMY_WAIT = 30 -- seconds

local function barrel_event_enemies()
	local count = 0

	for _, breed_name in ipairs(BARREL_EVENT_BREEDS) do
		count = count + (Managers.state.conflict:count_units_by_breed(breed_name) or 0)
	end

	return count
end

-- Puts the player next to the barrel that barrel() returns, looking at it, where the game offers to pick it up. It
-- tries eight places around the barrel and returns whether one worked. The barrel is read on the main thread, where
-- the engine's calls take it.
local function stand_by(t, runner, barrel)
	for i = 0, 7 do
		local placed = t.on_main_thread(function ()
			local nav_world = Managers.state.entity:system("ai_system"):nav_world()
			local center = Unit.world_position(barrel(), 0)
			local angle = i * math.pi / 4
			local position = center + Vector3(math.cos(angle), math.sin(angle), 0) * PICKUP_DISTANCE
			local on_navmesh, altitude = GwNavQueries.triangle_from_position(nav_world, position, 1, 1)

			if not on_navmesh then
				return nil
			end

			position = Vector3(Vector3.x(position), Vector3.y(position), altitude)

			local to_barrel = center - position

			runner.move_player(t.unit(), position, math.deg(math.atan2(-Vector3.x(to_barrel), Vector3.y(to_barrel))))

			return { Vector3.x(center), Vector3.y(center), Vector3.z(center) + BARREL_MIDDLE_HEIGHT }
		end)

		if placed then
			t.wait(0.3)
			t.aim_at_point(unpack(placed))

			local offered = t.on_main_thread(function ()
				local can_interact, _, _, unit = ScriptUnit.extension(t.unit(), "interactor_system"):can_interact()

				return can_interact and unit == barrel()
			end)

			if offered then
				return true
			end
		end
	end

	return false
end

-- Picks up the barrel the player looks at, as a player does: presses interact and holds it until the barrel is taken.
-- Returns whether it was taken.
local function pick_up(t, taken)
	t.set_input("interacting", true)
	t.tap("interact")

	local done = t.wait_until(taken, 5, "the barrel picked up")

	t.set_input("interacting", nil)

	return done
end

-- The character takes a barrel from its spawner, throws it down and picks it up again. The first pickup starts
-- barrel_pickup, which brings berzerkers or fanatics. The second one starts nothing.
local function barrel_brings_enemies_once(runner)
	return function (t)
		-- The barrels come out once a player reaches a gate, and its volume sends gate_investigated. It is sent while
		-- terror events are still off, so the gate's own events don't run.
		t.on_main_thread(function ()
			LevelHelper:flow_event(Managers.world:world("level_world"), "gate_investigated")
		end)

		local spawner, id

		if not t.wait_until(function ()
			spawner, id = barrel_in_spawner()

			return spawner ~= nil
		end, 10, "a barrel in a spawner") then
			t.expect(false, "no barrel came out of a spawner")

			return
		end

		-- The barrel events need terror events and hordes, which the test runner turns off.
		local terror_events_disabled = script_data.ai_terror_events_disabled
		local horde_spawning_disabled = script_data.ai_horde_spawning_disabled

		script_data.ai_terror_events_disabled = false
		script_data.ai_horde_spawning_disabled = false

		local barrel_events = 0
		local start_random_event = TerrorEventMixer.start_random_event

		TerrorEventMixer.start_random_event = function (event_chunk_name, ...)
			if event_chunk_name == "barrel_pickup" then
				barrel_events = barrel_events + 1
			end

			return start_random_event(event_chunk_name, ...)
		end

		t.after(function ()
			TerrorEventMixer.start_random_event = start_random_event
			script_data.ai_terror_events_disabled = terror_events_disabled
			script_data.ai_horde_spawning_disabled = horde_spawning_disabled
		end)

		local function taken()
			return spawner.items[id] == true
		end

		local function barrel()
			return spawner.items[id]
		end

		local enemies_before = t.on_main_thread(barrel_event_enemies)

		if not stand_by(t, runner, barrel) then
			t.expect(false, "the player can't reach the barrel")

			return
		end

		if not pick_up(t, taken) then
			t.expect(false, "the player didn't pick up the barrel")

			return
		end

		t.expect(barrel_events == 1, "the first pickup started barrel_pickup %d times", barrel_events)

		local enemies_came = t.wait_until(function ()
			return barrel_event_enemies() > enemies_before
		end, ENEMY_WAIT, "berzerkers or fanatics")

		t.expect(enemies_came, "no berzerkers or fanatics came after the first pickup")

		-- The carried barrel can only be thrown. It lands as a new barrel in the same slot of its spawner.
		t.look(-30, 0)
		t.press("action_one")

		local landed = t.wait_until(function ()
			local item = spawner.items[id]

			return item ~= nil and item ~= true and Unit.alive(item)
		end, 5, "the thrown barrel to land")

		if not landed then
			t.expect(false, "the thrown barrel isn't back in its spawner's slot")

			return
		end

		-- It rolls a little after it lands.
		t.wait(2)

		local enemies_after_first = t.on_main_thread(barrel_event_enemies)

		if not stand_by(t, runner, barrel) then
			t.expect(false, "the player can't reach the thrown barrel")

			return
		end

		if not pick_up(t, taken) then
			t.expect(false, "the player didn't pick up the thrown barrel")

			return
		end

		t.wait(ENEMY_WAIT)

		local enemies_after_second = t.on_main_thread(barrel_event_enemies)

		t.expect(barrel_events == 1, "picking up the thrown barrel started barrel_pickup again")
		t.expect(enemies_after_second <= enemies_after_first,
			"%d more berzerkers or fanatics came after picking up the thrown barrel",
			enemies_after_second - enemies_after_first)
		t.log("%d berzerkers or fanatics came after the first pickup, %d after the second",
			enemies_after_first - enemies_before, math.max(enemies_after_second - enemies_after_first, 0))
	end
end

-- Adds the suite to the Developer Tools test runner. level_key is the level's key in LevelSettings.
return function (runner, level_key)
	runner.add_suite({
		name = "sealed_gates",
		level = level_key,
		-- /test all skips this suite, so it doesn't load this level
		not_in_all = true,
		scenarios = {
			{
				name = "clan rats from every spawner aren't killed",
				run = enemies_survive_spawning("skaven_clan_rat", any_spawner),
			},
			{
				name = "chaos warriors from the hidden spawners aren't killed",
				run = enemies_survive_spawning("chaos_warrior", hidden_spawner),
			},
			{
				name = "a barrel from its spawner brings berzerkers or fanatics, not again after a drop",
				run = barrel_brings_enemies_once(runner),
			},
		},
	})
end
