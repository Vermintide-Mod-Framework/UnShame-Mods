local mod = get_mod("stromdorf_v1_port")

local terror_events = mod:dofile("levels/stromdorf_v1_port/reaching_out/terror_events")

-- Reaching Out's definition for Custom Missions. The level's settings are in level_settings.lua.
return {
	level_settings = mod:dofile("levels/stromdorf_v1_port/reaching_out/level_settings"),
	-- The materials of the level's pictures and its loading screen
	level_image_material = "levels/stromdorf_v1_port/reaching_out/level_image",
	small_level_image_material = "levels/stromdorf_v1_port/reaching_out/small_level_image",
	loading_screen = "loading_screen_stromdorf_v1_port_reaching_out",
	missions = mod:dofile("levels/stromdorf_v1_port/reaching_out/missions"),
	mission_templates = mod:dofile("levels/stromdorf_v1_port/reaching_out/mission_templates"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
	conflict_settings = mod:dofile("levels/stromdorf_v1_port/reaching_out/conflict_settings"),
	game_tables = mod:dofile("levels/stromdorf_v1_port/reaching_out/game_tables"),
	dialogue = mod:dofile("levels/stromdorf_v1_port/reaching_out/dialogue"),
	achievements = mod:dofile("levels/stromdorf_v1_port/reaching_out/achievements"),

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	-- group = "my_group",
	-- Sorts the levels in a row
	group_order = 0,
}
