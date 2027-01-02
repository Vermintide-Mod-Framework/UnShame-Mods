-- Tests for the items players carry in both hands, Wheat and Chaff's sacks and Black Powder's barrels: career skills drop
-- the carried item, and taking one from its spawner brings enemies. The levels' suites share them.

-- How long the player's new unit may take to appear after their career changes
local RESPAWN_TIMEOUT = 30 -- seconds
-- How long picking up, letting go of or removing an item may take
local ITEM_TIMEOUT = 5 -- seconds
-- The terror events that taking an item from its spawner starts, and the enemies each one brings
local AMBUSH_BREEDS = {
	pickup_berzerkers = "chaos_berzerker",
	pickup_plague_monks = "skaven_plague_monk",
}
-- How long an ambush may take to come. Its horde starts after 4 s.
local AMBUSH_TIMEOUT = 20 -- seconds
-- How near the player an enemy has to get, and how long an ambush's enemies may take. Enemies stop some way off to attack,
-- and others crowd them.
local REACH_DISTANCE = 7 -- m
local REACH_TIMEOUT = 60 -- seconds
-- An ambush is complete once none of its enemies has come out for this long
local LAST_SPAWN_WAIT = 5 -- seconds
-- How long the player waits with an item in their hands before doing something with it
local WIELD_TIME = 1 -- seconds

-- The careers whose skill drops a carried item
local CAREERS_THAT_DROP_ITEMS = {
	"bw_adept",
	"bw_scholar",
	"bw_unchained",
	"dr_ironbreaker",
	"dr_ranger",
	"dr_slayer",
	"es_huntsman",
	"es_knight",
	"es_mercenary",
	"es_questingknight",
	"we_maidenguard",
	"we_shade",
	"we_waywatcher",
	"wh_bountyhunter",
	"wh_captain",
	"wh_priest",
	"wh_zealot",
}

-- The careers that can't use their skill while they carry an item
local CAREERS_BLOCKED_BY_ITEMS = {
	"bw_necromancer",
	"dr_engineer",
	"we_thornsister",
}

local function inventory_of_player()
	return ScriptUnit.extension(Managers.player:local_player().player_unit, "inventory_system")
end

local function position_text(position)
	return string.format("(%.1f, %.1f, %.1f)", Vector3.x(position), Vector3.y(position), Vector3.z(position))
end

