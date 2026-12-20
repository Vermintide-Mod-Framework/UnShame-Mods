local mod = get_mod("custom_content")

-- Adds declared levels to LevelSettings and creates the statistics the game keeps for every level.

local ModLevels = mod:dofile("scripts/mods/custom_content/registry/ModLevels")
local RegisteredLevel = mod:dofile("scripts/mods/custom_content/registry/RegisteredLevel")

-- The files whose UI renderers draw mission pictures.
local LEVEL_IMAGE_RENDERER_CREATORS = { "ingame_ui", "level_end_view_base" }

-- The file that creates the UI renderer which draws the small mission pictures: the in-game UI, for the lobby browser's
-- list of games.
local SMALL_LEVEL_IMAGE_RENDERER_CREATOR = "ingame_ui"

local vmf = get_mod("VMF")

local HEROES = { "bright_wizard", "wood_elf", "empire_soldier", "witch_hunter", "dwarf_ranger" }

-- The registered levels' records by key
mod._registered_levels = {}

-- Returns the map name of a level's group, or its mod's name if it has no group.
mod._group_name = function (record)
	return record.definition.group and Localize(record.definition.group) or record.mod:get_readable_name()
end

-- Returns the groups of the given levels in map order. Each has a name and a list of level keys.
mod._level_groups = function (level_keys)
	local groups = {}
	local by_key = {}

	for _, level_key in ipairs(level_keys) do
		local record = mod._registered_levels[level_key]
		local group_text_id = record.definition.group
		local key = group_text_id or record.mod
		local group = by_key[key]

		if not group then
			group = {
				name = mod._group_name(record),
				text_id = group_text_id or mod._mod_name_text_id(record.mod),
				-- Orders groups with the same name
				id = group_text_id or record.mod:get_name(),
				level_keys = {},
			}
			by_key[key] = group
			groups[#groups + 1] = group
		end

		group.level_keys[#group.level_keys + 1] = level_key
	end

	table.sort(groups, function (a, b)
		if a.name ~= b.name then
			return a.name < b.name
		end

		return a.id < b.id
	end)

	for _, group in ipairs(groups) do
		table.sort(group.level_keys, function (a, b)
			local order_a = mod._registered_levels[a].definition.group_order or 0
			local order_b = mod._registered_levels[b].definition.group_order or 0

			if order_a ~= order_b then
				return order_a < order_b
			end

			return a < b
		end)
	end

	return groups
end

-- Returns a player's count for an achievement. For one with parts, it's the number of parts done.
mod._achievement_count = function (statistics_db, stats_id, achievement)
	if not achievement.requirements then
		return statistics_db:get_persistent_stat(stats_id, achievement.statistic) or 0
	end

	local done = 0

	for _, part in ipairs(achievement.requirements) do
		if (statistics_db:get_persistent_stat(stats_id, part.statistic) or 0) > 0 then
			done = done + 1
		end
	end

	return done
end

-- The names of level pictures that come from mods, as a set.
local own_level_images = {}

-- The vote and the settings windows read a mission picture's size from the atlas. A mod's own picture isn't in one, so
-- it gets the size of the game's mission pictures while they run.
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

-- MissionVotingUI is hooked by name, because the game loads it with the HUD, after mods have loaded.
mod:hook("MissionVotingUI", "_set_custom_game_presentation", with_level_image_size)

for _, class_name in ipairs({ "StartGameWindowSettings", "StartGameWindowAdventureModeSettings",
		"StartGameWindowTwitchGameSettings" }) do
	mod:hook(class_name, "_set_selected_level", with_level_image_size)
end

-- Adds a statistic at a path in StatisticsDefinitions.player. Its database_name makes the game save it with the
-- player's progress and load it back.
local function add_statistic(...)
	local path = { ... }
	local parent = StatisticsDefinitions.player

	for i = 1, #path - 1 do
		parent = parent[path[i]]
	end

	local name = path[#path]

	parent[name] = { value = 0, name = name, database_name = table.concat(path, "/"), source = "player_data" }
end

-- Sets the time limit and difficulties of a timed achievement, where the game's time challenge steps read them.
local function add_time_challenge(achievement)
	local lowest_rank = achievement.difficulty and DifficultySettings[achievement.difficulty].rank
	local difficulties = {}

	for difficulty, settings in pairs(DifficultySettings) do
		if not lowest_rank or settings.rank and settings.rank >= lowest_rank then
			difficulties[difficulty] = true
		end
	end

	QuestSettings[achievement.statistic] = achievement.time_limit
	QuestSettings.allowed_difficulties[achievement.statistic] = difficulties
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

-- The records of the levels mods add, in the order they were added
local added_records = {}

-- Whether all mods have loaded, after which levels can't be added, changed or removed
local closed = false

-- Puts a level in LevelSettings as soon as its mod adds or updates it, unless its definition is wrong. The game reads
-- the starting level's settings while it boots, before all mods have loaded, and a mod can make one of its levels the
-- starting level. The level is set up fully once all mods have loaded.
local function write_early_settings(record)
	if not record:validate() then
		LevelSettings[record.key] = record:build_level_settings()
	end
end

-- Returns the index and record of a level in added_records
local function find_added_record(level)
	for i, record in ipairs(added_records) do
		if record.key == level.key then
			return i, record
		end
	end
end

-- What each mod's levels tell the registry
local level_changes = {
	is_closed = function ()
		return closed
	end,
	level_added = function (level)
		local record = RegisteredLevel.new(level)

		added_records[#added_records + 1] = record
		write_early_settings(record)
	end,
	level_changed = function (level)
		local _, record = find_added_record(level)

		write_early_settings(record)
	end,
	level_removed = function (level)
		table.remove(added_records, (find_added_record(level)))
		LevelSettings[level.key] = nil
	end,
}

-- VMF creates each mod before running its script, so every mod gets mod.levels first. Custom Missions has to load
-- before the mods that add levels.
mod:hook_safe(VMFMod, "init", function (self)
	self.levels = ModLevels.new(self, level_changes)
end)

-- The loading view shows a level's own loading screen. The level's mod package has its material.
mod:hook("LoadingView", "texture_resource_loaded", function (func, self, level_key, act_progression_index,
		game_difficulty, optional_loading_ui_package_name, ...)
	local record = mod._registered_levels[level_key]

	if record and record.definition.loading_screen then
		optional_loading_ui_package_name = record.definition.loading_screen
	end

	return func(self, level_key, act_progression_index, game_difficulty, optional_loading_ui_package_name, ...)
end)

-- Sets up a list of horde variants as the game does: the dice that pick one by weight, and whether a variant has breeds
-- that can't come out of horde spawners (conflict_settings.lua)
local function set_up_horde_variants(variants)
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

-- Sets up a director's horde and pack spawning settings as the game sets up its own (conflict_settings.lua): the dice
-- of its horde pacing compositions and of its pack overrides. A level puts these straight into its director, as nothing
-- looks them up by name. Ones the director takes from the game's tables are set up already.
local function set_up_director_parts(director)
	for _, variants in pairs(director.horde and director.horde.compositions_pacing or {}) do
		if not variants.loaded_probs then
			set_up_horde_variants(variants)
		end
	end

	local pack_spawning = director.pack_spawning
	local roaming_set = pack_spawning and not pack_spawning.disabled and pack_spawning.roaming_set
	local override = roaming_set and roaming_set.breed_packs_override

	if override and not roaming_set.breed_packs_override_loaded_dice then
		local weights = {}

		for i = 1, #override do
			weights[i] = override[i][2]
		end

		roaming_set.breed_packs_override_loaded_dice = {
			LoadedDice.create(weights),
		}
	end
end

-- The conflict tables a level can add to, in set-up order. Directors come last, because finding a director's breeds
-- reads the horde wave compositions.
local CONFLICT_TABLES = {
	{
		key = "horde_compositions",
		name = "HordeCompositions",
		-- A list of variants for each difficulty
		set_up = function (_, composition)
			for _, variants in ipairs(composition) do
				set_up_horde_variants(variants)
			end
		end,
	},
	{
		key = "horde_compositions_pacing",
		name = "HordeCompositionsPacing",
		set_up = function (_, variants)
			set_up_horde_variants(variants)
		end,
	},
	{ key = "horde_wave_compositions", name = "HordeWaveCompositions" },
	{ key = "patrol_formations", name = "PatrolFormationSettings" },
	{
		key = "conflict_directors",
		name = "ConflictDirectors",
		-- Sets up the director, then lists the breeds it can spawn on each difficulty.
		set_up = function (name, director)
			director.name = name

			set_up_director_parts(director)

			director.contained_breeds = {}

			for _, difficulty in ipairs(Difficulties) do
				local breeds = {}

				ConflictUtils.find_conflict_director_breeds(director, difficulty, breeds)
				director.contained_breeds[difficulty] = breeds
			end
		end,
	},
}

-- The game's table at a path such as "AreaDamageTemplates.templates"
local function game_table_at(path)
	local game_table = _G

	for name in string.gmatch(path, "[^.]+") do
		game_table = rawget(game_table, name)
	end

	return game_table
end

-- The other game tables a level can add to, in its game_tables: the key there and the game's table. The game sends
-- the names in these tables as indices in the network lookup named here, and the level's names go in it.
local GAME_TABLES = {
	{ key = "area_damage_templates", name = "AreaDamageTemplates.templates", network_lookup = "area_damage_templates" },
	{
		key = "explosion_templates",
		name = "ExplosionTemplates",
		network_lookup = "explosion_templates",
		-- The game gives each its name (explosion_templates.lua), which explosions read
		set_up = function (name, template)
			template.name = name
		end,
	},
	-- Buffs made of the game's buff functions, perks and icons. The game's set-up of its buffs is for talents' texts,
	-- burn variants and DLCs' sub-buffs (buff_templates.lua), which a level's buff doesn't need.
	{ key = "buff_templates", name = "BuffTemplates", network_lookup = "buff_templates" },
	-- Each names the buff it gives every hero. The flow node Add Group Buff takes one by name.
	{ key = "group_buff_templates", name = "GroupBuffTemplates", network_lookup = "group_buff_templates" },
}

-- The network lookup of each game_tables key
local GAME_TABLE_LOOKUPS = {}

for _, game_table in ipairs(GAME_TABLES) do
	GAME_TABLE_LOOKUPS[game_table.key] = game_table.network_lookup
end

-- Adds a level's entries to the game's tables and sets them up. An entry replaces one of the same name. A table this
-- mod doesn't know is left alone, so a level made for a later version still loads.
local function add_entries(known_tables, entries)
	for _, known_table in ipairs(known_tables) do
		local game_table = game_table_at(known_table.name)

		for name, setting in pairs(entries[known_table.key] or {}) do
			if known_table.set_up then
				known_table.set_up(name, setting)
			end

			game_table[name] = setting
		end
	end
end

-- Adds a level that a mod declared, unless its definition is wrong. Its key starts with its mod's Workshop id, so no
-- game level or other mod's level has it.
local function register(record)
	local problem = record:validate()

	if problem then
		mod:error("Mod '%s' declares level '%s' with %s", record.mod:get_name(), record.name, problem)
		return
	end

	record:prepare(GAME_TABLE_LOOKUPS)

	local owner, declared_key, declared, level_key = record.mod, record.name, record.definition, record.key
	local owner_name = owner:get_name()
	local settings = record.settings

	-- Mission templates are added to the game's (mission_templates.lua). Missions name the template they use.
	for name, template in pairs(declared.mission_templates or {}) do
		MissionTemplates[name] = template
	end

	-- Missions are added to the game's, named as the game names its own (settings/missions.lua).
	for name, mission in pairs(declared.missions or {}) do
		mission.name = name
		Missions[name] = mission
	end

	mod._add_mod_texts(owner)

	-- A picture of the mod's own is given to every renderer that draws mission pictures. Without its material, a
	-- renderer crashes when it draws the picture.
	if declared.level_image_material then
		vmf.custom_textures(owner, settings.level_image)
		own_level_images[settings.level_image] = true

		for _, creator in ipairs(LEVEL_IMAGE_RENDERER_CREATORS) do
			vmf.inject_materials(owner, creator, declared.level_image_material)
		end
	end

	-- The lobby browser shows "?" for a small picture the game doesn't know, and VMF's custom textures don't count, so
	-- the picture is added to the game's own textures.
	if declared.small_level_image_material and settings.small_level_image then
		UIAtlasHelper.add_standalone_texture_by_name(settings.small_level_image)
		vmf.inject_materials(owner, SMALL_LEVEL_IMAGE_RENDERER_CREATOR, declared.small_level_image_material)
	end

	-- Adds the level's terror events and random chunks.
	if declared.terror_events then
		TerrorEventBlueprints[level_key] = declared.terror_events
		WeightedRandomTerrorEvents[level_key] = declared.weighted_random_terror_events

		-- Logs an error for a random chunk that names an event the level doesn't have.
		for chunk_name, chunk in pairs(declared.weighted_random_terror_events or {}) do
			for i = 1, #chunk, 2 do
				if not declared.terror_events[chunk[i]] then
					mod:error("Level '%s' of mod '%s' has a random terror event chunk '%s' with an event it doesn't have: '%s'.",
						declared_key, owner_name, chunk_name, tostring(chunk[i]))
				end
			end

			chunk.loaded_probability_table = LoadedDice.create_from_mixed(chunk)
		end
	end

	add_entries(CONFLICT_TABLES, declared.conflict_settings or {})
	add_entries(GAME_TABLES, declared.game_tables or {})

	-- The dialogue system reads these by the level's key when the level starts (dialogue_system.lua)
	if declared.dialogue then
		DialogueSettings.level_specific_load_files[level_key] = declared.dialogue.files
		DialogueSettings.blocked_auto_load_files[level_key] = declared.dialogue.block_auto_load_files or nil
	end

	LevelSettings[level_key] = settings
	mod._registered_levels[level_key] = record
	add_statistics(level_key)

	for _, achievement in ipairs(record.achievements) do
		add_statistic(achievement.statistic)

		for _, part in ipairs(achievement.requirements or {}) do
			add_statistic(part.statistic)
		end

		if achievement.time_limit then
			add_time_challenge(achievement)
		end
	end
end

-- Sets up every horde that mods added to HordeCompositions from their scripts. It runs once all mods have loaded, so a
-- horde two mods both add is set up once.
local function set_up_hordes()
	for _, composition in pairs(HordeCompositions) do
		for _, variants in ipairs(composition) do
			if not variants.loaded_probs then
				set_up_horde_variants(variants)
			end
		end
	end
end

-- A mod reload unloads the level mods, and their pictures' materials with them, but LevelSettings keeps the levels
-- until every mod has loaded again and they are added again. A menu opened in between would crash on a mod's own
-- picture, so the levels get the game's pictures until then.
local function use_game_pictures()
	for level_key, record in pairs(mod._registered_levels) do
		local settings = LevelSettings[level_key]

		if record.definition.level_image_material then
			settings.level_image = "level_image_any"
		end

		-- Without a small picture of its own, the game uses its "any" one.
		if record.definition.small_level_image_material then
			settings.small_level_image = nil
		end
	end
end

-- Sets up the hordes and registers the levels that mods added with mod.levels.
local function register_all()
	set_up_hordes()
	closed = true

	for _, record in ipairs(added_records) do
		register(record)
	end
end

return {
	register_all = register_all,
	use_game_pictures = use_game_pictures,
}
