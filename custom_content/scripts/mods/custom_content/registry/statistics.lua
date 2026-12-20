-- Adds statistics to the ones the game keeps for each player.

local HEROES = { "bright_wizard", "wood_elf", "empire_soldier", "witch_hunter", "dwarf_ranger" }

-- Adds a statistic at a path in StatisticsDefinitions.player. Its database_name makes the game save it with the
-- player's progress and load it back.
local function add(...)
	local path = { ... }
	local parent = StatisticsDefinitions.player

	for i = 1, #path - 1 do
		parent = parent[path[i]]
	end

	local name = path[#path]

	parent[name] = { value = 0, name = name, database_name = table.concat(path, "/"), source = "player_data" }
end

-- Adds the statistics the game keeps for each level in UnlockableLevels (statistics_definitions*.lua).
local function add_level(level_key)
	local player = StatisticsDefinitions.player

	add("completed_levels", level_key)
	add("played_levels_quickplay", level_key)
	add("played_levels_weekly_event", level_key)
	add("collected_grimoires", level_key)
	add("collected_tomes", level_key)
	add("collected_dice", level_key)
	add("collected_painting_scraps", level_key)

	for _, hero in ipairs(HEROES) do
		add("completed_levels_" .. hero, level_key)
	end

	local difficulty_name = level_key .. "_difficulty_completed"
	LevelDifficultyDBNames[level_key] = difficulty_name
	add("completed_levels_difficulty", difficulty_name)

	for career in pairs(player.completed_career_levels) do
		player.completed_career_levels[career][level_key] = {}

		for difficulty in pairs(DifficultySettings) do
			add("completed_career_levels", career, level_key, difficulty)
		end
	end

	-- Only some careers have a mission streak.
	for career in pairs(player.mission_streak) do
		add("mission_streak", career, level_key)
	end
end

return {
	add = add,
	add_level = add_level,
}
