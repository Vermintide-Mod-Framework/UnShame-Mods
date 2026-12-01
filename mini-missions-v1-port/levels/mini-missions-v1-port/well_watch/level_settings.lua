-- Well Watch's settings from Vermintide 1 (its level_settings.lua), for LevelSettings.well_watch. Editor test runs add
-- them to the Content's LevelSettings.well_watch (level_settings_mod_tools.lua).

-- Vermintide 1 had a list of pickups for each of its difficulties (easy, normal, hard, nightmare, cataclysm), which
-- only differ in healing. Vermintide 2 looks them up by its difficulties' names, and takes default for the others.
-- Vermintide 1's lorebook pages are left out: Vermintide 2 has no such pickup.
local function pickups(healing)
	return {
		ammo = 4,
		grenades = 6,
		healing = healing,
		potions = 4,
	}
end

return {
	default_surface_material = "stone",
	pickup_settings = {
		default = pickups(6),
		normal = pickups(10),
		hard = pickups(8),
		harder = pickups(6),
		hardest = pickups(6),
	},
}
