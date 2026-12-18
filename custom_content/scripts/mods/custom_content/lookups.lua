local mod = get_mod("custom_content")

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

-- The key that lists the host's base lengths: "<lookup>:<length>,..."
local HOST_BASE_LENGTHS_KEY = "custom_content_base_lengths"

-- Each lookup's length before the custom levels' names, saved when names are first added. Kept through mod reloads:
-- the lookups keep the custom names then, so their length no longer says where the game's entries end. Other mods can
-- add entries too, so the host's base length can differ from a client's.
local base_lengths = mod:persistent_table("base_lengths")

-- This player's own entries before the base length that the host's names have replaced, by lookup and index, so they
-- can be put back. And each lookup's first replaced index.
local replaced_entries = mod:persistent_table("replaced_entries")
local first_replaced_index = mod:persistent_table("first_replaced_index")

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

-- Whether a name is one of this player's entries before the custom levels' names: the game's or another mod's. The
-- host's names can sit in some of those slots for now, and the entries from there sit after the host's names.
local function is_base_entry(lookup_name, name)
	local first_replaced = first_replaced_index[lookup_name]
	local index = rawget(NetworkLookup[lookup_name], name)

	if index and index <= base_length(lookup_name) and not (first_replaced and index >= first_replaced) then
		return true
	end

	for _, replaced_name in pairs(replaced_entries[lookup_name] or {}) do
		if replaced_name == name then
			return true
		end
	end

	return false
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

-- Fills the slots of entries that only the host has, from other mods.
local PADDING_PREFIX = "custom_content_host_only_"

-- Puts a group's names into its lookups, after the host's base length. An untouched lookup stays untouched while the
-- group has no names. The lobby list is what a host puts in the lobby data for the group, its names unless given.
--
-- If the host's base is longer, the slots up to it get placeholders. If this player's base is longer, its entries past
-- the host's base go after the names: the host doesn't have them, so it never sends their indices.
local function use_order(group, order, lobby_list, host_base_lengths)
	for _, lookup_name in ipairs(group.lookups) do
		if #order > 0 or base_lengths[lookup_name] then
			local lookup = NetworkLookup[lookup_name]
			local own_base = base_length(lookup_name)
			local host_base = host_base_lengths and host_base_lengths[lookup_name] or own_base
			local first_index = math.min(own_base, host_base, (first_replaced_index[lookup_name] or own_base + 1) - 1) + 1
			local own_entries = replaced_entries[lookup_name] or {}
			local names = {}

			for index = first_index, own_base do
				own_entries[index] = own_entries[index] or rawget(lookup, index)
			end

			for index = first_index, math.min(own_base, host_base) do
				names[#names + 1] = own_entries[index]
			end

			for index = own_base + 1, host_base do
				names[#names + 1] = PADDING_PREFIX .. index
			end

			for _, name in ipairs(order) do
				names[#names + 1] = name
			end

			for index = host_base + 1, own_base do
				names[#names + 1] = own_entries[index]
			end

			base_lengths[lookup_name] = own_base
			replaced_entries[lookup_name] = own_entries
			first_replaced_index[lookup_name] = first_index
			replace_entries(lookup, first_index, names)
		end
	end

	current_orders[lobby_data_key(group)] = lobby_list or order
end

-- Returns this player's dialogue blocks, sorted by level key. Each has its lobby data id and its lines, without the
-- ones the game already has.
local function own_dialogue_blocks()
	local blocks = {}

	for level_key, entry in pairs(mod._registered_levels) do
		local lines = {}

		for _, name in ipairs(entry.dialogue_lines) do
			if not is_base_entry("dialogues", name) then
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
local function use_host_dialogue_order(host_list, host_base_lengths)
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

	use_order(DIALOGUES_GROUP, order, nil, host_base_lengths)
end

-- Returns this player's names for a group, sorted, without the ones the game already has.
local function own_order(group)
	local order = {}

	for name in pairs(group_names(group)) do
		if not is_base_entry(group.lookups[1], name) then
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

	local host_base_lengths = {}

	for lookup_name, length in pairs(base_lengths) do
		host_base_lengths[#host_base_lengths + 1] = lookup_name .. ":" .. length
	end

	table.sort(host_base_lengths)
	lobby_data_table[HOST_BASE_LENGTHS_KEY] = table.concat(host_base_lengths, ",")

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

	-- A host of an earlier version sends no base lengths, and its own are taken to be this player's
	local host_base_lengths = {}

	for lookup_name, length in string.gmatch(lobby_client:lobby_data(HOST_BASE_LENGTHS_KEY) or "", "([^,:]+):(%d+)") do
		host_base_lengths[lookup_name] = tonumber(length)
	end

	table.clear(current_orders)

	for _, group in ipairs(groups(host_lookups)) do
		local key = lobby_data_key(group)
		local host_list = (key == "custom_content" or host_lookups[group.lookups[1]]) and lobby_client:lobby_data(key) or ""

		if group == DIALOGUES_GROUP then
			use_host_dialogue_order(host_list, host_base_lengths)
		else
			use_order(group, host_order(group, host_list), nil, host_base_lengths)
		end
	end

	mod:info("Custom levels follow the host's order: %s", table.concat(current_orders.custom_content, ", "))

	return func(self, server_peer_id, wanted_profile_index, wanted_party_index, clear_peer_states, lobby_client, ...)
end)

return {
	save_base_lengths = save_base_lengths,
	use_own_order = use_own_order,
}
