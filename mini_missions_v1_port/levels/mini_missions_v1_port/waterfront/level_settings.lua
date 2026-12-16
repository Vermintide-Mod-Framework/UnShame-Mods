-- Waterfront's settings from Vermintide 1 (its level_settings.lua)

return {
	-- Text ids in the mod's localization file
	display_name = "level_waterfront",
	description_text = "level_waterfront_description",
	level_name = "levels/mini_missions_v1_port/waterfront/world",
	-- The picture on the map and the small picture in the lobby browser. They are PNGs in the level's folder.
	level_image = "level_image_mini_missions_v1_port_waterfront",
	small_level_image = "level_image_mini_missions_v1_port_waterfront_small",
	-- No boss events: the ferry's ogres and the patrol after the first area come from the level's own terror events
	boss_spawning_method = "bypassed",
	default_surface_material = "stone_wet",
	-- Lohner's briefing on the loading screen, from the mod's sound bank. The game plays one of these at random.
	loading_screen_wwise_events = {
		"nik_loading_screen_docks_01",
		"nik_loading_screen_docks_02",
	},
	-- The places the flow's location volumes name, which the game shows when a player enters one. The game makes its
	-- network list of locations from these.
	locations = {
		"location_docks_back_streets",
		"location_docks_backyard",
		"location_docks_docks",
		"location_docks_lumberyard",
		"location_docks_shipyard",
		"location_docks_warehouse",
	},
	-- Vermintide 1's pickups for each difficulty, by Vermintide 2's difficulty names. Other difficulties take default.
	-- The loot counters on the map. Empty, as the level has no tomes or grimoires, so only the painting scraps show.
	loot_objectives = {},
	-- Vermintide 2 has no lorebook pages. Instead, 3 painting scraps spawn at the lorebook pages' spawners, as many as on
	-- Vermintide 2's own maps.
	pickup_settings = {
		default = {
			ammo = 4,
			grenades = 4,
			healing = 6,
			painting_scrap = 3,
			potions =3,
		},
		normal = {
			ammo = 4,
			grenades = 4,
			healing = 11,
			painting_scrap = 3,
			potions =3,
		},
		hard = {
			ammo = 4,
			grenades = 4,
			healing = 7,
			painting_scrap = 3,
			potions =3,
		},
		harder = {
			ammo = 4,
			grenades = 4,
			healing = 6,
			painting_scrap = 3,
			potions =3,
		},
		hardest = {
			ammo = 4,
			grenades = 4,
			healing = 6,
			painting_scrap = 3,
			potions =3,
		},
	},
}
