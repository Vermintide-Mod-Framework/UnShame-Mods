local mod = get_mod("custom_content")

-- Builds a level's achievements from its definition.

local Achievement = require("scripts/mods/custom_content/registry/Achievement")

-- Returns an achievement's parts, each with the name of the statistic it counts in, or nil if they are wrong. Each part
-- needs an id of its own and a name. The part's id goes after a slash, so an achievement "a" with a part "b" and an
-- achievement "a_b" count in different statistics.
local function achievement_parts(achievement_statistic, declared)
	if type(declared) ~= "table" or #declared == 0 then
		return nil
	end

	local parts = {}
	local ids = {}

	for i, part in ipairs(declared) do
		if type(part) ~= "table" or type(part.id) ~= "string" or ids[part.id] or type(part.name) ~= "string" then
			return nil
		end

		ids[part.id] = true
		parts[i] = {
			id = part.id,
			name = part.name,
			statistic = achievement_statistic .. "/" .. part.id,
		}
	end

	return parts
end

-- The reward fields that can be left out, all text ids
local OPTIONAL_REWARD_TEXTS = { "item_type", "information_text", "description" }

-- Returns an achievement's reward, with the name of the statistic that keeps its claim, or nil if it's wrong. It needs a
-- display_name and an inventory_icon. The two slashes keep the statistic apart from the one of a part with the id
-- "claimed".
local function achievement_reward(achievement_statistic, declared)
	if type(declared) ~= "table" or type(declared.display_name) ~= "string"
		or type(declared.inventory_icon) ~= "string" then
		return nil
	end

	for _, field in ipairs(OPTIONAL_REWARD_TEXTS) do
		if declared[field] ~= nil and type(declared[field]) ~= "string" then
			return nil
		end
	end

	local rarity = declared.rarity or "plentiful"

	if not UISettings.item_rarity_textures[rarity] then
		return nil
	end

	return {
		display_name = declared.display_name,
		item_type = declared.item_type or "custom_content_reward",
		information_text = declared.information_text,
		description = declared.description,
		inventory_icon = declared.inventory_icon,
		rarity = rarity,
		statistic = achievement_statistic .. "//claimed",
	}
end

-- Returns a level's achievements from the ones its definition declares. If one of them is wrong, this logs an error
-- and returns an empty list. An achievement with parts has as its goal the number of its parts. The statistic is named
-- with the mod's name, the level's and the achievement's id. No two loaded mods have the same name, and the name is
-- the same in a Toolcenter test run, so a level can write it in its flow.
local function build(owner_name, level_name, declared)
	local achievements = {}
	local ids = {}

	for i, achievement in ipairs(declared or {}) do
		local id = achievement.id
		local goal = achievement.goal or 1
		local statistic = owner_name .. "_" .. level_name .. "_" .. tostring(id)
		local parts = achievement.requirements ~= nil and achievement_parts(statistic, achievement.requirements)
		local reward = achievement.reward ~= nil and achievement_reward(statistic, achievement.reward)

		if type(id) ~= "string" or ids[id] or type(achievement.name) ~= "string" or type(goal) ~= "number"
			or goal < 1 or goal % 1 ~= 0 or parts == nil or parts and achievement.goal ~= nil
			or reward == nil then
			mod:error("Level '%s' of mod '%s' has a wrong achievement: each one needs an id of its own, a name, and "
				.. "either a goal of 1 or more or parts (requirements), each with an id of its own and a name. "
				.. "A reward needs a display_name, an inventory_icon and, if it has one, a rarity of the game.",
				level_name, owner_name)
			return {}
		end

		ids[id] = true
		achievements[i] = Achievement.new({
			id = id,
			name = achievement.name,
			desc = achievement.desc,
			icon = achievement.icon,
			display_completion_ui = achievement.display_completion_ui or false,
			goal = parts and #parts or goal,
			requirements = parts or nil,
			statistic = statistic,
			time_limit = achievement.time_limit,
			difficulty = achievement.difficulty,
			reward = reward or nil,
		})
	end

	return achievements
end

return {
	build = build,
}
