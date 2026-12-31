local mod = get_mod("custom_content")

local Level = require("scripts/mods/custom_content/registry/Level")
local registry = require("scripts/mods/custom_content/registry")

-- A mod's levels, as mod.levels. Levels can be added until all mods have loaded, and are added to the game then.
--
-- Example: a mod adds a level.
--
--   local my_level = mod.levels:add("my_level", {
--     level_settings = {
--       display_name = "my_level_name",
--       level_name = "levels/my_level/world",
--     },
--     group = "my_group_name",
--   })
--
-- level_settings has the level's LevelSettings fields. The other fields are this mod's own. Text ids are looked up in
-- the level mod's localization file.
--
-- Example: a level with achievements. They show in Okri's Challenges, under Custom Missions, in the level's own part.
--
--   achievements = {
--     { id = "no_deaths", name = "my_achievement_name", desc = "my_achievement_description" },
--     { id = "kill_ogres", name = "...", desc = "...", goal = 10 },
--     { id = "fast", name = "...", desc = "...", display_completion_ui = true, icon = "achievement_trophy_02" },
--     { id = "gates", name = "...", desc = "...", requirements = {
--       { id = "left", name = "my_left_gate_name" },
--       { id = "right", name = "my_right_gate_name" },
--     } },
--   },
--
-- name, desc, icon, display_completion_ui and requirements work as in the game's own achievements. An achievement is
-- complete once it has been counted goal times, 1 by default, and the book shows the progress of a goal above 1. One
-- with parts is complete once each part has been counted, and the book lists its parts. Without an icon, the book shows
-- the level's map picture.
--
-- Example: an achievement with a reward, which the player claims in the book. my_level:on_reward_claimed sets what
-- claiming it does.
--
--   { id = "no_deaths", name = "...", desc = "...", reward = {
--     display_name = "my_reward_name", item_type = "my_reward_type", information_text = "my_reward_information",
--     description = "my_reward_description", inventory_icon = "icon_shillings_01", rarity = "exotic",
--   } },
--
-- The fields are those of the game's items. inventory_icon is an icon of the game's, or of an atlas the mod adds
-- with VMF. rarity is one of the game's, and the others are text ids. Only display_name and inventory_icon are required.
local ModLevels = {}

ModLevels.__index = ModLevels

-- Makes a mod's levels. It tells the registry about each level the mod adds.
function ModLevels.new(owner)
	return setmetatable({ _mod = owner, _levels = {} }, ModLevels)
end

-- Adds a level and returns it. Its key, which the game knows it by, is the mod's Workshop id and the name, such as
-- "3846702734_my_level".
function ModLevels:add(name, definition)
	if registry:is_closed() then
		self._mod:error("Level '%s' can't be added once all mods have loaded.", name)
		return nil
	end

	if self._levels[name] then
		self._mod:error("Level '%s' is added already.", name)
		return nil
	end

	local level = Level.new(self._mod, name, definition)

	self._levels[name] = level
	registry:add_level(level)

	return level
end

-- Returns a level the mod added, or nil.
function ModLevels:get(name)
	return self._levels[name]
end

return ModLevels
