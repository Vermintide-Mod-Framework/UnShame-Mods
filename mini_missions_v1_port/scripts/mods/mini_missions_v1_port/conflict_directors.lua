-- Vermintide 1's conflict settings for the levels (its conflict_settings.lua), which Vermintide 2 doesn't have, as
-- conflict directors the levels name.

local function conflict_director(settings)
	settings.debug_color = "maroon"
	settings.disabled = false
	settings.intensity = IntensitySettings.default
	settings.specials = SpecialsSettings.default
	settings.roaming = RoamingSettings.default
	settings.pack_spawning = PackSpawningSettings.default
	settings.horde = settings.horde or HordeSettings.default

	return settings
end

-- The default horde settings with the pacing's hordes off, for Well Watch. Vermintide 2's HordeSettings.disabled can't be
-- used: it is a copy made when the game loads, with the hordes there were then, so the mod's hordes aren't in it.
local NO_PACING_HORDES = {}

for key, value in pairs(HordeSettings.default) do
	NO_PACING_HORDES[key] = value
end

NO_PACING_HORDES.disabled = true

local CONFLICT_DIRECTORS = {
	-- No pacing and no bosses: the hordes come from the level's terror events
	vt1_event_level_with_roaming = conflict_director({
		pacing = PacingSettings.disabled,
		boss = BossSettings.disabled,
	}),
	-- Well Watch's, the same without the pacing's hordes, as its event leaves the pacing on so that the specials director
	-- goes on spawning specials during it
	vt1_well_watch = conflict_director({
		pacing = PacingSettings.disabled,
		boss = BossSettings.disabled,
		horde = NO_PACING_HORDES,
	}),
}

-- The game sets up which breeds each conflict director can spawn when it loads its own (conflict_settings.lua), so the
-- mod does that for the mod's, the same way.
for name, director in pairs(CONFLICT_DIRECTORS) do
	director.name = name
	director.contained_breeds = {}

	for _, difficulty in ipairs(Difficulties) do
		local breeds = {}

		ConflictUtils.find_conflict_director_breeds(director, difficulty, breeds)
		director.contained_breeds[difficulty] = breeds
	end

	ConflictDirectors[name] = director
end
