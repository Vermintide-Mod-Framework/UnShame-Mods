-- Stand-ins for what counts the levels' achievements, which the levels' test suites share

local wins = {}

-- Calls action, but no achievement is counted. Returns the ids of the achievements that would have been. level is the
-- level as mod.levels has it.
local function achievements_counted_by(t, level, action)
	local ids = {}

	t.on_main_thread(function ()
		level.increment_achievement = function (_, id)
			ids[#ids + 1] = id
		end

		action()

		-- Without this the level uses its class's own function again
		level.increment_achievement = nil
	end)

	return table.concat(ids, ", ")
end

-- Wins the level as its ending does, but the game isn't really won. Returns the ids of the achievements it would count.
function wins.achievements_of_a_win(t, level)
	return achievements_counted_by(t, level, function ()
		local game_mode = Managers.state.game_mode:game_mode()

		game_mode.complete_level = function () end
		game_mode.trigger_end_level_area_events = function () end

		Managers.state.game_mode:complete_level()

		-- Without these the game mode uses its class's own functions again
		game_mode.complete_level = nil
		game_mode.trigger_end_level_area_events = nil
	end)
end

-- Starts one of the level's missions and ends it, without the level's flow. Returns the ids of the achievements it would
-- count.
function wins.achievements_of_a_mission(t, level, mission_name)
	return achievements_counted_by(t, level, function ()
		local mission_system = Managers.state.entity:system("mission_system")

		mission_system:start_mission(mission_name)
		mission_system:end_mission(mission_name)

		mission_system.completed_missions[mission_name] = nil
	end)
end

return wins
