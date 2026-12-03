-- Waterfront's settings from Vermintide 1 (its level_settings.lua). The mod declares the level with them, and editor
-- test runs add them to the Content's LevelSettings.waterfront (level_settings_mod_tools.lua).

return {
	default_surface_material = "stone_wet",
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
	-- Vermintide 1's lorebook pages are left out: Vermintide 2 has no such pickup.
	pickup_settings = {
		default = {
			ammo = 4,
			grenades = 4,
			healing = 6,
			potions = 3,
		},
		normal = {
			ammo = 4,
			grenades = 4,
			healing = 11,
			potions = 3,
		},
		hard = {
			ammo = 4,
			grenades = 4,
			healing = 7,
			potions = 3,
		},
		harder = {
			ammo = 4,
			grenades = 4,
			healing = 6,
			potions = 3,
		},
		hardest = {
			ammo = 4,
			grenades = 4,
			healing = 6,
			potions = 3,
		},
	},
}
