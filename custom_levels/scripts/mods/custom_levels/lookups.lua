local mod = get_mod("custom_levels")

-- Keeps the indices of the custom levels' names in the network lookups the same as the host's: the levels, and what
-- they bring that the game sends by its index in a lookup, such as missions, terror event flow events, locations,
-- pickups, buffs and sounds.
--
-- Every player's lookups start with the same entries: the game's, then those of mods that don't use this mod. The
-- custom levels' names come after them. A host puts its own names there, sorted, and lists them in the lobby data. A
-- client copies the host's lists slot by slot when it joins.

-- Adds the keys of each table given to the set names, and returns it. A table that doesn't exist is skipped.
local function add_keys(names, ...)
	for i = 1, select("#", ...) do
		for name in pairs(select(i, ...) or {}) do
			names[name] = true
		end
	end

	return names
end

-- Returns the set of this player's custom level keys.
local function level_names()
	return add_keys({}, mod.levels)
end

-- Returns the set of flow events that the custom levels' terror events send to the clients.
local function flow_event_names()
	local names = {}

	for level_key in pairs(mod.levels) do
		for _, event in pairs(TerrorEventBlueprints[level_key] or {}) do
			for _, element in ipairs(event) do
				if element.flow_event_name and not element.disable_network_send then
					names[element.flow_event_name] = true
				end
			end
		end
	end

	return names
end

-- Returns the set of the custom levels' locations.
local function location_names()
	local names = {}

	for level_key in pairs(mod.levels) do
		for _, location in ipairs(LevelSettings[level_key].locations) do
			names[location] = true
		end
	end

	return names
end

-- Returns the set of the custom levels' music won states, which the game adds to its music states.
local function music_state_names()
	local names = {}

	for level_key in pairs(mod.levels) do
		local won_state = LevelSettings[level_key].music_won_state

		if won_state then
			names[won_state] = true
		end
	end

	return names
end

-- Whether a statistic, or one under it, is synced between players.
local function is_synced_statistic(statistic)
	if statistic.value then
		return statistic.sync_on_hot_join or statistic.sync_to_host
	end

	for _, child in pairs(statistic) do
		if type(child) == "table" and is_synced_statistic(child) then
			return true
		end
	end

	return false
end

-- Adds the names in the paths of synced statistics under a statistic to the set names.
local function add_synced_statistic_names(names, statistic)
	if statistic.value then
		return
	end

	for name, child in pairs(statistic) do
		if type(child) == "table" and is_synced_statistic(child) then
			names[name] = true
			add_synced_statistic_names(names, child)
		end
	end
end

-- Returns the set of names in the paths of synced statistics.
local function statistic_path_names()
	local names = {}

	for _, definitions in pairs(StatisticsDefinitions) do
		add_synced_statistic_names(names, definitions)
	end

	return names
end

-- Returns the set of names a table holds as its keys, for the tables the game makes lookups from.
local function keys_of(...)
	local tables = { ... }

	return function ()
		local names = {}

		for _, table_name in ipairs(tables) do
			local source = _G

			for part in string.gmatch(table_name, "[^.]+") do
				source = source and rawget(source, part)
			end

			add_keys(names, source)
		end

		return names
	end
end

-- Returns no names, for the lookups the game writes out by hand: a level lists its names for them itself.
local function none()
	return {}
end

