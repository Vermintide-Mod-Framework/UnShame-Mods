-- Waterfront's tests: the hidden spawners are on the navmesh, and enemies that come out of the level's spawners aren't killed by
-- the game for being off the navmesh. It is a suite of the Developer Tools mod's test runner (dev_tools), which the mod adds it
-- to when that mod is loaded. Run it with /test waterfront.

-- The Developer Tools' runner, which the suite is added to
local runner

-- How far above and below a spawner the game looks for the navmesh when an enemy appears there without a spawn animation
-- (BTSpawningAction.run): on it within this, the enemy stands there; below it within the fall distance, it falls there; with
-- none, it is killed.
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

-- Each hidden spawner has the navmesh where it puts enemies. Specials that find no hidden place on the navmesh appear at a
-- hidden spawner instead, whatever its id, and the waves' enemies that name no spawners and aren't rats appear at one too.
local function hidden_spawners_on_navmesh(t)
	local results = t.on_main_thread(function ()
		local spawner_system = Managers.state.entity:system("spawner_system")
		local nav_world = Managers.state.entity:system("ai_system"):nav_world()
		local list = {}

		for spawner in pairs(spawner_system:hidden_spawners_lookup()) do
			local position = Unit.local_position(spawner, 0)
			local on_mesh = GwNavQueries.triangle_from_position(nav_world, position, ON_NAVMESH_DISTANCE, ON_NAVMESH_DISTANCE)
			local below, altitude = GwNavQueries.triangle_from_position(nav_world, position, 0, FALL_DISTANCE)
			local nearest = not on_mesh and GwNavQueries.inside_position_from_outside_position(nav_world, position, 3, 3, 5, 0.3)

			list[#list + 1] = {
				name = spawner_name(spawner),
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

	t.log("%d hidden spawners", #results)
	t.expect(#results > 0, "no hidden spawners")
end

-- An enemy of the breed comes out of each spawner the filter picks, as a horde's would, with the spawner's own animation or
-- none for a hidden one. An enemy the game kills while nobody is near it, or that never comes out, is a failure, logged with
-- its spawner and the damage type of its death.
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

							-- The game removes enemies far from every player, and most spawners are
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
					-- The damage it takes, which says what killed it. The game's own kills (off the navmesh, kill volumes) are the
					-- enemy hurting itself, which its last_damage_data leaves out.
					local health_extension = ScriptUnit.has_extension(unit, "health_system")
					local damages, length

					if health_extension and health_extension.recent_damages then
						damages, length = health_extension:recent_damages()
					end

					for i = 1, length or 0, DamageDataIndex.STRIDE do
						entry.damage_type = damages[i + DamageDataIndex.DAMAGE_TYPE - 1]
						entry.damage_source = damages[i + DamageDataIndex.DAMAGE_SOURCE_NAME - 1]
					end

					local position = Unit.local_position(unit, 0)

					if HEALTH_ALIVE[unit] then
						entry.last_position = { Vector3.x(position), Vector3.y(position), Vector3.z(position) }
					else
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

-- Every spawner
local function any_spawner()
	return true
end

-- The spawners that send other enemies than rats: the hidden ones, and those of the ids the waves name for elite squads and
-- Chaos waves
local CHAOS_SPAWNER_IDS = {
	docks_shipyard_event = true,
}

local function chaos_spawner(spawner, spawner_system)
	return spawner_system:hidden_spawners_lookup()[spawner] or CHAOS_SPAWNER_IDS[Unit.get_data(spawner, "terror_event_id")]
end

-- Adds the suite to the Developer Tools' runner. The level is Waterfront by the key the game knows it by.
return function (test_runner, level_key)
	runner = test_runner

	runner.add_suite({
		name = "waterfront",
		level = level_key,
		-- (/test all leaves it out, so a run of the other mods' suites doesn't load this level)
		not_in_all = true,
		scenarios = {
			{
				name = "hidden spawners are on the navmesh",
				run = hidden_spawners_on_navmesh,
			},
			{
				name = "clan rats from every spawner aren't killed",
				run = enemies_survive_spawning("skaven_clan_rat", any_spawner),
			},
			{
				name = "chaos warriors from the hidden and the chaos spawners aren't killed",
				run = enemies_survive_spawning("chaos_warrior", chaos_spawner),
			},
		},
	})
end
