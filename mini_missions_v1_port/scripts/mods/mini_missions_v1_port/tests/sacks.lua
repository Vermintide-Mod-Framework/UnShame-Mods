-- Tests for Wheat and Chaff's sacks: career skills drop a carried sack, and Special Delivery counts a win without a drop.
-- wheat_and_chaff.lua adds them to its suite.

local mod = get_mod("mini_missions_v1_port")

local tests = {}

-- How long the player's new unit may take to appear after their career changes
local RESPAWN_TIMEOUT = 30 -- seconds
-- How long picking up or letting go of a sack may take
local SACK_TIMEOUT = 5 -- seconds
-- How long the player waits with a sack in their hands before doing something with it
local WIELD_TIME = 1 -- seconds

local function inventory_of_player()
	return ScriptUnit.extension(Managers.player:local_player().player_unit, "inventory_system")
end

local function has_sack()
	return inventory_of_player():has_inventory_item("slot_level_event", "grain_sack")
end

-- Gives the player a sack from one of the level's sack spawners, by the game's own pickup. The spawner makes a sack if it
-- has none. Returns the spawner, or nil if the player didn't get the sack.
local function pick_up_sack(t)
	local spawner = t.on_main_thread(function ()
		for _, sack_spawner in pairs(Managers.state.entity:system("limited_item_track_system").spawners) do
			-- The spawner's item is true while a player carries it
			if sack_spawner.template_name == "sack_spawner" and sack_spawner.items[1] ~= true then
				if not sack_spawner.items[1] then
					sack_spawner:spawn_item()
				end

				local interactor_extension = ScriptUnit.extension(Managers.player:local_player().player_unit, "interactor_system")

				interactor_extension:start_interaction(false, sack_spawner.items[1], "pickup_object", true)

				return sack_spawner
			end
		end
	end)

	if not t.expect(spawner, "the level has no sack to pick up") then
		return
	end

	local in_hands = t.wait_until(function ()
		return has_sack() and inventory_of_player():get_wielded_slot_name() == "slot_level_event"
	end, SACK_TIMEOUT, "the sack to be in the player's hands")

	if not t.expect(in_hands, "the player didn't pick up the sack") then
		return
	end

	t.wait(WIELD_TIME)

	return spawner
end

-- Waits until the player no longer has the sack and it's back in the level
local function sack_is_let_go(t, spawner)
	return t.wait_until(function ()
		return not has_sack() and spawner.items[1] ~= true
	end, SACK_TIMEOUT, "the sack to leave the player's hands")
end

-- Makes sure the player doesn't keep a sack after the scenario
local function drop_sack_afterwards(t)
	t.after(function ()
		if has_sack() then
			inventory_of_player():check_and_drop_pickups("career_ability")
		end
	end)
end

-- Respawns the player as the career, with their skill ready and a sack in their hands. Skips the scenario if the player
-- doesn't own the career. Returns the sack's spawner, or nil if something failed.
local function carry_sack_as(t, career_name)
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
	drop_sack_afterwards(t)

	local spawner = pick_up_sack(t)

	t.on_main_thread(function ()
		ScriptUnit.extension(t.unit(), "career_system"):reduce_activated_ability_cooldown_percent(1, 1, true)
	end)

	return spawner
end

-- Checks that the career's skill drops the sack
function tests.skill_drops_sack(career_name)
	return function (t)
		local spawner = carry_sack_as(t, career_name)

		if not spawner then
			return
		end

		-- A skill that is aimed is used when the key is let go
		t.press("action_career", 0.5)
		t.expect(sack_is_let_go(t, spawner), "the skill of %s didn't drop the sack", career_name)
	end
end

-- Checks that the career can't use their skill with a sack, and keeps the sack
function tests.skill_is_blocked_by_sack(career_name)
	return function (t)
		if not carry_sack_as(t, career_name) then
			return
		end

		t.press("action_career", 0.5)
		t.wait(1)

		local sack_kept, skill_ready = unpack(t.on_main_thread(function ()
			return { has_sack(), ScriptUnit.extension(t.unit(), "career_system"):can_use_activated_ability() }
		end))

		t.expect(sack_kept, "%s lost the sack", career_name)
		t.expect(skill_ready, "%s used the skill with a sack", career_name)
	end
end

-- Checks that a skill that is aimed and then cancelled keeps the sack
function tests.cancelled_skill_keeps_sack(career_name)
	return function (t)
		if not carry_sack_as(t, career_name) then
			return
		end

		t.hold("action_career")
		t.wait(0.5)
		t.tap("weapon_reload")
		t.release("action_career")
		t.wait(1)

		t.expect(t.on_main_thread(has_sack), "%s dropped the sack for a cancelled skill", career_name)
	end
end

-- Wins the level as the coach does, but the game isn't really won and no achievement is counted. Returns the ids of the
-- achievements that would have been.
local function achievements_of_a_win(t, level)
	local ids = {}

	t.on_main_thread(function ()
		local game_mode = Managers.state.game_mode:game_mode()

		game_mode.complete_level = function () end
		game_mode.trigger_end_level_area_events = function () end
		level.increment_achievement = function (_, id)
			ids[#ids + 1] = id
		end

		Managers.state.game_mode:complete_level()

		-- Without these the objects use their class's own functions again
		game_mode.complete_level = nil
		game_mode.trigger_end_level_area_events = nil
		level.increment_achievement = nil
	end)

	return table.concat(ids, ", ")
end

-- Checks that a win counts Special Delivery after six throws, which is one for each sack, and doesn't after a seventh. The
-- suites run on Legend, so a win counts for Champion and Legend.
function tests.special_delivery(level)
	return function (t)
		drop_sack_afterwards(t)

		-- The count starts over, as when the level starts. Other scenarios drop sacks too.
		t.on_main_thread(function ()
			mod.on_game_state_changed("enter", "StateIngame")
		end)

		local function throw_sack()
			local spawner = pick_up_sack(t)

			if not spawner then
				return false
			end

			t.press("action_one", 0.1)

			return t.expect(sack_is_let_go(t, spawner), "the player didn't throw the sack")
		end

		for _ = 1, 6 do
			if not throw_sack() then
				return
			end
		end

		local ids = achievements_of_a_win(t, level)

		t.expect(ids == "special_delivery_champion, special_delivery_legend",
			"after six throws a win on Legend counted: %s", ids == "" and "nothing" or ids)

		if not throw_sack() then
			return
		end

		ids = achievements_of_a_win(t, level)

		t.expect(ids == "", "after a seventh throw a win counted: %s", ids)
	end
end

return tests
