local localization = {
	mod_description = {
		en = "Test level built with the new modding tools. Type /test_level in chat to play it."
	},
	level_test_level = {
		en = "Test Level",
	},
	level_test_level_description = {
		en = "A test level built with the new modding tools.",
	},
	-- The fake achievements in test_level.lua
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
	test_achievement_hidden = {
		en = "Hidden Test Achievement",
	},
	test_achievement_hidden_description = {
		en = "A test achievement that is shown only once it is complete.",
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
}

-- The names of the test groups and test missions in test_level.lua
for i = 1, 5 do
	localization["level_group_campaign_" .. i] = {
		en = "Campaign " .. i,
	}
end

-- A name too long for one line, for checking how the map splits row labels into lines
localization.level_group_campaign_3.en = "Campaign 3 with a long name that does not fit on one line"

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
	localization[string.format("level_test_mission_%02d", i)] = {
		en = string.format("Test Mission %d", i),
	}
	localization[string.format("level_test_mission_%02d_description", i)] = {
		en = string.format(TEST_DESCRIPTIONS[(i - 1) % #TEST_DESCRIPTIONS + 1], i),
	}
end

return localization
