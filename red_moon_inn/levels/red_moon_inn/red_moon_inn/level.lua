local mod = get_mod("red_moon_inn")

local terror_events = mod:dofile("levels/red_moon_inn/red_moon_inn/terror_events")

-- The Red Moon Inn's definition for Custom Missions. It's a hub, so it's kept off the map.
return {
	display_name = "level_red_moon_inn",
	description_text = "level_red_moon_inn_description",
	level_name = "levels/red_moon_inn/red_moon_inn/world",
	-- The pictures are PNGs in the level's folder. Overwrite them with your own of the same size.
	level_image = "level_image_red_moon_inn_red_moon_inn",
	level_image_material = "levels/red_moon_inn/red_moon_inn/level_image",
	small_level_image = "level_image_red_moon_inn_red_moon_inn_small",
	small_level_image_material = "levels/red_moon_inn/red_moon_inn/small_level_image",
	loading_screen = "loading_screen_red_moon_inn_red_moon_inn",
	level_settings = mod:dofile("levels/red_moon_inn/red_moon_inn/level_settings"),
	missions = mod:dofile("levels/red_moon_inn/red_moon_inn/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,

	-- true keeps the level off the map
	hidden = true,
}
