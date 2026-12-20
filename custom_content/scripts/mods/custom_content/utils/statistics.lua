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

return {
	add = add,
}
