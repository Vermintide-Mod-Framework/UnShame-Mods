local mod = get_mod("example_level")

-- Example Level: its definition for the Custom Missions mod's mod.levels:add, which the mod's levels.lua calls
local terror_events = mod:dofile("levels/example_level/example_level/terror_events")

return {
	display_name = "level_example_level",
	description_text = "level_example_level_description",
	level_name = "levels/example_level/example_level/world",
	level_settings = mod:dofile("levels/example_level/example_level/level_settings"),
	missions = mod:dofile("levels/example_level/example_level/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
}
