-- Man the Ramparts' settings from Vermintide 1 (its level_settings.lua). The mod declares the level with them, and
-- editor test runs add them to the Content's LevelSettings.man_the_ramparts (level_settings_mod_tools.lua).

return {
	-- Text ids in the mod's localization file
	display_name = "level_man_the_ramparts",
	description_text = "level_man_the_ramparts_description",
	level_name = "levels/mini_missions_v1_port/man_the_ramparts/world",
	-- The picture on the map and the small picture in the lobby browser. They are PNGs in the level's folder.
	level_image = "level_image_mini_missions_v1_port_man_the_ramparts",
	small_level_image = "level_image_mini_missions_v1_port_man_the_ramparts_small",
	-- The level's own director, from conflict_settings.lua
	conflict_settings = "vt1_city_wall",
	-- Bosses spawn at the level's boss gizmos, and at most one rat ogre, as in Vermintide 1
	boss_spawning_method = "hand_placed",
	boss_events = {
		max_events_of_this_kind = {
			event_boss = 1,
		},
	},
	default_surface_material = "stone",
	-- Lohner's briefing on the loading screen, from the mod's sound bank. The game plays one of these at random.
	loading_screen_wwise_events = {
		"nik_loading_screen_city_wall_01",
		"nik_loading_screen_city_wall_02",
	},
	-- The places the flow's location volumes name, which the game shows when a player enters one. The game makes its
	-- network list of locations from these.
	locations = {
		"location_city_wall_tower_1",
		"location_city_wall_tower_2",
		"location_city_wall_tower_3",
		"location_city_wall_tower_4",
	},
	-- Vermintide 1's pickups for each difficulty, by Vermintide 2's difficulty names. Other difficulties take default.
	-- The loot counters on the map. Empty, as the level has no tomes or grimoires, so only the painting scraps show.
	loot_objectives = {},
	-- Vermintide 2 has no lorebook pages. Instead, 3 painting scraps spawn at the lorebook pages' spawners, as many as on
	-- Vermintide 2's own maps.
	pickup_settings = {
		default = {
			ammo = 8,
			grenades = 9,
			healing = 10,
			painting_scrap = 3,
			potions =12,
		},
		normal = {
			ammo = 8,
			grenades = 9,
			healing = 15,
			painting_scrap = 3,
			potions =12,
		},
		hard = {
			ammo = 8,
			grenades = 9,
			healing = 10,
			painting_scrap = 3,
			potions =12,
		},
		harder = {
			ammo = 8,
			grenades = 9,
			healing = 10,
			painting_scrap = 3,
			potions =12,
		},
		hardest = {
			ammo = 8,
			grenades = 9,
			healing = 10,
			painting_scrap = 3,
			potions =12,
		},
	},
}
