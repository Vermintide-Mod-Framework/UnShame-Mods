local mod = get_mod("red_moon_inn")

-- Chat commands for testing the inn. red_moon_inn.lua adds them only when the Developer Tools mod (dev_tools) is there.
return function (inn_key, rooms)
	local function in_inn()
		local handler = Managers.level_transition_handler

		if not handler or handler:get_current_level_key() ~= inn_key then
			mod:echo(mod:localize("not_in_inn"))

			return false
		end

		return true
	end

	-- Sends the flow event the backend sends during a live event
	mod:command("rmi_noticeboard", mod:localize("noticeboard_command"), function (state)
		if not in_inn() then
			return
		end

		local event = state == "off" and "event_interaction_disabled" or "event_interaction_enabled"

		LevelHelper:flow_event(Managers.world:world("level_world"), event)
		mod:echo(event)
	end)

	mod:command("rmi_rooms", mod:localize("rooms_command"), function ()
		if not in_inn() then
			return
		end

		mod:echo(mod:localize(rooms.toggle_all() and "all_rooms" or "players_rooms"))
	end)
end
