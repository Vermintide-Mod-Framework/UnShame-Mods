local mod = get_mod("custom_levels")

-- Keeps players out of custom missions they don't have. The host knows which custom missions each player has, and
-- refuses votes for missions a player lacks. A player can't join a lobby on a mission they don't have, and a client
-- leaves if the host loads one anyway.

local JOIN_FAILED_REASON = "custom_mission_missing"
local JOIN_FAILED_TEXT = "matchmaking_status_join_game_failed_" .. JOIN_FAILED_REASON

for _, text_id in ipairs({ JOIN_FAILED_TEXT, "custom_levels_join_failed_popup", "custom_levels_vote_refused" }) do
	mod._add_text(text_id, mod)
end

-- The keys of each other player's custom missions, as a set, by peer id. Players who haven't sent theirs have none.
local missions_by_peer = {}

-- A network message can't carry more than 500 characters, so the list of missions is sent in parts of at most this
-- many, which leaves room for how the message is packed.
local MAX_PART_LENGTH = 400

-- Returns this player's mission keys as comma-separated parts.
local function own_mission_parts()
	local parts = {}
	local part = ""

	for level_key in pairs(mod._registered_levels) do
		if part ~= "" and #part + 1 + #level_key > MAX_PART_LENGTH then
			parts[#parts + 1] = part
			part = ""
		end

		part = part == "" and level_key or part .. "," .. level_key
	end

	parts[#parts + 1] = part

	return parts
end

-- Which missions each player has. The first part of a list replaces what the player sent before.

mod:network_register("missions", function (sender, is_first_part, mission_list)
	local missions = not is_first_part and missions_by_peer[sender] or {}

	for level_key in string.gmatch(mission_list, "[^,]+") do
		missions[level_key] = true
	end

	missions_by_peer[sender] = missions
end)

mod.on_user_joined = function (player)
	for i, part in ipairs(own_mission_parts()) do
		mod:network_send("missions", player.peer_id, i == 1, part)
	end
end

mod.on_user_left = function (player)
	missions_by_peer[player.peer_id] = nil
end

-- Votes

-- Returns the names of the other human players who don't have a mission.
local function players_without(level_key)
	local names = {}
	local own_peer_id = Network.peer_id()

	for _, player in pairs(Managers.player:human_players()) do
		local peer_id = player.peer_id
		local missions = missions_by_peer[peer_id]

		if peer_id ~= own_peer_id and not (missions and missions[level_key]) then
			names[#names + 1] = player:name()
		end
	end

	return names
end

mod:hook("VoteManager", "can_start_vote", function (func, self, name, vote_data, ...)
	local level_key = vote_data.mission_id or vote_data.level_key

	if self.is_server and level_key and mod._registered_levels[level_key] then
		local names = players_without(level_key)

		if #names > 0 then
			self:_trigger_can_vote_fail_reply(name, vote_data,
				Localize("custom_levels_vote_refused") .. "\n" .. table.concat(names, "\n"))

			return false
		end
	end

	return func(self, name, vote_data, ...)
end)

-- Joining

-- Returns whether this player has a lobby's mission, the same way the lobby browser checks it.
local function has_mission(mission_id)
	return not mission_id or rawget(NetworkLookup.mission_ids, mission_id) or WeaveSettings.templates[mission_id]
end

-- The join checks the lobby's network hash once the player is in the Steam lobby, and then moves on to checking
-- whether the host is blocked. At that point, this checks the lobby's mission too.
mod:hook("MatchmakingStateRequestJoinGame", "update", function (func, self, dt, t, ...)
	local state_before = self._state
	-- The game returns the next state and its state context.
	local new_state, state_context = func(self, dt, t, ...)

	if new_state or state_before ~= "check_network_hash" or self._state ~= "verify_not_blocked" then
		return new_state, state_context
	end

	local lobby_client = Managers.lobby:query_lobby("matchmaking_join_lobby")

	if not lobby_client then
		return new_state, state_context
	end

	if has_mission(lobby_client:lobby_data("mission_id")) and has_mission(lobby_client:lobby_data("selected_mission_id")) then
		return new_state, state_context
	end

	self:_join_fail_popup(Localize("custom_levels_join_failed_popup"))

	return self:_join_game_failed(JOIN_FAILED_REASON, t, false)
end)

-- A client in a level it doesn't have

-- Returns the level a client's host has loaded or is loading, if the client doesn't have it.
local function missing_host_level(level_transition_handler)
	local network_state = level_transition_handler._network_state

	if not network_state or network_state:is_server() then
		return nil
	end

	local level_key = level_transition_handler:get_current_level_key()

	if level_key and not rawget(LevelSettings, level_key) then
		return level_key
	end
end

-- The game would load the level before it handles leaving, and crash without it.
mod:hook("LevelTransitionHandler", "needs_level_load", function (func, self, ...)
	if missing_host_level(self) then
		return false
	end

	return func(self, ...)
end)

-- The missing level whose chat message has been shown, so that it is shown once while the game is left.
local shown_missing_level_key

mod:hook("GameModeManager", "wanted_transition", function (func, self, ...)
	local level_key = Managers.level_transition_handler and missing_host_level(Managers.level_transition_handler)

	if not level_key then
		shown_missing_level_key = nil
	else
		if shown_missing_level_key ~= level_key then
			shown_missing_level_key = level_key

			local workshop_id = level_key:match("^(%d+)_")

			if workshop_id then
				mod:echo(mod:localize("left_missing_workshop_mission", workshop_id))
			else
				mod:echo(mod:localize("left_missing_mission"))
			end
		end

		return "leave_game"
	end

	return func(self, ...)
end)
