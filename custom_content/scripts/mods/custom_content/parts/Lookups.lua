local mod = get_mod("custom_content")

-- Loadout lookups. Levels never add to these.
local LOADOUT_LOOKUPS = {
	traits = true,
	properties = true,
	weapon_skins = true,
	cosmetics = true,
	hero_names = true,
	equipment_slots = true,
}

-- Returns the names of the lines in a level's dialogue files, sorted. The files are read as the dialogue system reads
-- them (tag_query_loader.lua), but only the lines' names are kept. A file that isn't loaded yet is skipped, such as a
-- game file whose lines the game's lookup already has.
local function read_dialogue_lines(dialogue)
	local names = {}
	local environment = {
		OP = {},
		CombiningOP = {},
		math = math,
		define_rule = function () end,
		add_dialogues = function (dialogues)
			for name in pairs(dialogues) do
				names[name] = true
			end
		end,
	}

	for _, file_name in ipairs(dialogue and dialogue.files or {}) do
		if Application.can_get("lua", file_name) then
			local file_function = dofile(file_name)

			setfenv(file_function, environment)
			file_function()
		end
	end

	local lines = table.keys(names)

	table.sort(lines)

	return lines
end

-- Returns the names a level adds to each network lookup. It logs an error for a lookup that levels can't add to. The
-- names in its game_tables go in the lookup that game_table_lookups gives for each key.
local function collect_network_names(record, game_table_lookups)
	local definition = record.definition
	local settings = record.settings
	local names = {}

	local function add(lookup_name, name)
		names[lookup_name] = names[lookup_name] or {}
		names[lookup_name][#names[lookup_name] + 1] = name
	end

	for lookup_name, list in pairs(definition.network_names or {}) do
		if lookup_name == "dialogues" then
			mod:error("Level '%s' of mod '%s' lists names for the network lookup 'dialogues'. Its lines are taken from its "
				.. "dialogue files instead.", record.name, record.mod:get_name())
		elseif LOADOUT_LOOKUPS[lookup_name] or type(rawget(NetworkLookup, lookup_name)) ~= "table" then
			mod:error("Level '%s' of mod '%s' lists names for the network lookup '%s', which levels can't add to.",
				record.name, record.mod:get_name(), lookup_name)
		else
			for _, name in ipairs(list) do
				add(lookup_name, name)
			end
		end
	end

	for name in pairs(definition.missions or {}) do
		add("mission_names", name)
	end

	for _, event in pairs(definition.terror_events or {}) do
		for _, element in ipairs(event) do
			if element.flow_event_name and not element.disable_network_send then
				add("terror_flow_events", element.flow_event_name)
			end
		end
	end

	for _, location in ipairs(settings.locations) do
		add("locations", location)
	end

	if settings.music_won_state then
		add("music_group_states", settings.music_won_state)
	end

	for _, achievement in ipairs(record.achievements) do
		add("statistics", achievement.statistic)

		for _, part in ipairs(achievement.requirements or {}) do
			add("statistics", part.statistic)
		end
	end

	for key, lookup_name in pairs(game_table_lookups) do
		for name in pairs((definition.game_tables or {})[key] or {}) do
			add(lookup_name, name)
		end
	end

	return names
end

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

-- Fills the slot of a host's name this player doesn't have.
local PLACEHOLDER_PREFIX = "custom_content_missing_"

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

-- Keeps the custom levels' names at the same indices in the network lookups as the host's.
--
-- The custom levels' names go after the game's entries. The host sorts its names and puts the lists in the lobby data.
-- A client copies them slot by slot when it joins. Only lookups that a level has names for are touched.
local Lookups = {}

Lookups.__index = Lookups

-- Hooks the lobby and the network so that the lookups follow the host. game_table_lookups maps each game_tables key to
-- the network lookup its names go in.
function Lookups.new(game_table_lookups)
	local self = setmetatable({
		_game_table_lookups = game_table_lookups,
		-- The names each registered level adds to each network lookup, by level key
		_network_names = {},
		-- The names of each registered level's dialogue lines, by level key. They go in the dialogues lookup as one block.
		_dialogue_lines = {},
		-- Each lookup's length before the custom levels' names, saved when names are first added. Kept through mod
		-- reloads: the lookups keep the custom names then, so their length no longer says where the game's entries end.
		_base_lengths = mod:persistent_table("base_lengths"),
		-- The lobby of the host whose order a client follows, kept through mod reloads, so a reload in the host's game
		-- puts the host's order back. Empty while this player hosts.
		_host_lobby = mod:persistent_table("host_lobby"),
		-- Each group's names in their lookups now, by the group's lobby data key.
		_current_orders = {},
		-- A table with as many entries as level_keys has before the custom levels. The lobby hash only reads its length.
		_base_level_keys = nil,
	}, Lookups)
	local lookups = self
	local host_lobby = self._host_lobby
	local current_orders = self._current_orders

	-- The lobby hash counts the level keys. It counts them without the custom levels, so players with different level
	-- mods still find each other.
	mod:hook(LobbyAux, "create_network_hash", function (func, ...)
		if not lookups._base_level_keys then
			return func(...)
		end

		local level_keys = NetworkLookup.level_keys
		NetworkLookup.level_keys = lookups._base_level_keys

		local hash = func(...)

		NetworkLookup.level_keys = level_keys

		return hash
	end)

	-- A player who hosts uses their own order.
	mod:hook_safe(LobbyHost, "init", function ()
		host_lobby.client = nil
		lookups:_use_own_order()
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
		lookups:_use_host_order(lobby_client)

		return func(self, server_peer_id, wanted_profile_index, wanted_party_index, clear_peer_states, lobby_client, ...)
	end)

	return self
end

-- Keeps the names a level adds to the network lookups and its dialogue lines.
function Lookups:add_level(record)
	self._network_names[record.key] = collect_network_names(record, self._game_table_lookups)
	self._dialogue_lines[record.key] = read_dialogue_lines(record.definition.dialogue)
end

-- Returns the groups to fill. Besides the levels group and the dialogue group, every lookup that a level, the host or
-- an earlier fill has names in is a group of its own.
function Lookups:_groups(host_lookups)
	local lookup_names = {}

	for _, level_names in pairs(self._network_names) do
		for lookup_name in pairs(level_names) do
			lookup_names[lookup_name] = true
		end
	end

	for lookup_name in pairs(host_lookups or {}) do
		lookup_names[lookup_name] = true
	end

	for lookup_name in pairs(self._base_lengths) do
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
function Lookups:_group_names(group)
	local names = {}

	for level_key, level_names in pairs(self._network_names) do
		if group == LEVELS_GROUP then
			names[level_key] = true
		else
			for _, name in ipairs(level_names[group.lookups[1]] or {}) do
				names[name] = true
			end
		end
	end

	return names
end

-- Saves the lengths of the level lookups before custom levels are added. The lobby hash uses the length of level_keys.
function Lookups:save_base_lengths()
	local base_lengths = self._base_lengths

	base_lengths.level_keys = base_lengths.level_keys or #NetworkLookup.level_keys
	base_lengths.mission_ids = base_lengths.mission_ids or #NetworkLookup.mission_ids
	self._base_level_keys = {}

	for i = 1, base_lengths.level_keys do
		self._base_level_keys[i] = true
	end
end

-- A lookup's length before the custom levels' names.
function Lookups:_base_length(lookup_name)
	return self._base_lengths[lookup_name] or #NetworkLookup[lookup_name]
end

-- Puts a group's names into its lookups. A lookup that never had custom names is left alone. A host puts lobby_list in
-- the lobby data, or the names without one.
function Lookups:_use_order(group, order, lobby_list)
	local base_lengths = self._base_lengths

	for _, lookup_name in ipairs(group.lookups) do
		if #order > 0 or base_lengths[lookup_name] then
			base_lengths[lookup_name] = self:_base_length(lookup_name)
			replace_entries(NetworkLookup[lookup_name], base_lengths[lookup_name] + 1, order)
		end
	end

	self._current_orders[lobby_data_key(group)] = lobby_list or order
end

-- Returns this player's dialogue blocks, sorted by level key. Each has its lobby data id and its lines, without the
-- ones the game already has.
function Lookups:_own_dialogue_blocks()
	local lookup = NetworkLookup.dialogues
	local game_length = self:_base_length("dialogues")
	local blocks = {}

	for level_key, level_lines in pairs(self._dialogue_lines) do
		local lines = {}

		for _, name in ipairs(level_lines) do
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
function Lookups:_use_own_dialogue_order()
	local order = {}
	local ids = {}

	for _, block in ipairs(self:_own_dialogue_blocks()) do
		ids[#ids + 1] = block.id

		for _, name in ipairs(block.lines) do
			order[#order + 1] = name
		end
	end

	self:_use_order(DIALOGUES_GROUP, order, ids)
end

-- Puts the host's dialogue blocks into the lookup, slot by slot. A block this player doesn't have with the same lines
-- is filled with placeholders. This player's other blocks go after the host's.
function Lookups:_use_host_dialogue_order(host_list)
	local own_blocks = self:_own_dialogue_blocks()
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

	self:_use_order(DIALOGUES_GROUP, order)
end

-- Returns this player's names for a group, sorted, without the ones the game already has.
function Lookups:_own_order(group)
	local first_lookup = NetworkLookup[group.lookups[1]]
	local first_base_length = self:_base_length(group.lookups[1])
	local order = {}

	for name in pairs(self:_group_names(group)) do
		local index = rawget(first_lookup, name)

		if not (index and index <= first_base_length) then
			order[#order + 1] = name
		end
	end

	table.sort(order)

	return order
end

-- Returns the host's names slot by slot, with placeholders for missing ones, then this player's other names.
function Lookups:_host_order(group, host_list)
	local own = self:_own_order(group)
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
function Lookups:_use_own_order()
	table.clear(self._current_orders)

	for _, group in ipairs(self:_groups()) do
		if group == DIALOGUES_GROUP then
			self:_use_own_dialogue_order()
		else
			self:_use_order(group, self:_own_order(group))
		end
	end
end

-- Puts the custom levels' names into the lookups in the order of the host of the lobby.
function Lookups:_use_host_order(lobby_client)
	local host_lookups = {}

	for lookup_name in string.gmatch(lobby_client:lobby_data(HOST_LOOKUPS_KEY) or "", "[^,]+") do
		host_lookups[lookup_name] = true
	end

	table.clear(self._current_orders)

	for _, group in ipairs(self:_groups(host_lookups)) do
		local key = lobby_data_key(group)
		local host_list = (key == "custom_content" or host_lookups[group.lookups[1]]) and lobby_client:lobby_data(key) or ""

		if group == DIALOGUES_GROUP then
			self:_use_host_dialogue_order(host_list)
		else
			self:_use_order(group, self:_host_order(group, host_list))
		end
	end

	mod:info("Custom levels follow the host's order: %s", table.concat(self._current_orders.custom_content, ", "))
end

-- Uses the host's order in a host's game, and this player's own order otherwise.
function Lookups:use_current_order()
	if self._host_lobby.client then
		self:_use_host_order(self._host_lobby.client)
	else
		self:_use_own_order()
	end
end

return Lookups
