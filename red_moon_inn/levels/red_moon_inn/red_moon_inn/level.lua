local mod = get_mod("red_moon_inn")

local terror_events = mod:dofile("levels/red_moon_inn/red_moon_inn/terror_events")

-- The Red Moon Inn's definition for Custom Missions. It's a hub, so it's kept off the map.
return {
	level_settings = mod:dofile("levels/red_moon_inn/red_moon_inn/level_settings"),
	-- The materials of the level's pictures and its loading screen
	level_image_material = "levels/red_moon_inn/red_moon_inn/level_image",
	small_level_image_material = "levels/red_moon_inn/red_moon_inn/small_level_image",
	loading_screen = "loading_screen_red_moon_inn_red_moon_inn",
	-- The small picture has a masked material too, which cuts it off at the edge of the lobby browser's list
	small_level_image_masked = true,
	missions = mod:dofile("levels/red_moon_inn/red_moon_inn/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
	dialogue = mod:dofile("levels/red_moon_inn/red_moon_inn/dialogue"),
	-- A reload in the inn goes through the Pilgrimage Chamber (red_moon_inn.lua)
	on_reload = function ()
		mod.reload_through_hub()
	end,

	-- true keeps the level off the map
	hidden = true,
}
