local mod = get_mod("custom_content")

local ModLevels = require("scripts/mods/custom_content/registry/ModLevels")
local RegisteredLevel = require("scripts/mods/custom_content/registry/RegisteredLevel")

-- Keeps the levels that mods add with mod.levels and adds them to the game once all mods have loaded. Its parts add a
-- level's game table entries, texts, pictures, statistics and achievements.
local Registry = {}

Registry.__index = Registry

-- Makes the registry and gives every mod mod.levels from now on.
function Registry.new()
	local self = setmetatable({
		_game_table_lookups = {},
		-- The records of the levels mods add, in the order they were added
		_added_records = {},
		-- The registered levels' records by key
		_records = {},
		_parts = {},
		-- Whether all mods have loaded, after which levels can't be added
		_closed = false,
	}, Registry)

	-- VMF creates each mod before running its script, so every mod gets mod.levels first. Custom Missions has to load
	-- before the mods that add levels.
	mod:hook_safe(VMFMod, "init", function (owner)
		owner.levels = ModLevels.new(owner, self)
	end)

	return self
end

-- Sets the parts that add each level to the game, in the order they add it.
function Registry:set_parts(parts)
	self._parts = parts
end

-- Sets the network lookup that the names of each game_tables key go in.
function Registry:set_game_table_lookups(game_table_lookups)
	self._game_table_lookups = game_table_lookups
end

-- Whether levels can no longer be added
function Registry:is_closed()
	return self._closed
end

-- Makes the record of a level a mod adds, or logs what's wrong with its definition. The level's settings go in
-- LevelSettings at once: the game reads the starting level's settings while it boots, before all mods have loaded, and
-- a mod can make one of its levels the starting level.
function Registry:add_level(level)
	local record, definition_error = RegisteredLevel.new(level, self._game_table_lookups)

	if not record then
		mod:error("Mod '%s' declares level '%s' with %s", level.mod:get_name(), level.name, definition_error)
		return
	end

	self._added_records[#self._added_records + 1] = record
	LevelSettings[record.key] = record.settings
end

-- Returns the record of a registered level, or nil.
function Registry:find(level_key)
	return self._records[level_key]
end

-- Returns an iterator over the registered levels' keys and records.
function Registry:levels()
	return pairs(self._records)
end

-- Adds a level's record to the game. Its key starts with its mod's Workshop id, so no game level or other mod's level
-- has it.
function Registry:_register(record)
	for _, part in ipairs(self._parts) do
		part:add_level(record)
	end

	self._records[record.key] = record
end

-- Registers the levels that mods added with mod.levels.
function Registry:register_all()
	self._closed = true

	for _, record in ipairs(self._added_records) do
		self:_register(record)
	end
end

-- Lets the parts undo what has to be undone while the mods reload.
function Registry:unload()
	for _, part in ipairs(self._parts) do
		if part.unload then
			part:unload()
		end
	end
end

return Registry
