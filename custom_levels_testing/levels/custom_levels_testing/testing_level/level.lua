local mod = get_mod("custom_levels_testing")

local terror_events = mod:dofile("levels/custom_levels_testing/testing_level/terror_events")

-- Testing Level's definition for Custom Missions
return {
	level_settings = mod:dofile("levels/custom_levels_testing/testing_level/level_settings"),
	-- The materials of the level's pictures and its loading screen
	level_image_material = "levels/custom_levels_testing/testing_level/level_image",
	small_level_image_material = "levels/custom_levels_testing/testing_level/small_level_image",
	loading_screen = "loading_screen_custom_levels_testing_testing_level",
	missions = mod:dofile("levels/custom_levels_testing/testing_level/missions"),
	terror_events = terror_events.terror_events,
	weighted_random_terror_events = terror_events.weighted_random_terror_events,

	-- true keeps the level off the map
	hidden = false,
	-- The text id of the level's row on the map. Without it, the row is named after the mod.
	group = "level_group_campaign_4",
	-- Sorts the levels in a row
	group_order = 0,
	achievements = {
		{ id = "plain", name = "test_achievement_plain", desc = "test_achievement_plain_description" },
		{ id = "counted", name = "test_achievement_counted", desc = "test_achievement_counted_description", goal = 10 },
		-- A reward with a type and an icon of the mod's own
		{
			id = "reward",
			name = "test_achievement_reward",
			desc = "test_achievement_reward_description",
			reward = {
				display_name = "test_reward_name",
				item_type = "test_reward_type",
				information_text = "test_reward_information",
				description = "test_reward_description",
				inventory_icon = "custom_levels_testing_medal",
				rarity = "exotic",
			},
		},
		-- A reward with the type and texts of the game's portrait frames
		{
			id = "frame_reward",
			name = "test_achievement_frame_reward",
			desc = "test_achievement_frame_reward_description",
			reward = {
				display_name = "test_frame_reward_name",
				item_type = "frame",
				information_text = "information_text_frame",
				description = "test_reward_description",
				inventory_icon = "icon_portrait_frame_celebration_07",
				rarity = "promo",
			},
		},
		-- A reward with only the required fields
		{
			id = "small_reward",
			name = "test_achievement_small_reward",
			desc = "test_achievement_small_reward_description",
			reward = { display_name = "test_small_reward_name", inventory_icon = "icon_shillings_02" },
		},
	},
}
