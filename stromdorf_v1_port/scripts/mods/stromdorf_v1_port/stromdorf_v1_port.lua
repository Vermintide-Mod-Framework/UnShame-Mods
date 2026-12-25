local mod = get_mod("stromdorf_v1_port")

-- Adds the mod's levels
local levels = mod:dofile("scripts/mods/stromdorf_v1_port/levels")

if not levels then
	return
end

-- Your mod code goes here.
-- https://vmf-docs.verminti.de
