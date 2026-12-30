-- Wheat and Chaff's challenges in Okri's Challenges. Champion, Legend and Cataclysm each have their own challenge. Each
-- counts on its difficulty and harder ones, and only on a win. name and desc are text ids in the mod's localization file.
return {
	-- Vermintide 1's Special Delivery is for delivering the sacks without dropping one. mini_missions_v1_port.lua counts it
	-- when the sixth sack is delivered, and the game keeps it only on a win.
	{
		id = "special_delivery_champion",
		name = "achievement_vt1_special_delivery_champion",
		desc = "achievement_vt1_special_delivery_description",
		display_completion_ui = true,
	},
	{
		id = "special_delivery_legend",
		name = "achievement_vt1_special_delivery_legend",
		desc = "achievement_vt1_special_delivery_description",
		display_completion_ui = true,
	},
	{
		id = "special_delivery_cataclysm",
		name = "achievement_vt1_special_delivery_cataclysm",
		desc = "achievement_vt1_special_delivery_description",
		display_completion_ui = true,
	},
}
