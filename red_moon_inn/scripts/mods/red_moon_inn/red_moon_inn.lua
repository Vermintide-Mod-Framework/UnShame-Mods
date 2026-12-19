local mod = get_mod("red_moon_inn")

-- This mod adds the inn as a new hub level, based on the keep's settings (level_settings.lua). When the mod is on and
-- Replace The Keep is set, the host loads the inn whenever the game would load the keep, including the event versions of
-- the keep.
--
-- Clients always load the level the host is in, so the option only matters for the host. Every player needs the mod,
-- and Custom Missions Support, which adds the inn to the game's network lists. Players without the mod don't see lobbies
-- in the inn. Players with the mod turned off don't see them either, and leave if they end up in the inn anyway.

-- Adds the mod's levels
local levels = mod:dofile("scripts/mods/red_moon_inn/levels")

if not levels then
	return
end

local INN_KEY = levels.red_moon_inn.key

local KEEP_KEYS = {
	inn_level = true,
	inn_level_celebrate = true,
	inn_level_halloween = true,
	inn_level_skulls = true,
	inn_level_sonnstill = true,
}

-- Keep lines that don't fit the inn, by their dialogue and line
local DROPPED_LINES = {
	-- Lohner on throwing practice dummies off the mountain
	nik_keep_idle_pool_01 = { "nik_keep_idle_10" },
	-- Lohner on preferring the Red Moon, and on the keep being more defensible than it
	nik_keep_idle_pool_02 = { "nik_hub_idle_06", "nik_hub_idle_12" },
}

-- Keep dialogues that don't fit the inn, by the name of the rule that starts them: Lohner's first welcome to the keep, and
-- the banter about singing at night, where Bardin asks whether the keep is haunted
local DROPPED_RULES = {
	nik_hub_welcome = true,
	nik_greeting_first_time = true,
	pes_we_backstory_three_01 = true,
}

-- Whether the dialogue system is loading the inn's dialogue files
local loading_inn_dialogue = false

mod:hook("TagQueryDatabase", "define_rule", function (func, self, rule_definition, ...)
	if loading_inn_dialogue and DROPPED_RULES[rule_definition.name] then
		return
	end

	return func(self, rule_definition, ...)
end)

-- The lines of a dialogue are parallel lists, with their counts in fields ending in _n
local LINE_LISTS = { "dialogue_animations", "face_animations", "localization_strings", "sound_events", "sound_events_duration" }

local function drop_line(dialogue, line)
	for index, sound_event in ipairs(dialogue.sound_events) do
		if sound_event == line then
			for _, list_name in ipairs(LINE_LISTS) do
				local list = dialogue[list_name]

				if list and list[index] ~= nil then
					table.remove(list, index)

					local count_name = list_name .. "_n"

					if dialogue[count_name] then
						dialogue[count_name] = dialogue[count_name] - 1
					end
				end
			end

			return
		end
	end
end

-- The inn has the keep's dialogue files (dialogue.lua). Some lines check whether the current level is the keep, so the
-- dialogue system is told that it is. The dialogue system loads its own copy of the files, so dropping lines here
-- leaves the keep's as they are.
mod:hook("DialogueSystem", "init", function (func, self, entity_system_creation_context, ...)
	loading_inn_dialogue = entity_system_creation_context.startup_data.level_key == INN_KEY

	func(self, entity_system_creation_context, ...)

	loading_inn_dialogue = false

	if self._global_context.current_level == INN_KEY then
		self._global_context.current_level = "inn_level"

		for dialogue_name, lines in pairs(DROPPED_LINES) do
			local dialogue = self._dialogues[dialogue_name]

			if dialogue then
				for _, line in ipairs(lines) do
					drop_line(dialogue, line)
				end
			end
		end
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

-- Hooked by name, because the game only loads the lobby browser with its window
hook_always_on("StartGameWindowLobbyBrowserConsole", "_valid_lobby", function (func, self, lobby_data, ...)
	if not mod:is_enabled() and lobby_data.mission_id == INN_KEY then
		return false
	end

	return func(self, lobby_data, ...)
end)

-- A client with the mod off can still end up in the inn: by joining a friend, from an invite, when the host loads the
-- inn, or by turning the mod off while there. When that happens, the client leaves the game.
hook_always_on(GameModeManager, "wanted_transition", function (func, self, ...)
	if not mod:is_enabled() and not self.is_server and self._level_key == INN_KEY and Managers.state.network:in_game_session() then
		mod:echo(mod:localize("left_inn"))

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

-- Reloading mods unloads this mod's package, which contains the inn's level. Doing that in the inn would crash the game.
-- So the host goes to the Chaos Wastes hub, reloads the mods there and comes back. It is a much smaller level than the
-- keep. A client can't take the party along, so a client can't reload in the inn.
local RELOAD_LEVEL_KEY = "morris_hub"

-- The step of the trip, kept here as the reload makes the mod again: "to_hub" while the host goes to the hub,
-- "reloading" while the mods reload there.
local reload_trip = mod:persistent_table("reload_trip")

mod:hook(ModManager, "_reload_mods", function (func, self, ...)
	local handler = Managers.level_transition_handler

	if handler and handler:get_current_level_key() == INN_KEY then
		self._reload_requested = false

		if Managers.player.is_server and Managers.state.game_mode then
			reload_trip.step = "to_hub"
			mod:echo(mod:localize("reload_in_hub"))
			Managers.state.game_mode:start_specific_level(RELOAD_LEVEL_KEY)
		else
			mod:echo(mod:localize("reload_blocked"))
		end

		return
	end

	return func(self, ...)
end)

local rooms = mod:dofile("scripts/mods/red_moon_inn/rooms")

-- The chat commands for testing are added only when the Developer Tools mod is there. It is looked for once all mods are
-- loaded, so it can be anywhere in the load order.
local add_development = mod:dofile("scripts/mods/red_moon_inn/development")

-- This runs before Custom Missions Support registers the levels again, as VMF runs the mods loaded last first. Starting
-- the inn only needs its LevelSettings entry, which is there from when the inn was added.
mod.on_all_mods_loaded = function ()
	if get_mod("dev_tools") then
		add_development(INN_KEY, rooms)
	end

	-- Back to the inn after a reload in the hub
	if reload_trip.step == "reloading" then
		reload_trip.step = nil

		if Managers.player.is_server and Managers.state.game_mode then
			Managers.state.game_mode:start_specific_level(INN_KEY)
		end
	end
end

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

	-- In the hub on the way to a reload, the mods reload. Anywhere else, the trip is over.
	if state_name == "StateIngame" and status == "enter" and reload_trip.step == "to_hub" then
		if Managers.level_transition_handler:get_current_level_key() == RELOAD_LEVEL_KEY then
			reload_trip.step = "reloading"
			Managers.mod._reload_requested = true
		else
			reload_trip.step = nil
		end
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
