-- Man the Ramparts' settings from Vermintide 1 (its level_settings.lua). The mod declares the level with them, and
-- editor test runs add them to the Content's LevelSettings.man_the_ramparts (level_settings_mod_tools.lua).

return {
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
	-- Vermintide 1's lorebook pages are left out: Vermintide 2 has no such pickup.
	pickup_settings = {
		default = {
			ammo = 8,
			grenades = 9,
			healing = 10,
			potions = 12,
		},
		normal = {
			ammo = 8,
			grenades = 9,
			healing = 15,
			potions = 12,
		},
		hard = {
			ammo = 8,
			grenades = 9,
			healing = 10,
			potions = 12,
		},
		harder = {
			ammo = 8,
			grenades = 9,
			healing = 10,
			potions = 12,
		},
		hardest = {
			ammo = 8,
			grenades = 9,
			healing = 10,
			potions = 12,
		},
	},
}
