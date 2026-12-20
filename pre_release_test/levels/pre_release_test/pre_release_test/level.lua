local mod = get_mod("pre_release_test")

local terror_events = mod:dofile("levels/pre_release_test/pre_release_test/terror_events")

-- Pre Release Test's definition for Custom Missions. The level's settings are in level_settings.lua.
return {
	level_settings = mod:dofile("levels/pre_release_test/pre_release_test/level_settings"),
	-- The materials of the level's pictures and its loading screen
	level_image_material = "levels/pre_release_test/pre_release_test/level_image",
	small_level_image_material = "levels/pre_release_test/pre_release_test/small_level_image",
	loading_screen = "loading_screen_pre_release_test_pre_release_test",
	missions = mod:dofile("levels/pre_release_test/pre_release_test/missions"),
	mission_templates = mod:dofile("levels/pre_release_test/pre_release_test/mission_templates"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
	conflict_settings = mod:dofile("levels/pre_release_test/pre_release_test/conflict_settings"),
	game_tables = mod:dofile("levels/pre_release_test/pre_release_test/game_tables"),
	dialogue = mod:dofile("levels/pre_release_test/pre_release_test/dialogue"),

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	group = "example_levels",
	-- Sorts the levels in a row
	group_order = 0,
}
