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
}

-- The names of the test groups and test missions in test_level.lua
for i = 1, 5 do
	localization["level_group_campaign_" .. i] = {
		en = "Campaign " .. i,
	}
end

-- A name too long for one line, for checking how the map splits row labels into lines
localization.level_group_campaign_3.en = "Campaign 3 with a long name that does not fit on one line"

for i = 1, 20 do
	localization[string.format("level_test_mission_%02d", i)] = {
		en = string.format("Test Mission %d", i),
	}
	localization[string.format("level_test_mission_%02d_description", i)] = {
		en = string.format("Test mission %d description", i),
	}
end

return localization
