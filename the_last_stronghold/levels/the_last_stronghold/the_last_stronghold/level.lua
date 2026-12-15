local mod = get_mod("the_last_stronghold")

local terror_events = mod:dofile("levels/the_last_stronghold/the_last_stronghold/terror_events")

-- The Last Stronghold's definition for Custom Missions. The level's settings are in level_settings.lua.
return {
	level_settings = mod:dofile("levels/the_last_stronghold/the_last_stronghold/level_settings"),
	-- The materials of the level's pictures and its loading screen
	level_image_material = "levels/the_last_stronghold/the_last_stronghold/level_image",
	small_level_image_material = "levels/the_last_stronghold/the_last_stronghold/small_level_image",
	loading_screen = "loading_screen_the_last_stronghold_the_last_stronghold",
	missions = mod:dofile("levels/the_last_stronghold/the_last_stronghold/missions"),
	mission_templates = mod:dofile("levels/the_last_stronghold/the_last_stronghold/mission_templates"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
	conflict_settings = mod:dofile("levels/the_last_stronghold/the_last_stronghold/conflict_settings"),
	dialogue = mod:dofile("levels/the_last_stronghold/the_last_stronghold/dialogue"),

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	-- group = "my_group",
	-- Sorts the levels in a row
	group_order = 0,
}
