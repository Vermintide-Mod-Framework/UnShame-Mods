local mod = get_mod("custom_levels")

-- Lets the game's Localize show texts from mods' localization files. The map shows level names, descriptions and
-- group names through Localize, and those texts are in the level mods' own files.

local vmf = get_mod("VMF")

-- The mod whose localization file has each text, by text id.
local owners = {}

-- Makes Localize look up a text in a mod's localization file.
mod.add_text = function (text_id, owner)
	owners[text_id] = owner
end

mod:hook("LocalizationManager", "_base_lookup", function (func, self, text_id, ...)
	local owner = owners[text_id]
	local text = owner and vmf.quick_localize(owner, text_id)

	if text then
		return text
	end

	return func(self, text_id, ...)
end)
