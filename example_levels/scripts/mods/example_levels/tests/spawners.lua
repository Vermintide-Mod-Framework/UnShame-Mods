-- Tests the spawners on Sealed Gates: the game doesn't kill enemies coming out of them, and a barrel taken from its
-- spawner sends barrel_picked_up once. Run it with /test sealed_gates.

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

-- Takes a barrel as the game does when a player picks it up: marks it as taken, then removes it.
local function pick_up(barrel)
	ScriptUnit.extension(barrel, "limited_item_track_system"):mark_for_transformation()
	Managers.state.unit_spawner:mark_for_deletion(barrel)
end

-- Takes a barrel from its spawner, drops it and takes it again. A dropped barrel is a new unit with the same spawner
-- and id, so it is made with the spawner's own code and the taken barrel's id. Only the first pickup sends
-- barrel_picked_up.
local function barrel_picked_up_once(t)
	local sent = 0
	local flow_event = LevelHelper.flow_event

	LevelHelper.flow_event = function (self, world, event_name, ...)
		if event_name == "barrel_picked_up" then
			sent = sent + 1
		end

		return flow_event(self, world, event_name, ...)
	end

	t.after(function ()
		LevelHelper.flow_event = flow_event
	end)

	-- The barrels come out once a player reaches a gate, and its volume sends gate_investigated.
	t.on_main_thread(function ()
		flow_event(LevelHelper, Managers.world:world("level_world"), "gate_investigated")
	end)

	local spawner, id

	if not t.wait_until(function ()
		spawner, id = barrel_in_spawner()

		return spawner ~= nil
	end, 10, "a barrel in a spawner") then
		t.expect(false, "no barrel came out of a spawner")

		return
	end

	local function taken()
		return spawner.items[id] == true
	end

	t.on_main_thread(function ()
		pick_up(spawner.items[id])
	end)
	t.expect(t.wait_until(taken, 2, "the barrel taken"), "the barrel wasn't taken")
	t.expect(sent == 1, "barrel_picked_up was sent %d times for the first pickup", sent)

	local dropped = t.on_main_thread(function ()
		local spawn_func = LimitedItemTrackSpawnerTemplates[spawner.template_name].spawn_func
		local unit = spawn_func(spawner.world, spawner.unit, { id = id })

		return { unit = unit, in_slot = spawner.items[id] == unit }
	end)

	t.expect(dropped.in_slot, "the dropped barrel isn't in its spawner's slot")

	t.on_main_thread(function ()
		pick_up(dropped.unit)
	end)
	t.expect(t.wait_until(taken, 2, "the dropped barrel taken"), "the dropped barrel wasn't taken")
	t.expect(sent == 1, "barrel_picked_up was sent again for a dropped barrel")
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
				name = "a barrel sends barrel_picked_up when taken from its spawner, not after a drop",
				run = barrel_picked_up_once,
			},
		},
	})
end
