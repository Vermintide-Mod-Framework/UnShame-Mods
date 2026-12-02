-- Black Powder's settings from Vermintide 1 (its level_settings.lua). The mod declares the level with them, and editor
-- test runs add them to the Content's LevelSettings.black_powder (level_settings_mod_tools.lua).

-- Vermintide 1 had a list of pickups for each of its difficulties (easy, normal, hard, nightmare, cataclysm).
-- Vermintide 2 looks them up by its difficulties' names, and takes default for the others. Vermintide 1's lorebook
-- pages are left out: Vermintide 2 has no such pickup.
local function pickups(healing, ammo, potions, grenades)
	return {
		ammo = ammo,
		grenades = grenades,
		healing = healing,
		potions = potions,
	}
end

return {
	default_surface_material = "stone",
	-- The places the flow's location volumes name, which the game shows when a player enters one. The game makes its
	-- network list of locations from these.
	locations = {
		"location_bridge_port",
		"location_bridge_underbelly",
	},
	pickup_settings = {
		default = pickups(7, 3, 4, 2),
		normal = pickups(12, 4, 5, 4),
		hard = pickups(7, 3, 4, 2),
		harder = pickups(7, 3, 4, 2),
		hardest = pickups(7, 3, 4, 2),
	},
}
