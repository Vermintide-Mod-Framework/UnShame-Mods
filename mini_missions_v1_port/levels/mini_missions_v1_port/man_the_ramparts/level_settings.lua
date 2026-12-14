-- Man the Ramparts' settings from Vermintide 1 (its level_settings.lua). The mod declares the level with them, and
-- editor test runs add them to the Content's LevelSettings.man_the_ramparts (level_settings_mod_tools.lua).

return {
	-- The level's own director, from conflict_directors.lua
	conflict_settings = "vt1_city_wall",
	default_surface_material = "stone",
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
