local mod = get_mod("custom_content")

-- Builds a level's achievements from its definition and adds them to the game.

local Achievement = mod:dofile("scripts/mods/custom_content/achievements/Achievement")
local statistics = mod:dofile("scripts/mods/custom_content/registry/statistics")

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

		if type(id) ~= "string" or ids[id] or type(achievement.name) ~= "string" or type(goal) ~= "number"
			or goal < 1 or goal % 1 ~= 0 or parts == nil or parts and achievement.goal ~= nil then
			mod:error("Level '%s' of mod '%s' has a wrong achievement: each one needs an id of its own, a name, and "
				.. "either a goal of 1 or more or parts (requirements), each with an id of its own and a name.",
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
		})
	end

	return achievements
end

-- Sets the time limit and difficulties of a timed achievement, where the game's time challenge steps read them.
local function add_time_challenge(achievement)
	local lowest_rank = achievement.difficulty and DifficultySettings[achievement.difficulty].rank
	local difficulties = {}

	for difficulty, settings in pairs(DifficultySettings) do
		if not lowest_rank or settings.rank and settings.rank >= lowest_rank then
			difficulties[difficulty] = true
		end
	end

	QuestSettings[achievement.statistic] = achievement.time_limit
	QuestSettings.allowed_difficulties[achievement.statistic] = difficulties
end

-- Adds the statistics of each achievement and its parts, and the time challenge of each timed one.
local function add_to_game(achievements)
	for _, achievement in ipairs(achievements) do
		statistics.add(achievement.statistic)

		for _, part in ipairs(achievement.requirements or {}) do
			statistics.add(part.statistic)
		end

		if achievement.time_limit then
			add_time_challenge(achievement)
		end
	end
end

return {
	build = build,
	add_to_game = add_to_game,
}
