-- Tests for Wheat and Chaff's sacks: taking one brings enemies, career skills drop a carried sack, and Special Delivery
-- counts six deliveries without a drop. wheat_and_chaff.lua adds them to its suite.

local mod = get_mod("mini_missions_v1_port")
local wins = mod:dofile("scripts/mods/mini_missions_v1_port/tests/wins")
local carried_items = mod:dofile("scripts/mods/mini_missions_v1_port/tests/carried_items")

local sacks = carried_items({
	name = "sack",
	item_names = { "grain_sack" },
	spawner_template = "sack_spawner",
})

local tests = {
	add_ambush_scenarios = sacks.add_ambush_scenarios,
	add_skill_scenarios = sacks.add_skill_scenarios,
}

-- The mission that ends when the sixth sack is delivered
local SACK_MISSION = "farm_gathering_event"

-- Checks that the end of the sack mission counts Special Delivery after six throws, which is one for each sack, and
-- doesn't after a seventh. The win doesn't count it again. The suites run on Legend, so it counts for Champion and
-- Legend.
function tests.special_delivery(level)
	return function (t)
		sacks.drop_afterwards(t)

		-- The count starts over, as when the level starts. Other scenarios drop sacks too.
		t.on_main_thread(function ()
			mod.on_game_state_changed("enter", "StateIngame")
		end)

		local function throw_sack()
			local spawner = sacks.pick_up(t)

			if not spawner then
				return false
			end

			t.press("action_one", 0.1)

			return t.expect(sacks.is_let_go(t, spawner), "the player didn't throw the sack")
		end

		for _ = 1, 6 do
			if not throw_sack() then
				return
			end
		end

		local ids = wins.achievements_of_a_mission(t, level, SACK_MISSION)

		t.expect(ids == "special_delivery_champion, special_delivery_legend",
			"after six throws the last delivery on Legend counted: %s", ids == "" and "nothing" or ids)

		ids = wins.achievements_of_a_win(t, level)

		t.expect(ids == "", "the win counted: %s", ids)

		if not throw_sack() then
			return
		end

		ids = wins.achievements_of_a_mission(t, level, SACK_MISSION)

		t.expect(ids == "", "after a seventh throw the last delivery counted: %s", ids)
	end
end

return tests
