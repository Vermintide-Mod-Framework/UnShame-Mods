local mod = get_mod("red_moon_inn")

-- The inn is a hub level of its own, a copy of the keep's settings with the inn's level. While the mod is on and Replace
-- The Keep is set, the host loads it wherever the game would load the keep, or one of the keeps it loads during events.
-- The game checks for the keep by its settings' hub_level, so those checks keep working.
--
-- Clients load the level the host tells them to, so the option only matters when hosting. Every player needs the mod,
-- which adds the inn's key to the game's lookups. The lobby browser leaves out lobbies whose level it doesn't know, so
-- players without the mod don't see a host in the inn. With the mod turned off, a player still has the lookups, but
-- stays out of the inn: the lobby browser hides lobbies in it, and a client that ends up in it leaves.

local INN_KEY = "red_moon_inn"
local INN_LEVEL = "levels/red_moon_inn/red_moon_inn/world"

-- The keep, and the keeps with the decorations of events
local KEEP_KEYS = {
	inn_level = true,
	inn_level_celebrate = true,
	inn_level_halloween = true,
	inn_level_skulls = true,
	inn_level_sonnstill = true,
}

-- The keep's occlusion data (tomes) hides parts of the inn. The keep's other packages are needed: its level package
-- also has the menus' preview levels, the keep's dialogue and the handbook.
local TOME_PACKAGES = "^resource_packages/levels/tomes/"

-- Adds a name to the end of a network lookup, which is a list with each name's index stored under the name too.
-- Every player has the mod, so every player gives the level the same index.
local function add_to_lookup(lookup, name)
	if rawget(lookup, name) then
		return
	end

	local index = #lookup + 1
	lookup[index] = name
	lookup[name] = index
end

