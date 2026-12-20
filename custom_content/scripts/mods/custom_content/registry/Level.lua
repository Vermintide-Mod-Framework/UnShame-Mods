local mod = get_mod("custom_content")

local level_keys = require("scripts/mods/custom_content/level_keys")

-- A level that a mod added with mod.levels. It holds its name, key, mod and definition.
local Level = {}

Level.__index = Level

-- Makes a level. Its key, which the game knows it by, is its mod's Workshop id and its name. The registry has its
-- record once it is registered.
function Level.new(owner, name, definition, registry)
	return setmetatable({
		name = name,
		key = level_keys.make(owner, name),
		mod = owner,
		definition = definition,
		_registry = registry,
	}, Level)
end


-- Adds 1 to an achievement's count for every player in the game, or for one with parts (requirements), marks the part
-- of an id done. Only the host counts: on a client this does nothing.
function Level:increment_achievement(id, part_id)
	local record = self._registry:find(self.key)
	local achievement = record and record:find_achievement(id)

	if not achievement then
		self.mod:error("Level '%s' has no achievement '%s'.", self.name, tostring(id))
		return
	end

	if not achievement:increment(part_id) then
		self.mod:error("Achievement '%s' of level '%s' has no part '%s'.", id, self.name, tostring(part_id))
	end
end

-- Whether the player on this machine has completed an achievement
function Level:achievement_completed(id)
	local record = self._registry:find(self.key)
	local achievement = record and record:find_achievement(id)

	if not achievement then
		self.mod:error("Level '%s' has no achievement '%s'.", self.name, tostring(id))
		return false
	end

	local player = Managers.player:local_player()

	if not player then
		return false
	end

	return achievement:is_completed(Managers.player:statistics_db(), player:stats_id())
end

return Level
