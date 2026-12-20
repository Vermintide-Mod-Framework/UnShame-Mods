local mod = get_mod("custom_content")

-- Adds declared levels to LevelSettings and creates the statistics the game keeps for every level.

-- These defaults suit a level whose resources come with its mod, in the mod's own package or in its package field. So
-- the level loads no game packages unless it lists them.
local DEFAULT_SETTINGS = {
	-- The game gives its own levels this when it starts. The loading screen picks its music by it.
	mechanism = "adventure",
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
	description_text = "custom_content_empty",
}

-- The LevelSettings fields every level needs
local REQUIRED_SETTINGS = { "level_name", "display_name" }

-- The fields of a level's definition. level_settings holds the level's LevelSettings fields. This mod reads the others.
local OWN_FIELDS = {
	-- Called in place of a mod reload that's asked for in the level.
	on_reload = true,
	achievements = true,
	-- Entries for the game's conflict tables, by table and name.
	conflict_settings = true,
	-- The level's dialogue files, and whether it leaves out the dialogue the game loads in every level.
	dialogue = true,
	-- Entries for other game tables, such as area damage templates, by table and name.
	game_tables = true,
	-- Mission templates for the level's missions, by name.
	mission_templates = true,
	-- A package of the level's mod that's loaded with the level.
	package = true,
	level_settings = true,
	missions = true,
	-- The level's names for each network lookup.
	network_names = true,
	-- The material of the level's loading screen.
	loading_screen = true,
	-- Keeps the level off the map.
	hidden = true,
	-- The text id of the level's row on the map. Levels with the same group share a row.
	group = true,
	-- Sorts the levels in a group.
	group_order = true,
	-- The materials that hold the level's picture and its small picture.
	level_image_material = true,
	small_level_image_material = true,
	-- The level's terror events and random chunks.
	terror_events = true,
	weighted_random_terror_events = true,
}

-- The files whose UI renderers draw mission pictures.
local LEVEL_IMAGE_RENDERER_CREATORS = { "ingame_ui", "level_end_view_base" }

-- The file that creates the UI renderer which draws the small mission pictures: the in-game UI, for the lobby browser's
-- list of games.
local SMALL_LEVEL_IMAGE_RENDERER_CREATOR = "ingame_ui"

local vmf = get_mod("VMF")

local HEROES = { "bright_wizard", "wood_elf", "empire_soldier", "witch_hunter", "dwarf_ranger" }

-- The custom levels by key. Each entry has the mod that declared the level, the name the mod gave it and the fields
-- from OWN_FIELDS.
mod._registered_levels = {}

-- Returns the map name of a level's group, or its mod's name if it has no group.
mod._group_name = function (entry)
	return entry.group and Localize(entry.group) or entry.owner:get_readable_name()
end

-- Returns the groups of the given levels in map order. Each has a name and a list of level keys.
mod._level_groups = function (level_keys)
	local groups = {}
	local by_key = {}

	for _, level_key in ipairs(level_keys) do
		local entry = mod._registered_levels[level_key]
		local key = entry.group or entry.owner
		local group = by_key[key]

		if not group then
			group = {
				name = mod._group_name(entry),
				-- Orders groups with the same name
				id = entry.group or entry.owner:get_name(),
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
			local order_a = mod._registered_levels[a].group_order or 0
			local order_b = mod._registered_levels[b].group_order or 0

			if order_a ~= order_b then
				return order_a < order_b
			end

			return a < b
		end)
	end

	return groups
end

-- Loadout lookups. Levels never add to these.
local LOADOUT_LOOKUPS = {
	traits = true,
	properties = true,
	weapon_skins = true,
	cosmetics = true,
	hero_names = true,
	equipment_slots = true,
}

