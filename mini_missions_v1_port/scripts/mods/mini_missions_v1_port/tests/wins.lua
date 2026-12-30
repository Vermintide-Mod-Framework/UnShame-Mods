-- A stand-in for winning a level, which the levels' test suites share

local wins = {}

-- Wins the level as its ending does, but the game isn't really won and no achievement is counted. Returns the ids of the
-- achievements that would have been. level is the level as mod.levels has it.
function wins.achievements_of_a_win(t, level)
	local ids = {}

	t.on_main_thread(function ()
		local game_mode = Managers.state.game_mode:game_mode()

		game_mode.complete_level = function () end
		game_mode.trigger_end_level_area_events = function () end
		level.increment_achievement = function (_, id)
			ids[#ids + 1] = id
		end

		Managers.state.game_mode:complete_level()

		-- Without these the objects use their class's own functions again
		game_mode.complete_level = nil
		game_mode.trigger_end_level_area_events = nil
		level.increment_achievement = nil
	end)

	return table.concat(ids, ", ")
end

return wins
