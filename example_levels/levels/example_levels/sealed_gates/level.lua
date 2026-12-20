local mod = get_mod("example_levels")

local terror_events = mod:dofile("levels/example_levels/sealed_gates/terror_events")

-- Sealed Gates's definition for Custom Missions. The level's settings are in level_settings.lua.
return {
	level_settings = mod:dofile("levels/example_levels/sealed_gates/level_settings"),
	-- The materials of the level's pictures and its loading screen
	level_image_material = "levels/example_levels/sealed_gates/level_image",
	small_level_image_material = "levels/example_levels/sealed_gates/small_level_image",
	loading_screen = "loading_screen_example_levels_sealed_gates",
	missions = mod:dofile("levels/example_levels/sealed_gates/missions"),
	mission_templates = mod:dofile("levels/example_levels/sealed_gates/mission_templates"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
	conflict_settings = mod:dofile("levels/example_levels/sealed_gates/conflict_settings"),
	game_tables = mod:dofile("levels/example_levels/sealed_gates/game_tables"),
	dialogue = mod:dofile("levels/example_levels/sealed_gates/dialogue"),
	achievements = mod:dofile("levels/example_levels/sealed_gates/achievements"),

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	group = "example_levels",
	-- Sorts the levels in a row
	group_order = 0,
}
