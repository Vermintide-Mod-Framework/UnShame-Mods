local mod = get_mod("custom_content")

local level_keys = mod:dofile("scripts/mods/custom_content/registry/level_keys")

-- A level that a mod added with mod.levels. It holds its name, key, mod and definition.
local Level = {}

Level.__index = Level

-- Makes a level. Its key, which the game knows it by, is its mod's Workshop id and its name.
function Level.new(owner, name, definition)
	return setmetatable({
		name = name,
		key = level_keys.make(owner, name),
		mod = owner,
		definition = definition,
	}, Level)
end


-- Adds 1 to an achievement's count for every player in the game, or for one with parts (requirements), marks the part
-- of an id done. Only the host counts: on a client this does nothing.
function Level:increment_achievement(id, part_id)
	local record = mod._registered_levels[self.key]
	local achievement = record and record:find_achievement(id)

	if not achievement then
		self.mod:error("Level '%s' has no achievement '%s'.", self.name, tostring(id))
		return
	end

	local statistic = achievement.statistic

	if achievement.requirements then
		local part = record:find_achievement_part(achievement, part_id)

		if not part then
			self.mod:error("Achievement '%s' of level '%s' has no part '%s'.", id, self.name, tostring(part_id))
			return
		end

		statistic = part.statistic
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
	local record = mod._registered_levels[self.key]
	local achievement = record and record:find_achievement(id)

	if not achievement then
		self.mod:error("Level '%s' has no achievement '%s'.", self.name, tostring(id))
		return false
	end

	local player = Managers.player:local_player()

	if not player then
		return false
	end

	return mod._achievement_count(Managers.player:statistics_db(), player:stats_id(), achievement) >= achievement.goal
end

return Level
