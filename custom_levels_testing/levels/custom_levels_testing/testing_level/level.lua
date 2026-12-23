local mod = get_mod("custom_levels_testing")

local terror_events = mod:dofile("levels/custom_levels_testing/testing_level/terror_events")

-- Testing Level's definition for Custom Missions
return {
	level_settings = mod:dofile("levels/custom_levels_testing/testing_level/level_settings"),
	-- The materials of the level's pictures and its loading screen
	level_image_material = "levels/custom_levels_testing/testing_level/level_image",
	small_level_image_material = "levels/custom_levels_testing/testing_level/small_level_image",
	loading_screen = "loading_screen_custom_levels_testing_testing_level",
	-- The small picture has a masked material too, which cuts it off at the edge of the lobby browser's list
	small_level_image_masked = true,
	missions = mod:dofile("levels/custom_levels_testing/testing_level/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	group = "level_group_campaign_4",
	-- Sorts the levels in a row
	group_order = 0,
	achievements = {
		{ id = "plain", name = "test_achievement_plain", desc = "test_achievement_plain_description" },
		{ id = "counted", name = "test_achievement_counted", desc = "test_achievement_counted_description", goal = 10 },
	},
}
