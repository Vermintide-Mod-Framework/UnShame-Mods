local statistics = require("scripts/mods/custom_content/utils/statistics")

-- Adds a level's achievements to the game.
local Achievements = {}

Achievements.__index = Achievements

function Achievements.new()
	return setmetatable({}, Achievements)
end

-- Sets the time limit and difficulties of a timed achievement, where the game's time challenge steps read them.
local function add_time_challenge(achievement)
	local lowest_rank = achievement.difficulty and DifficultySettings[achievement.difficulty].rank
	local difficulties = {}

	for difficulty, settings in pairs(DifficultySettings) do
		if not lowest_rank or settings.rank and settings.rank >= lowest_rank then
			difficulties[difficulty] = true
		end
	end

	QuestSettings[achievement.statistic] = achievement.time_limit
	QuestSettings.allowed_difficulties[achievement.statistic] = difficulties
end

-- Adds the statistics of each of a level's achievements, its parts and its reward's claim, and the time challenge of each timed one.
function Achievements:add_level(record)
	for _, achievement in ipairs(record.achievements) do
		statistics.add(achievement.statistic)

		for _, part in ipairs(achievement.requirements or {}) do
			statistics.add(part.statistic)
		end

		-- Other players are never told about a claim, so its statistic has no network lookup name.
		if achievement.reward then
			statistics.add(achievement.reward.statistic)
		end

		if achievement.time_limit then
			add_time_challenge(achievement)
		end
	end
end

return Achievements
