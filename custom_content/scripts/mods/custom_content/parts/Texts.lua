local mod = get_mod("custom_content")

local vmf = get_mod("VMF")

local level_groups = require("scripts/mods/custom_content/utils/level_groups")
local registry = require("scripts/mods/custom_content/registry")

-- Returns each text of a mod's localization table in the player's language, by text id
local function resolve(owner, localization_table)
	local texts = {}

	for text_id in pairs(localization_table) do
		texts[text_id] = vmf.quick_localize(owner, text_id)
	end

	return texts
end

local function add_mod_texts_to(localizer, localization_tables, owner)
	local texts = resolve(owner, localization_tables[owner:get_name()] or {})

	texts[level_groups.mod_name_text_id(owner)] = owner:get_readable_name()
	localizer:append_backend_localizations(texts)
end

-- Adds this mod's and the level mods' texts to the game's own table of extra texts, which Localize checks before the
-- game's strings files.
local Texts = {}

Texts.__index = Texts

-- Makes the part that adds texts and adds this mod's own.
function Texts.new()
	local self = setmetatable({
		-- Each mod's localization table, by mod name, as VMF loads it. This mod loads before the level mods.
		_localization_tables = {},
	}, Texts)
	local localization_tables = self._localization_tables

	mod:hook_safe(vmf, "initialize_mod_localization", function (owner, localization_table)
		localization_tables[owner:get_name()] = localization_table
	end)

	local own_localization_table = mod:dofile("scripts/mods/custom_content/custom_content_localization")

	-- The options menu makes a new localization manager when the language changes, so the texts are added to it again
	mod:hook_safe(LocalizationManager, "init", function (self)
		local owners = {}

		self:append_backend_localizations(resolve(mod, own_localization_table))

		for _, level in registry:levels() do
			owners[level.mod] = true
		end

		for owner in pairs(owners) do
			add_mod_texts_to(self, localization_tables, owner)
		end
	end)

	Managers.localizer:append_backend_localizations(resolve(mod, own_localization_table))

	return self
end

-- Adds every text in a level mod's localization file, and the mod's name
function Texts:add_level(record)
	add_mod_texts_to(Managers.localizer, self._localization_tables, record.mod)
end

return Texts
