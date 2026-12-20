local mod = get_mod("custom_content")

local Level = mod:dofile("scripts/mods/custom_content/registry/Level")
local RegisteredLevel = mod:dofile("scripts/mods/custom_content/registry/RegisteredLevel")

-- A mod's levels, as mod.levels. Levels can be added, changed and removed until it's closed.
local ModLevels = {}

ModLevels.__index = ModLevels

-- Makes a mod's levels.
function ModLevels.new(owner)
	return setmetatable({
		_mod = owner,
		_levels = {},
		_order = {},
		_closed = false,
	}, ModLevels)
end

-- Puts a level in LevelSettings as soon as its mod adds or updates it, unless its definition is wrong. The game reads
-- the starting level's settings while it boots, before all mods have loaded, and a mod can make one of its levels the
-- starting level. The level is set up fully once all mods have loaded.
function ModLevels:_put_settings(level)
	if RegisteredLevel.validate(level.definition) then
		return
	end

	LevelSettings[level.key] = RegisteredLevel.build_level_settings(level.key, level.definition)
end

-- Stops the levels from being added, changed or removed.
function ModLevels:close()
	self._closed = true
end

-- Returns the levels in the order they were added.
function ModLevels:levels()
	return self._order
end

-- Returns a level that can still be changed, or nil with an error.
function ModLevels:_changeable(name, action)
	if self._closed then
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
	if self._closed then
		self._mod:error("Level '%s' can't be added once all mods have loaded.", name)
		return nil
	end

	if self._levels[name] then
		self._mod:error("Level '%s' is added already.", name)
		return nil
	end

	local level = Level.new(self._mod, name, definition)

	self._levels[name] = level
	self._order[#self._order + 1] = level
	self:_put_settings(level)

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

		self:_put_settings(level)
	end

	return level
end

-- Removes a level the mod added.
function ModLevels:remove(name)
	local level = self:_changeable(name, "removed")

	if level then
		self._levels[name] = nil
		table.remove(self._order, table.find(self._order, level))
		LevelSettings[level.key] = nil
	end
end

return ModLevels
