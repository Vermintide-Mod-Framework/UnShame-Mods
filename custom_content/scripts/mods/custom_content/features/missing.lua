local mod = get_mod("custom_content")

local level_keys = require("scripts/mods/custom_content/utils/level_keys")
local registry = require("scripts/mods/custom_content/registry")

-- Keeps players out of custom missions they don't have. The host knows which custom missions each player has, and
-- refuses votes for missions a player lacks. A client doesn't vote for a mission its host lacks. The lobby browser
-- lists lobbies on missions the player doesn't have, with a link to the Workshop page. A player can't join a lobby on
-- a mission they don't have, and a client leaves if the host loads one anyway.

local JOIN_FAILED_REASON = "custom_mission_missing"

-- The list of missions is sent in parts of at most this many characters.
local MAX_PART_LENGTH = 400

-- Returns this player's mission keys as comma-separated parts.
local function own_mission_parts()
	local parts = {}
	local part = ""

	for level_key in registry:levels() do
		if part ~= "" and #part + 1 + #level_key > MAX_PART_LENGTH then
			parts[#parts + 1] = part
			part = ""
		end

		part = part == "" and level_key or part .. "," .. level_key
	end

	parts[#parts + 1] = part

	return parts
end

-- The keys of each other player's custom missions, as a set, by peer id, and the id of the lobby they were sent in.
-- Players who haven't sent theirs have none. They are kept through a mod reload, since the players don't send them
-- again then.
local mission_lists = mod:persistent_table("mission_lists")

-- Returns the other players' missions in the current lobby. Lists from another lobby are dropped, such as those of a
-- game this player hosted before. The game doesn't clear a player's data when the host leaves its own game.
local function missions_by_peer()
	local network = Managers.state.network
	local lobby = network and network:lobby()
	local lobby_id = lobby and lobby:id()

	if not mission_lists.by_peer or lobby_id and lobby_id ~= mission_lists.lobby_id then
		mission_lists.lobby_id = lobby_id
		mission_lists.by_peer = {}
	end

	return mission_lists.by_peer
end

-- Returns the names of the other players in the lobby who don't have a mission, then the names of those who are still
-- joining. A player who is still joining is in the lobby before the game adds them as a player, and they haven't sent
-- their missions yet.
local function players_without(level_key)
	local missing_names = {}
	local joining_names = {}
	local own_peer_id = Network.peer_id()
	local network = Managers.state.network
	local lobby = network and network:lobby()

	local lists = missions_by_peer()

	for peer_id in pairs(lobby and lobby:members():members_map() or {}) do
		local missions = lists[peer_id]

		if peer_id ~= own_peer_id and not (missions and missions[level_key]) then
			if missions or Managers.player:player_from_peer_id(peer_id) then
				missing_names[#missing_names + 1] = Steam.user_name(peer_id)
			else
				joining_names[#joining_names + 1] = Steam.user_name(peer_id)
			end
		end
	end

	return missing_names, joining_names
end

-- Returns whether this client's host has a custom mission. A host lists its custom missions in the lobby data, and a
-- host without this mod lists none.
local function host_has_mission(level_key)
	local network = Managers.state.network
	local lobby = network and network:lobby()
	local host_missions = "," .. (lobby and lobby:lobby_data("custom_content") or "") .. ","

	return string.find(host_missions, "," .. level_key .. ",", 1, true) ~= nil
end

-- Returns whether this player has a lobby's mission, the same way the game's lobby check does.
local function has_mission(mission_id)
	return not mission_id or rawget(NetworkLookup.mission_ids, mission_id) or WeaveSettings.templates[mission_id]
end

-- Returns the Workshop id of a lobby's custom mission that this player doesn't have. Missions the host doesn't list as
-- its custom missions don't count, nor do missions without a Workshop id.
local function missing_workshop_id(lobby_data)
	local host_missions = "," .. (lobby_data.custom_content or "") .. ","
	local workshop_id

	for _, key in ipairs({ "selected_mission_id", "mission_id" }) do
		local mission_id = lobby_data[key]

		if not has_mission(mission_id) then
			if not string.find(host_missions, "," .. mission_id .. ",", 1, true) then
				return nil
			end

			workshop_id = workshop_id or level_keys.workshop_id(mission_id)
		end
	end

	return workshop_id
end

-- Returns a copy of a lobby where the missions this player doesn't have are replaced by the keep, so the game's checks
-- and texts can read it.
local function as_in_keep(lobby_data)
	local copy = table.shallow_copy(lobby_data)

	if not has_mission(copy.selected_mission_id) then
		copy.selected_mission_id = nil
	end

	if not has_mission(copy.mission_id) then
		copy.mission_id = "inn_level"
	end

	return copy
end

-- Returns a value of the lobby the loading screen has joined, from the places the loading screen reads the lobby's
-- hash from.
local function joined_lobby_value(lobby, key)
	local stored_lobby_data = lobby:get_stored_lobby_data()
	local lobby_id = stored_lobby_data.id

	return lobby_id and LobbyInternal.get_lobby_data_from_id_by_key(lobby_id, key)
		or stored_lobby_data[key]
		or lobby:lobby_data(key)
end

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

-- Which missions each player has. The first part of a list replaces what the player sent before.

mod:network_register("missions", function (sender, is_first_part, mission_list)
	local lists = missions_by_peer()
	local missions = not is_first_part and lists[sender] or {}

	for level_key in string.gmatch(mission_list, "[^,]+") do
		missions[level_key] = true
	end

	lists[sender] = missions
end)

mod.on_user_joined = function (player)
	for i, part in ipairs(own_mission_parts()) do
		mod:network_send("missions", player.peer_id, i == 1, part)
	end
end

-- The host forgets a player's list when the player leaves its game, as it forgets their other data. A player who comes
-- back without this mod then has none. VMF's on_user_left isn't used, as VMF also calls it when a level changes.
mod:hook_safe("ProfileSynchronizer", "clear_peer_data", function (self, peer_id)
	missions_by_peer()[peer_id] = nil
end)

-- Votes

mod:hook("VoteManager", "can_start_vote", function (func, self, name, vote_data, ...)
	local level_key = vote_data.mission_id or vote_data.level_key

	if self.is_server and level_key and registry:find(level_key) then
		local missing_names, joining_names = players_without(level_key)
		local reasons = {}

		if #missing_names > 0 then
			reasons[#reasons + 1] = Localize("custom_content_vote_refused") .. "\n" .. table.concat(missing_names, "\n")
		end

		if #joining_names > 0 then
			reasons[#reasons + 1] = Localize("custom_content_vote_players_joining") .. "\n"
				.. table.concat(joining_names, "\n")
		end

		if #reasons > 0 then
			self:_trigger_can_vote_fail_reply(name, vote_data, table.concat(reasons, "\n\n"))

			return false
		end
	end

	return func(self, name, vote_data, ...)
end)

-- A client's vote names the mission by its index, and a host without the mission can't look the index up. So a client
-- doesn't send a vote for a custom mission its host doesn't have, and gets the game's refused vote popup.
mod:hook("VoteManager", "request_vote", function (func, self, name, vote_data, ...)
	local level_key = vote_data and (vote_data.mission_id or vote_data.level_key)

	if not self.is_server and level_key and registry:find(level_key) and not host_has_mission(level_key) then
		self:rpc_requirement_failed(nil, NetworkLookup.voting_types[name], Localize("custom_content_host_lacks_mission"))

		return
	end

	return func(self, name, vote_data, ...)
end)

-- The lobby browser

-- The lobby browser's own lobby finders. Matchmaking uses other ones, which still leave these lobbies out.
local browser_lobby_finders = setmetatable({}, { __mode = "k" })
local updating_browser_lobby_finder = false

mod:hook_safe("StartGameWindowLobbyBrowserConsole", "on_enter", function (self)
	browser_lobby_finders[self._lobby_finder] = true
end)

mod:hook("LobbyFinder", "update", function (func, self, ...)
	updating_browser_lobby_finder = browser_lobby_finders[self] or false

	func(self, ...)

	updating_browser_lobby_finder = false
end)

-- The game leaves out lobbies on missions the player doesn't have. For the lobby browser, a lobby on a missing custom
-- mission is kept if it passes the game's other checks.
mod:hook("LobbyAux", "verify_lobby_data", function (func, lobby_data, ...)
	if updating_browser_lobby_finder and missing_workshop_id(lobby_data) then
		return func(as_in_keep(lobby_data), ...)
	end

	return func(lobby_data, ...)
end)

-- The browser's list drops lobbies on missions the player doesn't have. It looks each mission up in
-- NetworkLookup.mission_ids, which errors for a mission it doesn't have, so the lobbies on missing custom missions are
-- kept out of the game's check and added after it.
mod:hook("LobbyBrowserConsoleUI", "_remove_invalid_lobbies", function (func, self, lobbies, ...)
	local checked_lobbies = {}
	local missing_mission_lobbies = {}

	for i = 1, #lobbies do
		local lobby_data = lobbies[i]

		if lobby_data and missing_workshop_id(lobby_data) then
			missing_mission_lobbies[#missing_mission_lobbies + 1] = lobby_data
		else
			checked_lobbies[#checked_lobbies + 1] = lobby_data
		end
	end

	local valid_lobbies, valid_lobbies_by_id = func(self, checked_lobbies, ...)

	for _, lobby_data in ipairs(missing_mission_lobbies) do
		valid_lobbies[#valid_lobbies + 1] = lobby_data
		valid_lobbies_by_id[lobby_data.id] = lobby_data
	end

	return valid_lobbies, valid_lobbies_by_id
end)

-- The browser's "joinable" filter still checks everything except the missing mission.
mod:hook("StartGameWindowLobbyBrowserConsole", "_valid_lobby", function (func, self, lobby_data, ...)
	if missing_workshop_id(lobby_data) then
		return func(self, as_in_keep(lobby_data), ...)
	end

	return func(self, lobby_data, ...)
end)

-- A lobby on a missing mission counts as joinable, because joining it opens the mission's Workshop page.
mod:hook("StartGameWindowLobbyBrowserConsole", "is_lobby_joinable", function (func, self, lobby_data, ...)
	if missing_workshop_id(lobby_data) then
		return true, "tutorial_no_text"
	end

	return func(self, lobby_data, ...)
end)

-- The list's entries come from the browser's definitions file, which reads the mission's level settings. The file is
-- loaded once the browser's UI is.
local LOBBY_BROWSER_DEFINITIONS = "scripts/ui/views/lobby_browser_console_ui_definitions"
local hooked_definitions = setmetatable({}, { __mode = "k" })

mod:hook_safe("LobbyBrowserConsoleUI", "init", function ()
	local definitions = package.loaded[LOBBY_BROWSER_DEFINITIONS]

	if not definitions or hooked_definitions[definitions] then
		return
	end

	hooked_definitions[definitions] = true

	mod:hook(definitions, "create_lobby_entry_func", function (func, offset_y, lobby_data, ...)
		if not missing_workshop_id(lobby_data) then
			return func(offset_y, lobby_data, ...)
		end

		local entry = func(offset_y, as_in_keep(lobby_data), ...)

		entry.content.lobby_data = lobby_data
		entry.content.selected_level_name = mod:localize("mission_not_installed")

		return entry
	end)
end)

mod:hook("LobbyBrowserConsoleUI", "_fill_details", function (func, self, lobby_data, ...)
	if not lobby_data or not missing_workshop_id(lobby_data) then
		return func(self, lobby_data, ...)
	end

	func(self, as_in_keep(lobby_data), ...)

	local details_widgets = self._details_widgets.adventure

	details_widgets.level_image.content.texture_id = "level_image_any"
	details_widgets.level_name.content.text = mod:localize("mission_not_installed")
	details_widgets.locked_reason.content.text = "tutorial_no_text"
	self._widgets.join_button.content.button_hotspot.disable_button = false

	if not has_mission(lobby_data.mission_id) then
		details_widgets.details_information.content.status_id = "lb_playing"
	end
end)

mod:hook_safe("LobbyBrowserConsoleUI", "_update_lobby_details", function (self, valid_lobbies_by_id)
	local lobby_data = self._selected_lobby_id and valid_lobbies_by_id[self._selected_lobby_id]
	local opens_workshop_page = lobby_data and missing_workshop_id(lobby_data)

	self._widgets.join_button.content.title_text = opens_workshop_page and mod:localize("open_workshop_page")
		or Localize("lb_join")
end)

-- The Download button opens the mission's Workshop page, with a popup that says the game needs a restart once the mod
-- is subscribed to.
mod:hook("StartGameWindowLobbyBrowserConsole", "_join", function (func, self, lobby_data, ...)
	local workshop_id = missing_workshop_id(lobby_data)

	if workshop_id then
		Steam.open_url(level_keys.workshop_page(workshop_id))
		Managers.simple_popup:queue_popup(mod:localize("restart_after_subscribing"), Localize("popup_needs_restart_topic"),
			"ok", Localize("popup_choice_ok"))

		return
	end

	return func(self, lobby_data, ...)
end)

-- Joining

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

	self:_join_fail_popup(Localize("custom_content_join_failed_popup"))

	return self:_join_game_failed(JOIN_FAILED_REASON, t, false)
end)

-- A join that the loading screen makes doesn't go through matchmaking. An invite accepted while the game was closed is
-- one. The loading screen checks the lobby before it connects to the host's game, and this checks the lobby's mission
-- before that. A missing mission ends the join as the loading screen's own checks do.
mod:hook("StateLoading", "_verify_joined_lobby", function (func, self, ...)
	local lobby = Managers.lobby:get_lobby("matchmaking_session_lobby")
	local has_missions = has_mission(joined_lobby_value(lobby, "mission_id"))
		and has_mission(joined_lobby_value(lobby, "selected_mission_id"))

	-- The loading screen shows one popup at a time.
	if has_missions or self._popup_id then
		return func(self, ...)
	end

	self:_destroy_lobby_client()
	self:create_popup("custom_content_join_failed_popup", "popup_error_topic", "restart_as_server", "menu_accept")

	self._lobby_verified = true
end)

-- A client in a level it doesn't have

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

			local workshop_id = level_keys.workshop_id(level_key)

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
