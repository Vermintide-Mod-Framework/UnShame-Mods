local mod = get_mod("custom_levels")

-- Keeps the indices of the custom levels' names in the network lookups the same as the host's: the levels, and what
-- they bring that the game sends by its index in a lookup, such as missions, terror event flow events and locations.
--
-- Every player's lookups start with the same entries: the game's, then those of mods that don't use this mod. The
-- custom levels' names come after them. A host puts its own names there, sorted, and lists them in the lobby data. A
-- client copies the host's lists slot by slot when it joins.
--
-- Only the lookups that a custom level brings names for are changed. Other mods' entries in other lookups, such as
-- weapons' and careers', stay as they are.

-- The levels themselves are in two lookups, which share one order. Every other lookup a level brings names for is a
-- group of its own, with the level's names for it in its network_names (registry.lua).
local LEVELS_GROUP = { lookups = { "level_keys", "mission_ids" } }

-- The lobby data key that holds the host's list for a group, and the key that lists the lookups the host has names
-- for, besides the levels'.
local function lobby_data_key(group)
	return group.lookups[1] == "level_keys" and "custom_levels" or "custom_levels_" .. group.lookups[1]
end

local HOST_LOOKUPS_KEY = "custom_levels_lookups"

-- The length of each lookup before the custom levels' names, saved when this mod first adds names to it. It is kept
-- through mod reloads, when the lookups still have those names in them. A lookup that has one is one this mod fills.
local base_lengths = mod:persistent_table("base_lengths")

-- Returns the groups of lookups to fill: the levels', and one for each other lookup that a custom level brings names
-- for, that the host lists (host_lookups, a set) or that this mod has filled before.
local function groups(host_lookups)
	local lookup_names = {}

	for _, entry in pairs(mod.levels) do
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

-- Returns the set of names this player has for a group: the level keys, or the levels' names for the group's lookup.
local function group_names(group)
	local names = {}

	for level_key, entry in pairs(mod.levels) do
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

-- Fills the slot of a name the host has and this player doesn't. Nothing has this name.
local PLACEHOLDER_PREFIX = "custom_levels_missing_"

-- The names each group has in its lookups now, in order, by the group's lobby data key
local current_orders = {}

-- A table with as many entries as level_keys has before the custom levels. The lobby hash only reads its length.
local base_level_keys

-- Saves the length of the level lookups before any custom level is added, which the lobby hash needs before a lobby
-- is made.
local function save_base_lengths()
	base_lengths.level_keys = base_lengths.level_keys or #NetworkLookup.level_keys
	base_lengths.mission_ids = base_lengths.mission_ids or #NetworkLookup.mission_ids
	base_level_keys = {}

	for i = 1, base_lengths.level_keys do
		base_level_keys[i] = true
	end
end

-- The length of a lookup before the custom levels' names: the saved one, or its length now if this mod hasn't added
-- names to it yet.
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

-- Puts a group's names into its lookups after their base length. A lookup this mod hasn't filled before is left alone
-- while the group has no names.
local function use_order(group, order)
	for _, lookup_name in ipairs(group.lookups) do
		if #order > 0 or base_lengths[lookup_name] then
			base_lengths[lookup_name] = base_length(lookup_name)
			replace_entries(NetworkLookup[lookup_name], base_lengths[lookup_name] + 1, order)
		end
	end

	current_orders[lobby_data_key(group)] = order
end

-- Returns this player's names for a group, sorted. Names the game's part of the lookup already has are left out.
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

-- Returns the order that matches a host's list: the host's names slot by slot, with placeholders for the ones this
-- player doesn't have, then this player's other names.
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

-- The host lists the custom levels, and each other lookup it has names for, with the lookups' names under
-- HOST_LOOKUPS_KEY.
mod:hook(LobbyHost, "set_lobby_data", function (func, self, lobby_data_table, ...)
	local host_lookups = {}

	for key, order in pairs(current_orders) do
		if key == "custom_levels" or #order > 0 then
			lobby_data_table[key] = table.concat(order, ",")
		end

		if key ~= "custom_levels" and #order > 0 then
			host_lookups[#host_lookups + 1] = key:sub(#"custom_levels_" + 1)
		end
	end

	table.sort(host_lookups)
	lobby_data_table[HOST_LOOKUPS_KEY] = table.concat(host_lookups, ",")

	return func(self, lobby_data_table, ...)
end)

-- A client takes the host's order when it joins the lobby, before it connects to the host's game. A host without this
-- mod lists no names, so the client keeps its own order.
mod:hook(LobbyClient, "update", function (func, self, ...)
	local old_state = self.state

	func(self, ...)

	if self.state == LobbyState.JOINED and old_state ~= LobbyState.JOINED then
		local host_lookups = {}

		for lookup_name in string.gmatch(self:lobby_data(HOST_LOOKUPS_KEY) or "", "[^,]+") do
			host_lookups[lookup_name] = true
		end

		table.clear(current_orders)

		for _, group in ipairs(groups(host_lookups)) do
			local key = lobby_data_key(group)
			local host_list = (key == "custom_levels" or host_lookups[group.lookups[1]]) and self:lobby_data(key) or ""

			use_order(group, host_order(group, host_list))
		end

		mod:info("Custom levels follow the host's order: %s", table.concat(current_orders.custom_levels, ", "))
	end
end)

return {
	save_base_lengths = save_base_lengths,
	use_own_order = use_own_order,
}
