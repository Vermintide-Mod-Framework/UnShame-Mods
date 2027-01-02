-- Black Powder's settings, from Vermintide 1's level_settings.lua.

return {
	-- Text ids in the mod's localization file
	display_name = "level_black_powder",
	description_text = "level_black_powder_description",
	level_name = "levels/mini_missions_v1_port/black_powder/world",
	-- The picture on the map and the small picture in the lobby browser. They are PNGs in the level's folder.
	level_image = "level_image_mini_missions_v1_port_black_powder",
	small_level_image = "level_image_mini_missions_v1_port_black_powder_small",
	-- The level's own director, from conflict_settings.lua
	conflict_settings = "vt1_black_powder",
	-- No random bosses or patrols. The level's terror event sends the rat ogres.
	boss_spawning_method = "bypassed",
	default_surface_material = "stone",
	-- Lohner's briefing on the loading screen, from the mod's sound bank. The game plays one of these at random.
	loading_screen_wwise_events = {
		"nik_loading_screen_bridge_01",
		"nik_loading_screen_bridge_02",
		"nik_loading_screen_bridge_03",
		"nik_loading_screen_bridge_04",
	},
	-- The places the flow's location volumes name, which the game shows when a player enters one. The game makes its
	-- network list of locations from these.
	locations = {
		"location_bridge_port",
		"location_bridge_underbelly",
	},
	-- The loot counters on the map. Empty, as the level has no tomes or grimoires, so only the painting scraps show.
	loot_objectives = {},
	-- Vermintide 1's pickups for each difficulty, by Vermintide 2's difficulty names. Other difficulties take default.
	-- Vermintide 2 has no lorebook pages. Instead, 3 painting scraps spawn at the lorebook pages' spawners, as many as on
	-- Vermintide 2's own maps.
	pickup_settings = {
		default = {
			ammo = 3,
			grenades = 2,
			healing = 7,
			painting_scrap = 3,
			potions =4,
		},
		normal = {
			ammo = 4,
			grenades = 4,
			healing = 12,
			painting_scrap = 3,
			potions =5,
		},
		hard = {
			ammo = 3,
			grenades = 2,
			healing = 7,
			painting_scrap = 3,
			potions =4,
		},
		harder = {
			ammo = 3,
			grenades = 2,
			healing = 7,
			painting_scrap = 3,
			potions =4,
		},
		hardest = {
			ammo = 3,
			grenades = 2,
			healing = 7,
			painting_scrap = 3,
			potions =4,
		},
	},
}
