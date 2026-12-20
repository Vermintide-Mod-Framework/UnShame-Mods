local mod = get_mod("custom_content")

local vmf = get_mod("VMF")

local Level = mod:dofile("scripts/mods/custom_content/registry/Level")

-- A mod's levels, as mod.levels, by name. Each level is a Level. Levels can be added, changed and removed until all
-- mods have loaded.
local ModLevels = {}

ModLevels.__index = ModLevels

-- Makes a mod's levels. Each level it adds also goes in added_levels, the list of every mod's levels.
function ModLevels.new(owner, added_levels)
	return setmetatable({ _mod = owner, _levels = {}, _added_levels = added_levels }, ModLevels)
end

-- Returns a level that can still be changed, or nil with an error.
function ModLevels:_changeable(name, action)
	if vmf.all_mods_were_loaded then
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
	if vmf.all_mods_were_loaded then
		self._mod:error("Level '%s' can't be added once all mods have loaded.", name)
		return nil
	end

	if self._levels[name] then
		self._mod:error("Level '%s' is added already.", name)
		return nil
	end

	local level = Level.new(self._mod, name, definition)

	self._levels[name] = level
	self._added_levels[#self._added_levels + 1] = level
	mod._add_early_settings(level)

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

		mod._add_early_settings(level)
	end

	return level
end

-- Removes a level the mod added.
function ModLevels:remove(name)
	local level = self:_changeable(name, "removed")

	if level then
		self._levels[name] = nil
		table.remove(self._added_levels, table.find(self._added_levels, level))
		LevelSettings[level.key] = nil
	end
end

return ModLevels
