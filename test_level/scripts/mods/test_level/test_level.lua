local mod = get_mod("test_level")

-- Adds the mod's levels
local levels = mod:dofile("scripts/mods/test_level/levels")

-- levels.lua has already reported that the Custom Missions Support mod is missing
if not mod.levels then
	return
end

mod:command("test_level", "- starts the test level", function()
	Managers.mechanism:debug_load_level(levels.test_level.key, 0)
end)
