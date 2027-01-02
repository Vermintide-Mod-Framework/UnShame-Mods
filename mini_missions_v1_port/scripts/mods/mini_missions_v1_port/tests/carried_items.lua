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
-- An enemy came close once it's this near the player, which is about where it attacks from
local CLOSE_DISTANCE = 3 -- m
-- How long the enemies keep fighting the player once all of them have come close
local FIGHT_TIME = 3 -- seconds
-- How long all of an ambush's enemies may take to come close
local CLOSE_TIMEOUT = 60 -- seconds
-- All of an ambush's enemies are out once none has come out for this long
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

	-- The test runner turns terror events and hordes off. This lets hordes and the terror events that are keys of the
	-- table through, and the level's other events stay off. Returns the list of those events that start from now on, in
	-- order.
	function tests.let_events_through(t, event_names)
		local started = {}
		local conflict = Managers.state.conflict
		local hordes_disabled = script_data.ai_horde_spawning_disabled
		local start_event = TerrorEventMixer.start_event

		conflict.start_terror_event = function (self, event_name, ...)
			if event_names[event_name] then
				started[#started + 1] = event_name
			end

			return ConflictDirector.start_terror_event(self, event_name, ...)
		end

		script_data.ai_horde_spawning_disabled = false

		TerrorEventMixer.start_event = function (event_name, ...)
			local events_disabled = script_data.ai_terror_events_disabled

			script_data.ai_terror_events_disabled = events_disabled and not event_names[event_name]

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

	-- Waits until each of an event's enemies of the breed has come right up to the player. They all stay until the last one
	-- has come, and are taken away after that. For each one that doesn't come, it logs where it came out, where it is and
	-- what it's doing.
	function tests.enemies_come_close(t, breed_name, place, close_distance)
		local conflict = Managers.state.conflict
		local enemies = {}
		local last_spawn = 0
		local last_close = 0

		t.wait_until(function ()
			local now = Managers.time:time("game")
			local player_position = Unit.local_position(t.unit(), 0)
			local waiting = false

			for unit in pairs(conflict:spawned_units_by_breed(breed_name)) do
				if not enemies[unit] then
					enemies[unit] = { breed_name = breed_name, from = position_text(Unit.local_position(unit, 0)) }
					last_spawn = now
				end
			end

			for unit, enemy in pairs(enemies) do
				if HEALTH_ALIVE[unit] then
					local position = Unit.local_position(unit, 0)
					local distance = Vector3.distance(position, player_position)
					local blackboard = BLACKBOARDS[unit]

					if distance < (close_distance or CLOSE_DISTANCE) and not enemy.close then
						enemy.close = true
						last_close = now
					end

					if not enemy.close then
						waiting = true
						enemy.last_seen = string.format("%.1f m away at %s, %s, %s", distance, position_text(position),
							blackboard.active_node and blackboard.active_node.name or "doing nothing",
							blackboard.no_path_found and "no path" or "has a path")
					end
				end
			end

			return next(enemies) and not waiting and now - last_spawn > LAST_SPAWN_WAIT and
				now - last_close > FIGHT_TIME
		end, CLOSE_TIMEOUT, "the enemies at " .. place)

		local close, total = 0, 0

		for unit, enemy in pairs(enemies) do
			total = total + 1

			if enemy.close then
				close = close + 1
			else
				t.expect(false, "the %s from %s didn't come close at %s: %s, last seen %s", enemy.breed_name, enemy.from, place,
					HEALTH_ALIVE[unit] and "alive" or "gone", enemy.last_seen or "where it came out")
			end
		end

		t.expect(total > 0, "no %s came at %s", breed_name, place)
		t.log("%d of %d enemies came close at %s", close, total, place)
		t.on_main_thread(function ()
			conflict:destroy_all_units()
		end)
	end

	-- Checks at each of the level's spawners that taking an item starts an ambush, that taking the same item again after a
	-- drop starts none, and that the ambush's enemies come right up to the player. The drop comes first, since a carried
	-- barrel explodes soon after an enemy hits the player.
	local function ambush_at_each_spawner(t)
		tests.drop_afterwards(t)

		local started = tests.let_events_through(t, AMBUSH_BREEDS)

		for _, spawner in ipairs(t.on_main_thread(item_spawners)) do
			local place = stand_at_spawner(t, spawner)

			t.wait(1)

			local ambushes_before = #started

			if not (take_new_item(t, spawner) and drop_item(t, spawner)) then
				return
			end

			-- Without this, pick_up_item would make a new item, which brings an ambush of its own
			if not t.expect(t.on_main_thread(function ()
				return lies_in_level(spawner.items[1])
			end), "the dropped %s at %s is gone", settings.name, place) then
				return
			end

			if not (pick_up_item(t, spawner) and drop_item(t, spawner)) then
				return
			end

			-- No item is left to explode in the fight
			t.expect(remove_items(t), "the %s at %s wasn't removed", settings.name, place)

			t.expect(#started == ambushes_before + 1, "taking the %s at %s twice started %d ambushes instead of 1",
				settings.name, place, #started - ambushes_before)

			if #started > ambushes_before then
				tests.enemies_come_close(t, AMBUSH_BREEDS[started[#started]], place)
			end
		end
	end

	-- Returns a scenario that sends a horde with the player at each of the level's spawners, as an event does without a
	-- spawner id: from hidden spawners 10 to 35 m away. Its enemies of the breed have to come right up to the player.
	function tests.horde_at_each_spawner(composition_type, breed_name)
		return function (t)
			for _, spawner in ipairs(t.on_main_thread(item_spawners)) do
				local place = stand_at_spawner(t, spawner)

				t.wait(1)
				t.on_main_thread(function ()
					local conflict = Managers.state.conflict

					conflict.horde_spawner:execute_event_horde(Managers.time:time("game"), nil, conflict.default_enemy_side_id,
						composition_type)
				end)
				tests.enemies_come_close(t, breed_name, place)
			end
		end
	end

	-- Adds the scenario for the ambushes to the list
	function tests.add_ambush_scenario(scenarios)
		scenarios[#scenarios + 1] = {
			name = "taking a " .. settings.name .. " from its spawner brings an ambush up to the player, not again after a drop",
			run = ambush_at_each_spawner,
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
