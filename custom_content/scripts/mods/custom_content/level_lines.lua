local mod = get_mod("custom_content")

-- Plays a level's own dialogue lines for the other players.
--
-- The host sends a line to the other players by its index in NetworkLookup.dialogues, which only has the game's lines.
-- Each player adds the level's own lines to the end of the lookup when the level starts. Their indices can differ
-- between players, so the host sends these lines by name instead, to the same players the game would send them to.

local PLAY_LINE_RPC = "rpc_play_dialogue_event"

-- The lines added to the lookup. Kept through mod reloads, as the lookup keeps them then.
local level_lines = mod:persistent_table("level_lines")

mod:hook_safe("DialogueSystem", "init", function (self)
	local lookup = NetworkLookup.dialogues

	for name in pairs(self._dialogues) do
		if not rawget(lookup, name) then
			local index = #lookup + 1

			lookup[index] = name
			lookup[name] = index
			level_lines[name] = true
		end
	end
end)

-- Returns the line's name if the RPC plays one of the levels' own lines
local function level_line_name(rpc_name, _, _, dialogue_id)
	if rpc_name ~= PLAY_LINE_RPC then
		return nil
	end

	local name = rawget(NetworkLookup.dialogues, dialogue_id)

	return level_lines[name] and name
end

local function send_line(peer_id, name, go_id, is_level_unit, _, dialogue_index)
	mod:network_send("play_level_line", peer_id, go_id, is_level_unit, name, dialogue_index)
end

mod:network_register("play_level_line", function (sender, go_id, is_level_unit, name, dialogue_index)
	local entity_manager = Managers.state.entity
	local dialogue_system = entity_manager and entity_manager:system("dialogue_system")
	local dialogue_id = rawget(NetworkLookup.dialogues, name)

	if dialogue_system and dialogue_id then
		dialogue_system:rpc_play_dialogue_event(PEER_ID_TO_CHANNEL[sender], go_id, is_level_unit, dialogue_id,
			dialogue_index)
	end
end)

-- The three ways the dialogue system sends a line: to the speaker's player, to all clients, or to a side's clients.

mod:hook("NetworkTransmit", "send_rpc", function (func, self, rpc_name, peer_id, ...)
	local name = level_line_name(rpc_name, ...)

	if not name then
		return func(self, rpc_name, peer_id, ...)
	end

	send_line(peer_id, name, ...)
end)

mod:hook("NetworkTransmit", "send_rpc_clients", function (func, self, rpc_name, ...)
	local name = level_line_name(rpc_name, ...)

	if not name then
		return func(self, rpc_name, ...)
	end

	if not self.game_session then
		return
	end

	for _, peer_id in ipairs(GameSession.other_peers(self.game_session)) do
		if not self.peer_ignore_list[peer_id] then
			send_line(peer_id, name, ...)
		end
	end
end)

-- The dialogue system sends lines without spectators
mod:hook("NetworkTransmit", "send_rpc_side_clients", function (func, self, rpc_name, side, include_allies,
	include_spectators, ...)
	local name = level_line_name(rpc_name, ...)

	if not name then
		return func(self, rpc_name, side, include_allies, include_spectators, ...)
	end

	if not self.game_session then
		return
	end

	local sides = { side }

	if include_allies then
		table.append(sides, side:get_allied_sides())
	end

	local side_peers = {}

	for _, peer_side in ipairs(sides) do
		for _, unit in ipairs(peer_side.PLAYER_UNITS) do
			side_peers[Managers.player:owner(unit):network_id()] = true
		end
	end

	for _, peer_id in ipairs(GameSession.other_peers(self.game_session)) do
		if side_peers[peer_id] and not self.peer_ignore_list[peer_id] then
			send_line(peer_id, name, ...)
		end
	end
end)
