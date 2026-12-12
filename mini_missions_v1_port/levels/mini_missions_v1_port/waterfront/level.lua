local mod = get_mod("mini_missions_v1_port")

local terror_events = mod:dofile("levels/mini_missions_v1_port/waterfront/terror_events")

-- Waterfront's definition for Custom Missions
return {
	display_name = "level_waterfront",
	description_text = "level_waterfront_description",
	level_name = "levels/mini_missions_v1_port/waterfront/world",
	-- The pictures are PNGs in the level's folder. Overwrite them with your own of the same size.
	level_image = "level_image_mini_missions_v1_port_waterfront",
	level_image_material = "levels/mini_missions_v1_port/waterfront/level_image",
	small_level_image = "level_image_mini_missions_v1_port_waterfront_small",
	small_level_image_material = "levels/mini_missions_v1_port/waterfront/small_level_image",
	loading_screen = "loading_screen_mini_missions_v1_port_waterfront",
	level_settings = mod:dofile("levels/mini_missions_v1_port/waterfront/level_settings"),
	missions = mod:dofile("levels/mini_missions_v1_port/waterfront/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
	-- Patrols walk the level's boss routes. The level's boss gizmo marks its map section, and no bosses spawn at it.
	boss_spawning_method = "hand_placed",
	boss_events = {
		max_events_of_this_kind = {
			event_boss = 0,
		},
	},

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	-- group = "my_group",
	-- Sorts the levels in a row: Vermintide 1's map order
	group_order = 12,
	-- More packages to load with the level. The mod's package already has the level's resources.
	packages = {},
}
