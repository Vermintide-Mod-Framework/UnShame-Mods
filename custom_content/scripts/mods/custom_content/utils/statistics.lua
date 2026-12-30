-- Adds a statistic at a path in StatisticsDefinitions.player, the statistics the game keeps for each player. Its
-- database_name makes the game save it with the player's progress and load it back.
local function add(...)
	local path = { ... }
	local parent = StatisticsDefinitions.player

	for i = 1, #path - 1 do
		parent = parent[path[i]]
	end

	local name = path[#path]

	parent[name] = { value = 0, name = name, database_name = table.concat(path, "/"), source = "player_data" }
end

-- Sets a player's statistic to a value, to be kept even if the mission is lost. The game saves it at the next
-- Managers.backend:commit().
local function set(statistics_db, stats_id, statistic, value)
	local stat = statistics_db:_get_or_create_stat(stats_id, 0, statistic)

	stat.value = value
	stat.persistent_value = value
	-- The value the game goes back to when a mission is lost
	stat.persistent_value_mirror = value
	-- The game saves the statistics that are marked as changed
	stat.dirty = true
end

return {
	add = add,
	set = set,
}
