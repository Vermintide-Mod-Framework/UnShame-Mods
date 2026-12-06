local mod = get_mod("custom_levels_testing")

local terror_events = mod:dofile("levels/custom_levels_testing/testing_level/terror_events")

-- Testing Level's definition for Custom Missions
return {
	display_name = "level_testing_level",
	description_text = "level_testing_level_description",
	level_name = "levels/custom_levels_testing/testing_level/world",
	-- The pictures are PNGs in the level's folder. Overwrite them with your own of the same size.
	level_image = "level_image_custom_levels_testing_testing_level",
	level_image_material = "levels/custom_levels_testing/testing_level/level_image",
	small_level_image = "level_image_custom_levels_testing_testing_level_small",
	small_level_image_material = "levels/custom_levels_testing/testing_level/small_level_image",
	loading_screen = "loading_screen_custom_levels_testing_testing_level",
	level_settings = mod:dofile("levels/custom_levels_testing/testing_level/level_settings"),
	missions = mod:dofile("levels/custom_levels_testing/testing_level/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	group = "level_group_campaign_4",
	-- Sorts the levels in a row
	group_order = 0,
	-- More packages to load with the level. The mod's package already has the level's resources.
	packages = {},
	achievements = {
		{ id = "plain", name = "test_achievement_plain", description = "test_achievement_plain_description" },
		{ id = "counted", name = "test_achievement_counted", description = "test_achievement_counted_description", goal = 10 },
	},
}
