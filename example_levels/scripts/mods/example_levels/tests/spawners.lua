-- Tests the spawners on Sealed Gates: the game doesn't kill enemies coming out of them, a barrel taken from its spawner
-- brings enemies only the first time, and those enemies reach the player. Run it with /test sealed_gates.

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

-- How far from a barrel the player tries to stand to pick it up. The game reaches things up to 2.5 m from the camera
-- (INTERACT_RAY_DISTANCE).
local PICKUP_DISTANCES = { 1.2, 0.8, 1.6 } -- m
-- How far above and below a spot the navmesh is looked for
local NAVMESH_SEARCH_HEIGHT = 2 -- m
-- The terror events that barrel_pickup picks from, and their enemies
local BARREL_EVENTS = { barrel_berzerkers = true, barrel_plague_monks = true }
local BARREL_EVENT_BREEDS = { "chaos_berzerker", "skaven_plague_monk" }
-- How long the test waits for the enemies of a barrel pickup to come, and watches that none come after the second
local ENEMY_WAIT = 30 -- seconds
-- How near the player an enemy has to get, and how long a barrel event's enemies may take. Enemies stop some way off to
-- attack, and others crowd them.
local REACH_DISTANCE = 7 -- m
local REACH_TIMEOUT = 60 -- seconds
-- A barrel event is complete once none of its enemies has come out for this long
local LAST_SPAWN_WAIT = 5 -- seconds

local function barrel_event_enemies()
	local count = 0

	for _, breed_name in ipairs(BARREL_EVENT_BREEDS) do
		count = count + (Managers.state.conflict:count_units_by_breed(breed_name) or 0)
	end

	return count
end

-- Describes what the player's interaction ray hits, as the game casts it (GenericUnitInteractorExtension.update), and
-- what the game offers to interact with, for the log of a spot where the barrel isn't offered.
local function describe_aim(player, barrel)
	local first_person_extension = ScriptUnit.extension(player, "first_person_system")
	local physics_world = World.get_data(Managers.world:world("level_world"), "physics_world")
	local hits, hits_n = PhysicsWorld.immediate_raycast(physics_world, first_person_extension:current_position(),
		Quaternion.forward(first_person_extension:current_rotation()), INTERACT_RAY_DISTANCE, "all", "collision_filter",
		"filter_ray_interaction")
	local hit_names = {}

	for i = 1, hits_n or 0 do
		local actor = hits[i][4]
		local hit_unit = actor and Actor.unit(actor)

		hit_names[i] = string.format("%s at %.2f m", hit_unit == barrel and "the barrel" or hit_unit == player and "the player"
			or hit_unit and ScriptUnit.has_extension(hit_unit, "interactable_system") and "something interactable" or "the level",
			hits[i][2])
	end

	local can_interact, fail_reason, interaction_type, target = ScriptUnit.extension(player, "interactor_system"):can_interact()

	return string.format("the ray hits %s; the game offers %s (%s, %s, %s)", #hit_names > 0 and table.concat(hit_names, ", ")
		or "nothing", target == barrel and "the barrel" or target and "something else" or "nothing", tostring(can_interact),
		tostring(fail_reason), tostring(interaction_type))
end

-- Puts the player next to the barrel that barrel() returns, looking at the middle of it, where the game offers to pick
-- it up. It tries eight places around the barrel at each distance and returns whether one worked. The barrel is read on
-- the main thread, where the engine's calls take it.
local function stand_by(t, runner, barrel)
	for _, distance in ipairs(PICKUP_DISTANCES) do
		for i = 0, 7 do
			local placed = t.on_main_thread(function ()
				local nav_world = Managers.state.entity:system("ai_system"):nav_world()
				local pose = Unit.box(barrel())
				local middle = Matrix4x4.translation(pose)
				local angle = i * math.pi / 4
				local position = middle + Vector3(math.cos(angle), math.sin(angle), 0) * distance
				local on_navmesh, altitude = GwNavQueries.triangle_from_position(nav_world, position, NAVMESH_SEARCH_HEIGHT,
					NAVMESH_SEARCH_HEIGHT)

				if not on_navmesh then
					return nil
				end

				position = Vector3(Vector3.x(position), Vector3.y(position), altitude)

				local to_barrel = middle - position

				runner.move_player(t.unit(), position, math.deg(math.atan2(-Vector3.x(to_barrel), Vector3.y(to_barrel))))

				return { Vector3.x(middle), Vector3.y(middle), Vector3.z(middle) }
			end)

			if placed then
				t.wait(0.3)
				t.aim_at_point(unpack(placed))

				local offered = t.on_main_thread(function ()
					local player = t.unit()
					local can_interact, _, _, unit = ScriptUnit.extension(player, "interactor_system"):can_interact()

					return can_interact and unit == barrel() or describe_aim(player, barrel())
				end)

				if offered == true then
					return true
				end

				t.log("%.1f m away, spot %d: %s", distance, i + 1, offered)
			else
				t.log("%.1f m away, spot %d: no navmesh", distance, i + 1)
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

