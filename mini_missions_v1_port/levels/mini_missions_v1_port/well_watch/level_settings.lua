-- Well Watch's settings from Vermintide 1 (its level_settings.lua). The mod declares the level with them, and editor
-- test runs add them to the Content's LevelSettings.well_watch (level_settings_mod_tools.lua).

return {
	default_surface_material = "stone",
	-- The places the flow's location volumes name, which the game shows when a player enters one. The game makes its
	-- network list of locations from these.
	locations = {
		"location_courtyard_leftwell",
		"location_courtyard_rightwell",
		"location_courtyard_courtyard",
	},
	-- Vermintide 1's pickups for each difficulty, by Vermintide 2's difficulty names. Other difficulties take default.
	-- Vermintide 1's lorebook pages are left out: Vermintide 2 has no such pickup.
	pickup_settings = {
		default = {
			ammo = 4,
			grenades = 6,
			healing = 6,
			potions = 4,
		},
		normal = {
			ammo = 4,
			grenades = 6,
			healing = 10,
			potions = 4,
		},
		hard = {
			ammo = 4,
			grenades = 6,
			healing = 8,
			potions = 4,
		},
		harder = {
			ammo = 4,
			grenades = 6,
			healing = 6,
			potions = 4,
		},
		hardest = {
			ammo = 4,
			grenades = 6,
			healing = 6,
			potions = 4,
		},
	},
}
