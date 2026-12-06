local mod = get_mod("mini_missions_v1_port")

local terror_events = mod:dofile("levels/mini_missions_v1_port/wheat_and_chaff/terror_events")

-- Wheat and Chaff's definition for Custom Missions
return {
	display_name = "level_wheat_and_chaff",
	description_text = "level_wheat_and_chaff_description",
	level_name = "levels/mini_missions_v1_port/wheat_and_chaff/world",
	-- The pictures are PNGs in the level's folder. Overwrite them with your own of the same size.
	level_image = "level_image_mini_missions_v1_port_wheat_and_chaff",
	level_image_material = "levels/mini_missions_v1_port/wheat_and_chaff/level_image",
	small_level_image = "level_image_mini_missions_v1_port_wheat_and_chaff_small",
	small_level_image_material = "levels/mini_missions_v1_port/wheat_and_chaff/small_level_image",
	loading_screen = "loading_screen_mini_missions_v1_port_wheat_and_chaff",
	level_settings = mod:dofile("levels/mini_missions_v1_port/wheat_and_chaff/level_settings"),
	missions = mod:dofile("levels/mini_missions_v1_port/wheat_and_chaff/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
	-- In conflict_directors.lua
	conflict_settings = "vt1_event_level_with_roaming",

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	-- group = "my_group",
	-- Sorts the levels in a row: Vermintide 1's map order
	group_order = 9,
	-- More packages to load with the level. The mod's package already has the level's resources.
	packages = {},
}
