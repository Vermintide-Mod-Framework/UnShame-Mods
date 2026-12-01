local mod = get_mod("custom_levels")

-- Keeps the indices of custom levels in the network lookups the same as the host's.
--
-- Every player's lookups start with the same entries: the game's levels, then levels from mods that don't use this
-- mod. The custom levels come after them. A host puts its custom levels there sorted by key, and lists them in the
-- lobby data. A client copies the host's list slot by slot when it joins.

local LOOKUP_NAMES = { "level_keys", "mission_ids" }

-- The lobby data key that holds the host's custom levels, in order, separated by commas.
local LOBBY_DATA_KEY = "custom_levels"

-- Fills the slot of a host level that this player doesn't have. No level has this name, so it can't be loaded.
local PLACEHOLDER_PREFIX = "custom_levels_missing_"

-- The length of each lookup before the custom levels. It is kept through mod reloads, when the lookups still have
-- the custom levels in them.
local base_lengths = mod:persistent_table("base_lengths")

-- The custom levels in the order they are in the lookups now.
local current_order = {}

-- A table with as many entries as level_keys has before the custom levels. The lobby hash only reads its length.
local base_level_keys

-- Saves the length of each lookup before any custom level is added.
local function save_base_lengths()
	for _, name in ipairs(LOOKUP_NAMES) do
		base_lengths[name] = base_lengths[name] or #NetworkLookup[name]
	end

	base_level_keys = {}

	for i = 1, base_lengths.level_keys do
		base_level_keys[i] = true
	end
end

-- Replaces the entries of a lookup from first_index on with the given names, in order.
local function replace_entries(lookup, first_index, names)
	for index = #lookup, first_index, -1 do
		lookup[lookup[index]] = nil
		lookup[index] = nil
	end

	for i, name in ipairs(names) do
		local index = first_index + i - 1
		lookup[index] = name
		lookup[name] = index
	end
end

local function use_order(order)
	for _, name in ipairs(LOOKUP_NAMES) do
		replace_entries(NetworkLookup[name], base_lengths[name] + 1, order)
	end

	current_order = order
end

-- Returns the keys of this player's custom levels, sorted.
local function own_order()
	local order = {}

	for level_key in pairs(mod.levels) do
		order[#order + 1] = level_key
	end

	table.sort(order)

	return order
end

-- Returns the order that matches a host's list: the host's levels slot by slot, with placeholders for the ones this
-- player doesn't have, then this player's other levels.
local function host_order(host_list)
	local order = {}
	local listed = {}

	for level_key in string.gmatch(host_list, "[^,]+") do
		local index = #order + 1
		order[index] = mod.levels[level_key] and level_key or PLACEHOLDER_PREFIX .. index
		listed[level_key] = true
	end

	for _, level_key in ipairs(own_order()) do
		if not listed[level_key] then
			order[#order + 1] = level_key
		end
	end

	return order
end

-- Puts the custom levels into the lookups in this player's own order.
local function use_own_order()
	use_order(own_order())
end

-- The lobby hash includes the number of level keys. The hash is made with the number from before the custom levels,
-- so players find each other whatever level mods they have.
mod:hook(LobbyAux, "create_network_hash", function (func, ...)
	if not base_level_keys then
		return func(...)
	end

	local level_keys = NetworkLookup.level_keys
	NetworkLookup.level_keys = base_level_keys

	local hash = func(...)

	NetworkLookup.level_keys = level_keys

	return hash
end)

-- A player who hosts uses their own order.
mod:hook_safe(LobbyHost, "init", function ()
	use_own_order()
end)

mod:hook(LobbyHost, "set_lobby_data", function (func, self, lobby_data_table, ...)
	lobby_data_table[LOBBY_DATA_KEY] = table.concat(current_order, ",")

	return func(self, lobby_data_table, ...)
end)

-- A client takes the host's order when it joins the lobby, before it connects to the host's game. A host without this
-- mod lists no levels, so the client keeps its own order.
mod:hook(LobbyClient, "update", function (func, self, ...)
	local old_state = self.state

	func(self, ...)

	if self.state == LobbyState.JOINED and old_state ~= LobbyState.JOINED then
		local host_list = self:lobby_data(LOBBY_DATA_KEY) or ""

		use_order(host_order(host_list))
		mod:info("Custom levels follow the host's order: %s", table.concat(current_order, ", "))
	end
end)

return {
	save_base_lengths = save_base_lengths,
	use_own_order = use_own_order,
}
