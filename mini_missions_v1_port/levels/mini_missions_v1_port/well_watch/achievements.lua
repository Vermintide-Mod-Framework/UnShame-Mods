-- Well Watch's challenges in Okri's Challenges. Champion, Legend and Cataclysm each have their own challenge. Each counts
-- on its difficulty and harder ones, and only on a win. name and desc are text ids in the mod's localization file.
return {
	-- Vermintide 1's Not On Your Watch is for winning without a well being poisoned. mini_missions_v1_port.lua counts it
	-- when the last defense ends, and the game keeps it only on a win.
	{
		id = "not_on_your_watch_champion",
		name = "achievement_vt1_not_on_your_watch_champion",
		desc = "achievement_vt1_not_on_your_watch_description",
		display_completion_ui = true,
	},
	{
		id = "not_on_your_watch_legend",
		name = "achievement_vt1_not_on_your_watch_legend",
		desc = "achievement_vt1_not_on_your_watch_description",
		display_completion_ui = true,
	},
	{
		id = "not_on_your_watch_cataclysm",
		name = "achievement_vt1_not_on_your_watch_cataclysm",
		desc = "achievement_vt1_not_on_your_watch_description",
		display_completion_ui = true,
	},
}
