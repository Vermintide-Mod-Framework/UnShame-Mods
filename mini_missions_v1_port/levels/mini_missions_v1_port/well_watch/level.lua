local mod = get_mod("mini_missions_v1_port")

local terror_events = mod:dofile("levels/mini_missions_v1_port/well_watch/terror_events")

-- Well Watch's definition for Custom Missions
return {
	level_settings = mod:dofile("levels/mini_missions_v1_port/well_watch/level_settings"),
	-- The materials of the level's pictures and its loading screen
	level_image_material = "levels/mini_missions_v1_port/well_watch/level_image",
	small_level_image_material = "levels/mini_missions_v1_port/well_watch/small_level_image",
	loading_screen = "loading_screen_mini_missions_v1_port_well_watch",
	missions = mod:dofile("levels/mini_missions_v1_port/well_watch/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
	conflict_settings = mod:dofile("levels/mini_missions_v1_port/well_watch/conflict_settings"),
	game_tables = mod:dofile("levels/mini_missions_v1_port/well_watch/game_tables"),
	dialogue = mod:dofile("levels/mini_missions_v1_port/well_watch/dialogue"),

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	-- group = "my_group",
	-- Sorts the levels in a row: Vermintide 1's map order
	group_order = 11,

	-- Counted in mini_missions_v1_port.lua
	achievements = {
		{
			id = "not_on_your_watch_champion",
			name = "achievement_vt1_not_on_your_watch_champion",
			desc = "achievement_vt1_not_on_your_watch_description",
		},
		{
			id = "not_on_your_watch_legend",
			name = "achievement_vt1_not_on_your_watch_legend",
			desc = "achievement_vt1_not_on_your_watch_description",
		},
		{
			id = "not_on_your_watch_cataclysm",
			name = "achievement_vt1_not_on_your_watch_cataclysm",
			desc = "achievement_vt1_not_on_your_watch_description",
		},
	},
}
