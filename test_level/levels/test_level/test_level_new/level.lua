local mod = get_mod("test_level")

local terror_events = mod:dofile("levels/test_level/test_level_new/terror_events")

-- Test Level New's definition for Custom Missions
return {
	display_name = "level_test_level_new",
	description_text = "level_test_level_new_description",
	level_name = "levels/test_level/test_level_new/world",
	-- The pictures are PNGs in the level's folder. Overwrite them with your own of the same size.
	level_image = "level_image_test_level_test_level_new",
	level_image_material = "levels/test_level/test_level_new/level_image",
	small_level_image = "level_image_test_level_test_level_new_small",
	small_level_image_material = "levels/test_level/test_level_new/small_level_image",
	loading_screen = "loading_screen_test_level_test_level_new",
	level_settings = mod:dofile("levels/test_level/test_level_new/level_settings"),
	missions = mod:dofile("levels/test_level/test_level_new/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	-- group = "my_group",
	-- Sorts the levels in a row
	group_order = 0,
	-- More packages to load with the level. The mod's package already has the level's resources.
	packages = {},
}
