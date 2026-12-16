-- Well Watch's settings from Vermintide 1 (its level_settings.lua)

return {
	-- Text ids in the mod's localization file
	display_name = "level_well_watch",
	description_text = "level_well_watch_description",
	level_name = "levels/mini_missions_v1_port/well_watch/world",
	-- The picture on the map and the small picture in the lobby browser. They are PNGs in the level's folder.
	level_image = "level_image_mini_missions_v1_port_well_watch",
	small_level_image = "level_image_mini_missions_v1_port_well_watch_small",
	-- The level's own director, from conflict_settings.lua
	conflict_settings = "vt1_event_level_with_roaming",
	default_surface_material = "stone",
	-- Lohner's briefing on the loading screen, from the mod's sound bank. The game plays one of these at random.
	loading_screen_wwise_events = {
		"nik_loading_screen_courtyard_01",
	},
	-- The places the flow's location volumes name, which the game shows when a player enters one. The game makes its
	-- network list of locations from these.
	locations = {
		"location_courtyard_leftwell",
		"location_courtyard_rightwell",
		"location_courtyard_courtyard",
	},
	-- Vermintide 1's pickups for each difficulty, by Vermintide 2's difficulty names. Other difficulties take default.
	-- The loot counters on the map. Empty, as the level has no tomes or grimoires, so only the painting scraps show.
	loot_objectives = {},
	-- Vermintide 2 has no lorebook pages. Instead, 3 painting scraps spawn at the lorebook pages' spawners, as many as on
	-- Vermintide 2's own maps.
	pickup_settings = {
		default = {
			ammo = 4,
			grenades = 6,
			healing = 6,
			painting_scrap = 3,
			potions =4,
		},
		normal = {
			ammo = 4,
			grenades = 6,
			healing = 10,
			painting_scrap = 3,
			potions =4,
		},
		hard = {
			ammo = 4,
			grenades = 6,
			healing = 8,
			painting_scrap = 3,
			potions =4,
		},
		harder = {
			ammo = 4,
			grenades = 6,
			healing = 6,
			painting_scrap = 3,
			potions =4,
		},
		hardest = {
			ammo = 4,
			grenades = 6,
			healing = 6,
			painting_scrap = 3,
			potions =4,
		},
	},
}
