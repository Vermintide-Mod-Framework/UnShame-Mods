local mod = get_mod("stromdorf_v1_port")

local terror_events = mod:dofile("levels/stromdorf_v1_port/the_courier/terror_events")

-- The Courier's definition for Custom Missions. The level's settings are in level_settings.lua.
return {
	level_settings = mod:dofile("levels/stromdorf_v1_port/the_courier/level_settings"),
	-- The materials of the level's pictures and its loading screen
	level_image_material = "levels/stromdorf_v1_port/the_courier/level_image",
	small_level_image_material = "levels/stromdorf_v1_port/the_courier/small_level_image",
	loading_screen = "loading_screen_stromdorf_v1_port_the_courier",
	missions = mod:dofile("levels/stromdorf_v1_port/the_courier/missions"),
	mission_templates = mod:dofile("levels/stromdorf_v1_port/the_courier/mission_templates"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
	conflict_settings = mod:dofile("levels/stromdorf_v1_port/the_courier/conflict_settings"),
	game_tables = mod:dofile("levels/stromdorf_v1_port/the_courier/game_tables"),
	dialogue = mod:dofile("levels/stromdorf_v1_port/the_courier/dialogue"),
	achievements = mod:dofile("levels/stromdorf_v1_port/the_courier/achievements"),

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	-- group = "my_group",
	-- Sorts the levels in a row
	group_order = 0,
}
