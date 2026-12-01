local mod = get_mod("test_level")

-- Adds the mod's level to the game through the Custom Missions mod, and a chat command that starts it.

mod.custom_levels = {
	test_level = {
		display_name = "level_test_level",
		description_text = "level_test_level_description",
		level_name = "levels/test_level/world",
		level_image = "level_image_test_level",
		level_image_material = "materials/ui/level_images/test_level",
		group = "level_group_campaign_4",
		no_terror_events = true,
	},
}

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

local mission_number = 0

for _, test_group in ipairs(TEST_GROUPS) do
	for i = 1, test_group.count + (test_group.hidden or 0) do
		mission_number = mission_number + 1

		local settings = {
			display_name = string.format("level_test_mission_%02d", mission_number),
			level_name = "levels/test_level/world",
			group = test_group.group,
			no_terror_events = true,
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

		mod.custom_levels[string.format("test_mission_%02d", mission_number)] = settings
	end
end

mod.on_all_mods_loaded = function ()
	if not get_mod("custom_levels") then
		mod:error("The Test Level needs the Custom Missions mod.")
	end
end

mod:command("test_level", "- starts the test level", function ()
	local level_key = get_mod("custom_levels").level_key(mod, "test_level")

	Managers.mechanism:debug_load_level(level_key, 0)
end)
