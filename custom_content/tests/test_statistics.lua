test("a level gets the statistics the game keeps for each of its own levels", function ()
	local Statistics = require("scripts/mods/custom_content/registry_parts/Statistics")

	Statistics.new():add_level({ key = "123_my_level" })

	local player = StatisticsDefinitions.player

	expect_equal(player.completed_levels["123_my_level"], {
		value = 0,
		name = "123_my_level",
		database_name = "completed_levels/123_my_level",
		source = "player_data",
	})
	expect(player.collected_painting_scraps["123_my_level"], "the painting scraps statistic")
	expect(player.completed_levels_dwarf_ranger["123_my_level"], "a hero's statistic")
	expect_equal(LevelDifficultyDBNames["123_my_level"], "123_my_level_difficulty_completed")
	expect(player.completed_levels_difficulty["123_my_level_difficulty_completed"], "the difficulty statistic")
	expect_equal(player.completed_career_levels.es_mercenary["123_my_level"].hard.database_name,
		"completed_career_levels/es_mercenary/123_my_level/hard")
	expect(player.mission_streak.es_mercenary["123_my_level"], "the mission streak statistic")
end)
