-- Pre Release Test's spawner tests: enemies that come out of the level's spawners aren't killed by the game. It is a suite of
-- the Developer Tools mod's test runner (dev_tools), which the mod adds it to when that mod is loaded. Run it with
-- /test pre_release_test.

-- How far above and below a spawner the game looks for the navmesh when an enemy appears there without a spawn animation
-- (BTSpawningAction.run)
local ON_NAVMESH_DISTANCE = 0.5 -- m
local FALL_DISTANCE = 20 -- m
-- How long the spawned enemies are watched: long enough for a climb or a fall
local WATCH_TIME = 15 -- seconds

local function spawner_name(spawner)
	local position = Unit.local_position(spawner, 0)
	local id = Unit.get_data(spawner, "terror_event_id")

	return string.format("%s at (%.2f, %.2f, %.2f)", id ~= "" and id or "no id", Vector3.x(position), Vector3.y(position),
		Vector3.z(position))
end

-- An enemy of the breed comes out of each spawner the filter picks, with the spawner's own animation, or none for a hidden
-- one. An enemy the game kills while nobody is near it, or that never comes out, is a failure, logged with its spawner, the
-- damage that killed it and where it died.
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
					-- The damage it takes says what killed it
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

-- Adds the suite to the Developer Tools' runner, for the level by the key the game knows it by
return function (runner, level_key)
	runner.add_suite({
		name = "pre_release_test",
		level = level_key,
		-- /test all leaves it out, so a run of the other mods' suites doesn't load this level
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
		},
	})
end
