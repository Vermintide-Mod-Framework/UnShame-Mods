local mod = get_mod("mini_missions_v1_port")

local terror_events = mod:dofile("levels/mini_missions_v1_port/waterfront/terror_events")

-- Waterfront's definition for Custom Missions
return {
	level_settings = mod:dofile("levels/mini_missions_v1_port/waterfront/level_settings"),
	-- The materials of the level's pictures and its loading screen
	level_image_material = "levels/mini_missions_v1_port/waterfront/level_image",
	small_level_image_material = "levels/mini_missions_v1_port/waterfront/small_level_image",
	loading_screen = "loading_screen_mini_missions_v1_port_waterfront",
	missions = mod:dofile("levels/mini_missions_v1_port/waterfront/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
	conflict_settings = mod:dofile("levels/mini_missions_v1_port/waterfront/conflict_settings"),
	dialogue = mod:dofile("levels/mini_missions_v1_port/waterfront/dialogue"),

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	-- group = "my_group",
	-- Sorts the levels in a row: Vermintide 1's map order
	group_order = 12,

	-- Counted in mini_missions_v1_port.lua. Vermintide 1's challenges for the level are counted when the warehouses are
	-- escaped in time. The game then tells each player to finish the level to complete them, and keeps them only if the
	-- level is won. The patrol ones are counted when the level is won.
	achievements = {
		{
			id = "coordinated_assault_champion",
			name = "achievement_vt1_coordinated_assault_champion",
			desc = "achievement_vt1_coordinated_assault_description",
			display_completion_ui = true,
		},
		{
			id = "coordinated_assault_legend",
			name = "achievement_vt1_coordinated_assault_legend",
			desc = "achievement_vt1_coordinated_assault_description",
			display_completion_ui = true,
		},
		{
			id = "coordinated_assault_cataclysm",
			name = "achievement_vt1_coordinated_assault_cataclysm",
			desc = "achievement_vt1_coordinated_assault_description",
			display_completion_ui = true,
		},
		{
			id = "past_the_patrols_champion",
			name = "achievement_past_the_patrols_champion",
			desc = "achievement_past_the_patrols_description",
		},
		{
			id = "past_the_patrols_legend",
			name = "achievement_past_the_patrols_legend",
			desc = "achievement_past_the_patrols_description",
		},
		{
			id = "past_the_patrols_cataclysm",
			name = "achievement_past_the_patrols_cataclysm",
			desc = "achievement_past_the_patrols_description",
		},
	},
}
