-- A fake of the parts of the game and VMF that the mod's files use, made fresh for each test.

local game = {}

-- The game's table helpers (foundation/scripts/util/table.lua) that the mod uses
function table.clone(source)
	local copy = {}

	for key, value in pairs(source) do
		copy[key] = type(value) == "table" and table.clone(value) or value
	end

	return copy
end

function table.shallow_copy(source)
	local copy = {}

	for key, value in pairs(source) do
		copy[key] = value
	end

	return copy
end

function table.keys(source)
	local keys = {}

	for key in pairs(source) do
		keys[#keys + 1] = key
	end

	return keys
end

function table.clear(source)
	for key in pairs(source) do
		source[key] = nil
	end
end

function table.find(source, value)
	for index, entry in ipairs(source) do
		if entry == value then
			return index
		end
	end
end

-- Makes a fake VMF mod. Its errors, echoes and hooks are kept, so tests can read them.
function game.new_mod(name, workshop_id)
	local fake = {
		name = name,
		workshop_id = workshop_id,
		errors = {},
		echoes = {},
		hooks = {},
		commands = {},
		network = {},
		persistent = {},
	}

	function fake:get_name()
		return self.name
	end

	function fake:get_readable_name()
		return self.readable_name or self.name
	end

	function fake:get_internal_data(key)
		if key == "workshop_id" then
			return self.workshop_id
		end
	end

	function fake:error(text, ...)
		self.errors[#self.errors + 1] = string.format(text, ...)
	end

	function fake:echo(text, ...)
		self.echoes[#self.echoes + 1] = string.format(text, ...)
	end

	function fake:info()
	end

	function fake:warning()
	end

	function fake:localize(text_id)
		return text_id
	end

	for _, kind in ipairs({ "hook", "hook_safe", "hook_origin" }) do
		fake[kind] = function (self, target, method, func)
			self.hooks[#self.hooks + 1] = { kind = kind, target = target, method = method, func = func }
		end
	end

	function fake:persistent_table(table_name)
		self.persistent[table_name] = self.persistent[table_name] or {}

		return self.persistent[table_name]
	end

	function fake:network_register(message, func)
		self.network[message] = func
	end

	function fake:network_send()
	end

	function fake:command(command_name, _, func)
		self.commands[command_name] = func
	end

	function fake:dofile(path)
		return dofile(game.mod_folder .. "/" .. path .. ".lua")
	end

	return fake
end

-- Returns the function this mod hooked a method with. The method's name has to be hooked once.
function game.hook(method)
	local found

	for _, hook in ipairs(game.mod.hooks) do
		if hook.method == method then
			assert(not found, "More than one hook of " .. method)
			found = hook.func
		end
	end

	return assert(found, "No hook of " .. method)
end

-- A fake statistics database. Its values are by stats id, then by statistic.
function game.new_statistics_db(values)
	local db = { values = values or {}, increments = {} }

	function db:get_persistent_stat(stats_id, statistic)
		return (self.values[stats_id] or {})[statistic]
	end

	-- Returns a statistic whose persistent value is the database's own, as tests read it
	function db:_get_or_create_stat(stats_id, _, statistic)
		self.values[stats_id] = self.values[stats_id] or {}

		return setmetatable({}, {
			__newindex = function (_, key, value)
				if key == "persistent_value" then
					self.values[stats_id][statistic] = value
				end
			end,
		})
	end

	function db:increment_stat(stats_id, statistic)
		self.increments[#self.increments + 1] = { stats_id, statistic }
	end

	return db
end

-- Sets the game's globals and this mod's fake again, and forgets the mod's files, so they run again when required.
function game.reset()
	for path in pairs(package.loaded) do
		if string.find(path, "scripts/mods/custom_content/", 1, true) == 1 then
			package.loaded[path] = nil
		end
	end

	game.mod = game.new_mod("custom_content", "1000")
	game.vmf = game.new_mod("VMF")
	game.rpcs = {}
	game.injected_materials = {}

	function game.vmf.quick_localize(owner, text_id)
		return owner:get_name() .. ":" .. text_id
	end

	function game.vmf.custom_textures()
	end

	function game.vmf.inject_materials(_, creator, material)
		game.injected_materials[#game.injected_materials + 1] = { creator, material }
	end

	_G.UIAtlasHelper = {
		_ui_atlas_settings = {},
		has_atlas_settings_by_texture_name = function (texture_name)
			return UIAtlasHelper._ui_atlas_settings[texture_name] ~= nil
		end,
		get_atlas_settings_by_texture_name = function (texture_name)
			return UIAtlasHelper._ui_atlas_settings[texture_name]
		end,
	}

	-- A fake gui is a table of its materials by name.
	_G.Gui = {
		material = function (gui, name)
			return gui[name]
		end,
	}

	-- A fake of the game's localization manager, which keeps what is appended to it
	_G.LocalizationManager = {}
	LocalizationManager.__index = LocalizationManager

	function LocalizationManager.new()
		return setmetatable({ texts = {} }, LocalizationManager)
	end

	function LocalizationManager:append_backend_localizations(texts)
		for text_id, text in pairs(texts) do
			self.texts[text_id] = text
		end
	end

	local mods = { custom_content = game.mod, VMF = game.vmf }

	_G.get_mod = function (name)
		return mods[name]
	end

	_G.VMFMod = {}
	_G.Localize = function (text_id)
		return text_id
	end

	_G.Application = {
		can_get = function ()
			return false
		end,
	}

	_G.UISettings = { item_rarity_textures = { plentiful = "icon_bg_plentiful", exotic = "icon_bg_exotic" } }
	_G.UIPasses = {}
	_G.UITooltipPasses = { item_information_text = {} }
	_G.CanWieldAllItemTemplates = {}
	_G.AchievementTemplates = { achievements = {} }
	package.loaded["scripts/managers/achievements/achievements_outline"] = { categories = {} }
	game.commits = 0

	_G.LevelSettings = {}
	_G.Missions = {}
	_G.MissionTemplates = {}
	_G.TerrorEventBlueprints = {}
	_G.WeightedRandomTerrorEvents = {}
	_G.DialogueSettings = { level_specific_load_files = {}, blocked_auto_load_files = {} }
	_G.NetworkLookup = {
		level_keys = {},
		mission_ids = {},
		dialogues = {},
		statistics = {},
		mission_names = {},
		locations = {},
		terror_flow_events = {},
		music_group_states = {},
		buff_templates = {},
		traits = {},
	}
	_G.LoadedDice = {
		create = function (weights)
			return { weights = weights }
		end,
		create_from_mixed = function (chunk)
			return { mixed = chunk }
		end,
	}

	_G.HordeCompositions = {}
	_G.HordeCompositionsPacing = {}
	_G.HordeWaveCompositions = {}
	_G.PatrolFormationSettings = {}
	_G.ConflictDirectors = {}
	_G.Breeds = {}
	_G.Difficulties = { "normal", "hard" }
	_G.ConflictUtils = {
		find_conflict_director_breeds = function (_, difficulty, breeds)
			breeds[difficulty] = true
		end,
	}

	_G.AreaDamageTemplates = { templates = {} }
	_G.ExplosionTemplates = {}
	_G.BuffTemplates = {}
	_G.GroupBuffTemplates = {}

	_G.DifficultySettings = { normal = { rank = 2 }, hard = { rank = 3 }, cataclysm = { rank = 6 } }
	_G.QuestSettings = { allowed_difficulties = {} }
	_G.LevelDifficultyDBNames = {}
	_G.StatisticsDefinitions = {
		player = {
			completed_levels = {},
			played_levels_quickplay = {},
			played_levels_weekly_event = {},
			collected_grimoires = {},
			collected_tomes = {},
			collected_dice = {},
			collected_painting_scraps = {},
			completed_levels_bright_wizard = {},
			completed_levels_wood_elf = {},
			completed_levels_empire_soldier = {},
			completed_levels_witch_hunter = {},
			completed_levels_dwarf_ranger = {},
			completed_levels_difficulty = {},
			completed_career_levels = { es_mercenary = {} },
			mission_streak = { es_mercenary = {} },
		},
	}

	_G.Managers = {
		localizer = LocalizationManager.new(),
		state = {},
		backend = {
			commit = function ()
				game.commits = game.commits + 1
			end,
		},
		player = {
			local_player = function ()
				return { stats_id = function () return "local" end }
			end,
			statistics_db = function ()
				return game.statistics_db
			end,
		},
	}
	game.statistics_db = game.new_statistics_db()

	_G.ModManager = {}
	_G.LevelTransitionHandler = {}
	_G.GlobalResources = { loaded = true }
	_G.script_data = {}
	_G.EndZoneSettings = { end_zone_timer = 3 }
	package.loaded["scripts/settings/end_zone_settings"] = true
end

-- Makes the game this machine is in the host's, which counts achievements.
function game.host()
	Managers.state.network = {
		is_server = true,
		network_transmit = {
			send_rpc_clients = function (_, rpc, ...)
				game.rpcs[#game.rpcs + 1] = { rpc, ... }
			end,
		},
	}
end

-- Checks

local function describe(value)
	if type(value) ~= "table" then
		return type(value) == "string" and string.format("%q", value) or tostring(value)
	end

	local keys = table.keys(value)

	table.sort(keys, function (a, b)
		return tostring(a) < tostring(b)
	end)

	local parts = {}

	for _, key in ipairs(keys) do
		parts[#parts + 1] = tostring(key) .. " = " .. describe(value[key])
	end

	return "{ " .. table.concat(parts, ", ") .. " }"
end

local function same(a, b)
	if a == b then
		return true
	end

	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end

	for key, value in pairs(a) do
		if not same(value, b[key]) then
			return false
		end
	end

	for key in pairs(b) do
		if a[key] == nil then
			return false
		end
	end

	return true
end

-- Fails the test if actual isn't expected. Tables are compared by their contents.
function _G.expect_equal(actual, expected, what)
	if not same(actual, expected) then
		error(string.format("%s: expected %s, got %s", what or "value", describe(expected), describe(actual)), 2)
	end
end

-- Fails the test if value is false or nil.
function _G.expect(value, what)
	if not value then
		error(what or "expected a true value", 2)
	end
end

return game