-- The groups of lookups that this mod fills. The lookups in a group share one order, and a lookup is in one group
-- only. Each group has a function that returns the names this player has for it, as a set, and the host's list is in
-- the lobby data under "custom_levels_" and the group's first lookup (the levels' under "custom_levels").
--
-- The names come from the tables the game makes these lookups from (network_lookup.lua). Missions, templates, buffs,
-- pickups, interactions, objective lists and breeds aren't kept per level, so every one a mod adds is counted. The game
-- writes the other lookups out by hand, so a level lists its names for them in its network_names field. A level can
-- list names for any of these lookups there.
local GROUPS = {
	{ lookups = { "level_keys", "mission_ids" }, names = level_names },
	{ lookups = { "mission_names" }, names = keys_of("Missions") },
	{ lookups = { "terror_flow_events" }, names = flow_event_names },
	{ lookups = { "locations" }, names = location_names },
	{ lookups = { "music_group_states" }, names = music_state_names },
	{ lookups = { "area_damage_templates" }, names = keys_of("AreaDamageTemplates.templates") },
	{ lookups = { "liquid_area_damage_templates" }, names = keys_of("LiquidAreaDamageTemplates.templates") },
	{ lookups = { "damage_wave_templates" }, names = keys_of("DamageWaveTemplates.templates") },
	{ lookups = { "damage_blob_templates" }, names = keys_of("DamageBlobTemplates.templates") },
	{ lookups = { "explosion_templates" }, names = keys_of("ExplosionTemplates") },
	{ lookups = { "buff_templates" }, names = keys_of("BuffTemplates") },
	{ lookups = { "group_buff_templates" }, names = keys_of("GroupBuffTemplates") },
	{ lookups = { "pickup_names" }, names = keys_of("AllPickups") },
	{ lookups = { "interactions" }, names = keys_of("InteractionDefinitions") },
	{ lookups = { "objective_lists" }, names = keys_of("ObjectiveLists") },
	{ lookups = { "breeds" }, names = keys_of("Breeds", "PlayerBreeds") },
	-- Breeds and liquid areas are damage sources too.
	{ lookups = { "damage_sources" },
		names = keys_of("Breeds", "PlayerBreeds", "LiquidAreaDamageTemplates.templates", "EnvironmentalHazards") },
	{ lookups = { "statistics_path_names" }, names = statistic_path_names },
	{ lookups = { "sound_events" }, names = none },
	{ lookups = { "effects" }, names = none },
	{ lookups = { "husks" }, names = none },
	{ lookups = { "tutorials" }, names = none },
	{ lookups = { "objective_names" }, names = none },
	{ lookups = { "objective_tooltips" }, names = none },
	{ lookups = { "dialogue_events" }, names = none },
	{ lookups = { "dialogue_event_data_names" }, names = none },
	{ lookups = { "statistics" }, names = none },
}

for _, group in ipairs(GROUPS) do
	group.lobby_data_key = group.lookups[1] == "level_keys" and "custom_levels" or "custom_levels_" .. group.lookups[1]
end

-- Returns the names this player has for a group: its own, and those the custom levels list for its lookups.
local function group_names(group)
	local names = group.names()

	for _, entry in pairs(mod.levels) do
		local network_names = entry.network_names

		if network_names then
			for _, lookup_name in ipairs(group.lookups) do
				for _, name in ipairs(network_names[lookup_name] or {}) do
					names[name] = true
				end
			end
		end
	end

	return names
end

-- Fills the slot of a name the host has and this player doesn't. Nothing has this name.
local PLACEHOLDER_PREFIX = "custom_levels_missing_"

-- The length of each lookup before the custom levels' names. It is kept through mod reloads, when the lookups still
-- have those names in them.
local base_lengths = mod:persistent_table("base_lengths")

-- The names each group has in its lookups now, in order, by group
local current_orders = {}

-- A table with as many entries as level_keys has before the custom levels. The lobby hash only reads its length.
local base_level_keys

-- Saves the length of each lookup before any custom level's name is added. Level mods leave these lookups to this
-- mod, so this is the length the game made them with.
local function save_base_lengths()
	for _, group in ipairs(GROUPS) do
		for _, name in ipairs(group.lookups) do
			base_lengths[name] = base_lengths[name] or #NetworkLookup[name]
		end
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

local function use_order(group, order)
	for _, name in ipairs(group.lookups) do
		replace_entries(NetworkLookup[name], base_lengths[name] + 1, order)
	end

	current_orders[group] = order
end

-- Returns this player's names for a group, sorted. Names the game's part of the lookup already has are left out.
local function own_order(group)
	local first_lookup = NetworkLookup[group.lookups[1]]
	local base_length = base_lengths[group.lookups[1]]
	local order = {}

	for name in pairs(group_names(group)) do
		local index = type(name) == "string" and rawget(first_lookup, name)

		if type(name) == "string" and not (index and index <= base_length) then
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
	for _, group in ipairs(GROUPS) do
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

mod:hook(LobbyHost, "set_lobby_data", function (func, self, lobby_data_table, ...)
	for _, group in ipairs(GROUPS) do
		lobby_data_table[group.lobby_data_key] = table.concat(current_orders[group] or {}, ",")
	end

	return func(self, lobby_data_table, ...)
end)

-- A client takes the host's order when it joins the lobby, before it connects to the host's game. A host without this
-- mod lists no names, so the client keeps its own order.
mod:hook(LobbyClient, "update", function (func, self, ...)
	local old_state = self.state

	func(self, ...)

	if self.state == LobbyState.JOINED and old_state ~= LobbyState.JOINED then
		for _, group in ipairs(GROUPS) do
			use_order(group, host_order(group, self:lobby_data(group.lobby_data_key) or ""))
		end

		mod:info("Custom levels follow the host's order: %s", table.concat(current_orders[GROUPS[1]], ", "))
	end
end)

return {
	save_base_lengths = save_base_lengths,
	use_own_order = use_own_order,
}
