-- The levels' achievements come in one for each of these difficulties, as the game's own level challenges come in a
-- Legend and a Cataclysm one. Each difficulty's suffix goes after the achievement's id and its name's text id. A win
-- counts the achievement of its difficulty and the ones below it. Vermintide 1's Nightmare and Cataclysm are Champion
-- and Legend here.
local DIFFICULTIES = {
	{ suffix = "champion", difficulty = "harder" },
	{ suffix = "legend", difficulty = "hardest" },
	{ suffix = "cataclysm", difficulty = "cataclysm" },
}

return {
	difficulties = DIFFICULTIES,
}
