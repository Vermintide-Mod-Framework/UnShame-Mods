-- Wheat and Chaff's settings, from Vermintide 1's level_settings.lua.

return {
	-- Text ids in the mod's localization file
	display_name = "level_wheat_and_chaff",
	description_text = "level_wheat_and_chaff_description",
	level_name = "levels/mini_missions_v1_port/wheat_and_chaff/world",
	-- The picture on the map and the small picture in the lobby browser. They are PNGs in the level's folder.
	level_image = "level_image_mini_missions_v1_port_wheat_and_chaff",
	small_level_image = "level_image_mini_missions_v1_port_wheat_and_chaff_small",
	-- No random bosses or patrols. The level's terror events send the rat ogres.
	boss_spawning_method = "bypassed",
	default_surface_material = "stone",
	-- Lohner's briefing on the loading screen, from the mod's sound bank. The game plays one of these at random.
	loading_screen_wwise_events = {
		"nik_loading_screen_farm_01",
		"nik_loading_screen_farm_02",
	},
	-- The places the flow's location volumes name, which the game shows when a player enters one. The game makes its
	-- network list of locations from these.
	locations = {
		"location_farm_left",
		"location_farm_middle",
		"location_farm_right",
	},
	-- The loot counters on the map. Empty, as the level has no tomes or grimoires, so only the painting scraps show.
	loot_objectives = {},
	-- Vermintide 1's pickups for each difficulty, by Vermintide 2's difficulty names. Other difficulties take default.
	-- Vermintide 2 has no lorebook pages. Instead, 3 painting scraps spawn at the lorebook pages' spawners, as many as on
	-- Vermintide 2's own maps.
	pickup_settings = {
		default = {
			ammo = 5,
			grenades = 6,
			healing = 7,
			painting_scrap = 3,
			potions =4,
		},
		normal = {
			ammo = 5,
			grenades = 6,
			healing = 12,
			painting_scrap = 3,
			potions =4,
		},
		hard = {
			ammo = 5,
			grenades = 6,
			healing = 9,
			painting_scrap = 3,
			potions =4,
		},
		harder = {
			ammo = 5,
			grenades = 6,
			healing = 7,
			painting_scrap = 3,
			potions =4,
		},
		hardest = {
			ammo = 5,
			grenades = 6,
			healing = 7,
			painting_scrap = 3,
			potions =4,
		},
	},
}
