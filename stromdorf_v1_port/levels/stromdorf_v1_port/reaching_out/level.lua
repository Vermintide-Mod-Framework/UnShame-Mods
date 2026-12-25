local mod = get_mod("stromdorf_v1_port")

local terror_events = mod:dofile("levels/stromdorf_v1_port/reaching_out/terror_events")

-- Reaching Out's definition for Custom Missions
return {
	level_settings = mod:dofile("levels/stromdorf_v1_port/reaching_out/level_settings"),
	-- The materials of the level's pictures and its loading screen
	level_image_material = "levels/stromdorf_v1_port/reaching_out/level_image",
	small_level_image_material = "levels/stromdorf_v1_port/reaching_out/small_level_image",
	loading_screen = "loading_screen_stromdorf_v1_port_reaching_out",
	missions = mod:dofile("levels/stromdorf_v1_port/reaching_out/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
	dialogue = mod:dofile("levels/stromdorf_v1_port/reaching_out/dialogue"),

	-- true keeps the level off the map
	hidden = false,
	-- Sorts the levels in a row: Vermintide 1's map order
	group_order = 2,
}
