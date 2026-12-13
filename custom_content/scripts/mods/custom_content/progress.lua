local mod = get_mod("custom_content")

-- Records what the player beat on custom missions with the game's own level completion code, and keeps it.
--
-- The game registers the player's statistics again every time a level loads, with the values the backend has. The
-- backend has no values for custom mission statistics, so they would start at 0 in every level. This mod keeps the
-- local player's values itself, puts them back whenever the statistics are created, and saves them to a file.

local FILE_NAME = "custom_content"
local FILE_VERSION = 1

-- values: the kept saved values of the local player's custom mission statistics, by path.
-- loaded: whether the file has been loaded.
-- It is kept through mod reloads.
local progress = mod:persistent_table("progress", { values = {}, loaded = false })

local saving = false
local save_again = false

local function local_stats_id()
	return PlayerUtils.unique_player_id(Network.peer_id(), 1)
end

local function path_name(path)
	return table.concat(path, "/")
end

local function save()
	if saving then
		save_again = true
		return
	end

	saving = true

	Managers.save:auto_save(FILE_NAME, { version = FILE_VERSION, values = progress.values }, function (info)
		saving = false

		if info.error then
			mod:error("Couldn't save what you beat on custom missions: %s", tostring(info.error))
		end

		if save_again then
			save_again = false
			save()
		end
	end)
end

-- Copies the saved values of the local player's custom mission statistics, and saves them if any of them changed.
-- Before the file is loaded, the values are only kept, so that the file isn't overwritten without its values.
local function keep(statistics_db)
	local stats = statistics_db.statistics[local_stats_id()]

	if not stats then
		return
	end

	local changed = false

	for _, path in ipairs(mod._statistic_paths) do
		local stat = statistics_db:_get_stat(stats, unpack(path))
		local value = stat and stat.persistent_value
		local name = path_name(path)

		if value and value ~= (progress.values[name] or 0) then
			progress.values[name] = value
			changed = true
		end
	end

	if changed and progress.loaded then
		save()
	end
end

-- Puts the kept values into the local player's custom mission statistics.
mod._restore_progress = function (statistics_db, stats_id)
	if stats_id ~= local_stats_id() then
		return
	end

	local stats = statistics_db.statistics[stats_id]

	for _, path in ipairs(mod._statistic_paths) do
		local value = progress.values[path_name(path)]
		local stat = value and statistics_db:_get_stat(stats, unpack(path))

		if stat then
			stat.persistent_value = value
			stat.persistent_value_mirror = value
		end
	end
end

-- Loads the file, unless it was loaded before the mods were reloaded. Values kept before it loaded are newer, so they
-- win over the file's.
local function load()
	if progress.loaded then
		return
	end

	Managers.save:auto_load(FILE_NAME, function (info)
		local data = info.data
		local file_values = type(data) == "table" and data.values or {}
		local kept_before = false

		for name, value in pairs(file_values) do
			if progress.values[name] == nil then
				progress.values[name] = value
			end
		end

		for name in pairs(progress.values) do
			if file_values[name] == nil then
				kept_before = true
			end
		end

		progress.loaded = true

		local statistics_db = Managers.player and Managers.player:statistics_db()

		if statistics_db and statistics_db.statistics[local_stats_id()] then
			mod._restore_progress(statistics_db, local_stats_id())
		end

		if kept_before then
			save()
		end
	end)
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

-- The values are kept when the game saves the local player's statistics: when a level is won, and when one is lost,
-- after it has put back the values the level raised. A player who leaves a level saves nothing, as in the game.
mod:hook_safe(BackendInterfaceStatisticsPlayFab, "save", function ()
	keep(Managers.player:statistics_db())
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
-- or not done, and saves it.
local function change_achievement(level_name, achievement_id, count)
	local statistics_db = Managers.player and Managers.player:statistics_db()
	local stats = statistics_db and statistics_db.statistics[local_stats_id()]

	if not stats then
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

	local function set(statistic, value)
		local stat = statistics_db:_get_stat(stats, statistic)

		stat.value = value
		stat.persistent_value = value
		stat.persistent_value_mirror = value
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

	keep(statistics_db)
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
	load = load,
	add_test_commands = add_test_commands,
}
