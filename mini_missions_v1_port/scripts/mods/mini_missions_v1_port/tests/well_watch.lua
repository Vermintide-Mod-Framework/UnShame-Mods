-- Well Watch's tests: rats keep attacking a well, the hidden spawners are on the navmesh, enemies from the event's spawners
-- and the event's waves reach the players, and the end coach completes the level. It is a suite of the Developer Tools mod's test runner (dev_tools), which the mod adds it to when that mod
-- is loaded. Run it with /test well_watch.
--
-- For the well attacks, slave rats are spawned around the well nearest to the player and pick their targets as the game's rats do. They are the
-- rats that attack wells: clan rats leave wells alone (their breed's perception_exceptions), in Vermintide 1 too. The test counts
-- each rat's hits on the well. Every few seconds it logs, for each rat, what its next attack needs: its target, whether
-- it sees the target, whether it has a slot at it, its attack cooldown and how far away the target is.

-- The Developer Tools' runner, which the suite is added to
local runner

-- How long the rats are watched
local WATCH_TIME = 30 -- seconds
-- How often each rat's state is logged
local LOG_EVERY = 2 -- seconds
-- How far from the well the rats are spawned
local SPAWN_DISTANCE = 5 -- m
-- A rat that has hit the well should hit it at least this many times while it is watched
local MIN_HITS = 3

-- The standing well nearest to the player
local function find_well(t)
	return t.on_main_thread(function ()
		local player_position = Unit.local_position(Managers.player:local_player().player_unit, 0)
		local aggro_system = Managers.state.entity:system("aggro_system")
		local nearest, nearest_distance

		for _, units in pairs(aggro_system.aggroable_units) do
			for unit in pairs(units) do
				if HEALTH_ALIVE[unit] and Unit.get_data(unit, "target_type") == "poison_well" then
					local distance = Vector3.distance(Unit.world_position(unit, 0), player_position)

					if not nearest or distance < nearest_distance then
						nearest = unit
						nearest_distance = distance
					end
				end
			end
		end

		return nearest
	end)
end

-- Places on the navmesh around the well, as { x, y, z }
local function places_around(t, well, count)
	return t.on_main_thread(function ()
		local nav_world = Managers.state.entity:system("ai_system"):nav_world()
		local center = Unit.world_position(well, 0)
		local places = {}

		for _ = 1, count do
			local position = ConflictUtils.get_spawn_pos_on_circle(nav_world, center, SPAWN_DISTANCE, 2, 20)

			if position then
				places[#places + 1] = { Vector3.x(position), Vector3.y(position), Vector3.z(position) }
			end
		end

		return places
	end)
end

local function yes_no(value)
	return value and "yes" or "no"
end

-- A line for each rat: what it is doing and what its next attack needs
local function rat_lines(well, rats, hits)
	local t = Managers.time:time("game")
	local player = Managers.player:local_player().player_unit
	local slot_extension = ScriptUnit.has_extension(well, "ai_slot_system")
	local ai_slot_system = Managers.state.entity:system("ai_slot_system")
	local lines = {}

	if slot_extension then
		lines[1] = string.format("well: %d slots taken, %d blocked", slot_extension.num_occupied_slots,
			ai_slot_system:disabled_slots_count(well))
	end

	for i, rat in ipairs(rats) do
		local blackboard = HEALTH_ALIVE[rat] and BLACKBOARDS[rat]

		if blackboard then
			local target = blackboard.target_unit
			local target_name = target == well and "well" or target == player and "player" or target and "other" or "none"
			local cooldown = blackboard.is_in_attack_cooldown and blackboard.attack_cooldown_at - t or 0
			local node = blackboard.active_node and blackboard.active_node.name or "-"

			lines[#lines + 1] = string.format(
				"rat %d: target %s, %s, sees it %s, slot %s, cooldown %.1f s, %.1f m away, %.1f m up, %.1f m to its spot, %d swings, %d hits",
				i, target_name, node, yes_no(blackboard.has_line_of_sight), yes_no(blackboard.have_slot == 1), cooldown,
				math.sqrt(blackboard.target_dist_xy_sq or math.huge), blackboard.target_dist_z_abs or math.huge,
				blackboard.destination_dist or 0, blackboard.attacks_done or 0, hits[rat])
		else
			lines[#lines + 1] = string.format("rat %d: dead, %d hits", i, hits[rat])
		end
	end

	return lines
end

-- Spawns that many rats of the breed around the well, lets them pick their targets, and checks that each rat that hits the
-- well keeps hitting it
local function keeps_attacking(breed_name, count)
	return function (t)
		local well = find_well(t)

		if not well then
			t.skip("there is no well standing")
		end

		local rats = {}
		local hits = {}

		for _, place in ipairs(places_around(t, well, count)) do
			local rat = t.spawn_at(breed_name, place[1], place[2], place[3])

			if rat then
				rats[#rats + 1] = rat
				hits[rat] = 0
			end
		end

		if not t.expect(#rats == count, "%d of %d rats spawned", #rats, count) then
			return
		end

		-- Each hit on the well is counted for the rat that made it. The well is kept unhurt, so it stands the whole time.
		runner.frame_watchers[#runner.frame_watchers + 1] = function ()
			local health_extension = Unit.alive(well) and ScriptUnit.has_extension(well, "health_system")

			if not health_extension then
				return
			end

			local damages, length = health_extension:recent_damages()

			for i = 1, length or 0, DamageDataIndex.STRIDE do
				local attacker = damages[i + DamageDataIndex.ATTACKER - 1]

				if hits[attacker] then
					hits[attacker] = hits[attacker] + 1
				end
			end

			health_extension:set_current_damage(0)
		end

		t.on_main_thread(function ()
			for _, rat in ipairs(rats) do
				runner.provoke(rat)
			end
		end)

		for elapsed = LOG_EVERY, WATCH_TIME, LOG_EVERY do
			t.wait(LOG_EVERY)
			t.log("after %d s:", elapsed)

			for _, line in ipairs(t.on_main_thread(function ()
				return rat_lines(well, rats, hits)
			end)) do
				t.log("  %s", line)
			end
		end

		local total = 0

		for i, rat in ipairs(rats) do
			total = total + hits[rat]

			if hits[rat] > 0 then
				t.expect(hits[rat] >= MIN_HITS, "rat %d hit the well %d times in %d s", i, hits[rat], WATCH_TIME)
			end
		end

		t.expect(total > 0, "no rat hit the well")
	end
end

-- The ambush spawners, which elite squads and Chaos waves come from, and the ones the rat waves come from
local AMBUSH_SPAWNERS = { "courtyard_a_ambush", "courtyard_b_ambush" }
local RAT_SPAWNERS = { "courtyard_vermin", "courtyard_a", "courtyard_b", "courtyard_c" }
-- How long an enemy has to reach the player, and how near counts as reached. An enemy stops some way off to attack, and others
-- crowd it. Slave rats go for the wells instead, so near a well counts too.
local REACH_TIME = 60 -- seconds
local REACH_DISTANCE = 7 -- m
-- How far above and below a spawner the game looks for the navmesh when an enemy appears there without a spawn animation
-- (BTSpawningAction.run): on it within this, the enemy stands there; below it within the fall distance, it falls there; with
-- none, it is killed.
local ON_NAVMESH_DISTANCE = 0.5 -- m
local FALL_DISTANCE = 20 -- m

-- Puts the player on the navmesh between the wells, where players defend them. Far from all players, the game removes enemies.
-- Returns where the wells are, as { x, y, z } each.
local function stand_between_wells(t)
	local wells = t.on_main_thread(function ()
		local aggro_system = Managers.state.entity:system("aggro_system")
		local sum = Vector3.zero()
		local list = {}

		for _, units in pairs(aggro_system.aggroable_units) do
			for unit in pairs(units) do
				if Unit.get_data(unit, "target_type") == "poison_well" then
					local position = Unit.world_position(unit, 0)

					sum = sum + position
					list[#list + 1] = { Vector3.x(position), Vector3.y(position), Vector3.z(position) }
				end
			end
		end

		if #list == 0 then
			return nil
		end

		local nav_world = Managers.state.entity:system("ai_system"):nav_world()
		local spot = ConflictUtils.get_spawn_pos_on_circle(nav_world, sum * (1 / #list), 2, 2, 20)

		if not spot then
			return nil
		end

		runner.move_player(Managers.player:local_player().player_unit, spot)

		return list
	end)

	if not wells then
		t.skip("no place on the navmesh between the wells")
	end

	t.wait(1)

	return wells
end

-- An enemy of the breed comes out of each spawner of each id at once, as an event horde's would, and has to get near the
-- player or a well in time. Where each one got to is logged with its spawner.
local function enemies_reach_player(breed_name, ids)
	return function (t)
		local wells = stand_between_wells(t)

		local enemies = t.on_main_thread(function ()
			local spawner_system = Managers.state.entity:system("spawner_system")
			local side_id = Managers.state.conflict.default_enemy_side_id
			local list = {}

			for _, id in ipairs(ids) do
				for _, spawner in ipairs(spawner_system._id_lookup[id] or {}) do
					local position = Unit.world_position(spawner, 0)
					local entry = {
						id = id,
						name = string.format("%s at (%.1f, %.1f, %.1f)", id, Vector3.x(position), Vector3.y(position), Vector3.z(position)),
					}

					local extension = ScriptUnit.extension(spawner, "spawner_system")

					spawner_system._active_spawners[spawner] = extension
					extension:on_activate({ breed_name }, side_id, nil, {
						spawned_func = function (unit)
							entry.unit = unit
						end,
					})
					list[#list + 1] = entry
				end
			end

			return list
		end)

		local reached = {}
		local nearest = {}

		t.watch(REACH_TIME, function ()
			local player_position = Unit.local_position(Managers.player:local_player().player_unit, 0)

			for _, entry in ipairs(enemies) do
				local unit = entry.unit

				if unit and HEALTH_ALIVE[unit] then
					local position = Unit.local_position(unit, 0)
					local distance = Vector3.distance(position, player_position)

					for _, well in ipairs(wells) do
						distance = math.min(distance, Vector3.distance(position, Vector3(well[1], well[2], well[3])))
					end

					nearest[entry] = math.min(nearest[entry] or math.huge, distance)
					reached[entry] = reached[entry] or distance < REACH_DISTANCE
				end
			end
		end)

		for _, entry in ipairs(enemies) do
			local unit = entry.unit
			local where = unit and t.on_main_thread(function ()
				if Unit.alive(unit) then
					local position = Unit.local_position(unit, 0)

					return { Vector3.x(position), Vector3.y(position), Vector3.z(position) }
				end
			end)
			local state = not unit and "never spawned"
				or reached[entry] and "reached the player"
				or where and string.format("didn't reach the player: nearest %.1f m, now at (%.1f, %.1f, %.1f)", nearest[entry] or -1,
					where[1], where[2], where[3])
				or string.format("didn't reach the player: nearest %.1f m, then died", nearest[entry] or -1)

			t.log("%s: %s", entry.name, state)

			t.expect(reached[entry], "the %s from %s didn't reach the player", breed_name, entry.name)

			if unit then
				t.remove(unit)
			end
		end

		t.expect(#enemies > 0, "no spawners with ids %s", table.concat(ids, ", "))
	end
end

-- How long a wave's enemies have to reach the player
local WAVE_TIME = 90 -- seconds

local function vector_text(position)
	return string.format("(%.1f, %.1f, %.1f)", position[1], position[2], position[3])
end

local function as_table(position)
	return { Vector3.x(position), Vector3.y(position), Vector3.z(position) }
end

-- Starts a few of the event's waves at once, as the event starts each one: from 2 spawners picked at random among the ids. Each
-- enemy has to get near the player or a well in time, and is taken away when it does, as if the players killed it. For each enemy
-- that doesn't, it logs where it came from, where it is, and what it is doing.
local function waves_reach_player(composition_type, ids, waves)
	return function (t)
		local wells = stand_between_wells(t)
		local enemies = {}

		local started = t.on_main_thread(function ()
			local conflict = Managers.state.conflict
			local now = Managers.time:time("game")

			for _ = 1, waves do
				local optional_data = {
					spawned_func = function (unit, breed)
						enemies[#enemies + 1] = {
							unit = unit,
							breed_name = breed.name,
							spawned_at = Managers.time:time("game"),
							from = as_table(Unit.local_position(unit, 0)),
						}
					end,
				}

				conflict.horde_spawner:execute_event_horde(now, ids, conflict.default_enemy_side_id, composition_type, 2, false, nil,
					nil, nil, nil, nil, optional_data)
			end

			return now
		end)

		-- Until every enemy that spawned has reached the player or is gone, with none spawned for the last 5 s
		t.wait_until(function ()
			local now = Managers.time:time("game")
			local player = Managers.player:local_player().player_unit
			local player_position = Unit.local_position(player, 0)
			local waiting = #enemies == 0
			local last_spawn = started

			for _, enemy in ipairs(enemies) do
				local unit = enemy.unit

				last_spawn = math.max(last_spawn, enemy.spawned_at)

				if not enemy.reached_after and HEALTH_ALIVE[unit] then
					local position = Unit.local_position(unit, 0)
					local distance = Vector3.distance(position, player_position)

					for _, well in ipairs(wells) do
						distance = math.min(distance, Vector3.distance(position, Vector3(well[1], well[2], well[3])))
					end

					enemy.last_seen = as_table(position)
					enemy.nearest = math.min(enemy.nearest or math.huge, distance)

					if distance < REACH_DISTANCE then
						enemy.reached_after = now - enemy.spawned_at

						Managers.state.conflict:destroy_unit(unit, BLACKBOARDS[unit], "test")
					else
						local blackboard = BLACKBOARDS[unit]
						local target = blackboard.target_unit

						enemy.doing = string.format("%s, target %s, %s", blackboard.active_node and blackboard.active_node.name or "-",
							target == player and "player" or target and "other" or "none",
							blackboard.no_path_found and "no path" or "has a path")
						waiting = true
					end
				end
			end

			return not waiting and now - last_spawn > 5
		end, WAVE_TIME, "the waves' enemies")

		if not t.expect(#enemies > 0, "no enemies spawned") then
			return
		end

		local reached = 0
		local slowest = 0

		for _, enemy in ipairs(enemies) do
			if enemy.reached_after then
				reached = reached + 1
				slowest = math.max(slowest, enemy.reached_after)
			else
				local alive = t.on_main_thread(function ()
					return HEALTH_ALIVE[enemy.unit] and true or false
				end)
				local state = alive and string.format("now at %s, %s", vector_text(enemy.last_seen), enemy.doing)
					or string.format("gone, last seen at %s", enemy.last_seen and vector_text(enemy.last_seen) or "its spawner")

				t.log("%s from %s didn't reach the player: nearest %.1f m, %s", enemy.breed_name, vector_text(enemy.from),
					enemy.nearest or -1, state)
				t.expect(false, "the %s from %s didn't reach the player", enemy.breed_name, vector_text(enemy.from))
			end
		end

		t.log("%d of %d enemies reached the player, the slowest after %.0f s", reached, #enemies, slowest)
	end
end

-- Each hidden spawner has the navmesh where it puts enemies. Specials that find no hidden place on the navmesh appear at a
-- hidden spawner instead, whatever its id, and the hordes' enemies without a spawn animation appear at one too.
local function hidden_spawners_on_navmesh(t)
	local results = t.on_main_thread(function ()
		local spawner_system = Managers.state.entity:system("spawner_system")
		local nav_world = Managers.state.entity:system("ai_system"):nav_world()
		local list = {}

		for spawner in pairs(spawner_system:hidden_spawners_lookup()) do
			local position = Unit.local_position(spawner, 0)
			local on_mesh = GwNavQueries.triangle_from_position(nav_world, position, ON_NAVMESH_DISTANCE, ON_NAVMESH_DISTANCE)
			local below, altitude = GwNavQueries.triangle_from_position(nav_world, position, 0, FALL_DISTANCE)

			-- The nearest place on the navmesh, for moving the spawner there
			local nearest = not on_mesh and GwNavQueries.inside_position_from_outside_position(nav_world, position, 3, 3, 5, 0.3)

			list[#list + 1] = {
				name = string.format("%s at (%.2f, %.2f, %.2f)", Unit.get_data(spawner, "terror_event_id") or "?", Vector3.x(position),
					Vector3.y(position), Vector3.z(position)),
				on_mesh = on_mesh,
				fall = below and Vector3.z(position) - altitude,
				nearest = nearest and string.format("(%.2f, %.2f, %.2f)", Vector3.x(nearest), Vector3.y(nearest), Vector3.z(nearest)),
			}
		end

		return list
	end)

	for _, spawner in ipairs(results) do
		if not spawner.on_mesh then
			t.log("%s: %s; nearest navmesh %s", spawner.name, spawner.fall and string.format("no navmesh, enemies fall %.1f m", spawner.fall)
				or "no navmesh below, enemies are killed", spawner.nearest or "not within 5 m")
		end

		t.expect(spawner.on_mesh, "the hidden spawner %s is off the navmesh", spawner.name)
	end

	t.expect(#results > 0, "no hidden spawners")
end

-- The end coach. Its flow turns its end area on when its door is closed, around the node c_trigger_volume. Custom Missions
-- completes the level once every player has been in the end area for the portal end zones' countdown.
local COACH_UNIT = "levels/mini_missions_v1_port/units/prop_armoured_coach_01_enterable"
local END_AREA_NODE = "c_trigger_volume"
-- The flow event the door interaction sends the coach, which closes an open door and opens a closed one
local DOOR_EVENT = "lua_interaction_stopped_door_SUCCESS"
-- How long the coach's flow ignores the door after it moves
local DOOR_WAIT = 2 -- seconds
-- How far the level's completion may be from the countdown's end
local COUNTDOWN_MARGIN = 0.5 -- seconds
-- The missions the coach's "Level Finished" flow ends. The level flow starts them through their mission units, whose flow
-- ends a mission only once it was started with the unit: escape_wagon on the level event open_gate, which the gate opening
-- sends at the end of the event, and well_watch_keep_wells_alive when the round starts.
local ESCAPE_MISSIONS = { "escape_wagon", "well_watch_keep_wells_alive" }
local ESCAPE_EVENT = "open_gate"

local function game_time()
	return Managers.time:time("game")
end

-- Sets up a scenario at the closed coach: finds the coach, sends the level the event that starts escape_wagon, and stands in
-- for the game mode manager's complete_level on the object itself. Mini-Missions hooks it for the achievements, and a mod
-- may hook a function only once. The stand-in does what the game's does except winning the game: it sends the end areas
-- their lua_level_completed_triggered event, once. Then it turns the coach's end area off, which stops the countdown, and
-- notes the time. Everything is put back after the scenario. Returns the coach and the list of completion times.
local function at_the_coach(t)
	local completions = {}
	local coach = t.on_main_thread(function ()
		local level = LevelHelper:current_level(Managers.world:world("level_world"))

		for _, unit in ipairs(Level.units(level)) do
			if Unit.is_a(unit, COACH_UNIT) then
				return unit
			end
		end
	end)

	if not coach then
		t.skip("the level has no end coach")
	end

	t.on_main_thread(function ()
		if not Managers.state.entity:system("mission_system").active_missions.escape_wagon then
			LevelHelper:flow_event(Managers.world:world("level_world"), ESCAPE_EVENT)
		end

		local game_mode_manager = Managers.state.game_mode

		game_mode_manager.complete_level = function (self)
			completions[#completions + 1] = game_time()

			if #completions == 1 then
				self._game_mode:trigger_end_level_area_events()
			end

			self._game_mode:disable_end_level_area(coach)
		end
	end)

	t.after(function ()
		Managers.state.game_mode.complete_level = nil
		Managers.state.game_mode._game_mode:disable_end_level_area(coach)
	end)

	return coach, completions
end

-- Where the coach's end area is: the node it is around. Players stand on the coach's floor just below it.
local function inside_coach(t, coach)
	return t.on_main_thread(function ()
		return as_table(Unit.world_position(coach, Unit.node(coach, END_AREA_NODE)))
	end)
end

local function move_player_to(t, place)
	t.on_main_thread(function ()
		runner.move_player(Managers.player:local_player().player_unit, Vector3(place[1], place[2], place[3]))
	end)
end

-- Closes or opens the coach's door, as the door interaction does, and waits until the coach's flow takes the door again
local function use_door(t, coach)
	t.on_main_thread(function ()
		Unit.flow_event(coach, DOOR_EVENT)
	end)
	t.wait(DOOR_WAIT)
end

local function running_escape_missions()
	local active_missions = Managers.state.entity:system("mission_system").active_missions
	local names = {}

	for _, mission_name in ipairs(ESCAPE_MISSIONS) do
		if active_missions[mission_name] then
			names[#names + 1] = mission_name
		end
	end

	return names
end

-- Closes the door with the player inside, and returns when the end area turned on, or nil if it didn't
local function close_with_player_inside(t, coach)
	move_player_to(t, inside_coach(t, coach))
	t.wait(0.5)
	t.on_main_thread(function ()
		Unit.flow_event(coach, DOOR_EVENT)
	end)

	local turned_on = t.wait_until(function ()
		return Managers.state.game_mode._game_mode._end_level_areas[coach] ~= nil
	end, 2, "the coach's end area")

	return turned_on and game_time() or nil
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

local function coach_completes_level(t)
	local start = { t.position() }
	local coach, completions = at_the_coach(t)

	-- Going into the coach starts the round if it hasn't started, and with it well_watch_keep_wells_alive
	move_player_to(t, inside_coach(t, coach))

	local missions_running = t.wait_until(function ()
		return #running_escape_missions() == #ESCAPE_MISSIONS
	end, 5, "the escape missions")

	if not t.expect(missions_running, "the level runs only these escape missions: %s",
		table.concat(t.on_main_thread(running_escape_missions), ", ")) then
		return
	end

	local closed_at = close_with_player_inside(t, coach)

	if not t.expect(closed_at, "closing the door with the player inside didn't turn the end area on") then
		return
	end

	if expect_completion_after_countdown(t, completions, closed_at) then
		t.wait(1)
		t.expect(#completions == 1, "the level completed %d times", #completions)

		local running = t.on_main_thread(running_escape_missions)

		t.expect(#running == 0, "the coach's flow didn't end %s", table.concat(running, ", "))
	end

	use_door(t, coach)
	move_player_to(t, start)
end

local function leaving_coach_starts_over(t)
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

-- Adds the suite to the Developer Tools' runner. The level is Well Watch by the key the game knows it by.
return function (test_runner, level_key)
	runner = test_runner

	runner.add_suite({
		name = "well_watch",
		level = level_key,
		-- (/test all leaves it out, so a run of the other mods' suites doesn't load this level)
		not_in_all = true,
		scenarios = {
			{
				name = "slave rats keep attacking a well",
				run = keeps_attacking("skaven_slave", 4),
			},
			{
				name = "a crowd of slave rats keeps attacking a well",
				run = keeps_attacking("skaven_slave", 12),
			},
			{
				name = "hidden spawners are on the navmesh",
				run = hidden_spawners_on_navmesh,
			},
			{
				name = "chaos warriors from the elite squads' spawners reach the player",
				run = enemies_reach_player("chaos_warrior", AMBUSH_SPAWNERS),
			},
			{
				name = "clan rats from the rat waves' spawners reach the player",
				run = enemies_reach_player("skaven_clan_rat", RAT_SPAWNERS),
			},
			{
				name = "slave rats from the rat waves' spawners reach the player or a well",
				run = enemies_reach_player("skaven_slave", RAT_SPAWNERS),
			},
			{
				name = "the event's rat waves reach the player",
				run = waves_reach_player("event_extra_spice_small", { "courtyard_vermin" }, 3),
			},
			{
				name = "the event's big rat waves reach the player",
				run = waves_reach_player("event_extra_spice_large", { "courtyard_vermin" }, 2),
			},
			{
				name = "the event's small chaos waves reach the player",
				run = waves_reach_player("event_small_chaos", AMBUSH_SPAWNERS, 2),
			},
			{
				name = "the event's medium chaos waves reach the player",
				run = waves_reach_player("event_medium_chaos", AMBUSH_SPAWNERS, 2),
			},
			{
				name = "closing the coach with the player inside completes the level after the countdown",
				run = coach_completes_level,
			},
			{
				name = "leaving the coach before the countdown ends starts it over",
				run = leaving_coach_starts_over,
			},
		},
	})
end
