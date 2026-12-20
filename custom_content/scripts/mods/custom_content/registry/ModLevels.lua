local mod = get_mod("custom_content")

local Level = require("scripts/mods/custom_content/registry/Level")
local registry = require("scripts/mods/custom_content/registry")

-- A mod's levels, as mod.levels. Levels can be added until all mods have loaded.
local ModLevels = {}

ModLevels.__index = ModLevels

-- Makes a mod's levels. It tells the registry about each level the mod adds.
function ModLevels.new(owner)
	return setmetatable({ _mod = owner, _levels = {} }, ModLevels)
end

-- Adds a level and returns it.
function ModLevels:add(name, definition)
	if registry:is_closed() then
		self._mod:error("Level '%s' can't be added once all mods have loaded.", name)
		return nil
	end

	if self._levels[name] then
		self._mod:error("Level '%s' is added already.", name)
		return nil
	end

	local level = Level.new(self._mod, name, definition)

	self._levels[name] = level
	registry:add_level(level)

	return level
end

-- Returns a level the mod added, or nil.
function ModLevels:get(name)
	return self._levels[name]
end

return ModLevels
