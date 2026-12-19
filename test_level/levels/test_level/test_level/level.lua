local mod = get_mod("test_level")

local terror_events = mod:dofile("levels/test_level/test_level/terror_events")

-- Test Level's definition for Custom Missions. The level's settings are in level_settings.lua.
return {
	level_settings = mod:dofile("levels/test_level/test_level/level_settings"),
	-- The materials of the level's pictures and its loading screen
	level_image_material = "levels/test_level/test_level/level_image",
	small_level_image_material = "levels/test_level/test_level/small_level_image",
	loading_screen = "loading_screen_test_level_test_level",
	missions = mod:dofile("levels/test_level/test_level/missions"),
	mission_templates = mod:dofile("levels/test_level/test_level/mission_templates"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
	conflict_settings = mod:dofile("levels/test_level/test_level/conflict_settings"),
	game_tables = mod:dofile("levels/test_level/test_level/game_tables"),
	dialogue = mod:dofile("levels/test_level/test_level/dialogue"),

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	-- group = "my_group",
	-- Sorts the levels in a row
	group_order = 0,
}
