-- Tests for the items players carry in both hands, Wheat and Chaff's sacks and Black Powder's barrels: career skills drop
-- the carried item. The levels' suites share them.

-- How long the player's new unit may take to appear after their career changes
local RESPAWN_TIMEOUT = 30 -- seconds
-- How long picking up, letting go of or removing an item may take
local ITEM_TIMEOUT = 5 -- seconds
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
	-- has none. Returns the spawner, or nil if the player didn't get the item.
	function tests.pick_up(t)
		if settings.always_new and not t.expect(remove_items(t), "a %s in the level wasn't removed", settings.name) then
			return
		end

		local spawner = t.on_main_thread(function ()
			for _, item_spawner in ipairs(item_spawners()) do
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