-- Returns the tests for one kind of item. settings has:
--   name               what the tests' names and messages call the item
--   item_names         the names the item can have in the player's inventory
--   spawner_template   the template_name of the level's spawners that make the item
--   always_new         true to remove the items lying in the level before the player picks one up, so it's always a new one
return function (settings)
	local tests = {}

	function tests.has_item()
		for _, item_name in ipairs(settings.item_names) do
			if inventory_of_player():has_inventory_item("slot_level_event", item_name) then
				return true
			end
		end

		return false
	end

	-- The level's spawners that make the item
	local function item_spawners()
		local list = {}

		for _, spawner in pairs(Managers.state.entity:system("limited_item_track_system").spawners) do
			if spawner.template_name == settings.spawner_template then
				list[#list + 1] = spawner
			end
		end

		return list
	end

	-- A spawner's item is a unit while it lies in the level, and true while a player carries it
	local function lies_in_level(item)
		return item and item ~= true
	end

	-- Removes the items that lie in the level. Returns whether they are gone.
	local function remove_items(t)
		t.on_main_thread(function ()
			for _, spawner in ipairs(item_spawners()) do
				if lies_in_level(spawner.items[1]) then
					Managers.state.unit_spawner:mark_for_deletion(spawner.items[1])
				end
			end
		end)

		return t.wait_until(function ()
			for _, spawner in ipairs(item_spawners()) do
				if lies_in_level(spawner.items[1]) then
					return false
				end
			end

			return true
		end, ITEM_TIMEOUT, "the items in the level to be removed")
	end

	-- Gives the player an item from one of the level's spawners, by the game's own pickup. The spawner makes an item if it
	-- has none. With from_spawner, the item is that spawner's. Returns the spawner, or nil if the player didn't get the
	-- item.
	local function pick_up_item(t, from_spawner)
		local spawner = t.on_main_thread(function ()
			for _, item_spawner in ipairs(from_spawner and { from_spawner } or item_spawners()) do
				if item_spawner.items[1] ~= true then
					if not item_spawner.items[1] then
						item_spawner:spawn_item()
					end

					local interactor_extension = ScriptUnit.extension(Managers.player:local_player().player_unit, "interactor_system")

					interactor_extension:start_interaction(false, item_spawner.items[1], "pickup_object", true)

					return item_spawner
				end
			end
		end)

		if not t.expect(spawner, "the level has no %s to pick up", settings.name) then
			return
		end

		local in_hands = t.wait_until(function ()
			return tests.has_item() and inventory_of_player():get_wielded_slot_name() == "slot_level_event"
		end, ITEM_TIMEOUT, "the " .. settings.name .. " to be in the player's hands")

		if not t.expect(in_hands, "the player didn't pick up the %s", settings.name) then
			return
		end

		t.wait(WIELD_TIME)

		return spawner
	end

	-- Like pick_up_item, but the item is always a new one
	local function take_new_item(t, from_spawner)
		if t.expect(remove_items(t), "a %s in the level wasn't removed", settings.name) then
			return pick_up_item(t, from_spawner)
		end
	end

	function tests.pick_up(t)
		if settings.always_new then
			return take_new_item(t)
		end

		return pick_up_item(t)
	end

	-- Waits until the player no longer has the item and it's back in the level
	function tests.is_let_go(t, spawner)
		return t.wait_until(function ()
			return not tests.has_item() and spawner.items[1] ~= true
		end, ITEM_TIMEOUT, "the " .. settings.name .. " to leave the player's hands")
	end

	-- Makes sure the player doesn't keep an item after the scenario
	function tests.drop_afterwards(t)
		t.after(function ()
			if tests.has_item() then
				inventory_of_player():check_and_drop_pickups("career_ability")
			end
		end)
	end

	-- Respawns the player as the career, with their skill ready and an item in their hands. Skips the scenario if the
	-- player doesn't own the career. Returns the item's spawner, or nil if something failed.
	local function carry_as(t, career_name)
		local career = CareerSettings[career_name]

		if not career:is_dlc_unlocked() then
			t.skip("the player doesn't own " .. career_name)
		end

		local previous_unit = t.unit()

		t.on_main_thread(function ()
			Managers.state.network:request_profile(1, career.profile_name, career_name, true)
		end)

		local respawned = t.wait_until(function ()
			local unit = t.unit()

			return unit and unit ~= previous_unit and HEALTH_ALIVE[unit] and
				Managers.player:local_player():career_name() == career_name
		end, RESPAWN_TIMEOUT, "the player to respawn as " .. career_name)

		if not t.expect(respawned, "the player didn't respawn as %s", career_name) then
			return
		end

		-- A moment for the new unit to settle
		t.wait(1)
		t.go_to_start()
		tests.drop_afterwards(t)

		local spawner = tests.pick_up(t)

		t.on_main_thread(function ()
			ScriptUnit.extension(t.unit(), "career_system"):reduce_activated_ability_cooldown_percent(1, 1, true)
		end)

		return spawner
	end

	-- Checks that the career's skill drops the item
	local function skill_drops_item(career_name)
		return function (t)
			local spawner = carry_as(t, career_name)

			if not spawner then
				return
			end

			-- A skill that is aimed is used when the key is let go
			t.press("action_career", 0.5)
			t.expect(tests.is_let_go(t, spawner), "the skill of %s didn't drop the %s", career_name, settings.name)
		end
	end

	-- Checks that the career can't use their skill with an item, and keeps the item
	local function skill_is_blocked(career_name)
		return function (t)
			if not carry_as(t, career_name) then
				return
			end

			t.press("action_career", 0.5)
			t.wait(1)

			local item_kept, skill_ready = unpack(t.on_main_thread(function ()
				return { tests.has_item(), ScriptUnit.extension(t.unit(), "career_system"):can_use_activated_ability() }
			end))

			t.expect(item_kept, "%s lost the %s", career_name, settings.name)
			t.expect(skill_ready, "%s used the skill with a %s", career_name, settings.name)
		end
	end

	-- Checks that a skill that is aimed and then cancelled keeps the item
	local function cancelled_skill_keeps_item(career_name)
		return function (t)
			if not carry_as(t, career_name) then
				return
			end

			t.hold("action_career")
			t.wait(0.5)
			t.tap("weapon_reload")
			t.release("action_career")
			t.wait(1)

			t.expect(t.on_main_thread(tests.has_item), "%s dropped the %s for a cancelled skill", career_name, settings.name)
		end
	end

	-- Makes the player drop the item at their feet. Returns whether it's back in the level.
	local function drop_item(t, spawner)
		t.on_main_thread(function ()
			inventory_of_player():check_and_drop_pickups("career_ability")
		end)

		return t.expect(tests.is_let_go(t, spawner), "the player didn't drop the %s", settings.name)
	end

	-- Records the ambushes that start from now on, in order. The test runner turns terror events and hordes off. The
	-- ambushes get through, and the level's other events stay off.
	local function record_ambushes(t)
		local started = {}
		local conflict = Managers.state.conflict
		local hordes_disabled = script_data.ai_horde_spawning_disabled
		local start_event = TerrorEventMixer.start_event

		conflict.start_terror_event = function (self, event_name, ...)
			if AMBUSH_BREEDS[event_name] then
				started[#started + 1] = event_name
			end

			return ConflictDirector.start_terror_event(self, event_name, ...)
		end

		script_data.ai_horde_spawning_disabled = false

		TerrorEventMixer.start_event = function (event_name, ...)
			local events_disabled = script_data.ai_terror_events_disabled

			script_data.ai_terror_events_disabled = events_disabled and not AMBUSH_BREEDS[event_name]

			local result = start_event(event_name, ...)

			script_data.ai_terror_events_disabled = events_disabled

			return result
		end

		t.after(function ()
			conflict.start_terror_event = nil
			TerrorEventMixer.start_event = start_event
			script_data.ai_horde_spawning_disabled = hordes_disabled
		end)

		return started
	end

	-- Removes all enemies and puts the player at the item's spawner. Returns where that is, for the log.
	local function stand_at_spawner(t, spawner)
		return t.on_main_thread(function ()
			Managers.state.conflict:destroy_all_units()

			local position = Unit.world_position(spawner.unit, 0)

			get_mod("dev_tools").test_runner.move_player(t.unit(), position + Vector3(0, 0, 0.5))

			return position_text(position)
		end)
	end

	-- Checks at each of the level's spawners that taking an item brings the ambush's enemies, and that taking the same
	-- item again after a drop starts no ambush
	local function ambush_at_each_spawner(t)
		tests.drop_afterwards(t)

		local started = record_ambushes(t)
		local conflict = Managers.state.conflict

		for _, spawner in ipairs(t.on_main_thread(item_spawners)) do
			local place = stand_at_spawner(t, spawner)

			t.wait(1)

			local ambushes_before = #started

			if not take_new_item(t, spawner) then
				return
			end

			local breed_name = AMBUSH_BREEDS[started[#started]]

			if t.expect(#started == ambushes_before + 1, "taking the %s at %s started %d ambushes", settings.name, place,
				#started - ambushes_before) then
				local enemies_came = t.wait_until(function ()
					return (conflict:count_units_by_breed(breed_name) or 0) > 0
				end, AMBUSH_TIMEOUT, breed_name .. " at " .. place)

				t.expect(enemies_came, "no %s came to the %s at %s", breed_name, settings.name, place)
				t.on_main_thread(function ()
					conflict:destroy_all_units()
				end)
			end

			if not (drop_item(t, spawner) and pick_up_item(t, spawner)) then
				return
			end

			t.expect(#started <= ambushes_before + 1, "taking the dropped %s at %s started an ambush", settings.name, place)

			if not drop_item(t, spawner) then
				return
			end
		end
	end

	-- Starts both ambushes at each of the level's spawners. Every enemy has to get near the player in time, and is taken
	-- away when it does. For each one that doesn't, it logs where it came out, where it is and what it's doing.
	local function ambushes_reach_player(t)
		record_ambushes(t)

		local conflict = Managers.state.conflict

		for _, spawner in ipairs(t.on_main_thread(item_spawners)) do
			local place = stand_at_spawner(t, spawner)
			local enemies = {}
			local came = {}
			local last_spawn = 0

			t.wait(1)
			t.on_main_thread(function ()
				for event_name in pairs(AMBUSH_BREEDS) do
					conflict:start_terror_event(event_name)
				end
			end)

			t.wait_until(function ()
				local now = Managers.time:time("game")
				local player_position = Unit.local_position(t.unit(), 0)
				local waiting = false

				for _, breed_name in pairs(AMBUSH_BREEDS) do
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
			end, REACH_TIMEOUT, "the ambushes' enemies at " .. place)

			for _, breed_name in pairs(AMBUSH_BREEDS) do
				t.expect(came[breed_name], "no %s came to the %s at %s", breed_name, settings.name, place)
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

	-- Adds the scenarios for the ambushes to the list
	function tests.add_ambush_scenarios(scenarios)
		scenarios[#scenarios + 1] = {
			name = "taking a " .. settings.name .. " from its spawner brings an ambush, not again after a drop",
			run = ambush_at_each_spawner,
		}
		scenarios[#scenarios + 1] = {
			name = settings.name .. " ambushes of berzerkers and plague monks reach the player",
			run = ambushes_reach_player,
		}
	end

	-- Adds a scenario for each career's skill, and one for a cancelled skill, to the list
	function tests.add_skill_scenarios(scenarios)
		scenarios[#scenarios + 1] = {
			name = "a cancelled skill keeps the " .. settings.name,
			run = cancelled_skill_keeps_item("bw_adept"),
		}

		for _, career_name in ipairs(CAREERS_THAT_DROP_ITEMS) do
			scenarios[#scenarios + 1] = {
				name = "the skill of " .. career_name .. " drops the " .. settings.name,
				run = skill_drops_item(career_name),
			}
		end

		for _, career_name in ipairs(CAREERS_BLOCKED_BY_ITEMS) do
			scenarios[#scenarios + 1] = {
				name = career_name .. " can't use their skill with a " .. settings.name,
				run = skill_is_blocked(career_name),
			}
		end
	end

	return tests
end
