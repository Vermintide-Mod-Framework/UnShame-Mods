-- Waterfront's challenges in Okri's Challenges. Champion, Legend and Cataclysm each have their own challenge. Each counts
-- on its difficulty and harder ones, and only on a win. name and desc are text ids in the mod's localization file.
return {
	-- Vermintide 1's Coordinated Assault is for escaping the second warehouse within 45 seconds of escaping the first.
	-- The level's terror events time it.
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
	-- None the Wiser is for winning without a patrol going for a player. mini_missions_v1_port.lua counts it.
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
