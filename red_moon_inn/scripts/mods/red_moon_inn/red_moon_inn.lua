local mod = get_mod("red_moon_inn")

-- This mod adds the inn as a new hub level, based on the keep's settings. When the mod is on and Replace The Keep is
-- set, the host loads the inn whenever the game would load the keep, including the event versions of the keep. The game
-- recognises a hub by its hub_level setting, which the inn keeps, so code that checks for the keep still works.
--
-- Clients always load the level the host is in, so the option only matters for the host. Every player needs the mod,
-- because it adds the inn to the game's network lists. Players without the mod don't see lobbies in the inn. Players
-- with the mod turned off don't see them either, and leave if they end up in the inn anyway.

local INN_KEY = "red_moon_inn"
local INN_LEVEL = "levels/red_moon_inn/red_moon_inn/world"

local KEEP_KEYS = {
	inn_level = true,
	inn_level_celebrate = true,
	inn_level_halloween = true,
	inn_level_skulls = true,
	inn_level_sonnstill = true,
}

-- These packages hold the keep's occlusion data, which hides parts of the inn, so the inn doesn't load them. It still
-- loads the keep's other packages, because they also contain the menu preview levels, the keep's dialogue and the
-- handbook.
local TOME_PACKAGES = "^resource_packages/levels/tomes/"

-- The game sends these numbers between players, so players only agree on the inn's number if they have the same mods
-- that add to these lists, loaded in the same order.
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
-- When players join or leave, the keep shows their paintings in three frames. The inn has no such frames and the game
-- would crash looking for them, so this is turned off.
settings.use_keep_decorations = false
LevelSettings[INN_KEY] = settings

-- Its texture is registered in red_moon_inn_data.lua
settings.level_image = "level_image_red_moon_inn"

add_to_lookup(NetworkLookup.level_keys, INN_KEY)
add_to_lookup(NetworkLookup.mission_ids, INN_KEY)

-- The portal needs its own objective text because the inn has no waystone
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

local LOADING_SCREEN = "red_moon_inn"

mod:hook("LoadingView", "texture_resource_loaded", function (func, self, level_key, act_progression_index, game_difficulty,
		optional_loading_ui_package_name, ...)
	if level_key == INN_KEY then
		optional_loading_ui_package_name = LOADING_SCREEN
	end

	return func(self, level_key, act_progression_index, game_difficulty, optional_loading_ui_package_name, ...)
end)

-- The dialogue system picks its files by level name, so the inn is given the keep's files. Some lines check whether the
-- current level is the keep, so the dialogue system is told that it is. This is done when the dialogue system starts,
-- because its settings aren't loaded before then.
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

local function redirect(level_key)
	if KEEP_KEYS[level_key] and replaces_keep() then
		return INN_KEY
	elseif level_key == INN_KEY and not replaces_keep() then
		return AdventureMechanism.get_starting_level()
	end

	return level_key
end

-- Every level the host loads next passes through here
mod:hook("LevelTransitionHandler", "apply_defaults_to_level_data", function (func, self, level_key, ...)
	return func(self, redirect(level_key), ...)
end)

mod:hook("AdventureMechanism", "get_starting_level", function (func, ...)
	return redirect(func(...))
end)

-- During live events the backend sends flow events to the keep by level name, for example to show the event
-- noticeboard. The inn gets the events meant for the keep it replaces.
mod:hook("StateIngame", "_gather_backend_flow_events", function (func, self, ...)
	if self.level_key ~= INN_KEY then
		return func(self, ...)
	end

	self.level_key = Managers.backend:get_level_variation_data().hub_level or "inn_level"
	func(self, ...)
	self.level_key = INN_KEY
end)

local function swap_keep()
	local handler = Managers.level_transition_handler
	local level_key = handler and handler:get_current_level_key()
	local wanted_key = redirect(level_key)

	if wanted_key ~= level_key and Managers.player.is_server and Managers.state.game_mode then
		handler:set_next_level(wanted_key)
		handler:promote_next_level_data()
	end
end

-- Hooks that keep working while the mod is off, to keep players out of the inn. Each one checks whether the mod is on.
local ALWAYS_ON = {}

local function hook_always_on(obj, method, handler)
	mod:hook(obj, method, handler)
	ALWAYS_ON[#ALWAYS_ON + 1] = { obj, method }
end

-- After leaving a lobby, the game loads the hub it picked when it started. The mod or Replace The Keep may have changed
-- since then, so the hub is picked again here.
hook_always_on(LevelTransitionHandler, "deregister_network_state", function (func, self, ...)
	func(self, ...)

	local level_data = self._offline_level_data
	level_data.level_key = redirect(level_data.level_key)
end)

hook_always_on(StartGameWindowLobbyBrowser, "_valid_lobby", function (func, self, lobby_data, ...)
	if not mod:is_enabled() and lobby_data.mission_id == INN_KEY then
		return false
	end

	return func(self, lobby_data, ...)
end)

-- A client with the mod off can still end up in the inn: by joining a friend, from an invite, when the host loads the
-- inn, or by turning the mod off while there. When that happens, the client leaves the game.
local left_inn = false

hook_always_on(GameModeManager, "wanted_transition", function (func, self, ...)
	if not mod:is_enabled() and not self.is_server and self._level_key == INN_KEY and Managers.state.network:in_game_session() then
		left_inn = true

		return "leave_game"
	end

	return func(self, ...)
end)

-- In the modded realm the backend is read-only, so the game doesn't let players use the forge or the rewards chest. This
-- lets them open those menus anyway. The menus do their own checks, so crafting and opening chests stay disabled.
for _, interaction_type in ipairs({ "forge_access", "loot_access" }) do
	mod:hook(InteractionDefinitions[interaction_type].client, "can_interact", function ()
		return true
	end)
end

-- Reloading mods unloads this mod's package, which contains the inn's level. Doing that in the inn would crash the game,
-- so reloading is blocked there.
mod:hook(ModManager, "_reload_mods", function (func, self, ...)
	local handler = Managers.level_transition_handler

	if handler and handler:get_current_level_key() == INN_KEY then
		self._reload_requested = false
		mod:echo(mod:localize("reload_blocked"))

		return
	end

	return func(self, ...)
end)

local rooms = mod:dofile("scripts/mods/red_moon_inn/rooms")

-- Used by the extras mod's chat commands
mod.INN_KEY = INN_KEY
mod.rooms = rooms

-- The rooms are updated in the game state's update, not the mod's. The mod's update runs at the start of the frame,
-- before the game refreshes player positions, and moving a player out of a room fails then.
mod:hook_safe("StateIngame", "update", function (self, dt)
	rooms.update(INN_KEY, dt)
end)

mod:hook("AdventureSpawning", "_find_spawn_point", function (func, self, status)
	local position, rotation = rooms.spawn_point(INN_KEY, status.slot_id)

	if position then
		return position, rotation
	end

	return func(self, status)
end)

-- Make sure the player's room exists before the client spawns them in it
mod:hook("PlayerManager", "rpc_to_client_spawn_player", function (func, ...)
	rooms.bring_up_to_date(INN_KEY)

	return func(...)
end)

-- Each room's level has a spawn point, which would add itself to the inn's spawn points and stay there after the room is
-- gone. Only the inn's own spawn points are added.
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

	-- Show the message once the player is back in their own hub, because the chat is cleared while loading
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

-- VMF turns off all of the mod's hooks when the mod is turned off. The ones that keep players out of the inn are turned
-- back on.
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
