local HEROES = { "bright_wizard", "wood_elf", "empire_soldier", "witch_hunter", "dwarf_ranger" }

-- Adds statistics to the ones the game keeps for each player.
local Statistics = {}

Statistics.__index = Statistics

function Statistics.new()
	return setmetatable({}, Statistics)
end

-- Adds a statistic at a path in StatisticsDefinitions.player. Its database_name makes the game save it with the
-- player's progress and load it back.
function Statistics:add(...)
	local path = { ... }
	local parent = StatisticsDefinitions.player

	for i = 1, #path - 1 do
		parent = parent[path[i]]
	end

	local name = path[#path]

	parent[name] = { value = 0, name = name, database_name = table.concat(path, "/"), source = "player_data" }
end

-- Adds the statistics the game keeps for each level in UnlockableLevels (statistics_definitions*.lua).
function Statistics:add_level(record)
	local level_key = record.key
	local player = StatisticsDefinitions.player

	self:add("completed_levels", level_key)
	self:add("played_levels_quickplay", level_key)
	self:add("played_levels_weekly_event", level_key)
	self:add("collected_grimoires", level_key)
	self:add("collected_tomes", level_key)
	self:add("collected_dice", level_key)
	self:add("collected_painting_scraps", level_key)

	for _, hero in ipairs(HEROES) do
		self:add("completed_levels_" .. hero, level_key)
	end

	local difficulty_name = level_key .. "_difficulty_completed"
	LevelDifficultyDBNames[level_key] = difficulty_name
	self:add("completed_levels_difficulty", difficulty_name)

	for career in pairs(player.completed_career_levels) do
		player.completed_career_levels[career][level_key] = {}

		for difficulty in pairs(DifficultySettings) do
			self:add("completed_career_levels", career, level_key, difficulty)
		end
	end

	-- Only some careers have a mission streak.
	for career in pairs(player.mission_streak) do
		self:add("mission_streak", career, level_key)
	end
end

return Statistics
