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

-- The hordes. The game sets up each horde's weights when it loads its own (conflict_settings.lua), so the mod does that
-- for every horde without weights yet. The Mini-Missions mod defines the same hordes, so whichever of the two mods
-- loads second replaces them with tables that have none.
mod:dofile("levels/man_the_ramparts_v1_port/hordes")

for _, composition in pairs(HordeCompositions) do
	for _, variants in ipairs(composition) do
		if not variants.loaded_probs then
			local weights = {}

			for j, variant in ipairs(variants) do
				weights[j] = variant.weight

				for k = 1, #variant.breeds, 2 do
					if not Breeds[variant.breeds[k]].can_use_horde_spawners then
						variant.must_use_hidden_spawners = true
					end
				end
			end

			variants.loaded_probs = {
				LoadedDice.create(weights),
			}
		end
	end
end

-- The level ends as in Vermintide 1. When every player is in an end area, the level is completed first, which sends
-- lua_level_completed_triggered to the area's unit, and the game is won 0.4 seconds later. Vermintide 2 is won at once
-- and doesn't send the event.
local LEVEL_COMPLETE_DELAY = 0.4
local mod_level_key = nil

mod:hook("GameModeAdventure", "evaluate_end_conditions", function (func, self, round_started, dt, t, ...)
	if self._level_key ~= mod_level_key or script_data.disable_gamemode_end then
		return func(self, round_started, dt, t, ...)
	end

	if not self._level_completed and self:update_end_level_areas() then
		Managers.state.game_mode:complete_level()
		self.man_the_ramparts_won_at = t + LEVEL_COMPLETE_DELAY

		return false
	end

	if self.man_the_ramparts_won_at and t < self.man_the_ramparts_won_at then
		return false
	end

	return func(self, round_started, dt, t, ...)
end)

-- The loading screen's material (materials/ui/loading_screens), which the mod's package has
mod:hook("LoadingView", "texture_resource_loaded", function (func, self, level_key, act_progression_index, game_difficulty,
		optional_loading_ui_package_name, ...)
	if level_key == mod_level_key then
		optional_loading_ui_package_name = "loading_screen_" .. LEVEL_KEY
	end

	return func(self, level_key, act_progression_index, game_difficulty, optional_loading_ui_package_name, ...)
end)

-- The game knows the level by the key the Custom Missions mod gives it, so the end and the loading screen use that key
-- once it has loaded.
mod.on_all_mods_loaded = function ()
	local custom_levels = get_mod("custom_levels")

	if not custom_levels then
		mod:error("Vermintide 1 Man the Ramparts needs the Custom Missions mod.")
		return
	end

	mod_level_key = custom_levels.level_key(mod, LEVEL_KEY)
end

-- The level's, mission's and locations' texts, from Vermintide 1: every text of the mod's localization file but its
-- description
local TEXTS = {}

for text_id in pairs(mod:dofile("scripts/mods/man_the_ramparts_v1_port/man_the_ramparts_v1_port_localization")) do
	if text_id ~= "mod_description" then
		TEXTS[text_id] = true
	end
end

mod:hook("LocalizationManager", "_base_lookup", function (func, self, text_id, ...)
	if TEXTS[text_id] then
		return mod:localize(text_id)
	end

	return func(self, text_id, ...)
end)
