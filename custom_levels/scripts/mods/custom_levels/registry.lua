local mod = get_mod("custom_levels")

-- Adds declared levels to LevelSettings and creates the statistics the game keeps for every level.

-- These defaults suit a level whose resources are in its mod's own package. The mod manager loads that package with
-- the mod, so the level has no packages for the level transition to load.
local DEFAULT_SETTINGS = {
	packages = {},
	level_particle_effects = {},
	level_screen_effects = {},
	knocked_down_setting = "knocked_down",
	player_aux_bus_name = "environment_reverb_outside",
	source_aux_bus_name = "environment_reverb_outside_source",
	environment_state = "exterior",
	ambient_sound_event = "silent_default_world_sound",
	locations = {},
	level_image = "level_image_any",
	loading_ui_package_name = "loading_screen_1",
	description_text = "custom_levels_empty",
}

local REQUIRED_FIELDS = { "level_name", "display_name" }

-- These fields are only read by this mod, so they are kept out of LevelSettings:
-- hidden keeps the level off the map, group names the row the map shows it in, group_order sorts the levels in
-- a group, level_image_material is the material that holds the level's picture, and small_level_image_material the
-- one that holds its small picture. terror_events and weighted_random_terror_events are the level's terror events and
-- random chunks. network_names lists, by network lookup, the names the level brings that the game sends by index
-- (level_network_names).
local OWN_FIELDS = {
	network_names = true,
	hidden = true,
	group = true,
	group_order = true,
	level_image_material = true,
	small_level_image_material = true,
	terror_events = true,
	weighted_random_terror_events = true,
}

-- The files that create the UI renderers which draw mission pictures: the in-game UI (the map, the victory screen, the
-- lobby browser and the mission vote) and the level end view's score screen.
local LEVEL_IMAGE_RENDERER_CREATORS = { "ingame_ui", "level_end_view_base" }

-- The file that creates the UI renderer which draws the small mission pictures: the in-game UI, for the lobby browser's
-- list of games.
local SMALL_LEVEL_IMAGE_RENDERER_CREATOR = "ingame_ui"

local vmf = get_mod("VMF")

-- These fields are text ids that the level's mod has in its localization file.
local TEXT_FIELDS = { "display_name", "description_text", "group" }

local HEROES = { "bright_wizard", "wood_elf", "empire_soldier", "witch_hunter", "dwarf_ranger" }

-- The keys of the levels this mod has added to LevelSettings. It is kept through mod reloads, when LevelSettings
-- still has them.
local added_keys = mod:persistent_table("added_keys")

-- The paths in StatisticsDefinitions.player of the statistics created for each level.
local statistics = {}

mod.statistic_paths = statistics

-- The custom levels by key. Each entry has the mod that declared the level and the fields from OWN_FIELDS.
mod.levels = {}

-- The network lookups of players' loadouts: weapons' traits, properties and skins, cosmetics, heroes and equipment
-- slots. A level never adds to them, so they are left to the mods that add weapons and careers. Items aren't among
-- them, as a level can have its own, such as a torch.
local LOADOUT_LOOKUPS = {
	traits = true,
	properties = true,
	weapon_skins = true,
	cosmetics = true,
	hero_names = true,
	equipment_slots = true,
}

