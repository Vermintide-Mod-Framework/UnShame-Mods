local mod = get_mod("custom_content")

-- Records what the player beat on custom missions with the game's own level completion code.
--
-- The game keeps it. The custom missions' statistics have a database_name (registry.lua), so the game saves their
-- values with the player's progress and reads them back, as it does for its own.

local function local_stats_id()
	return PlayerUtils.unique_player_id(Network.peer_id(), 1)
end

-- The game records a won mission only if it is in UnlockableLevels. The custom mission is put there while the game
-- records it. It is kept out the rest of the time, because quests and achievements count the missions in that list,
-- and the game sends a mission's index in it to the backend.
mod:hook(StatisticsUtil, "register_complete_level", function (func, statistics_db, ...)
	local level_key = LevelHelper:current_level_settings().level_id

	if not mod._registered_levels[level_key] then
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

	if not mod._registered_levels[level_key] or not pickup_settings or pickup_settings.type ~= "painting_scrap" then
		return func(world, interactor_unit, interactable_unit, ...)
	end

	UnlockableLevels[#UnlockableLevels + 1] = level_key

	func(world, interactor_unit, interactable_unit, ...)

	table.remove(UnlockableLevels, table.find(UnlockableLevels, level_key))
end)

-- Returns a custom level by its key or by the name its mod gave it, or nil with why.
local function find_level(name)
	if mod._registered_levels[name] then
		return mod._registered_levels[name]
	end

	local found

	for _, entry in pairs(mod._registered_levels) do
		if entry.name == name then
			if found then
				return nil, string.format("More than one mod has a level named %s. Give its key.", name)
			end

			found = entry
		end
	end

	return found, not found and string.format("There is no custom level %s.", tostring(name)) or nil
end

-- For testing: completes or clears an achievement for the local player, sets its count, or marks one of its parts done
-- or not done. In the keep the game saves it at once. In a mission it saves it when it saves the mission's result.
local function change_achievement(level_name, achievement_id, count)
	local statistics_db = Managers.player and Managers.player:statistics_db()

	if not statistics_db or not statistics_db.statistics[local_stats_id()] then
		mod:echo("Achievements can be changed once you are in the keep or a mission.")
		return
	end

	local entry, problem = find_level(level_name)

	if not entry then
		mod:echo(problem)
		return
	end

	local achievement
	local ids = {}

	for _, level_achievement in ipairs(entry.achievements or {}) do
		ids[#ids + 1] = level_achievement.id

		if level_achievement.id == achievement_id then
			achievement = level_achievement
		end
	end

	if not achievement then
		mod:echo("%s's achievements: %s.", entry.name, #ids > 0 and table.concat(ids, ", ") or "none")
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

	local completed = mod._achievement_count(statistics_db, local_stats_id(), achievement) >= achievement.goal

	if achievement.requirements then
		-- With parts, the count is a part's id: it marks that part done, or not done if it is.
		local part

		for _, level_part in ipairs(achievement.requirements) do
			if level_part.id == count then
				part = level_part
			end
		end

		if count and not part then
			local part_ids = {}

			for i, level_part in ipairs(achievement.requirements) do
				part_ids[i] = level_part.id
			end

			mod:echo("Its parts: %s.", table.concat(part_ids, ", "))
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
	mod:echo("%s, %s: %d/%d. Okri's Challenges shows it when it next opens.", entry.name, achievement.id,
		mod._achievement_count(statistics_db, local_stats_id(), achievement), achievement.goal)
end

-- The command is only there for players who have the Developer Tools mod.
local function add_test_commands()
	if get_mod("dev_tools") then
		mod:command("achievement", "<level> <achievement> [count or part] - completes a custom level's achievement for "
			.. "you, or clears it if it is complete; with a count, sets its count; for one with parts, with a part's "
			.. "id, marks that part done or not done. The level is its key or its name, such as well_watch",
			change_achievement)
	end
end

return {
	add_test_commands = add_test_commands,
}
