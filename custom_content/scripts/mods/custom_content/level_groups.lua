-- Groups levels the way the map shows them. A level's group is its group field, or its mod if it has none.

local registry = require("scripts/mods/custom_content/registry")

-- The text id of a level mod's name, for a map group without a text id of its own
local function mod_name_text_id(owner)
	return "custom_content_mod_name_" .. owner:get_name()
end

-- Returns the map name of a level's group, or its mod's name if it has no group.
local function group_name(record)
	return record.definition.group and Localize(record.definition.group) or record.mod:get_readable_name()
end

-- Returns the groups of the given levels in map order. Each has a name and a list of level keys.
local function in_map_order(level_keys)
	local groups = {}
	local by_key = {}

	for _, level_key in ipairs(level_keys) do
		local record = registry:find(level_key)
		local group_text_id = record.definition.group
		local key = group_text_id or record.mod
		local group = by_key[key]

		if not group then
			group = {
				name = group_name(record),
				text_id = group_text_id or mod_name_text_id(record.mod),
				-- Orders groups with the same name
				id = group_text_id or record.mod:get_name(),
				level_keys = {},
			}
			by_key[key] = group
			groups[#groups + 1] = group
		end

		group.level_keys[#group.level_keys + 1] = level_key
	end

	table.sort(groups, function (a, b)
		if a.name ~= b.name then
			return a.name < b.name
		end

		return a.id < b.id
	end)

	for _, group in ipairs(groups) do
		table.sort(group.level_keys, function (a, b)
			local order_a = registry:find(a).definition.group_order or 0
			local order_b = registry:find(b).definition.group_order or 0

			if order_a ~= order_b then
				return order_a < order_b
			end

			return a < b
		end)
	end

	return groups
end

return {
	mod_name_text_id = mod_name_text_id,
	group_name = group_name,
	in_map_order = in_map_order,
}
