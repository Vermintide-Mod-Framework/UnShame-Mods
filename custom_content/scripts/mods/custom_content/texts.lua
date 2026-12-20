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

local function add_texts(texts)
	for text_id, text in pairs(texts) do
		added_texts[text_id] = text
	end

	Managers.localizer:append_backend_localizations(texts)
end

-- The options menu makes a new localization manager when the language changes, so the texts are added to it again
mod:hook_safe(LocalizationManager, "init", function (self)
	self:append_backend_localizations(added_texts)
end)

-- Adds a text from a mod's localization file
mod._add_text = function (text_id, owner)
	add_texts({ [text_id] = vmf.quick_localize(owner, text_id) })
end

-- Adds every text in a level mod's localization file
mod._add_level_mod_texts = function (owner)
	local texts = {}

	for text_id in pairs(localization_tables[owner:get_name()] or {}) do
		texts[text_id] = vmf.quick_localize(owner, text_id)
	end

	add_texts(texts)
end

-- Adds a text this mod makes while the game runs, such as the name of a part of Okri's Challenges
mod._set_text = function (text_id, text)
	add_texts({ [text_id] = text })
end
