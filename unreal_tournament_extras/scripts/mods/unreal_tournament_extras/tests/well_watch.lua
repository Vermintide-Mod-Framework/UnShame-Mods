local mod = get_mod("unreal_tournament_extras")
local ut = get_mod("unreal_tournament")

-- Checks that rats keep attacking a well in Well Watch, a level of the Vermintide 1 Mini-Missions mod
-- (mini-missions-v1-port), which has to be enabled. Run it with /ut_test well_watch.
--
-- Slave rats are spawned around the well nearest to the player and pick their targets as the game's rats do. They are the
-- rats that attack wells: clan rats leave wells alone (their breed's perception_exceptions), in Vermintide 1 too. The test counts
-- each rat's hits on the well. Every few seconds it logs, for each rat, what its next attack needs: its target, whether
-- it sees the target, whether it has a slot at it, its attack cooldown and how far away the target is.

local runner = mod.test_runner

-- The level's key: the mod's Workshop id and the level's name, as the Custom Missions mod makes it
local LEVEL = "3848609062_well_watch"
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

-- (the suite needs a weapon: Bardin's flak cannon, as in the effects suite)
local definition = ut.items.weapons.flak_cannon_dr

runner.add_suite({
	name = "well_watch",
	item = definition.key,
	template = definition.template,
	slot = "slot_ranged",
	careers = { "dr_ironbreaker" },
	level = LEVEL,
	-- (it needs the other mod, so the weapons' run leaves it out)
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
	},
})
