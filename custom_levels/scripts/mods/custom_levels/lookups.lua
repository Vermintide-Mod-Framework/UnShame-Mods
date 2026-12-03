local mod = get_mod("custom_levels")

-- Keeps the indices of the custom levels' names in the network lookups the same as the host's: the levels, and the
-- missions, terror event flow events, locations and area damage templates they bring.
--
-- Every player's lookups start with the same entries: the game's, then those of mods that don't use this mod. The
-- custom levels' names come after them. A host puts its own names there, sorted, and lists them in the lobby data. A
-- client copies the host's lists slot by slot when it joins.

-- Returns the set of this player's custom level keys.
local function level_names()
	return mod.levels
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

-- The groups of lookups that this mod fills. The lookups in a group share one order. Each group has the lobby data
-- key that holds the host's list, and a function that returns the names this player has for it, as the keys of a
-- table. Missions and area damage templates aren't kept per level, so every mission and template that isn't in the
-- game's lookup is counted. The names come from the tables the game makes these lookups from (network_lookup.lua).
local GROUPS = {
	{
		lookups = { "level_keys", "mission_ids" },
		lobby_data_key = "custom_levels",
		names = level_names,
	},
	{
		lookups = { "mission_names" },
		lobby_data_key = "custom_levels_mission_names",
		names = function () return Missions end,
	},
	{
		lookups = { "terror_flow_events" },
		lobby_data_key = "custom_levels_terror_flow_events",
		names = flow_event_names,
	},
	{
		lookups = { "locations" },
		lobby_data_key = "custom_levels_locations",
		names = location_names,
	},
	{
		lookups = { "area_damage_templates" },
		lobby_data_key = "custom_levels_area_damage_templates",
		names = function () return AreaDamageTemplates.templates end,
	},
}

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

	for name in pairs(group.names()) do
		local index = rawget(first_lookup, name)

		if not (index and index <= base_length) then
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
