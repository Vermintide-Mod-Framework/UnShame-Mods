local mod = get_mod("mini_missions_v1_port")

local terror_events = mod:dofile("levels/mini_missions_v1_port/waterfront/terror_events")

-- Waterfront's definition for Custom Missions
return {
	level_settings = mod:dofile("levels/mini_missions_v1_port/waterfront/level_settings"),
	-- The materials of the level's pictures and its loading screen
	level_image_material = "levels/mini_missions_v1_port/waterfront/level_image",
	small_level_image_material = "levels/mini_missions_v1_port/waterfront/small_level_image",
	loading_screen = "loading_screen_mini_missions_v1_port_waterfront",
	-- The small picture has a masked material too, which cuts it off at the edge of the lobby browser's list
	small_level_image_masked = true,
	missions = mod:dofile("levels/mini_missions_v1_port/waterfront/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
	conflict_settings = mod:dofile("levels/mini_missions_v1_port/waterfront/conflict_settings"),
	dialogue = mod:dofile("levels/mini_missions_v1_port/waterfront/dialogue"),
	achievements = mod:dofile("levels/mini_missions_v1_port/waterfront/achievements"),

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	-- group = "my_group",
	-- Sorts the levels in a row: Vermintide 1's map order
	group_order = 12,
}
