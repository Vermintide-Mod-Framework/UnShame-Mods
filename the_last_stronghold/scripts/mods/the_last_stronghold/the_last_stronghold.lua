local mod = get_mod("the_last_stronghold")

-- Adds the mod's levels
local levels = mod:dofile("scripts/mods/the_last_stronghold/levels")

if not levels then
	return
end

-- Your mod code goes here.
-- https://vmf-docs.verminti.de
