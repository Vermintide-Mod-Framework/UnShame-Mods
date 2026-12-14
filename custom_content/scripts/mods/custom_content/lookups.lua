local mod = get_mod("custom_content")

-- Keeps the custom levels' names at the same indices in the network lookups as the host's.
--
-- The custom levels' names go after the game's entries. The host sorts its names and puts the lists in the lobby data.
-- A client copies them slot by slot when it joins. Only lookups that a level has names for are touched.

-- The level keys and mission ids share one order. Every other lookup is its own group.
local LEVELS_GROUP = { lookups = { "level_keys", "mission_ids" } }

-- A group's lobby data key, and the key that lists the host's other lookups.
local function lobby_data_key(group)
	return group.lookups[1] == "level_keys" and "custom_content" or "custom_content_" .. group.lookups[1]
end

local HOST_LOOKUPS_KEY = "custom_content_lookups"

-- Each lookup's length before the custom levels' names, saved when names are first added. Kept through mod reloads:
-- the lookups keep the custom names then, so their length no longer says where the game's entries end.
local base_lengths = mod:persistent_table("base_lengths")

-- Returns the groups to fill: the levels', plus every lookup a level, the host or an earlier fill has names in.
local function groups(host_lookups)
	local lookup_names = {}

	for _, entry in pairs(mod._registered_levels) do
		for lookup_name in pairs(entry.network_names) do
			lookup_names[lookup_name] = true
		end
	end

	for lookup_name in pairs(host_lookups or {}) do
		lookup_names[lookup_name] = true
	end

	for lookup_name in pairs(base_lengths) do
		lookup_names[lookup_name] = true
	end

	lookup_names.level_keys = nil
	lookup_names.mission_ids = nil

	local sorted = {}

	for lookup_name in pairs(lookup_names) do
		if type(rawget(NetworkLookup, lookup_name)) == "table" then
			sorted[#sorted + 1] = lookup_name
		end
	end

	table.sort(sorted)

	local result = { LEVELS_GROUP }

	for _, lookup_name in ipairs(sorted) do
		result[#result + 1] = { lookups = { lookup_name } }
	end

	return result
end

-- Returns this player's names for a group, as a set.
local function group_names(group)
	local names = {}

	for level_key, entry in pairs(mod._registered_levels) do
		if group == LEVELS_GROUP then
			names[level_key] = true
		else
			for _, name in ipairs(entry.network_names[group.lookups[1]] or {}) do
				names[name] = true
			end
		end
	end

	return names
end

-- Fills the slot of a host's name this player doesn't have.
local PLACEHOLDER_PREFIX = "custom_content_missing_"

-- Each group's names in their lookups now, by the group's lobby data key.
local current_orders = {}

-- A table with as many entries as level_keys has before the custom levels. The lobby hash only reads its length.
local base_level_keys

-- Saves the level lookups' lengths before custom levels are added. The lobby hash needs them.
local function save_base_lengths()
	base_lengths.level_keys = base_lengths.level_keys or #NetworkLookup.level_keys
	base_lengths.mission_ids = base_lengths.mission_ids or #NetworkLookup.mission_ids
	base_level_keys = {}

	for i = 1, base_lengths.level_keys do
		base_level_keys[i] = true
	end
end

-- A lookup's length before the custom levels' names.
local function base_length(lookup_name)
	return base_lengths[lookup_name] or #NetworkLookup[lookup_name]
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

-- Puts a group's names into its lookups. An untouched lookup stays untouched while the group has no names.
local function use_order(group, order)
	for _, lookup_name in ipairs(group.lookups) do
		if #order > 0 or base_lengths[lookup_name] then
			base_lengths[lookup_name] = base_length(lookup_name)
			replace_entries(NetworkLookup[lookup_name], base_lengths[lookup_name] + 1, order)
		end
	end

	current_orders[lobby_data_key(group)] = order
end

-- Returns this player's names for a group, sorted, without the ones the game already has.
local function own_order(group)
	local first_lookup = NetworkLookup[group.lookups[1]]
	local first_base_length = base_length(group.lookups[1])
	local order = {}

	for name in pairs(group_names(group)) do
		local index = rawget(first_lookup, name)

		if not (index and index <= first_base_length) then
			order[#order + 1] = name
		end
	end

	table.sort(order)

	return order
end

-- Returns the host's names slot by slot, with placeholders for missing ones, then this player's other names.
local function host_order(group, host_list)
	local own = own_order(group)
	local has = {}

	for _, name in ipairs(own) do
		has[name] = true
	end

	local order = {}
	local listed = {}

	for name in string.gmatch(host_list, "[^,]+") do
		local index = #order + 1
		order[index] = has[name] and name or PLACEHOLDER_PREFIX .. index
		listed[name] = true
	end

	for _, name in ipairs(own) do
		if not listed[name] then
			order[#order + 1] = name
		end
	end

	return order
end

-- Puts the custom levels' names into the lookups in this player's own order.
local function use_own_order()
	table.clear(current_orders)

	for _, group in ipairs(groups()) do
		use_order(group, own_order(group))
	end
end

-- The lobby hash counts the level keys. It counts them without the custom levels, so players with different level
-- mods still find each other.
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

-- The host puts its lists in the lobby data.
mod:hook(LobbyHost, "set_lobby_data", function (func, self, lobby_data_table, ...)
	local host_lookups = {}

	for key, order in pairs(current_orders) do
		if key == "custom_content" or #order > 0 then
			lobby_data_table[key] = table.concat(order, ",")
		end

		if key ~= "custom_content" and #order > 0 then
			host_lookups[#host_lookups + 1] = key:sub(#"custom_content_" + 1)
		end
	end

	table.sort(host_lookups)
	lobby_data_table[HOST_LOOKUPS_KEY] = table.concat(host_lookups, ",")

	return func(self, lobby_data_table, ...)
end)

-- A client takes the host's order when it starts to connect to the host's game. It has left its own game by then.
-- It joins the host's lobby earlier, while it is still in its own game, and that join can still fail.
mod:hook("NetworkClient", "init", function (func, self, server_peer_id, wanted_profile_index, wanted_party_index,
	clear_peer_states, lobby_client, ...)
	local host_lookups = {}

	for lookup_name in string.gmatch(lobby_client:lobby_data(HOST_LOOKUPS_KEY) or "", "[^,]+") do
		host_lookups[lookup_name] = true
	end

	table.clear(current_orders)

	for _, group in ipairs(groups(host_lookups)) do
		local key = lobby_data_key(group)
		local host_list = (key == "custom_content" or host_lookups[group.lookups[1]]) and lobby_client:lobby_data(key) or ""

		use_order(group, host_order(group, host_list))
	end

	mod:info("Custom levels follow the host's order: %s", table.concat(current_orders.custom_content, ", "))

	return func(self, server_peer_id, wanted_profile_index, wanted_party_index, clear_peer_states, lobby_client, ...)
end)

return {
	save_base_lengths = save_base_lengths,
	use_own_order = use_own_order,
}
