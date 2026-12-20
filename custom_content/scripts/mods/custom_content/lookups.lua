local mod = get_mod("custom_content")

local registered_levels = require("scripts/mods/custom_content/registered_levels")

-- Keeps the custom levels' names at the same indices in the network lookups as the host's.
--
-- The custom levels' names go after the game's entries. The host sorts its names and puts the lists in the lobby data.
-- A client copies them slot by slot when it joins. Only lookups that a level has names for are touched.

-- The level keys and mission ids share one order. Every other lookup is its own group.
local LEVELS_GROUP = { lookups = { "level_keys", "mission_ids" } }

-- The levels' dialogue lines are kept in blocks, one for each level, sorted by level key. A level has hundreds of
-- lines, so the lobby data lists blocks, not lines: "<level key>:<number of lines>:<hash of the lines' names>".
local DIALOGUES_GROUP = { lookups = { "dialogues" } }

-- A group's lobby data key, and the key that lists the host's other lookups.
local function lobby_data_key(group)
	return group.lookups[1] == "level_keys" and "custom_content" or "custom_content_" .. group.lookups[1]
end

local HOST_LOOKUPS_KEY = "custom_content_lookups"

-- Each lookup's length before the custom levels' names, saved when names are first added. Kept through mod reloads:
-- the lookups keep the custom names then, so their length no longer says where the game's entries end.
local base_lengths = mod:persistent_table("base_lengths")

-- The lobby of the host whose order a client follows, kept through mod reloads, so a reload in the host's game puts the
-- host's order back. Empty while this player hosts.
local host_lobby = mod:persistent_table("host_lobby")

-- Returns the groups to fill. Besides the levels group and the dialogue group, every lookup that a level, the host or
-- an earlier fill has names in is a group of its own.
local function groups(host_lookups)
	local lookup_names = {}

	for _, level in pairs(registered_levels) do
		for lookup_name in pairs(level.network_names) do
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
	lookup_names.dialogues = nil

	local sorted = {}

	for lookup_name in pairs(lookup_names) do
		if type(rawget(NetworkLookup, lookup_name)) == "table" then
			sorted[#sorted + 1] = lookup_name
		end
	end

	table.sort(sorted)

	local result = { LEVELS_GROUP, DIALOGUES_GROUP }

	for _, lookup_name in ipairs(sorted) do
		result[#result + 1] = { lookups = { lookup_name } }
	end

	return result
end

-- Returns this player's names for a group, as a set.
local function group_names(group)
	local names = {}

	for level_key, level in pairs(registered_levels) do
		if group == LEVELS_GROUP then
			names[level_key] = true
		else
			for _, name in ipairs(level.network_names[group.lookups[1]] or {}) do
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

-- Saves the lengths of the level lookups before custom levels are added. The lobby hash uses the length of level_keys.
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

-- Puts a group's names into its lookups. A lookup that never had custom names is left alone. A host puts lobby_list in
-- the lobby data, or the names without one.
local function use_order(group, order, lobby_list)
	for _, lookup_name in ipairs(group.lookups) do
		if #order > 0 or base_lengths[lookup_name] then
			base_lengths[lookup_name] = base_length(lookup_name)
			replace_entries(NetworkLookup[lookup_name], base_lengths[lookup_name] + 1, order)
		end
	end

	current_orders[lobby_data_key(group)] = lobby_list or order
end

-- Returns this player's dialogue blocks, sorted by level key. Each has its lobby data id and its lines, without the
-- ones the game already has.
local function own_dialogue_blocks()
	local lookup = NetworkLookup.dialogues
	local game_length = base_length("dialogues")
	local blocks = {}

	for level_key, level in pairs(registered_levels) do
		local lines = {}

		for _, name in ipairs(level.dialogue_lines) do
			local index = rawget(lookup, name)

			if not (index and index <= game_length) then
				lines[#lines + 1] = name
			end
		end

		if #lines > 0 then
			local hash = string.sub(Application.make_hash(table.concat(lines, ",")), 1, 8)

			blocks[#blocks + 1] = {
				id = string.format("%s:%d:%s", level_key, #lines, hash),
				level_key = level_key,
				lines = lines,
			}
		end
	end

	table.sort(blocks, function (a, b)
		return a.level_key < b.level_key
	end)

	return blocks
end

-- Puts this player's dialogue blocks into the lookup, one after another
local function use_own_dialogue_order()
	local order = {}
	local ids = {}

	for _, block in ipairs(own_dialogue_blocks()) do
		ids[#ids + 1] = block.id

		for _, name in ipairs(block.lines) do
			order[#order + 1] = name
		end
	end

	use_order(DIALOGUES_GROUP, order, ids)
end

-- Puts the host's dialogue blocks into the lookup, slot by slot. A block this player doesn't have with the same lines
-- is filled with placeholders. This player's other blocks go after the host's.
local function use_host_dialogue_order(host_list)
	local own_blocks = own_dialogue_blocks()
	local own_by_id = {}

	for _, block in ipairs(own_blocks) do
		own_by_id[block.id] = block
	end

	local order = {}
	local listed = {}

	for id in string.gmatch(host_list, "[^,]+") do
		local block = own_by_id[id]
		local count = tonumber(string.match(id, ":(%d+):%x+$")) or 0

		listed[id] = true

		for i = 1, count do
			local index = #order + 1
			order[index] = block and block.lines[i] or PLACEHOLDER_PREFIX .. index
		end
	end

	for _, block in ipairs(own_blocks) do
		if not listed[block.id] then
			for _, name in ipairs(block.lines) do
				order[#order + 1] = name
			end
		end
	end

	use_order(DIALOGUES_GROUP, order)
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
		if group == DIALOGUES_GROUP then
			use_own_dialogue_order()
		else
			use_order(group, own_order(group))
		end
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

-- Puts the custom levels' names into the lookups in the order of the host of the lobby.
local function use_host_order(lobby_client)
	local host_lookups = {}

	for lookup_name in string.gmatch(lobby_client:lobby_data(HOST_LOOKUPS_KEY) or "", "[^,]+") do
		host_lookups[lookup_name] = true
	end

	table.clear(current_orders)

	for _, group in ipairs(groups(host_lookups)) do
		local key = lobby_data_key(group)
		local host_list = (key == "custom_content" or host_lookups[group.lookups[1]]) and lobby_client:lobby_data(key) or ""

		if group == DIALOGUES_GROUP then
			use_host_dialogue_order(host_list)
		else
			use_order(group, host_order(group, host_list))
		end
	end

	mod:info("Custom levels follow the host's order: %s", table.concat(current_orders.custom_content, ", "))
end

-- Uses the host's order in a host's game, and this player's own order otherwise.
local function use_current_order()
	if host_lobby.client then
		use_host_order(host_lobby.client)
	else
		use_own_order()
	end
end

-- A player who hosts uses their own order.
mod:hook_safe(LobbyHost, "init", function ()
	host_lobby.client = nil
	use_own_order()
end)

-- Once the client leaves the host's lobby, there's no host order to go back to
mod:hook_safe(LobbyClient, "destroy", function (self)
	if host_lobby.client == self then
		host_lobby.client = nil
	end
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
	host_lobby.client = lobby_client
	use_host_order(lobby_client)

	return func(self, server_peer_id, wanted_profile_index, wanted_party_index, clear_peer_states, lobby_client, ...)
end)

return {
	save_base_lengths = save_base_lengths,
	use_current_order = use_current_order,
}
