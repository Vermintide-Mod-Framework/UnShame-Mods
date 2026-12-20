-- Adds a level's achievements to the game.
local Achievements = {}

Achievements.__index = Achievements

-- Makes the part that adds achievements. Their statistics go in the given statistics.
function Achievements.new(statistics)
	return setmetatable({ _statistics = statistics }, Achievements)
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

-- Adds the statistics of each of a level's achievements and its parts, and the time challenge of each timed one.
function Achievements:add_level(record)
	for _, achievement in ipairs(record.achievements) do
		self._statistics:add(achievement.statistic)

		for _, part in ipairs(achievement.requirements or {}) do
			self._statistics:add(part.statistic)
		end

		if achievement.time_limit then
			add_time_challenge(achievement)
		end
	end
end

return Achievements
