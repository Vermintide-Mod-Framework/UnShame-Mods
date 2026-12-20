local mod = get_mod("custom_content")

-- Adds this mod's and the level mods' texts to the game's own table of extra texts, which Localize checks before the
-- game's strings files.

local vmf = get_mod("VMF")

-- Each mod's localization table, by mod name, as VMF loads it. This mod loads before the level mods.
local localization_tables = {}

mod:hook_safe(vmf, "initialize_mod_localization", function (owner, localization_table)
	localization_tables[owner:get_name()] = localization_table
end)

-- Every text this mod has added, by text id
local added_texts = {}

local function append(texts)
	for text_id, text in pairs(texts) do
		added_texts[text_id] = text
	end

	Managers.localizer:append_backend_localizations(texts)
end

-- Returns each text of a mod's localization table in the player's language, by text id
local function resolve(owner, localization_table)
	local texts = {}

	for text_id in pairs(localization_table) do
		texts[text_id] = vmf.quick_localize(owner, text_id)
	end

	return texts
end

-- The options menu makes a new localization manager when the language changes, so the texts are added to it again
mod:hook_safe(LocalizationManager, "init", function (self)
	self:append_backend_localizations(added_texts)
end)

-- The text id of a level mod's name, for a map group without a text id of its own
mod._mod_name_text_id = function (owner)
	return "custom_content_mod_name_" .. owner:get_name()
end

-- Adds every text in a level mod's localization file, and the mod's name
mod._add_mod_texts = function (owner)
	append(resolve(owner, localization_tables[owner:get_name()] or {}))
	append({ [mod._mod_name_text_id(owner)] = owner:get_readable_name() })
end

append(resolve(mod, mod:dofile("scripts/mods/custom_content/custom_content_localization")))
