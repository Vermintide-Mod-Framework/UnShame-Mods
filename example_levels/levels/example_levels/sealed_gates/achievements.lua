-- Sealed Gates' challenges, in Okri's Challenges. name and desc are text ids in the mod's localization file.
return {
	-- Seal the Deal, one for each difficulty: the second gate collapses within 15 seconds of the first. The level's terror
	-- events time it. Each counts on its difficulty and the harder ones, and only if the level is won.
	{
		id = "seal_the_deal_champion",
		name = "sealed_gates_seal_the_deal_champion",
		desc = "sealed_gates_seal_the_deal_description",
		time_limit = 15,
		difficulty = "harder",
		display_completion_ui = true,
	},
	{
		id = "seal_the_deal_legend",
		name = "sealed_gates_seal_the_deal_legend",
		desc = "sealed_gates_seal_the_deal_description",
		time_limit = 15,
		difficulty = "hardest",
		display_completion_ui = true,
	},
	{
		id = "seal_the_deal_cataclysm",
		name = "sealed_gates_seal_the_deal_cataclysm",
		desc = "sealed_gates_seal_the_deal_description",
		time_limit = 15,
		difficulty = "cataclysm",
		display_completion_ui = true,
	},
}
