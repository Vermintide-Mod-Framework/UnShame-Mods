-- The names of the test groups and test missions in custom_levels_testing.lua
local test_texts = {}

for i = 1, 5 do
	test_texts["level_group_campaign_" .. i] = {
		en = "Campaign " .. i,
	}
end

-- A name too long for one line, for checking how the map splits row labels into lines
test_texts.level_group_campaign_3.en = "Campaign 3 with a long name that does not fit on one line"

-- Descriptions of different lengths, for checking how the mission panel fits them in its box: from one short line to
-- more than the box holds at its normal font size
local TEST_DESCRIPTIONS = {
	"Test mission %d.",
	"Test mission %d: a description of two lines or so, as most of the game's missions have.",
	"Test mission %d: a longer description. The heroes set out from the keep at dawn, cross the river at the old mill, "
		.. "and make their way through the woods to the village, where they hold out until the cart comes.",
	"Test mission %d: a very long description. The heroes set out from the keep at dawn, cross the river at the old "
		.. "mill, and make their way through the woods to the village. There they gather the supplies the villagers left "
		.. "behind, ring the bell to call the cart, and hold the square against the horde until it comes. Once the cart "
		.. "is loaded they escort it back through the woods, past the mill and over the bridge, and the mission ends when "
		.. "everyone is inside the keep's gate with the doors shut behind them.",
}

for i = 1, 20 do
	test_texts[string.format("level_test_mission_%02d", i)] = {
		en = string.format("Test Mission %d", i),
	}
	test_texts[string.format("level_test_mission_%02d_description", i)] = {
		en = string.format(TEST_DESCRIPTIONS[(i - 1) % #TEST_DESCRIPTIONS + 1], i),
	}
end

-- vmb add level adds a level's texts at the end of this table, so it stays last in the file
local localization = {
	mod_description = {
		en = "Test missions and fake achievements for checking the Custom Missions map and mission panel.",
	},
	-- The fake achievements in custom_levels_testing.lua
	test_achievement_plain = {
		en = "Plain Test Achievement",
	},
	test_achievement_plain_description = {
		en = "A test achievement that is complete after one count.",
	},
	test_achievement_counted = {
		en = "Counted Test Achievement",
	},
	test_achievement_counted_description = {
		en = "A test achievement that is complete after ten counts.",
	},
	test_achievement_parts = {
		en = "Test Achievement With Parts",
	},
	test_achievement_parts_description = {
		en = "A test achievement that is complete once each of its three parts is.",
	},
	test_achievement_part_first = {
		en = "First Part",
	},
	test_achievement_part_second = {
		en = "Second Part",
	},
	test_achievement_part_third = {
		en = "Third Part",
	},
	test_achievement_long_name = {
		en = "Test Achievement With a Name Far Too Long to Fit on One Line of the Mission Panel",
	},
	test_achievement_long_description = {
		en = "Long Description Test Achievement",
	},
	test_achievement_long_description_description = {
		en = "A test achievement with a description of several lines, as an achievement with a few conditions might "
			.. "have: win the mission on Champion or higher, with no hero downed, and with every tome and grimoire carried "
			.. "to the end.",
	},
	test_achievement_reward = {
		en = "Test Achievement With a Reward",
	},
	test_achievement_reward_description = {
		en = "A test achievement whose reward has a type and an icon of the mod's own.",
	},
	test_achievement_frame_reward = {
		en = "Test Achievement With a Frame",
	},
	test_achievement_frame_reward_description = {
		en = "A test achievement whose reward is shown as a portrait frame.",
	},
	test_achievement_small_reward = {
		en = "Test Achievement With a Small Reward",
	},
	test_achievement_small_reward_description = {
		en = "A test achievement whose reward has only a name and an icon.",
	},
	test_reward_name = {
		en = "Test Reward",
	},
	test_reward_type = {
		en = "Test Reward Type",
	},
	test_reward_information = {
		en = "A test reward that gives nothing.",
	},
	test_reward_description = {
		en = "You completed a test achievement.",
	},
	test_frame_reward_name = {
		en = "Test Portrait Frame",
	},
	test_small_reward_name = {
		en = "Small Test Reward",
	},
	level_testing_level = {
		en = "Testing Level",
	},
	level_testing_level_description = {
		en = "",
	},
}

for key, text in pairs(test_texts) do
	localization[key] = text
end

return localization
