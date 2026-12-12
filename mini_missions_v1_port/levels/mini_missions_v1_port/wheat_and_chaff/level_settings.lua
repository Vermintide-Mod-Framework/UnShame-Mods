-- Wheat and Chaff's settings from Vermintide 1 (its level_settings.lua)

return {
	default_surface_material = "stone",
	-- The places the flow's location volumes name, which the game shows when a player enters one. The game makes its
	-- network list of locations from these.
	locations = {
		"location_farm_left",
		"location_farm_middle",
		"location_farm_right",
	},
	-- Vermintide 1's pickups for each difficulty, by Vermintide 2's difficulty names. Other difficulties take default.
	-- The loot counters on the map. Empty, as the level has no tomes or grimoires, so only the painting scraps show.
	loot_objectives = {},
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
