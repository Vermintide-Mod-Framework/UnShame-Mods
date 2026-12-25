local mod = get_mod("stromdorf_v1_port")

-- The Courier's definition for Custom Missions
return {
	level_settings = mod:dofile("levels/stromdorf_v1_port/the_courier/level_settings"),
	-- The materials of the level's pictures and its loading screen
	level_image_material = "levels/stromdorf_v1_port/the_courier/level_image",
	small_level_image_material = "levels/stromdorf_v1_port/the_courier/small_level_image",
	loading_screen = "loading_screen_stromdorf_v1_port_the_courier",
	missions = mod:dofile("levels/stromdorf_v1_port/the_courier/missions"),
	dialogue = mod:dofile("levels/stromdorf_v1_port/the_courier/dialogue"),

	-- true keeps the level off the map
	hidden = false,
	-- Sorts the levels in a row: Vermintide 1's map order
	group_order = 1,
}
