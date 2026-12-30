local mod = get_mod("custom_levels_testing")

-- Adds the mod's levels
local levels = mod:dofile("scripts/mods/custom_levels_testing/levels")

if not levels then
	return
end

-- Says in chat when one of the testing level's rewards is given. They give nothing else. The first is also given each
-- time the game starts, once it's claimed.
local function give_test_reward(id, call_on_launch)
	levels.testing_level:on_reward_claimed(id, function ()
		mod:echo("Gave the reward of '%s'.", id)
	end, call_on_launch)
end

give_test_reward("reward", true)
give_test_reward("frame_reward")
give_test_reward("small_reward")

-- Test missions for checking how the Custom Missions map lays out groups, rows and pages, and fake achievements for
-- checking Okri's Challenges and the mission panel's Challenges button. They all load the testing level.
local TESTING_LEVEL = levels.testing_level.definition.level_settings.level_name

-- The groups are sorted by name on the map, and a row holds four missions, so:
-- Campaign 1 is a part row, Campaign 2 has a hidden mission, Campaign 3's nine missions take three rows, the third of
-- them on the second page, Campaign 4 joins the testing level, and Campaign 5 is one full row with its missions in
-- reverse order of their keys.
local TEST_GROUPS = {
	{ group = "level_group_campaign_1", count = 3 },
	{ group = "level_group_campaign_2", count = 2, hidden = 1 },
	{ group = "level_group_campaign_3", count = 9 },
	{ group = "level_group_campaign_4", count = 1 },
	{ group = "level_group_campaign_5", count = 4, reverse_order = true },
}

local NUM_GAME_PICTURES = 13

-- Each mission takes the first few, from none to all five: a plain one, one with a count, one with parts, one with a
-- name too long for a line and no description, and one with a description of several lines.
local TEST_ACHIEVEMENTS = {
	{ id = "plain", name = "test_achievement_plain", desc = "test_achievement_plain_description" },
	{ id = "counted", name = "test_achievement_counted", desc = "test_achievement_counted_description", goal = 10 },
	{
		id = "parts",
		name = "test_achievement_parts",
		desc = "test_achievement_parts_description",
		requirements = {
			{ id = "first", name = "test_achievement_part_first" },
			{ id = "second", name = "test_achievement_part_second" },
			{ id = "third", name = "test_achievement_part_third" },
		},
	},
	{ id = "long_name", name = "test_achievement_long_name" },
	{
		id = "long_description",
		name = "test_achievement_long_description",
		desc = "test_achievement_long_description_description",
	},
}

local function test_achievements(count)
	local achievements = {}

	for i = 1, count do
		achievements[i] = TEST_ACHIEVEMENTS[i]
	end

	return achievements
end

local mission_number = 0

for _, test_group in ipairs(TEST_GROUPS) do
	for i = 1, test_group.count + (test_group.hidden or 0) do
		mission_number = mission_number + 1

		local settings = {
			display_name = string.format("level_test_mission_%02d", mission_number),
			level_name = TESTING_LEVEL,
			no_terror_events = true,
		}
		local definition = {
			level_settings = settings,
			group = test_group.group,
			-- Missions 1, 7, 13 and 19 have none, the next one has one, and so on up to five.
			achievements = test_achievements((mission_number - 1) % (#TEST_ACHIEVEMENTS + 1)),
		}

		-- Every fifth mission has no picture and every third has no description, as a level mod might leave them out.
		if mission_number % 5 ~= 0 then
			settings.level_image = string.format("level_icon_%02d", (mission_number - 1) % NUM_GAME_PICTURES + 1)
		end

		if mission_number % 3 ~= 0 then
			settings.description_text = string.format("level_test_mission_%02d_description", mission_number)
		end

		if test_group.reverse_order then
			definition.group_order = test_group.count - i
		end

		if i > test_group.count then
			definition.hidden = true
		end

		mod.levels:add(string.format("test_mission_%02d", mission_number), definition)
	end
end
