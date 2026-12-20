local mod = get_mod("custom_content")

-- A level from mod.levels. It holds its name, key, mod and definition, and once it's registered, its achievements with
-- their statistics.
local Level = {}

Level.__index = Level

-- Makes a level. Its key, which the game knows it by, is its mod's Workshop id and its name.
function Level.new(owner, name, definition)
	return setmetatable({
		name = name,
		key = tostring(owner:get_internal_data("workshop_id")) .. "_" .. name,
		mod = owner,
		definition = definition,
		achievements = {},
	}, Level)
end

-- Returns the level's achievement with this id, or logs an error.
function Level:_achievement(id)
	for _, level_achievement in ipairs(self.achievements) do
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

return Level
