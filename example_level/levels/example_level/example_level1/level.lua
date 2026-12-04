local mod = get_mod("example_level")

-- Example Level1 level definition, passed to mod.levels:add in levels.lua
local terror_events = mod:dofile("levels/example_level/example_level1/terror_events")

return {
	display_name = "level_example_level1",
	description_text = "level_example_level1_description",
	level_name = "levels/example_level/example_level1/world",
	level_settings = mod:dofile("levels/example_level/example_level1/level_settings"),
	missions = mod:dofile("levels/example_level/example_level1/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
}
