local mod = get_mod("red_moon_inn")

local terror_events = mod:dofile("levels/red_moon_inn/red_moon_inn/terror_events")

-- These packages hold the keep's occlusion data, which hides parts of the inn, so the inn doesn't load them. It still
-- loads the keep's other packages, because they also contain the menu preview levels, the keep's dialogue and the
-- handbook.
local TOME_PACKAGES = "^resource_packages/levels/tomes/"

local function without_tomes(packages)
	local kept = {}

	for _, package in ipairs(packages) do
		if not package:find(TOME_PACKAGES) then
			kept[#kept + 1] = package
		end
	end

	return kept
end

-- The Red Moon Inn's definition for Custom Missions. It's a hub, so it's kept off the map.
return {
	display_name = "level_red_moon_inn",
	description_text = "level_red_moon_inn_description",
	level_name = "levels/red_moon_inn/red_moon_inn/world",
	-- The inn's sign, in the shape of the keep's picture. The lobby browser shows it.
	level_image = "level_image_red_moon_inn",
	level_image_material = "materials/ui/level_images/red_moon_inn",
	loading_screen = "red_moon_inn",
	level_settings = mod:dofile("levels/red_moon_inn/red_moon_inn/level_settings"),
	missions = mod:dofile("levels/red_moon_inn/red_moon_inn/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,

	-- true keeps the level off the map
	hidden = true,
	-- The keep's packages
	packages = without_tomes(LevelSettings.inn_level.packages),
}
