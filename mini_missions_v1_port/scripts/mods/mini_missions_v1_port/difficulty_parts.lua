-- The parts of an achievement done on several difficulties: one for each difficulty, with its key in DifficultySettings as
-- the id and the game's name for it. A win counts the part of its difficulty and the ones below it.
local DIFFICULTIES = { "harder", "hardest", "cataclysm" }

local parts = {}

for i, difficulty in ipairs(DIFFICULTIES) do
	parts[i] = {
		id = difficulty,
		name = DifficultySettings[difficulty].display_name,
	}
end

return parts
