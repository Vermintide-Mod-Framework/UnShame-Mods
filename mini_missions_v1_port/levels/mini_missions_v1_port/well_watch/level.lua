local mod = get_mod("mini_missions_v1_port")

local terror_events = mod:dofile("levels/mini_missions_v1_port/well_watch/terror_events")

-- Well Watch's definition for Custom Missions
return {
	level_settings = mod:dofile("levels/mini_missions_v1_port/well_watch/level_settings"),
	-- The materials of the level's pictures and its loading screen
	level_image_material = "levels/mini_missions_v1_port/well_watch/level_image",
	small_level_image_material = "levels/mini_missions_v1_port/well_watch/small_level_image",
	loading_screen = "loading_screen_mini_missions_v1_port_well_watch",
	-- The small picture has a masked material too, which cuts it off at the edge of the lobby browser's list
	small_level_image_masked = true,
	missions = mod:dofile("levels/mini_missions_v1_port/well_watch/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
	conflict_settings = mod:dofile("levels/mini_missions_v1_port/well_watch/conflict_settings"),
	game_tables = mod:dofile("levels/mini_missions_v1_port/well_watch/game_tables"),
	dialogue = mod:dofile("levels/mini_missions_v1_port/well_watch/dialogue"),

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	-- group = "my_group",
	-- Sorts the levels in a row: Vermintide 1's map order
	group_order = 11,

	achievements = mod:dofile("levels/mini_missions_v1_port/well_watch/achievements"),
}
