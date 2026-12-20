local mod = get_mod("custom_content")

-- Gives every mod mod.levels, which adds, changes and removes the mod's levels until all mods have loaded.

-- The levels mods add, in order
local added_levels = {}
local levels_registered = false

-- Returns the key the game knows a mod's level by: the mod's Workshop id and the key the mod gave it.
local function game_level_key(owner, name)
	return tostring(owner:get_internal_data("workshop_id")) .. "_" .. name
end

-- A level from mod.levels.
local Level = {}

Level.__index = Level

-- Returns the level's achievement with this id, or logs an error.
function Level:_achievement(id)
	local entry = mod._registered_levels[self.key]

	for _, level_achievement in ipairs(entry and entry.achievements or {}) do
		if level_achievement.id == id then
			return level_achievement
		end
	end

	self.mod:error("Level '%s' has no achievement '%s'.", self.name, tostring(id))
end

-- Adds 1 to an achievement's count for every player in the game, or for one with parts (requirements), marks the part
-- of an id done. Only the host counts: on a client this does nothing.
function Level:increment_achievement(id, part_id)
	local achievement = self:_achievement(id)

	if not achievement then
		return
	end

	local statistic = achievement.statistic

	if achievement.requirements then
		statistic = nil

		for _, part in ipairs(achievement.requirements) do
			if part.id == part_id then
				statistic = part.statistic
			end
		end

		if not statistic then
			self.mod:error("Achievement '%s' of level '%s' has no part '%s'.", id, self.name, tostring(part_id))
			return
		end
	end

	local network_manager = Managers.state.network
	local player = Managers.player:local_player()

	if not (network_manager and network_manager.is_server and player) then
		return
	end

	-- As the game's Increment All Players Statistics flow node does
	Managers.player:statistics_db():increment_stat(player:stats_id(), statistic)
	network_manager.network_transmit:send_rpc_clients("rpc_increment_stat", NetworkLookup.statistics[statistic])
end

-- Whether the player on this machine has completed an achievement
function Level:achievement_completed(id)
	local achievement = self:_achievement(id)
	local player = Managers.player:local_player()

	if not (achievement and player) then
		return false
	end

	return mod._achievement_count(Managers.player:statistics_db(), player:stats_id(), achievement) >= achievement.goal
end

-- A mod's levels, as mod.levels. Each level holds its name, key, mod and definition, and has the methods of Level.
local ModLevels = {}

ModLevels.__index = ModLevels

-- Returns a level that can still be changed, or nil with an error.
function ModLevels:_changeable(name, action)
	if levels_registered then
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
	if levels_registered then
		self._mod:error("Level '%s' can't be added once all mods have loaded.", name)
		return nil
	end

	if self._levels[name] then
		self._mod:error("Level '%s' is added already.", name)
		return nil
	end

	local level = setmetatable({
		name = name,
		key = game_level_key(self._mod, name),
		mod = self._mod,
		definition = definition,
	}, Level)

	self._levels[name] = level
	added_levels[#added_levels + 1] = level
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
		table.remove(added_levels, table.find(added_levels, level))
		LevelSettings[level.key] = nil
	end
end

-- VMF creates each mod before running its script, so every mod gets its levels object first. Custom Missions has to
-- load before the mods that add levels.
mod:hook_safe(VMFMod, "init", function (self)
	self.levels = setmetatable({ _mod = self, _levels = {} }, ModLevels)
end)

return {
	-- Returns the levels mods have added, in order, and stops them from being changed
	close = function ()
		levels_registered = true

		return added_levels
	end,
}
