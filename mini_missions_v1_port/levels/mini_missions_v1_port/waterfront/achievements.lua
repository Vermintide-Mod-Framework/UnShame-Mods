-- Waterfront's challenges, in Okri's Challenges, one for each difficulty: Champion, Legend and Cataclysm. Each counts
-- on its difficulty and the harder ones, and only if the level is won. name and desc are text ids in the mod's
-- localization file.
return {
	-- Vermintide 1's Coordinated Assault: escaping the second warehouse within 45 seconds of escaping the first. The
	-- level's terror events time it.
	{
		id = "coordinated_assault_champion",
		name = "achievement_vt1_coordinated_assault_champion",
		desc = "achievement_vt1_coordinated_assault_description",
		time_limit = 45,
		difficulty = "harder",
		display_completion_ui = true,
	},
	{
		id = "coordinated_assault_legend",
		name = "achievement_vt1_coordinated_assault_legend",
		desc = "achievement_vt1_coordinated_assault_description",
		time_limit = 45,
		difficulty = "hardest",
		display_completion_ui = true,
	},
	{
		id = "coordinated_assault_cataclysm",
		name = "achievement_vt1_coordinated_assault_cataclysm",
		desc = "achievement_vt1_coordinated_assault_description",
		time_limit = 45,
		difficulty = "cataclysm",
		display_completion_ui = true,
	},
	-- None the Wiser: winning without a patrol going for a player, counted in mini_missions_v1_port.lua
	{
		id = "none_the_wiser_champion",
		name = "achievement_none_the_wiser_champion",
		desc = "achievement_none_the_wiser_description",
		display_completion_ui = true,
	},
	{
		id = "none_the_wiser_legend",
		name = "achievement_none_the_wiser_legend",
		desc = "achievement_none_the_wiser_description",
		display_completion_ui = true,
	},
	{
		id = "none_the_wiser_cataclysm",
		name = "achievement_none_the_wiser_cataclysm",
		desc = "achievement_none_the_wiser_description",
		display_completion_ui = true,
	},
}
