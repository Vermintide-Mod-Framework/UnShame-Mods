local mod = get_mod("custom_levels")

-- Records what the player beat on custom missions, with the game's own level completion code.

-- The game records a won mission only if it is in UnlockableLevels. The custom mission is put there while the game
-- records it. It is kept out the rest of the time, because quests and achievements count the missions in that list,
-- and the game sends a mission's index in it to the backend.
mod:hook(StatisticsUtil, "register_complete_level", function (func, statistics_db, ...)
	local level_key = LevelHelper:current_level_settings().level_id

	if not mod.levels[level_key] then
		return func(statistics_db, ...)
	end

	UnlockableLevels[#UnlockableLevels + 1] = level_key

	func(statistics_db, ...)

	table.remove(UnlockableLevels, table.find(UnlockableLevels, level_key))
end)
