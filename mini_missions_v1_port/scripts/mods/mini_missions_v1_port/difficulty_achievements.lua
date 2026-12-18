-- The levels' achievements come in one for each of these difficulties, as the game's own level challenges come in a
-- Legend and a Cataclysm one. Each difficulty's suffix goes after the achievement's id and its name's text id. A win
-- counts the achievement of its difficulty and the ones below it. Vermintide 1's Nightmare and Cataclysm are Champion
-- and Legend here.
local DIFFICULTIES = {
	{ suffix = "champion", difficulty = "harder" },
	{ suffix = "legend", difficulty = "hardest" },
	{ suffix = "cataclysm", difficulty = "cataclysm" },
}

-- A level's achievements, one for each difficulty of each of these: { id = ..., name = ..., desc = ... }. Each posts the
-- game's "Finish the level to complete the challenge" message when it is counted, as the game's own challenges do.
local function for_each_difficulty(declared)
	local achievements = {}

	for _, achievement in ipairs(declared) do
		for _, entry in ipairs(DIFFICULTIES) do
			achievements[#achievements + 1] = {
				id = achievement.id .. "_" .. entry.suffix,
				name = achievement.name .. "_" .. entry.suffix,
				desc = achievement.desc,
				display_completion_ui = true,
			}
		end
	end

	return achievements
end

return {
	difficulties = DIFFICULTIES,
	for_each_difficulty = for_each_difficulty,
}
