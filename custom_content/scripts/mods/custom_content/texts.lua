local mod = get_mod("custom_content")

-- Lets the game's Localize show texts from mods' localization files: this mod's own, and every text of the mods that
-- declare levels, such as their level names, missions and locations.

local vmf = get_mod("VMF")

-- The mod whose localization file has each text, by text id.
local owners = {}

-- The mods that declare levels, as a set.
local level_mods = {}

-- Texts every mod has, which VMF reads for each mod itself.
local VMF_TEXTS = {
	mod_name = true,
	mod_description = true,
}

-- Makes Localize look up a text in a mod's localization file.
mod._add_text = function (text_id, owner)
	owners[text_id] = owner
end

-- Makes Localize look up every text in a level mod's localization file.
mod._add_level_mod_texts = function (owner)
	level_mods[owner] = true
end

-- Texts this mod makes up while the game runs, such as the names of Okri's Challenges' parts, by text id
local made_texts = {}

-- Makes Localize give a text for a text id of this mod's own
mod._set_text = function (text_id, text)
	made_texts[text_id] = text
end

mod:hook("LocalizationManager", "_base_lookup", function (func, self, text_id, ...)
	if made_texts[text_id] then
		return made_texts[text_id]
	end

	local owner = owners[text_id]
	local text = owner and vmf.quick_localize(owner, text_id)

	if not VMF_TEXTS[text_id] then
		for level_mod in pairs(level_mods) do
			text = text or vmf.quick_localize(level_mod, text_id)
		end
	end

	if text then
		return text
	end

	return func(self, text_id, ...)
end)
