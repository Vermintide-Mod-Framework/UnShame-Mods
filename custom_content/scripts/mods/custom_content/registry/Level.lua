local mod = get_mod("custom_content")

local level_keys = require("scripts/mods/custom_content/utils/level_keys")
local registry = require("scripts/mods/custom_content/registry")

-- A level that a mod added with mod.levels. It holds its name, key, mod and definition.
local Level = {}

Level.__index = Level

-- Makes a level. Its key, which the game knows it by, is its mod's Workshop id and its name.
function Level.new(owner, name, definition)
	return setmetatable({
		name = name,
		key = level_keys.make(owner, name),
		mod = owner,
		definition = definition,
	}, Level)
end

-- Adds 1 to an achievement's count for every player in the game, or for one with parts, marks a part done. Only the host
-- counts, so on a client this does nothing. As with the game's own achievements, a count is kept only if the level is
-- won. With display_completion_ui, the game tells each player who hasn't completed the achievement to finish the level
-- once it reaches its goal.
--
-- In flow, the game's Increment All Players Statistics node does the same with the statistic "<mod>_<level>_<id>", or
-- "<mod>_<level>_<id>/<part id>" for a part.
--
-- For testing, with the Developer Tools mod loaded, the chat command /achievement my_level no_deaths completes or clears
-- an achievement for the local player.
function Level:increment_achievement(id, part_id)
	local record = registry:find(self.key)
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
	local record = registry:find(self.key)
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
