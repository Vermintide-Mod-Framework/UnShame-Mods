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

	-- Counted in mini_missions_v1_port.lua, with a part for each difficulty. Vermintide 1's challenge for the level is
	-- counted when the warehouses are escaped in time. Once that completes it, the game tells each player to finish the
	-- level, and keeps the count only if the level is won. None the Wiser is counted when the level is won, and gets the
	-- same message once that completes it.
	achievements = {
		{
			id = "coordinated_assault",
			name = "achievement_vt1_coordinated_assault",
			desc = "achievement_vt1_coordinated_assault_description",
			display_completion_ui = true,
			requirements = mod:dofile("scripts/mods/mini_missions_v1_port/difficulty_parts"),
		},
		{
			id = "none_the_wiser",
			name = "achievement_none_the_wiser",
			desc = "achievement_none_the_wiser_description",
			display_completion_ui = true,
			requirements = mod:dofile("scripts/mods/mini_missions_v1_port/difficulty_parts"),
		},
	},
}
