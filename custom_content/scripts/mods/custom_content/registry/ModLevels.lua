local mod = get_mod("custom_content")

local Level = mod:dofile("scripts/mods/custom_content/registry/Level")

-- A mod's levels, as mod.levels. Levels can be added, changed and removed until all mods have loaded.
local ModLevels = {}

ModLevels.__index = ModLevels

-- Makes a mod's levels. It tells the registry about each level the mod adds, changes or removes.
function ModLevels.new(owner, registry)
	return setmetatable({ _mod = owner, _levels = {}, _registry = registry }, ModLevels)
end

-- Returns a level that can still be changed, or nil with an error.
function ModLevels:_changeable(name, action)
	if self._registry.is_closed() then
		self._mod:error("Level '%s' can't be %s once all mods have loaded.", name, action)
		return nil
	end

	local level = self._levels[name]

	if not level then
		self._mod:error("Level '%s' can't be %s: the mod hasn't added it.", name, action)
	end

	return level
end

-- Adds a level and returns it.
function ModLevels:add(name, definition)
	if self._registry.is_closed() then
		self._mod:error("Level '%s' can't be added once all mods have loaded.", name)
		return nil
	end

	if self._levels[name] then
		self._mod:error("Level '%s' is added already.", name)
		return nil
	end

	local level = Level.new(self._mod, name, definition)

	self._levels[name] = level
	self._registry.level_added(level)

	return level
end

-- Returns a level the mod added, or nil.
function ModLevels:get(name)
	return self._levels[name]
end

-- Sets fields of a level's definition and returns the level.
function ModLevels:update(name, fields)
	local level = self:_changeable(name, "updated")

	if level then
		for field, value in pairs(fields) do
			level.definition[field] = value
		end

		self._registry.level_changed(level)
	end

	return level
end

-- Removes a level the mod added.
function ModLevels:remove(name)
	local level = self:_changeable(name, "removed")

	if level then
		self._levels[name] = nil
		self._registry.level_removed(level)
	end
end

return ModLevels
