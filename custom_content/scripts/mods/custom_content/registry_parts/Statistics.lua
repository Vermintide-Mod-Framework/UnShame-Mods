local statistics = require("scripts/mods/custom_content/utils/statistics")

local HEROES = { "bright_wizard", "wood_elf", "empire_soldier", "witch_hunter", "dwarf_ranger" }

-- Adds the statistics the game keeps for each level.
local Statistics = {}

Statistics.__index = Statistics

function Statistics.new()
	return setmetatable({}, Statistics)
end

-- Adds the statistics the game keeps for each level in UnlockableLevels (statistics_definitions*.lua).
function Statistics:add_level(record)
	local level_key = record.key
	local player = StatisticsDefinitions.player

	statistics.add("completed_levels", level_key)
	statistics.add("played_levels_quickplay", level_key)
	statistics.add("played_levels_weekly_event", level_key)
	statistics.add("collected_grimoires", level_key)
	statistics.add("collected_tomes", level_key)
	statistics.add("collected_dice", level_key)
	statistics.add("collected_painting_scraps", level_key)

	for _, hero in ipairs(HEROES) do
		statistics.add("completed_levels_" .. hero, level_key)
	end

	local difficulty_name = level_key .. "_difficulty_completed"
	LevelDifficultyDBNames[level_key] = difficulty_name
	statistics.add("completed_levels_difficulty", difficulty_name)

	for career in pairs(player.completed_career_levels) do
		player.completed_career_levels[career][level_key] = {}

		for difficulty in pairs(DifficultySettings) do
			statistics.add("completed_career_levels", career, level_key, difficulty)
		end
	end

	-- Only some careers have a mission streak.
	for career in pairs(player.mission_streak) do
		statistics.add("mission_streak", career, level_key)
	end
end

return Statistics
