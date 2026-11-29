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
	level_group_test = {
		en = "Tests",
	},
	level_group_hills = {
		en = "Hills",
	},
	level_group_marshes = {
		en = "Marshes",
	},
	level_group_ruins = {
		en = "Ruins of the Eastern March",
	},
	level_group_woods = {
		en = "Woods",
	},
	level_test_mission_description = {
		en = "A test mission for checking the map. It loads the test level.",
	},
}

-- The names of the test missions in test_level.lua
for i = 1, 20 do
	localization[string.format("level_test_mission_%02d", i)] = {
		en = string.format("Test Mission %d", i),
	}
end

return localization