-- Collects the names a level adds to each network lookup. It logs an error for a lookup that levels can't add to.
local function level_network_names(owner_name, level_key, declared, settings, missions, terror_events, achievements)
	local names = {}

	local function add(lookup_name, name)
		names[lookup_name] = names[lookup_name] or {}
		names[lookup_name][#names[lookup_name] + 1] = name
	end

	for lookup_name, list in pairs(declared or {}) do
		if lookup_name == "dialogues" then
			mod:error("Level '%s' of mod '%s' lists names for the network lookup 'dialogues'. Its lines are taken from its "
				.. "dialogue files instead.", level_key, owner_name)
		elseif LOADOUT_LOOKUPS[lookup_name] or type(rawget(NetworkLookup, lookup_name)) ~= "table" then
			mod:error("Level '%s' of mod '%s' lists names for the network lookup '%s', which levels can't add to.",
				level_key, owner_name, lookup_name)
		else
			for _, name in ipairs(list) do
				add(lookup_name, name)
			end
		end
	end

	for name in pairs(missions or {}) do
		add("mission_names", name)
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

	for _, achievement in ipairs(achievements or {}) do
		add("statistics", achievement.statistic)

		for _, part in ipairs(achievement.requirements or {}) do
			add("statistics", part.statistic)
		end
	end

	return names
end

-- Returns the names of the lines in a level's dialogue files, sorted. The files are read as the dialogue system reads
-- them (tag_query_loader.lua), but only the lines' names are kept. A file that isn't loaded yet is skipped, such as a
-- game file whose lines the game's lookup already has.
local function level_dialogue_lines(dialogue)
	local names = {}
	local environment = {
		OP = {},
		CombiningOP = {},
		math = math,
		define_rule = function () end,
		add_dialogues = function (dialogues)
			for name in pairs(dialogues) do
				names[name] = true
			end
		end,
	}

	for _, file_name in ipairs(dialogue and dialogue.files or {}) do
		if Application.can_get("lua", file_name) then
			local file_function = dofile(file_name)

			setfenv(file_function, environment)
			file_function()
		end
	end

	local lines = table.keys(names)

	table.sort(lines)

	return lines
end

-- Returns an achievement's parts, each with the name of the statistic it counts in, or nil if they are wrong: each
-- part needs an id of its own and a name. The part's id goes after a slash, so an achievement "a" with a part "b" and
-- an achievement "a_b" count in different statistics.
local function achievement_parts(achievement_statistic, declared)
	if type(declared) ~= "table" or #declared == 0 then
		return nil
	end

	local parts = {}
	local ids = {}

	for i, part in ipairs(declared) do
		if type(part) ~= "table" or type(part.id) ~= "string" or ids[part.id] or type(part.name) ~= "string" then
			return nil
		end

		ids[part.id] = true
		parts[i] = {
			id = part.id,
			name = part.name,
			statistic = achievement_statistic .. "/" .. part.id,
		}
	end

	return parts
end

-- Returns a level's achievements, each with the name of the statistic it counts in. If one of them is wrong, this
-- logs an error and returns nil. An achievement with parts (requirements) has as its goal the number of its parts.
-- The statistic is named with the mod's name, the level's and the achievement's id. No two loaded mods have the same
-- name, and the name is the same in a Toolcenter test run, so a level can write it in its flow.
local function level_achievements(owner_name, declared_key, declared)
	local achievements = {}
	local ids = {}

	for i, achievement in ipairs(declared) do
		local id = achievement.id
		local goal = achievement.goal or 1
		local statistic = owner_name .. "_" .. declared_key .. "_" .. tostring(id)
		local parts = achievement.requirements ~= nil and achievement_parts(statistic, achievement.requirements)

		if type(id) ~= "string" or ids[id] or type(achievement.name) ~= "string" or type(goal) ~= "number"
			or goal < 1 or goal % 1 ~= 0 or parts == nil or parts and achievement.goal ~= nil then
			mod:error("Level '%s' of mod '%s' has a wrong achievement: each one needs an id of its own, a name, and "
				.. "either a goal of 1 or more or parts (requirements), each with an id of its own and a name.",
				declared_key, owner_name)
			return nil
		end

		ids[id] = true
		achievements[i] = {
			id = id,
			name = achievement.name,
			desc = achievement.desc,
			icon = achievement.icon,
			display_completion_ui = achievement.display_completion_ui or false,
			goal = parts and #parts or goal,
			requirements = parts or nil,
			statistic = statistic,
			time_limit = achievement.time_limit,
			difficulty = achievement.difficulty,
		}
	end

	return achievements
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

-- Returns the key the game knows a mod's level by: the mod's Workshop id and the key the mod gave it.
local function game_level_key(owner, declared_key)
	return tostring(owner:get_internal_data("workshop_id")) .. "_" .. declared_key
end

-- Returns what's wrong with a level's definition, or nil if it has level_settings with the required fields.
local function definition_problem(declared)
	if type(declared.level_settings) ~= "table" then
		return "no level_settings table"
	end

	for _, field in ipairs(REQUIRED_SETTINGS) do
		if declared.level_settings[field] == nil then
			return string.format("no '%s' in level_settings", field)
		end
	end
end

-- Returns a level's LevelSettings: the defaults, then its level_settings.
local function level_settings(level_key, declared)
	local settings = table.clone(DEFAULT_SETTINGS)

	for field, value in pairs(declared.level_settings) do
		settings[field] = value
	end

	settings.level_id = level_key

	return settings
end

-- Puts a level in LevelSettings as soon as its mod adds it, or updates it. The game reads the starting level's
-- settings while it boots, before all mods have loaded, and a mod can make one of its levels the starting level, as the
-- Red Moon Inn does. The level is set up fully once all mods have loaded.
local function add_early_settings(level)
	if definition_problem(level.definition) then
		return
	end

	LevelSettings[level.key] = level_settings(level.key, level.definition)
end

-- The levels mods add, in order. They are registered once all mods have loaded, and can't be changed after that.
local added_levels = {}
local levels_registered = false

-- A level from mod.levels.
local Level = {}

Level.__index = Level

-- Returns the level's achievement with this id, or logs an error.
function Level:_achievement(id)
	local entry = mod._registered_levels[self.key]

	for _, level_achievement in ipairs(entry and entry.achievements or {}) do
		if level_achievement.id == id then
			return level_achievement
		end
	end

	self.mod:error("Level '%s' has no achievement '%s'.", self.name, tostring(id))
end

-- Adds 1 to an achievement's count for every player in the game, or for one with parts (requirements), marks the part
-- of an id done. Only the host counts: on a client this does nothing.
function Level:increment_achievement(id, part_id)
	local achievement = self:_achievement(id)

	if not achievement then
		return
	end

	local statistic = achievement.statistic

	if achievement.requirements then
		statistic = nil

		for _, part in ipairs(achievement.requirements) do
			if part.id == part_id then
				statistic = part.statistic
			end
		end

		if not statistic then
			self.mod:error("Achievement '%s' of level '%s' has no part '%s'.", id, self.name, tostring(part_id))
			return
		end
	end

	local network_manager = Managers.state.network
	local player = Managers.player:local_player()

	if not (network_manager and network_manager.is_server and player) then
		return
	end

	-- As the game's Increment All Players Statistics flow node does
	Managers.player:statistics_db():increment_stat(player:stats_id(), statistic)
	network_manager.network_transmit:send_rpc_clients("rpc_increment_stat", NetworkLookup.statistics[statistic])
end

-- Whether the player on this machine has completed an achievement
function Level:achievement_completed(id)
	local achievement = self:_achievement(id)
	local player = Managers.player:local_player()

	if not (achievement and player) then
		return false
	end

	return mod._achievement_count(Managers.player:statistics_db(), player:stats_id(), achievement) >= achievement.goal
end

-- A mod's levels, as mod.levels. Each level holds its name, key, mod and definition, and has the methods of Level.
local ModLevels = {}

ModLevels.__index = ModLevels

-- Returns a level that can still be changed, or nil with an error.
function ModLevels:_changeable(name, action)
	if levels_registered then
		self._mod:error("Level '%s' can't be %s once all mods have loaded.", name, action)
		return nil
	end

	local level = self._levels[name]

	if not level then
		self._mod:error("Level '%s' can't be %s: the mod hasn't added it.", name, action)
	end

	return level
end

-- Adds a level and returns it.
function ModLevels:add(name, definition)
	if levels_registered then
		self._mod:error("Level '%s' can't be added once all mods have loaded.", name)
		return nil
	end

	if self._levels[name] then
		self._mod:error("Level '%s' is added already.", name)
		return nil
	end

	local level = setmetatable({
		name = name,
		key = game_level_key(self._mod, name),
		mod = self._mod,
		definition = definition,
	}, Level)

	self._levels[name] = level
	added_levels[#added_levels + 1] = level
	add_early_settings(level)

	return level
end

-- Returns a level the mod added, or nil.
function ModLevels:get(name)
	return self._levels[name]
end

-- Sets fields of a level's definition and returns the level.
function ModLevels:update(name, fields)
	local level = self:_changeable(name, "updated")

	if level then
		for field, value in pairs(fields) do
			level.definition[field] = value
		end

		add_early_settings(level)
	end

	return level
end

-- Removes a level the mod added.
function ModLevels:remove(name)
	local level = self:_changeable(name, "removed")

	if level then
		self._levels[name] = nil
		table.remove(added_levels, table.find(added_levels, level))
		LevelSettings[level.key] = nil
	end
end

-- VMF creates each mod before running its script, so every mod gets its levels object first. Custom Missions has to
-- load before the mods that add levels.
mod:hook_safe(VMFMod, "init", function (self)
	self.levels = setmetatable({ _mod = self, _levels = {} }, ModLevels)
end)

-- The loading view shows a level's own loading screen. The level's mod package has its material.
mod:hook("LoadingView", "texture_resource_loaded", function (func, self, level_key, act_progression_index,
		game_difficulty, optional_loading_ui_package_name, ...)
	local entry = mod._registered_levels[level_key]

	if entry and entry.loading_screen then
		optional_loading_ui_package_name = entry.loading_screen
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
local function register(owner, declared_key, declared)
	local owner_name = owner:get_name()
	local level_key = game_level_key(owner, declared_key)
	local problem = definition_problem(declared)

	if problem then
		mod:error("Mod '%s' declares level '%s' with %s", owner_name, declared_key, problem)
		return
	end

	local settings = level_settings(level_key, declared)
	local entry = { owner = owner, name = declared_key }

	for field, value in pairs(declared) do
		if OWN_FIELDS[field] then
			entry[field] = value
		end
	end

	entry.achievements = declared.achievements and level_achievements(owner_name, declared_key, declared.achievements)
	entry.network_names = level_network_names(owner_name, declared_key, declared.network_names, settings,
		entry.missions, entry.terror_events, entry.achievements)
	-- The level's lines go in the dialogues lookup as one block (lookups.lua)
	entry.dialogue_lines = level_dialogue_lines(entry.dialogue)

	for _, game_table in ipairs(GAME_TABLES) do
		local lookup_name = game_table.network_lookup

		for name in pairs((entry.game_tables or {})[game_table.key] or {}) do
			entry.network_names[lookup_name] = entry.network_names[lookup_name] or {}
			table.insert(entry.network_names[lookup_name], name)
		end
	end

	-- Mission templates are added to the game's (mission_templates.lua). Missions name the template they use.
	for name, template in pairs(entry.mission_templates or {}) do
		MissionTemplates[name] = template
	end

	-- Missions are added to the game's, named as the game names its own (settings/missions.lua).
	for name, mission in pairs(entry.missions or {}) do
		mission.name = name
		Missions[name] = mission
	end

	mod._add_level_mod_texts(owner)

	-- A picture of the mod's own is given to every renderer that draws mission pictures. Without its material, a
	-- renderer crashes when it draws the picture.
	if entry.level_image_material then
		vmf.custom_textures(owner, settings.level_image)
		own_level_images[settings.level_image] = true

		for _, creator in ipairs(LEVEL_IMAGE_RENDERER_CREATORS) do
			vmf.inject_materials(owner, creator, entry.level_image_material)
		end
	end

	-- The lobby browser shows "?" for a small picture the game doesn't know, and VMF's custom textures don't count, so
	-- the picture is added to the game's own textures.
	if entry.small_level_image_material and settings.small_level_image then
		UIAtlasHelper.add_standalone_texture_by_name(settings.small_level_image)
		vmf.inject_materials(owner, SMALL_LEVEL_IMAGE_RENDERER_CREATOR, entry.small_level_image_material)
	end

	-- Adds the level's terror events and random chunks.
	if entry.terror_events then
		TerrorEventBlueprints[level_key] = entry.terror_events
		WeightedRandomTerrorEvents[level_key] = entry.weighted_random_terror_events

		-- A time challenge step names one of the level's achievements, by its id. The game reads the challenge by the
		-- achievement's statistic (add_time_challenge).
		local statistics = {}

		for _, achievement in ipairs(entry.achievements or {}) do
			statistics[achievement.id] = achievement.statistic
		end

		for _, event in pairs(entry.terror_events) do
			for _, element in ipairs(event) do
				local statistic = element.time_challenge_name and statistics[element.time_challenge_name]

				if statistic then
					element.time_challenge_name = statistic
				end
			end
		end

		-- Logs an error for a random chunk that names an event the level doesn't have.
		for chunk_name, chunk in pairs(entry.weighted_random_terror_events or {}) do
			for i = 1, #chunk, 2 do
				if not entry.terror_events[chunk[i]] then
					mod:error("Level '%s' of mod '%s' has a random terror event chunk '%s' with an event it doesn't have: '%s'.",
						declared_key, owner_name, chunk_name, tostring(chunk[i]))
				end
			end

			chunk.loaded_probability_table = LoadedDice.create_from_mixed(chunk)
		end
	end

	add_entries(CONFLICT_TABLES, entry.conflict_settings or {})
	add_entries(GAME_TABLES, entry.game_tables or {})

	-- The dialogue system reads these by the level's key when the level starts (dialogue_system.lua)
	if entry.dialogue then
		DialogueSettings.level_specific_load_files[level_key] = entry.dialogue.files
		DialogueSettings.blocked_auto_load_files[level_key] = entry.dialogue.block_auto_load_files or nil
	end

	LevelSettings[level_key] = settings
	mod._registered_levels[level_key] = entry
	add_statistics(level_key)

	for _, achievement in ipairs(entry.achievements or {}) do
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
	for level_key, entry in pairs(mod._registered_levels) do
		local settings = LevelSettings[level_key]

		if entry.level_image_material then
			settings.level_image = "level_image_any"
		end

		-- Without a small picture of its own, the game uses its "any" one.
		if entry.small_level_image_material then
			settings.small_level_image = nil
		end
	end
end

-- Sets up the hordes and registers every level that mods added with mod.levels.
local function register_all()
	set_up_hordes()

	for _, level in ipairs(added_levels) do
		register(level.mod, level.name, level.definition)
	end

	levels_registered = true
end

return {
	register_all = register_all,
	use_game_pictures = use_game_pictures,
}
