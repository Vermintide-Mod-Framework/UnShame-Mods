local mod = get_mod("man_the_ramparts_v1_port")

-- This mod adds Vermintide 1's Man the Ramparts to the game. It is one of the Vermintide 1 Mini-Missions mod's levels,
-- kept in a mod of its own for now, and set up the same way: its hordes, missions and terror events are Lua files in the
-- mod's levels folder, which editor test runs load too. The game has already loaded its own when the mod loads, so the
-- mod adds the level's to the game's tables here.

local LEVEL_KEY = "man_the_ramparts"
local LEVEL_FOLDER = "levels/man_the_ramparts_v1_port/man_the_ramparts"

-- The level's place on Vermintide 1's map
local MAP_ORDER = 7

-- Vermintide 1's conflict settings for the level (its conflict_settings.lua), which Vermintide 2 doesn't have: the
-- level's own pacing, and a rat ogre at one of the level's boss gizmos. Vermintide 1 could send a storm vermin patrol
-- from a gizmo instead, but Vermintide 2's patrols walk the level's patrol routes, which it doesn't have, so that is
-- left out.
local CONFLICT_DIRECTOR_NAME = "vt1_city_wall"

local director = {
	debug_color = "maroon",
	disabled = false,
	intensity = IntensitySettings.default,
	specials = SpecialsSettings.default,
	roaming = RoamingSettings.default,
	pack_spawning = PackSpawningSettings.default,
	horde = HordeSettings.default,
	pacing = PacingSettings.city_wall,
	boss = {
		disabled = false,
		boss_events = {
			chance_of_encampment = 0,
			debug_color = "deep_sky_blue",
			name = "boss_events",
			terror_events_using_packs = false,
			events = {
				"event_boss",
				"nothing",
			},
			event_lookup = {
				event_boss = {
					"boss_event_rat_ogre",
				},
			},
		},
		rare_events = BossSettings.default.rare_events,
	},
}

-- The game sets up which breeds each conflict director can spawn when it loads its own (conflict_settings.lua), so the
-- mod does that for its own, the same way.
director.name = CONFLICT_DIRECTOR_NAME
director.contained_breeds = {}

for _, difficulty in ipairs(Difficulties) do
	local breeds = {}

	ConflictUtils.find_conflict_director_breeds(director, difficulty, breeds)
	director.contained_breeds[difficulty] = breeds
end

ConflictDirectors[CONFLICT_DIRECTOR_NAME] = director

-- The Custom Missions mod adds the level to the game and its map. It is shown in a group named after this mod. Its
-- name, description, map picture, loading screen and conflict settings are Vermintide 1's, and its settings file has
-- the rest (pickups, locations and so on). The conflict settings are kept out of that file, as editor test runs read it
-- and the Content doesn't have the mod's conflict director. Bosses spawn at the level's boss gizmos, and at most one
-- rat ogre, as in Vermintide 1. The terror events are a Lua file in the level's folder, which editor test runs load too.
-- The game sends missions between players as their index in a network list, so the level lists its missions'
-- names in network_names, and the Custom Missions mod adds them to that list.
local terror_events, weighted_random_terror_events = unpack(mod:dofile(LEVEL_FOLDER .. "/terror_events"))
local mission_names = {}

for name in pairs(mod:dofile("levels/man_the_ramparts_v1_port/missions")) do
	mission_names[#mission_names + 1] = name
end

local settings = {
	display_name = "level_vt1_" .. LEVEL_KEY,
	description_text = "level_vt1_" .. LEVEL_KEY .. "_description",
	level_name = LEVEL_FOLDER .. "/world",
	level_image = "level_image_" .. LEVEL_KEY,
	level_image_material = "materials/ui/level_images/" .. LEVEL_KEY,
	loading_screen = "loading_screen_" .. LEVEL_KEY,
	group_order = MAP_ORDER,
	terror_events = terror_events,
	weighted_random_terror_events = weighted_random_terror_events,
	network_names = {
		mission_names = mission_names,
	},
	conflict_settings = CONFLICT_DIRECTOR_NAME,
	boss_spawning_method = "hand_placed",
	boss_events = {
		max_events_of_this_kind = {
			event_boss = 1,
		},
	},
}

for field, value in pairs(mod:dofile(LEVEL_FOLDER .. "/level_settings")) do
	settings[field] = value
end

mod.custom_levels = {
	[LEVEL_KEY] = settings,
}

-- The hordes. The Custom Missions mod sets up their weights.
mod:dofile("levels/man_the_ramparts_v1_port/hordes")

mod.on_all_mods_loaded = function ()
	if not get_mod("custom_levels") then
		mod:error("Vermintide 1 Man the Ramparts needs the Custom Missions mod.")
	end
end
