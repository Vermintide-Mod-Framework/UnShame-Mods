local mod = get_mod("test_level")

-- Adds the mod's level to the game through the Custom Missions mod, and a chat command that starts it.

if not mod.levels then
	mod:error("The Test Level needs the Custom Missions Support mod, loaded before it.")
	return
end

local test_level = mod.levels:add("test_level", {
	display_name = "level_test_level",
	description_text = "level_test_level_description",
	level_name = "levels/test_level/world",
	level_image = "level_image_test_level",
	level_image_material = "materials/ui/level_images/test_level",
	group = "level_group_campaign_4",
	no_terror_events = true,
	achievements = {
		{ id = "plain", name = "test_achievement_plain", description = "test_achievement_plain_description" },
		{ id = "counted", name = "test_achievement_counted", description = "test_achievement_counted_description", goal = 10 },
	},
})

-- Test missions for checking how the Custom Missions map lays out groups, rows and pages. They all load the test
-- level. The groups are sorted by name on the map, and a row holds four missions, so:
-- Campaign 1 is a part row, Campaign 2 has a hidden mission, Campaign 3's nine missions take three rows, the third of
-- them on the second page, Campaign 4 joins the test level, and Campaign 5 is one full row with its missions in
-- reverse order of their keys.
local TEST_GROUPS = {
	{ group = "level_group_campaign_1", count = 3 },
	{ group = "level_group_campaign_2", count = 2, hidden = 1 },
	{ group = "level_group_campaign_3", count = 9 },
	{ group = "level_group_campaign_4", count = 1 },
	{ group = "level_group_campaign_5", count = 4, reverse_order = true },
}

local NUM_GAME_PICTURES = 13

-- Fake achievements for checking the mission panel's counter and list. Each mission takes the first few, from none to
-- all five: a plain one, one with a count, a hidden one, one with a name too long for a line and no description, and
-- one with a description of several lines. Together they don't fit in the list's box, so the list scrolls.
local TEST_ACHIEVEMENTS = {
	{ id = "plain", name = "test_achievement_plain", description = "test_achievement_plain_description" },
	{ id = "counted", name = "test_achievement_counted", description = "test_achievement_counted_description", goal = 10 },
	{ id = "hidden", name = "test_achievement_hidden", description = "test_achievement_hidden_description", hidden = true },
	{ id = "long_name", name = "test_achievement_long_name" },
	{
		id = "long_description",
		name = "test_achievement_long_description",
		description = "test_achievement_long_description_description",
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
			level_name = "levels/test_level/world",
			group = test_group.group,
			no_terror_events = true,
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
			settings.group_order = test_group.count - i
		end

		if i > test_group.count then
			settings.hidden = true
		end

		mod.levels:add(string.format("test_mission_%02d", mission_number), settings)
	end
end

mod:command("test_level", "- starts the test level", function ()
	Managers.mechanism:debug_load_level(test_level.key, 0)
end)