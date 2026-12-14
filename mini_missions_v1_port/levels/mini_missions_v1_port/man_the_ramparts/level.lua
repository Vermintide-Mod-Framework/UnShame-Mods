local mod = get_mod("mini_missions_v1_port")

local terror_events = mod:dofile("levels/mini_missions_v1_port/man_the_ramparts/terror_events")

-- Man the Ramparts' definition for Custom Missions
return {
	display_name = "level_man_the_ramparts",
	description_text = "level_man_the_ramparts_description",
	level_name = "levels/mini_missions_v1_port/man_the_ramparts/world",
	-- The pictures are PNGs in the level's folder. Overwrite them with your own of the same size.
	level_image = "level_image_mini_missions_v1_port_man_the_ramparts",
	level_image_material = "levels/mini_missions_v1_port/man_the_ramparts/level_image",
	small_level_image = "level_image_mini_missions_v1_port_man_the_ramparts_small",
	small_level_image_material = "levels/mini_missions_v1_port/man_the_ramparts/small_level_image",
	loading_screen = "loading_screen_mini_missions_v1_port_man_the_ramparts",
	level_settings = mod:dofile("levels/mini_missions_v1_port/man_the_ramparts/level_settings"),
	missions = mod:dofile("levels/mini_missions_v1_port/man_the_ramparts/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,
	conflict_directors = mod:dofile("levels/mini_missions_v1_port/man_the_ramparts/conflict_directors"),
	-- Bosses spawn at the level's boss gizmos, and at most one rat ogre, as in Vermintide 1
	boss_spawning_method = "hand_placed",
	boss_events = {
		max_events_of_this_kind = {
			event_boss = 1,
		},
	},

	-- true keeps the level off the map
	hidden = true,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	-- group = "my_group",
	-- Sorts the levels in a row: Vermintide 1's map order
	group_order = 7,
}
