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
	-- The pictures are PNGs in the level's folder. Overwrite them with your own of the same size.
	level_image = "level_image_red_moon_inn_red_moon_inn",
	level_image_material = "levels/red_moon_inn/red_moon_inn/level_image",
	small_level_image = "level_image_red_moon_inn_red_moon_inn_small",
	small_level_image_material = "levels/red_moon_inn/red_moon_inn/small_level_image",
	loading_screen = "loading_screen_red_moon_inn_red_moon_inn",
	level_settings = mod:dofile("levels/red_moon_inn/red_moon_inn/level_settings"),
	missions = mod:dofile("levels/red_moon_inn/red_moon_inn/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,

	-- true keeps the level off the map
	hidden = true,
	-- The keep's packages
	packages = without_tomes(LevelSettings.inn_level.packages),
}