-- Returns the names a level brings that the game sends by their index in a network lookup, as lists by lookup: the
-- names the level lists in network_names, and those the game takes from a level itself (network_lookup.lua), which
-- are its terror events' flow events, its locations and its music won state. lookups.lua keeps them in the host's
-- order. Names for a loadout lookup, or a lookup the game doesn't have, are left out.
local function level_network_names(owner_name, level_key, declared, settings, terror_events)
	local names = {}

	local function add(lookup_name, name)
		names[lookup_name] = names[lookup_name] or {}
		names[lookup_name][#names[lookup_name] + 1] = name
	end

	for lookup_name, list in pairs(declared or {}) do
		if LOADOUT_LOOKUPS[lookup_name] or type(rawget(NetworkLookup, lookup_name)) ~= "table" then
			mod:error("Level '%s' of mod '%s' lists names for the network lookup '%s', which levels can't add to.",
				level_key, owner_name, lookup_name)
		else
			for _, name in ipairs(list) do
				add(lookup_name, name)
			end
		end
	end

	for _, event in pairs(terror_events or {}) do
		for _, element in ipairs(event) do
			if element.flow_event_name and not element.disable_network_send then
				add("terror_flow_events", element.flow_event_name)
			end
		end
	end

	for _, location in ipairs(settings.locations) do
		add("locations", location)
	end

	if settings.music_won_state then
		add("music_group_states", settings.music_won_state)
	end

	return names
end

-- The names of the levels' pictures that are their mods' own, as keys.
local own_level_images = {}

-- The mission vote and the game settings windows size the mission's picture by its atlas settings. A picture of a
-- mod's own isn't in an atlas, so the game found no settings and crashed. While these windows set the picture, it gets
-- the size of the game's own mission pictures.
local function with_level_image_size(func, ...)
	local get_atlas_settings = UIAtlasHelper.get_atlas_settings_by_texture_name
	local size = get_atlas_settings("level_image_any").size

	UIAtlasHelper.get_atlas_settings_by_texture_name = function (texture_name, ...)
		if own_level_images[texture_name] then
			return { size = size }
		end

		return get_atlas_settings(texture_name, ...)
	end

	func(...)

	UIAtlasHelper.get_atlas_settings_by_texture_name = get_atlas_settings
end

-- The classes are hooked by name, because the game only loads them with the windows.
mod:hook("MissionVotingUI", "_set_custom_game_presentation", with_level_image_size)

for _, class_name in ipairs({ "StartGameWindowSettings", "StartGameWindowAdventureModeSettings",
		"StartGameWindowTwitchGameSettings" }) do
	mod:hook(class_name, "_set_selected_level", with_level_image_size)
end

-- Adds a statistic definition at a path in StatisticsDefinitions.player. It has no database_name, so the game never
-- sends it to the backend.
local function add_statistic(...)
	local path = { ... }
	local parent = StatisticsDefinitions.player

	for i = 1, #path - 1 do
		parent = parent[path[i]]
	end

	local name = path[#path]

	parent[name] = { value = 0, persistent_value = 0, persistent_value_mirror = 0, name = name }
	statistics[#statistics + 1] = path
end

-- Adds the statistics the game keeps for each level in UnlockableLevels (statistics_definitions*.lua).
local function add_statistics(level_key)
	local player = StatisticsDefinitions.player

	add_statistic("completed_levels", level_key)
	add_statistic("played_levels_quickplay", level_key)
	add_statistic("played_levels_weekly_event", level_key)
	add_statistic("collected_grimoires", level_key)
	add_statistic("collected_tomes", level_key)
	add_statistic("collected_dice", level_key)
	add_statistic("collected_painting_scraps", level_key)

	for _, hero in ipairs(HEROES) do
		add_statistic("completed_levels_" .. hero, level_key)
	end

	local difficulty_name = level_key .. "_difficulty_completed"
	LevelDifficultyDBNames[level_key] = difficulty_name
	add_statistic("completed_levels_difficulty", difficulty_name)

	for career in pairs(player.completed_career_levels) do
		player.completed_career_levels[career][level_key] = {}

		for difficulty in pairs(DifficultySettings) do
			add_statistic("completed_career_levels", career, level_key, difficulty)
		end
	end

	-- Only some careers have a mission streak.
	for career in pairs(player.mission_streak) do
		add_statistic("mission_streak", career, level_key)
	end
end

-- Creates the level statistics for a player. The game only gives a saved value to statistics that have a
-- database_name, and it reads the saved value when a level ends, so they are created here with a saved value of 0.
-- The local player's kept values are then put back (progress.lua).
local function create_statistics(statistics_db, stats_id)
	for _, path in ipairs(statistics) do
		statistics_db:_get_or_create_stat(stats_id, 0, unpack(path))
	end

	mod.restore_progress(statistics_db, stats_id)
end

mod:hook_safe(StatisticsDatabase, "register", function (self, id, category)
	if category == "player" then
		create_statistics(self, id)
	end
end)

-- Returns the key the game knows a mod's level by: the mod's Workshop id and the key the mod declared. Level mods call
-- this to get the key of their own level.
mod.level_key = function (owner, declared_key)
	return tostring(owner:get_internal_data("workshop_id")) .. "_" .. declared_key
end

-- Adds a level that a mod declared, unless its key is taken or a required field is missing.
local function register(owner, declared_key, declared)
	local owner_name = owner:get_name()
	local level_key = mod.level_key(owner, declared_key)

	if rawget(LevelSettings, level_key) and not added_keys[level_key] then
		mod:error("Mod '%s' declares level '%s', which the game or another mod already has.", owner_name, level_key)
		return
	end

	for _, field in ipairs(REQUIRED_FIELDS) do
		if declared[field] == nil then
			mod:error("Mod '%s' declares level '%s' without '%s'.", owner_name, declared_key, field)
			return
		end
	end

	local settings = table.clone(DEFAULT_SETTINGS)
	local entry = { owner = owner }

	for field, value in pairs(declared) do
		if OWN_FIELDS[field] then
			entry[field] = value
		else
			settings[field] = value
		end
	end

	settings.level_id = level_key

	entry.network_names = level_network_names(owner_name, declared_key, declared.network_names, settings,
		entry.terror_events)

	for _, field in ipairs(TEXT_FIELDS) do
		if declared[field] then
			mod.add_text(declared[field], owner)
		end
	end

	-- A picture of the mod's own is given to every renderer that draws mission pictures. Without its material, a
	-- renderer crashes when it draws the picture.
	if entry.level_image_material then
		vmf.custom_textures(owner, settings.level_image)
		own_level_images[settings.level_image] = true

		for _, creator in ipairs(LEVEL_IMAGE_RENDERER_CREATORS) do
			vmf.inject_materials(owner, creator, entry.level_image_material)
		end
	end

	-- The lobby browser shows a small picture only if the game knows its texture name
	-- (LevelHelper.get_small_level_image), and the "?" picture otherwise. A picture of the mod's own is added to the
	-- game's textures that aren't in an atlas, which VMF's custom textures aren't counted among.
	if entry.small_level_image_material and settings.small_level_image then
		UIAtlasHelper.add_standalone_texture_by_name(settings.small_level_image)
		vmf.inject_materials(owner, SMALL_LEVEL_IMAGE_RENDERER_CREATOR, entry.small_level_image_material)
	end

	-- The terror events are set up as the game sets up its own levels' (terror_event_blueprints.lua).
	if entry.terror_events then
		settings.no_terror_events = false
		TerrorEventBlueprints[level_key] = entry.terror_events
		WeightedRandomTerrorEvents[level_key] = entry.weighted_random_terror_events

		for _, chunk in pairs(entry.weighted_random_terror_events or {}) do
			chunk.loaded_probability_table = LoadedDice.create_from_mixed(chunk)
		end
	end

	LevelSettings[level_key] = settings
	added_keys[level_key] = true
	mod.levels[level_key] = entry
	add_statistics(level_key)
end

-- Adds the levels from the custom_levels table of every mod.
local function register_all()
	local mods = get_mod("VMF").mods
	local mod_names = {}

	for mod_name, other_mod in pairs(mods) do
		if type(other_mod.custom_levels) == "table" then
			mod_names[#mod_names + 1] = mod_name
		end
	end

	table.sort(mod_names)

	for _, mod_name in ipairs(mod_names) do
		for declared_key, declared in pairs(mods[mod_name].custom_levels) do
			register(mods[mod_name], declared_key, declared)
		end
	end

	-- Players registered before the levels were added
	local statistics_db = Managers.player and Managers.player:statistics_db()

	if statistics_db then
		for stats_id in pairs(statistics_db.statistics) do
			create_statistics(statistics_db, stats_id)
		end
	end
end

return {
	register_all = register_all,
}