-- The test runner turns terror events and hordes off. This lets hordes back on, and of the terror events only the barrel
-- events, so the level's other events don't bring berzerkers too.
local function let_barrel_events_through(t)
	local horde_spawning_disabled = script_data.ai_horde_spawning_disabled
	local start_event = TerrorEventMixer.start_event

	script_data.ai_horde_spawning_disabled = false

	TerrorEventMixer.start_event = function (event_name, ...)
		if not BARREL_EVENTS[event_name] then
			return start_event(event_name, ...)
		end

		local terror_events_disabled = script_data.ai_terror_events_disabled

		script_data.ai_terror_events_disabled = false

		local result = start_event(event_name, ...)

		script_data.ai_terror_events_disabled = terror_events_disabled

		return result
	end

	t.after(function ()
		TerrorEventMixer.start_event = start_event
		script_data.ai_horde_spawning_disabled = horde_spawning_disabled
	end)
end

-- The character takes a barrel from its spawner, throws it down and picks it up again. The first pickup starts
-- barrel_pickup, which brings berzerkers or plague monks. The second one starts nothing.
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

		let_barrel_events_through(t)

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
		end, ENEMY_WAIT, "berzerkers or plague monks")

		t.expect(enemies_came, "no berzerkers or plague monks came after the first pickup")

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
			"%d more berzerkers or plague monks came after picking up the thrown barrel",
			enemies_after_second - enemies_after_first)
		t.log("%d berzerkers or plague monks came after the first pickup, %d after the second",
			enemies_after_first - enemies_before, math.max(enemies_after_second - enemies_after_first, 0))
	end
end

local function position_text(position)
	return string.format("(%.1f, %.1f, %.1f)", Vector3.x(position), Vector3.y(position), Vector3.z(position))
end

-- Starts both barrel events at each barrel spawner. Every enemy has to get near the player in time, and is taken away
-- when it does. For each one that doesn't, it logs where it came out, where it is and what it's doing.
local function barrel_enemies_reach_player(runner)
	return function (t)
		let_barrel_events_through(t)

		local conflict = Managers.state.conflict
		local spawners = t.on_main_thread(function ()
			local list = {}

			for spawner in pairs(Managers.state.entity:system("limited_item_track_system").spawners) do
				list[#list + 1] = spawner
			end

			return list
		end)

		t.expect(#spawners > 0, "no barrel spawners")

		for _, spawner in ipairs(spawners) do
			local enemies = {}
			local came = {}
			local last_spawn = 0
			local place = t.on_main_thread(function ()
				conflict:destroy_all_units()

				local position = Unit.world_position(spawner, 0)

				runner.move_player(t.unit(), position + Vector3(0, 0, 0.5))

				return position_text(position)
			end)

			t.wait(1)
			t.on_main_thread(function ()
				for event_name in pairs(BARREL_EVENTS) do
					conflict:start_terror_event(event_name)
				end
			end)

			t.wait_until(function ()
				local now = Managers.time:time("game")
				local player_position = Unit.local_position(t.unit(), 0)
				local waiting = false

				for _, breed_name in ipairs(BARREL_EVENT_BREEDS) do
					for unit in pairs(conflict:spawned_units_by_breed(breed_name)) do
						if not enemies[unit] then
							enemies[unit] = { breed_name = breed_name, from = position_text(Unit.local_position(unit, 0)) }
							came[breed_name] = true
							last_spawn = now
						end
					end

					waiting = waiting or not came[breed_name]
				end

				for unit, enemy in pairs(enemies) do
					if not enemy.reached and HEALTH_ALIVE[unit] then
						local position = Unit.local_position(unit, 0)
						local distance = Vector3.distance(position, player_position)
						local blackboard = BLACKBOARDS[unit]

						if distance < REACH_DISTANCE then
							enemy.reached = true

							conflict:destroy_unit(unit, blackboard, "test")
						else
							enemy.last_seen = string.format("%.1f m away at %s, %s, %s", distance, position_text(position),
								blackboard.active_node and blackboard.active_node.name or "doing nothing",
								blackboard.no_path_found and "no path" or "has a path")
							waiting = true
						end
					end
				end

				return not waiting and now - last_spawn > LAST_SPAWN_WAIT
			end, REACH_TIMEOUT, "the barrel events' enemies at " .. place)

			for _, breed_name in ipairs(BARREL_EVENT_BREEDS) do
				t.expect(came[breed_name], "no %s came to the barrel at %s", breed_name, place)
			end

			local reached, total = 0, 0

			for unit, enemy in pairs(enemies) do
				total = total + 1

				if enemy.reached then
					reached = reached + 1
				else
					t.expect(false, "the %s from %s didn't reach the player at %s: %s, last seen %s", enemy.breed_name, enemy.from,
						place, HEALTH_ALIVE[unit] and "alive" or "gone", enemy.last_seen or "where it came out")
				end
			end

			t.log("%d of %d enemies reached the player at %s", reached, total, place)
		end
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
				name = "a barrel from its spawner brings berzerkers or plague monks, not again after a drop",
				run = barrel_brings_enemies_once(runner),
			},
			{
				name = "the barrel berzerkers and plague monks reach the player",
				run = barrel_enemies_reach_player(runner),
			},
		},
	})
end
