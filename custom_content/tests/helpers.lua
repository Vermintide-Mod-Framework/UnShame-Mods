-- Shared set-up for the tests: level mods and the levels they add.

local helpers = {}

-- A definition with the level_settings every level needs, and the given fields
function helpers.definition(fields)
	local definition = {
		level_settings = { level_name = "levels/test/world", display_name = "test_level_name" },
	}

	for key, value in pairs(fields or {}) do
		definition[key] = value
	end

	return definition
end

-- A level mod with mod.levels, as VMF and Custom Missions give it
function helpers.level_mod(name, workshop_id)
	local ModLevels = require("scripts/mods/custom_content/registry/ModLevels")
	local owner = game.new_mod(name or "my_mod", workshop_id or "123")

	owner.levels = ModLevels.new(owner)

	return owner
end

-- Adds a level and registers every added level, as happens once all mods have loaded. Returns the level.
function helpers.registered_level(owner, name, fields)
	local level = owner.levels:add(name, helpers.definition(fields))

	require("scripts/mods/custom_content/registry"):register_all()

	return level
end

return helpers
