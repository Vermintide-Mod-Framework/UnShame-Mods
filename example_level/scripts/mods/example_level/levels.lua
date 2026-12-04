-- Made by vmb from config.json, and made again by vmb add level and vmb sync, so changes here are lost. Each level's
-- definition is the level.lua in its folder.
local mod = get_mod("example_level")

if not mod.levels then
	mod:error("`Example Mission` mod must be lower than Custom Missions Support in your launcher's load order.")
	return {}
end

return {
	example_level = mod.levels:add("example_level", mod:dofile("levels/example_level/example_level/level")),
}
