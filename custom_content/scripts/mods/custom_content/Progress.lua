local mod = get_mod("custom_content")

local function local_stats_id()
	return PlayerUtils.unique_player_id(Network.peer_id(), 1)
end

-- Returns a custom level by its key or by the name its mod gave it, or nil with why.
local function find_level(registry, name)
	if registry:find(name) then
		return registry:find(name)
	end

	local found

	for _, level in registry:levels() do
		if level.name == name then
			if found then
				return nil, string.format("More than one mod has a level named %s. Give its key.", name)
			end

			found = level
		end
	end

	return found, not found and string.format("There is no custom level %s.", tostring(name)) or nil
end

-- For testing: completes or clears an achievement for the local player, sets its count, or marks one of its parts done
-- or not done. In the keep the game saves it at once. In a mission it saves it when it saves the mission's result.
local function change_achievement(registry, level_name, achievement_id, count)
	local statistics_db = Managers.player and Managers.player:statistics_db()

	if not statistics_db or not statistics_db.statistics[local_stats_id()] then
		mod:echo("Achievements can be changed once you are in the keep or a mission.")
		return
	end

	local level, problem = find_level(registry, level_name)

	if not level then
		mod:echo(problem)
		return
	end

	local achievement = level:find_achievement(achievement_id)

	if not achievement then
		local ids = {}

		for i, level_achievement in ipairs(level.achievements) do
			ids[i] = level_achievement.id
		end

		mod:echo("%s's achievements: %s.", level.name, #ids > 0 and table.concat(ids, ", ") or "none")
		return
	end

	-- The game saves a statistic that is marked as changed (dirty). The mirror is the value it goes back to when a
	-- mission is lost.
	local function set(statistic, value)
		local stat = statistics_db:_get_or_create_stat(local_stats_id(), 0, statistic)

		stat.value = value
		stat.persistent_value = value
		stat.persistent_value_mirror = value
		stat.dirty = true
	end

	local completed = achievement:is_completed(statistics_db, local_stats_id())

	if achievement.requirements then
		-- With parts, the count is a part's id: it marks that part done, or not done if it is.
		local part = achievement:find_part(count)

		if count and not part then
			local part_ids = {}

			for i, level_part in ipairs(achievement.requirements) do
				part_ids[i] = level_part.id
			end

			mod:echo("%s's parts: %s.", achievement.id, table.concat(part_ids, ", "))
			return
		end

		for _, level_part in ipairs(achievement.requirements) do
			if not part then
				set(level_part.statistic, completed and 0 or 1)
			elseif level_part == part then
				local done = statistics_db:get_persistent_stat(local_stats_id(), part.statistic) > 0

				set(part.statistic, done and 0 or 1)
			end
		end
	else
		local value

		if count then
			value = tonumber(count)

			if not value or value < 0 or value % 1 ~= 0 then
				mod:echo("The count has to be a whole number, 0 or more.")
				return
			end
		else
			value = completed and 0 or achievement.goal
		end

		set(achievement.statistic, value)
	end

	-- In the keep, this makes the game save the changed statistics.
	Managers.backend:commit()
	mod:echo("%s, %s: %d/%d. Okri's Challenges shows it when it next opens.", level.name, achievement.id,
		achievement:count(statistics_db, local_stats_id()), achievement.goal)
end

-- Records what the player beat on custom missions with the game's own level completion code.
--
-- The statistics of custom missions have a database_name, so the game saves and loads them like its own.
local Progress = {}

Progress.__index = Progress

-- Hooks the game's level completion code. The registry has the custom missions.
function Progress.new(registry)
	local self = setmetatable({ _registry = registry }, Progress)

	-- The game records a won mission only if it is in UnlockableLevels. The custom mission is put there while the game
	-- records it. It is kept out the rest of the time, because quests and achievements count the missions in that list,
	-- and the game sends a mission's index in it to the backend.
	mod:hook(StatisticsUtil, "register_complete_level", function (func, statistics_db, ...)
		local level_key = LevelHelper:current_level_settings().level_id

		if not registry:find(level_key) then
			return func(statistics_db, ...)
		end

		UnlockableLevels[#UnlockableLevels + 1] = level_key

		func(statistics_db, ...)

		table.remove(UnlockableLevels, table.find(UnlockableLevels, level_key))
	end)

	-- A painting scrap picked up counts toward the level's scraps and all scraps only on a level in UnlockableLevels, so
	-- the custom mission is put there while the game records the pickup. All scraps are what the painting achievements
	-- count.
	local pickup_client = InteractionDefinitions.pickup_object.client

	mod:hook(pickup_client, "stop", function (func, world, interactor_unit, interactable_unit, ...)
		local level_key = Managers.state.game_mode:level_key()
		local pickup_extension = ScriptUnit.has_extension(interactable_unit, "pickup_system")
		local pickup_settings = pickup_extension and pickup_extension:get_pickup_settings()

		if not registry:find(level_key) or not pickup_settings or pickup_settings.type ~= "painting_scrap" then
			return func(world, interactor_unit, interactable_unit, ...)
		end

		UnlockableLevels[#UnlockableLevels + 1] = level_key

		func(world, interactor_unit, interactable_unit, ...)

		table.remove(UnlockableLevels, table.find(UnlockableLevels, level_key))
	end)

	return self
end

-- The command is only there for players who have the Developer Tools mod.
function Progress:add_test_commands()
	local registry = self._registry

	if get_mod("dev_tools") then
		mod:command("achievement", "<level> <achievement> [count or part] - completes or clears a custom level's "
			.. "achievement for you. A count sets its count, and a part's id marks that part done or not done. "
			.. "<level> is the level's key or name, such as well_watch.",
			function (...)
				change_achievement(registry, ...)
			end)
	end
end

return Progress