local function without_tomes(packages)
	local kept = {}

	for _, package in ipairs(packages) do
		if not package:find(TOME_PACKAGES) then
			kept[#kept + 1] = package
		end
	end

	return kept
end

local settings = table.clone(LevelSettings.inn_level)
settings.level_name = INN_LEVEL
settings.level_id = INN_KEY
settings.packages = without_tomes(LevelSettings.inn_level.packages)
settings.display_name = "level_name_red_moon_inn"
-- The keep's decorations: when the players change, the keep shows the other players' paintings in its three frames for
-- them. The inn has none of those frames, and the game would crash looking for them.
settings.use_keep_decorations = false
LevelSettings[INN_KEY] = settings

-- The level's image, which the lobby browser shows for a lobby in the inn: the inn's sign, in the shape of the keep's.
-- It is a texture of its own, which the mod's data gives the in-game UI.
settings.level_image = "level_image_red_moon_inn"

add_to_lookup(NetworkLookup.level_keys, INN_KEY)
add_to_lookup(NetworkLookup.mission_ids, INN_KEY)

-- Texts the game looks up by key, which the mod has: the level's name, and the portal's objective (the inn has no waystone)
local TEXTS = {
	[settings.display_name] = "level_name",
	objective_red_moon_inn_portal = "objective_portal",
}

mod:hook("LocalizationManager", "_base_lookup", function (func, self, text_id, ...)
	local text = TEXTS[text_id]

	if text then
		return mod:localize(text)
	end

	return func(self, text_id, ...)
end)

-- The loading screen shows the inn's picture. The loading view finds a level's picture in a loading screen package, which
-- it loads by name; the inn's is in the mod's own package, so the inn keeps the keep's package and the view is given the
-- inn's picture instead.
local LOADING_SCREEN = "red_moon_inn"

mod:hook("LoadingView", "texture_resource_loaded", function (func, self, level_key, act_progression_index, game_difficulty,
		optional_loading_ui_package_name, ...)
	if level_key == INN_KEY then
		optional_loading_ui_package_name = LOADING_SCREEN
	end

	return func(self, level_key, act_progression_index, game_difficulty, optional_loading_ui_package_name, ...)
end)

-- The dialogue system loads its files by the level's key: the inn has the keep's. Some lines are kept out of the keep
-- by a rule on the current level's key. The dialogue settings are only loaded with the dialogue system.
mod:hook("DialogueSystem", "init", function (func, self, ...)
	DialogueSettings.level_specific_load_files[INN_KEY] = DialogueSettings.level_specific_load_files.inn_level
	DialogueSettings.blocked_auto_load_files[INN_KEY] = true

	func(self, ...)

	if self._global_context.current_level == INN_KEY then
		self._global_context.current_level = "inn_level"
	end
end)

local function replaces_keep()
	return mod:is_enabled() and mod:get("replace_keep")
end

-- The hub the host loads in place of a keep or the inn: the inn while it replaces the keep, otherwise the keep the game
-- starts in, which is the event's keep during an event
local function redirect(level_key)
	if KEEP_KEYS[level_key] and replaces_keep() then
		return INN_KEY
	elseif level_key == INN_KEY and not replaces_keep() then
		return AdventureMechanism.get_starting_level()
	end

	return level_key
end

-- Every level the host loads next is set here
mod:hook("LevelTransitionHandler", "apply_defaults_to_level_data", function (func, self, level_key, ...)
	return func(self, redirect(level_key), ...)
end)

-- The keep the game starts in, and the one it loads when no level is given
mod:hook("AdventureMechanism", "get_starting_level", function (func, ...)
	return redirect(func(...))
end)

-- During live events the backend sends flow events to the keep, such as the ones that show the event noticeboard.
-- It sends them by level key, so the inn gets the ones for the keep it replaces.
mod:hook("StateIngame", "_gather_backend_flow_events", function (func, self, ...)
	if self.level_key ~= INN_KEY then
		return func(self, ...)
	end

	self.level_key = Managers.backend:get_level_variation_data().hub_level or "inn_level"
	func(self, ...)
	self.level_key = INN_KEY
end)

-- Turning the mod or Replace The Keep on or off in the keep or the inn loads the other one. Only the host can.
local function swap_keep()
	local handler = Managers.level_transition_handler
	local level_key = handler and handler:get_current_level_key()
	local wanted_key = redirect(level_key)

	if wanted_key ~= level_key and Managers.player.is_server and Managers.state.game_mode then
		handler:set_next_level(wanted_key)
		handler:promote_next_level_data()
	end
end

-- These hooks keep working while the mod is off, to keep the player out of the inn. Each checks the mod's state itself.
local ALWAYS_ON = {}

local function hook_always_on(obj, method, handler)
	mod:hook(obj, method, handler)
	ALWAYS_ON[#ALWAYS_ON + 1] = { obj, method }
end

-- Leaving a lobby loads the hub the game remembers from its start. It is set again here, as the mod or Replace The Keep
-- may have changed since.
hook_always_on(LevelTransitionHandler, "deregister_network_state", function (func, self, ...)
	func(self, ...)

	local level_data = self._offline_level_data
	level_data.level_key = redirect(level_data.level_key)
end)

-- With the mod off, the lobby browser leaves out lobbies in the inn
hook_always_on(StartGameWindowLobbyBrowser, "_valid_lobby", function (func, self, lobby_data, ...)
	if not mod:is_enabled() and lobby_data.mission_id == INN_KEY then
		return false
	end

	return func(self, lobby_data, ...)
end)

-- A client with the mod off can still get to the inn: by joining a friend or an invite, by the host loading it, or by
-- turning the mod off there. Once in the game, the client leaves.
local left_inn = false

hook_always_on(GameModeManager, "wanted_transition", function (func, self, ...)
	if not mod:is_enabled() and not self.is_server and self._level_key == INN_KEY and Managers.state.network:in_game_session() then
		left_inn = true

		return "leave_game"
	end

	return func(self, ...)
end)

-- In the modded realm the game's backend is read only, and the forge and the rewards can't be used. They can here, to
-- open their menus. The menus keep their own checks, so crafting and opening chests stay off in the modded realm.
for _, interaction_type in ipairs({ "forge_access", "loot_access" }) do
	mod:hook(InteractionDefinitions[interaction_type].client, "can_interact", function ()
		return true
	end)
end

-- Reloading mods unloads every mod's package, and this mod's has the inn's level: in the inn, the game would unload the
-- level it is in and crash. There, the mod's package is kept loaded through the reload instead. The reloaded mod loads
-- its package again, and the kept one is released once the game has left the inn.
local PACKAGE = "resource_packages/red_moon_inn/red_moon_inn"
local kept_packages = mod:persistent_table("kept_packages")

mod:hook(ModManager, "_reload_mods", function (func, self, ...)
	local handler = Managers.level_transition_handler

	if handler and handler:get_current_level_key() == INN_KEY then
		for i = 1, self._num_mods do
			local entry = self._mods[i]

			if entry and entry.data and table.contains(entry.data.packages or {}, PACKAGE) then
				for _, handle in ipairs(entry.loaded_packages) do
					kept_packages[#kept_packages + 1] = handle
				end

				-- (the game releases what is left in this list)
				entry.loaded_packages = {}
			end
		end
	end

	return func(self, ...)
end)

local function release_kept_packages()
	for i = #kept_packages, 1, -1 do
		Mod.release_resource_package(kept_packages[i])
		kept_packages[i] = nil
	end
end

local rooms = mod:dofile("scripts/mods/red_moon_inn/rooms")

-- For the extras mod's commands
mod.INN_KEY = INN_KEY
mod.rooms = rooms

-- The rooms update with the game's state, not in the mod's update. The mod's update runs first in the frame, before the
-- game refreshes the players' positions, and moving a player then fails on last frame's positions.
mod:hook_safe("StateIngame", "update", function (self, dt)
	rooms.update(INN_KEY, dt)
end)

-- Players spawn in their room. Bots have no room and spawn at the inn's spawn points.
mod:hook("AdventureSpawning", "_find_spawn_point", function (func, self, status)
	local position, rotation = rooms.spawn_point(INN_KEY, status.slot_id)

	if position then
		return position, rotation
	end

	return func(self, status)
end)

mod:hook("PlayerManager", "rpc_to_client_spawn_player", function (func, ...)
	rooms.bring_up_to_date(INN_KEY)

	return func(...)
end)

-- Each room's spawn point would also add itself to the inn's own, and stay there after its room goes. Only the inn's
-- own spawn points are added.
mod:hook("GameModeInn", "flow_callback_add_spawn_point", function (func, self, unit, ...)
	if rooms.has_unit(unit) then
		return
	end

	return func(self, unit, ...)
end)

mod.on_game_state_changed = function (status, state_name)
	if state_name == "StateIngame" and status == "exit" then
		rooms.forget()
	end

	-- (loading comes after the game has taken the inn's world down)
	if state_name == "StateLoading" and status == "enter" then
		release_kept_packages()
	end

	-- (said once the player is back in their own hub, as the chat is cleared on the way)
	if state_name == "StateIngame" and status == "enter" and left_inn then
		left_inn = false
		mod:echo(mod:localize("left_inn"))
	end
end

mod.on_enabled = function (initial_call)
	if not initial_call then
		swap_keep()
	end
end

-- The framework turns all the mod's hooks off with it
mod.on_disabled = function (initial_call)
	for _, hook in ipairs(ALWAYS_ON) do
		mod:hook_enable(hook[1], hook[2])
	end

	if not initial_call then
		swap_keep()
	end
end

mod.on_setting_changed = function (setting_id)
	if setting_id == "replace_keep" then
		swap_keep()
	end
end
