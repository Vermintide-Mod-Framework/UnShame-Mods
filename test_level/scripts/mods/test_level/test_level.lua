local mod = get_mod("test_level")

-- Adds the mod's levels
local levels = mod:dofile("scripts/mods/test_level/levels")

if not levels then
	return
end
