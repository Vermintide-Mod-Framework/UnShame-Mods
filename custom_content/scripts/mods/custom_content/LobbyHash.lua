local mod = get_mod("custom_content")

-- The game decodes the backend's data each time the hub is read, so the hub is read once a second.
local HUB_READ_INTERVAL = 1

-- Keeps players without this mod out of lobbies that have to do with a custom level, which would crash them.
--
-- A host publishes a second hash while its level, its selected mission or its hub is a custom one, and the game's hash
-- otherwise. Players without this mod never see a lobby with the second hash. Players with this mod read it as their
-- own hash.
local LobbyHash = {}

LobbyHash.__index = LobbyHash

-- Hooks the lobby's hash for the host and for players with this mod. The registry has the custom levels.
function LobbyHash.new(registry)
	local self = setmetatable({
		_registry = registry,
		-- The second hash made from each game hash.
		_second_hashes = {},
		_next_hub_read = 0,
		_hub_is_custom = false,
	}, LobbyHash)
	local lobby_hash = self

	-- The host

	-- The game writes the hash into the lobby's data once, when the lobby is made. This writes the second hash while the
	-- host has a custom level, and the game's hash again once it doesn't.
	mod:hook_safe(LobbyHost, "update", function (self)
		if self.state ~= LobbyState.JOINED then
			return
		end

		local hash = lobby_hash:_has_custom_level(self) and lobby_hash:_second_hash(self.network_hash) or self.network_hash

		if self:lobby_data("network_hash") ~= hash then
			self.lobby:set_data("network_hash", hash)

			-- The game sets the lobby's data from this table again
			if self.lobby_data_table then
				self.lobby_data_table.network_hash = hash
			end

			mod:info("The lobby has the %s hash", hash == self.network_hash and "game's" or "second")
		end
	end)

	-- Players with this mod

	-- The game makes LobbyInternal when the network starts, after mods load. So its functions are hooked by its name,
	-- and VMF hooks them once it exists.

	-- The lobbies the lobby finder gets from Steam
	mod:hook("LobbyInternal", "get_lobby", function (func, ...)
		local lobby_data = func(...)

		if lobby_data.network_hash then
			lobby_data.network_hash = lobby_hash:_as_own_hash(lobby_data.network_hash)
		end

		return lobby_data
	end)

	-- The join reads the lobby's hash here.
	mod:hook(LobbyClient, "lobby_data", function (func, self, key, ...)
		local value = func(self, key, ...)

		if key == "network_hash" and value then
			return lobby_hash:_as_own_hash(value)
		end

		return value
	end)

	-- Invites and friends-list joins read the lobby's data here.
	mod:hook("LobbyInternal", "get_lobby_data_from_id", function (func, ...)
		local lobby_data = func(...)

		if lobby_data and lobby_data.network_hash then
			lobby_data.network_hash = lobby_hash:_as_own_hash(lobby_data.network_hash)
		end

		return lobby_data
	end)

	-- The loading screen reads the lobby's hash here.
	mod:hook("LobbyInternal", "get_lobby_data_from_id_by_key", function (func, id, key, ...)
		local value = func(id, key, ...)

		if key == "network_hash" and value then
			return lobby_hash:_as_own_hash(value)
		end

		return value
	end)

	-- Quickplay asks Steam for lobbies with this player's hash only, and Steam can't be asked for one of two hashes. So
	-- Steam isn't asked for the hash. The lobby finder still drops the lobbies with another hash.
	mod:hook("LobbyInternal", "add_filter_requirements", function (func, requirements, ...)
		requirements.filters.network_hash = nil

		return func(requirements, ...)
	end)

	return self
end

function LobbyHash:_second_hash(hash)
	self._second_hashes[hash] = self._second_hashes[hash] or Application.make_hash(hash, "custom_content")

	return self._second_hashes[hash]
end

function LobbyHash:_is_custom_level(level_key)
	return level_key ~= nil and self._registry:find(level_key) ~= nil
end

function LobbyHash:_has_custom_hub()
	if os.clock() >= self._next_hub_read then
		local mechanism = Managers.mechanism

		self._next_hub_read = os.clock() + HUB_READ_INTERVAL
		self._hub_is_custom = self:_is_custom_level(mechanism and mechanism:get_starting_level())
	end

	return self._hub_is_custom
end

-- Returns whether the host's level, its selected mission or its hub is a custom one.
function LobbyHash:_has_custom_level(lobby_host)
	local lobby_data = lobby_host.lobby_data_table or {}
	local level_transition_handler = Managers.level_transition_handler

	return self:_is_custom_level(lobby_data.mission_id)
		or self:_is_custom_level(lobby_data.selected_mission_id)
		or self:_is_custom_level(level_transition_handler and level_transition_handler:get_current_level_key())
		or self:_has_custom_hub()
end

-- Returns a lobby's hash, or this player's own hash if the lobby has the second hash made from it.
function LobbyHash:_as_own_hash(hash)
	local own_hash = LobbySetup.network_hash()

	return hash == self:_second_hash(own_hash) and own_hash or hash
end

return LobbyHash
