local mod = get_mod("red_moon_inn_extras")

-- Chat commands for testing The Red Moon Inn mod (red_moon_inn). They use that mod's code, which they reach through
-- get_mod("red_moon_inn").
local inn = get_mod("red_moon_inn")

local function in_inn()
	local handler = Managers.level_transition_handler

	if not handler or handler:get_current_level_key() ~= inn.INN_KEY then
		mod:echo(mod:localize("not_in_inn"))

		return false
	end

	return true
end

-- Shows the event noticeboard without a live event: sends the level the flow event the backend sends during one
mod:command("rmi_noticeboard", mod:localize("noticeboard_command"), function (state)
	if not in_inn() then
		return
	end

	local event = state == "off" and "event_interaction_disabled" or "event_interaction_enabled"

	LevelHelper:flow_event(Managers.world:world("level_world"), event)
	mod:echo(event)
end)

-- Spawns every room, each with a different hero's, which opens their doors
mod:command("rmi_rooms", mod:localize("rooms_command"), function ()
	if not in_inn() then
		return
	end

	mod:echo(mod:localize(inn.rooms.toggle_all() and "all_rooms" or "players_rooms"))
end)
