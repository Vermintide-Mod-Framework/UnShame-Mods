-- An achievement of a level. It is complete when it's made and doesn't change. An achievement with parts has them in
-- requirements, each with an id, a name and the statistic it counts in.
local Achievement = {}

Achievement.__index = Achievement

-- Makes an achievement from a table of its fields.
function Achievement.new(fields)
	return setmetatable({
		id = fields.id,
		name = fields.name,
		desc = fields.desc,
		icon = fields.icon,
		display_completion_ui = fields.display_completion_ui,
		goal = fields.goal,
		statistic = fields.statistic,
		requirements = fields.requirements,
		time_limit = fields.time_limit,
		difficulty = fields.difficulty,
		reward = fields.reward,
	}, Achievement)
end

-- Returns the part with this id, or nil.
function Achievement:find_part(part_id)
	for _, part in ipairs(self.requirements or {}) do
		if part.id == part_id then
			return part
		end
	end
end

-- Returns a player's count. For an achievement with parts, it's the number of parts done.
function Achievement:count(statistics_db, stats_id)
	if not self.requirements then
		return statistics_db:get_persistent_stat(stats_id, self.statistic) or 0
	end

	local done = 0

	for _, part in ipairs(self.requirements) do
		if (statistics_db:get_persistent_stat(stats_id, part.statistic) or 0) > 0 then
			done = done + 1
		end
	end

	return done
end

-- Whether a player has completed the achievement
function Achievement:is_completed(statistics_db, stats_id)
	return self:count(statistics_db, stats_id) >= self.goal
end

-- Whether a player has claimed the achievement's reward. False without a reward.
function Achievement:is_reward_claimed(statistics_db, stats_id)
	return self.reward ~= nil and (statistics_db:get_persistent_stat(stats_id, self.reward.statistic) or 0) > 0
end

-- Adds 1 to the count for every player in the game. For an achievement with parts, it marks the part with this id
-- done. Returns false if the achievement has parts and none has this id. Only the host counts, so on a client this
-- does nothing.
function Achievement:increment(part_id)
	local statistic = self.statistic

	if self.requirements then
		local part = self:find_part(part_id)

		if not part then
			return false
		end

		statistic = part.statistic
	end

	local network_manager = Managers.state.network
	local player = Managers.player:local_player()

	if network_manager and network_manager.is_server and player then
		-- As the game's Increment All Players Statistics flow node does
		Managers.player:statistics_db():increment_stat(player:stats_id(), statistic)
		network_manager.network_transmit:send_rpc_clients("rpc_increment_stat", NetworkLookup.statistics[statistic])
	end

	return true
end

return Achievement
