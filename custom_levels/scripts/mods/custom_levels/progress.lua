local mod = get_mod("custom_levels")

-- Records what the player beat on custom missions with the game's own level completion code, and keeps it.
--
-- The game registers the player's statistics again every time a level loads, with the values the backend has. The
-- backend has no values for custom mission statistics, so they would start at 0 in every level. This mod keeps the
-- local player's values itself, puts them back whenever the statistics are created, and saves them to a file.

local FILE_NAME = "custom_missions"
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

	keep(statistics_db)
end)

-- The local player's statistics are unregistered when a level ends, and registered again in the next one.
mod:hook(StatisticsDatabase, "unregister", function (func, self, id, ...)
	if id == local_stats_id() then
		keep(self)
	end

	return func(self, id, ...)
end)

return {
	load = load,
}
