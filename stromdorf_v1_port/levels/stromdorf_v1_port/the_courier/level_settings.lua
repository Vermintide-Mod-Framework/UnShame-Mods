-- The Courier's settings, from Vermintide 1's level_settings_dlc_stromdorf.lua
return {
	-- Text ids in the mod's localization file
	display_name = "level_the_courier",
	description_text = "level_the_courier_description",
	level_name = "levels/stromdorf_v1_port/the_courier/world",
	-- The picture on the map and the small picture in the lobby browser. They are PNGs in the level's folder.
	level_image = "level_image_stromdorf_v1_port_the_courier",
	small_level_image = "level_image_stromdorf_v1_port_the_courier_small",
	-- Bosses spawn at the level's boss gizmos, and at most one a game, as in Vermintide 1. The level has no patrol
	-- routes, and the game crashes when it picks a patrol without one.
	boss_spawning_method = "hand_placed",
	boss_events = {
		max_events_of_this_kind = {
			event_boss = 1,
			event_patrol = 0,
		},
	},
	default_surface_material = "grass",
	-- The passage where players need a torch
	darkness_settings = {
		volumes = {
			"environment_darkness",
		},
	},
	-- Lohner's briefing on the loading screen, from the mod's sound bank. The game plays one of these at random.
	loading_screen_wwise_events = {
		"nik_loading_screen_stromdorf_hills_01",
		"nik_loading_screen_stromdorf_hills_02",
	},
	-- The places the flow's location volumes name, which the game shows when a player enters one
	locations = {
		"location_stromdorf_hills_beach",
		"location_stromdorf_hills_hills",
		"location_stromdorf_hills_canyon",
		"location_stromdorf_hills_tower",
		"location_stromdorf_hills_marsh",
		"location_stromdorf_hills_cemetery",
		"location_stromdorf_hills_chamber",
		"location_stromdorf_hills_passage",
		"location_stromdorf_hills_gate",
	},
	-- The loot counters on the map: Vermintide 1's tomes and grimoire in the level
	loot_objectives = {
		grimoire = 1,
		tome = 2,
	},
	-- Vermintide 1's pickups for each difficulty, by Vermintide 2's difficulty names. Other difficulties take default.
	-- Vermintide 2 has no lorebook pages, so painting scraps spawn at their spawners instead.
	pickup_settings = {
		default = {
			ammo = 8,
			grenades = 9,
			healing = 12,
			painting_scrap = 3,
			potions = 10,
		},
		normal = {
			ammo = 8,
			grenades = 9,
			healing = 17,
			painting_scrap = 3,
			potions = 10,
		},
		hard = {
			ammo = 8,
			grenades = 9,
			healing = 12,
			painting_scrap = 3,
			potions = 10,
		},
		harder = {
			ammo = 8,
			grenades = 9,
			healing = 12,
			painting_scrap = 3,
			potions = 10,
		},
		hardest = {
			ammo = 8,
			grenades = 9,
			healing = 12,
			painting_scrap = 3,
			potions = 10,
		},
	},
}
