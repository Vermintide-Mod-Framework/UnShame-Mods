-- Reaching Out's settings, from Vermintide 1's level_settings_dlc_stromdorf.lua
return {
	-- Text ids in the mod's localization file
	display_name = "level_reaching_out",
	description_text = "level_reaching_out_description",
	level_name = "levels/stromdorf_v1_port/reaching_out/world",
	-- The picture on the map and the small picture in the lobby browser. They are PNGs in the level's folder.
	level_image = "level_image_stromdorf_v1_port_reaching_out",
	small_level_image = "level_image_stromdorf_v1_port_reaching_out_small",
	-- Bosses spawn at the level's boss gizmos, and at most one a game, as in Vermintide 1. The level has no patrol
	-- routes, and the game crashes when it picks a patrol without one.
	boss_spawning_method = "hand_placed",
	boss_events = {
		max_events_of_this_kind = {
			event_boss = 1,
			event_patrol = 0,
		},
	},
	default_surface_material = "stone_wet",
	-- Lohner's briefing on the loading screen, from the mod's sound bank. The game plays one of these at random.
	loading_screen_wwise_events = {
		"nik_loading_screen_stromdorf_town_01",
		"nik_loading_screen_stromdorf_town_02",
	},
	-- The places the flow's location volumes name, which the game shows when a player enters one
	locations = {
		"location_stromdorf_coffin_road",
		"location_stromdorf_west_gate",
		"location_stromdorf_west_road",
		"location_stromdorf_market",
		"location_stromdorf_east_road",
		"location_stromdorf_alleys",
		"location_stromdorf_north_road",
		"location_stromdorf_tannery",
		"location_stromdorf_north_gate",
	},
	-- The loot counters on the map: Vermintide 1's tomes and grimoire in the level
	loot_objectives = {
		grimoire = 1,
		tome = 3,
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
