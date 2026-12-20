local mod = get_mod("custom_content")

-- Adds this mod's and the level mods' texts to the game's own table of extra texts, which Localize checks before the
-- game's strings files.

local vmf = get_mod("VMF")

local registered_levels = require("scripts/mods/custom_content/registered_levels")

-- Each mod's localization table, by mod name, as VMF loads it. This mod loads before the level mods.
local localization_tables = {}

mod:hook_safe(vmf, "initialize_mod_localization", function (owner, localization_table)
	localization_tables[owner:get_name()] = localization_table
end)

local own_localization_table = mod:dofile("scripts/mods/custom_content/custom_content_localization")

-- Returns each text of a mod's localization table in the player's language, by text id
local function resolve(owner, localization_table)
	local texts = {}

	for text_id in pairs(localization_table) do
		texts[text_id] = vmf.quick_localize(owner, text_id)
	end

	return texts
end

-- The text id of a level mod's name, for a map group without a text id of its own
local function mod_name_text_id(owner)
	return "custom_content_mod_name_" .. owner:get_name()
end

local function add_mod_texts_to(localizer, owner)
	local texts = resolve(owner, localization_tables[owner:get_name()] or {})

	texts[mod_name_text_id(owner)] = owner:get_readable_name()
	localizer:append_backend_localizations(texts)
end

-- Adds every text in a level mod's localization file, and the mod's name
local function add_mod_texts(owner)
	add_mod_texts_to(Managers.localizer, owner)
end

-- The options menu makes a new localization manager when the language changes, so the texts are added to it again
mod:hook_safe(LocalizationManager, "init", function (self)
	local owners = {}

	self:append_backend_localizations(resolve(mod, own_localization_table))

	for _, level in pairs(registered_levels) do
		owners[level.mod] = true
	end

	for owner in pairs(owners) do
		add_mod_texts_to(self, owner)
	end
end)

Managers.localizer:append_backend_localizations(resolve(mod, own_localization_table))

return {
	mod_name_text_id = mod_name_text_id,
	add_mod_texts = add_mod_texts,
}
