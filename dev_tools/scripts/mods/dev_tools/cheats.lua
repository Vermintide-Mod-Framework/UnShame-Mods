local mod = get_mod("dev_tools")

-- Unreal Tournament's cheats as chat commands, done with the game's own mechanics. Other mods add to /allammo and /recharge
-- with the lists below.

-- Functions called with the player's unit by /allammo, for ammo of a mod's own, and by /recharge, for what a mod fills
mod.allammo_callbacks = {}
mod.recharge_callbacks = {}

local function call_all(callbacks, ...)
	for i = 1, #callbacks do
		callbacks[i](...)
	end
end

local function local_player_and_unit()
	local player = Managers.player:local_player_safe()
	local unit = player and player.player_unit

	if unit and Unit.alive(unit) then
		return player, unit
	end

	return player, nil
end

-- UT's "slomo": the game runs at that speed. Below 1 slows it down, above 1 speeds it up, 1 is normal.
mod:command("slomo", "<speed> - sets the game speed: 1 is normal, lower is slower, higher is faster, 0 stops time", function (scale)
	local number = tonumber(scale)

	if not number or number < 0 then
		mod:echo("slomo: a number, 1 is normal")

		return
	end

	Managers.time:set_global_time_scale(number)
	mod:echo("slomo: %g", number)
end)

-- UT's cheat "god" (CheatManager.God): the player who uses it takes no damage, until they use it again. The damage is the host's to
-- give, so the player's machine tells the host, which marks the character's health as invincible (the game's own flag, which
-- PlayerUnitHealthExtension.add_damage looks at). A new character (after dying, or in the next level) is marked again.
local god_mode = false
local god_unit

mod:network_register("god", function (_, go_id, enabled)
	local unit = Managers.player.is_server and mod.utils.unit_of_go_id(go_id)
	local health_extension = unit and Unit.alive(unit) and ScriptUnit.has_extension(unit, "health_system")

	if health_extension then
		health_extension.is_invincible = enabled
	end
end)

local function send_god_mode(unit)
	local go_id = Managers.state.unit_storage:go_id(unit)

	if go_id then
		mod:network_send("god", "all", go_id, god_mode)
	end
end

mod:command("god", "- toggles taking no damage", function ()
	local _, unit = local_player_and_unit()

	god_mode = not god_mode

	if unit then
		god_unit = unit

		send_god_mode(unit)
	end

	mod:echo(god_mode and "God mode on" or "God mode off")
end)

mod.update_callbacks[#mod.update_callbacks + 1] = function ()
	if not god_mode then
		return
	end

	local _, unit = local_player_and_unit()

	if unit and unit ~= god_unit and Managers.state.unit_storage:go_id(unit) then
		god_unit = unit

		send_god_mode(unit)
	end
end

-- Stops or continues enemy spawns by holding the conflict director's spawn queue, which every enemy spawn goes through.
-- Stopping also removes the enemies already there. Hordes, events and the pacing go on and queue their enemies, which
-- spawn when spawns continue.
local spawns_stopped = false

mod:hook(ConflictDirector, "update_spawn_queue", function (func, self, t)
	if not spawns_stopped then
		return func(self, t)
	end
end)

mod:command("spawns", "- toggles enemy spawns; turning them off removes all enemies, and held ones spawn when they are back on", function ()
	spawns_stopped = not spawns_stopped

	local conflict = Managers.state.conflict

	if spawns_stopped and conflict then
		conflict:destroy_all_units()
	end

	mod:echo(spawns_stopped and "Enemy spawns stopped" or "Enemy spawns continue")
end)

-- UT's cheat "allammo" (CheatManager.AllAmmo): fills the ranged weapon's ammo, or sets it to the amount given, and calls the
-- other mods' allammo_callbacks
mod:command("allammo", "[amount] - fills your ammo, or sets it to the amount", function (amount)
	local number = tonumber(amount)

	if amount and (not number or number ~= math.floor(number) or number < 0) then
		mod:echo("allammo: a whole number, or nothing to fill it")

		return
	end

	local _, unit = local_player_and_unit()

	call_all(mod.allammo_callbacks, unit)

	local inventory_extension = unit and ScriptUnit.has_extension(unit, "inventory_system")
	local slot_data = inventory_extension and inventory_extension:get_slot_data("slot_ranged")
	local ammo_extension = slot_data and GearUtils.get_ammo_extension(slot_data.right_unit_1p, slot_data.left_unit_1p)

	if not ammo_extension then
		mod:echo("allammo: no ranged weapon with ammo")

		return
	end

	if number then
		-- The clip holds what it can, and the rest is in reserve
		local total = math.min(number, ammo_extension:max_ammo())
		local in_clip = math.min(total, ammo_extension:clip_size())

		ammo_extension._shots_fired = 0
		ammo_extension._current_ammo = in_clip
		ammo_extension._available_ammo = total - in_clip
		ammo_extension:_update_anim_ammo()
	else
		ammo_extension:add_ammo()
	end

	mod:echo("allammo: %d", ammo_extension:total_remaining_ammo())
end)

-- UT's cheats "fly", "ghost" and "walk" (the flight is in flight.lua)
mod:command("fly", "- fly where you look, until /walk", function ()
	if mod.flight.start(false) then
		mod:echo("You feel much lighter")
	end
end)

mod:command("ghost", "- fly where you look, through walls, until /walk", function ()
	if mod.flight.start(true) then
		mod:echo("You feel ethereal")
	end
end)

mod:command("walk", "- stops flying", function ()
	mod.flight.stop()
end)

-- UT's "suicide" (PlayerController.Suicide): the player dies at once. The host is asked to kill the character with the request the game
-- sends when a player falls into a kill zone (PlayerUnitHealthExtension.entered_kill_volume), with the game's damage type for a forced
-- kill.
mod:command("suicide", "- kills you", function ()
	local _, unit = local_player_and_unit()
	local unit_id = unit and Managers.state.unit_storage:go_id(unit)

	if unit_id then
		Managers.state.network.network_transmit:send_rpc_server("rpc_request_insta_kill", unit_id, NetworkLookup.damage_types.forced)
	end
end)

-- Fills the career ability's bar at once (the cooldown runs on the machine of the player whose it is), and calls the other mods'
-- recharge_callbacks
mod:command("recharge", "- fills your career skill", function ()
	local _, unit = local_player_and_unit()
	local career_extension = unit and ScriptUnit.has_extension(unit, "career_system")

	if career_extension then
		career_extension:reduce_activated_ability_cooldown_percent(1, 1, true)
	end

	if unit then
		call_all(mod.recharge_callbacks, unit)
	end
end)

-- UT's "addbots" and "killbots" (DeathMatch.AddBots and KillBots): the hero bots. The game adds bots to the party's empty slots, up to
-- its cap on the number of bots, and removes bots above it (GameModeAdventure._handle_bots). These set that cap for the call that handles
-- the bots, so the game adds or removes them. Only the host has bots. The cap lasts until the level is left, as UT's last until the match
-- ends.
local bot_cap

for _, game_mode_name in ipairs({
	"GameModeAdventure",
	"GameModeDeus",
	"GameModeWeave",
}) do
	local game_mode = rawget(_G, game_mode_name)

	if game_mode then
		mod:hook(game_mode, "_handle_bots", function (func, self, ...)
			local cap = script_data.cap_num_bots

			if bot_cap then
				script_data.cap_num_bots = bot_cap
			end

			func(self, ...)

			script_data.cap_num_bots = cap
		end)
	end
end

-- Returns whether the command can be used, and the number of bots it was given
local function bot_command(command, argument)
	local number = argument and tonumber(argument)

	if argument and (not number or number ~= math.floor(number) or number < 1) then
		mod:echo("%s: a whole number of bots", command)

		return false
	end

	if not Managers.player.is_server then
		mod:echo("%s: only the host has bots", command)

		return false
	end

	return true, number
end

mod:command("addbots", "[number] - adds hero bots, 1 by default", function (argument)
	local ok, number = bot_command("addbots", argument)

	if ok then
		bot_cap = math.min(#Managers.player:bots() + (number or 1), Managers.party:get_party(1).num_slots)
	end
end)

mod:command("killbots", "[number] - removes hero bots, all by default", function (argument)
	local ok, number = bot_command("killbots", argument)

	if ok then
		bot_cap = number and math.max(#Managers.player:bots() - number, 0) or 0
	end
end)

mod.level_exit_callbacks[#mod.level_exit_callbacks + 1] = function ()
	bot_cap = nil
end

-- UT's "togglescreenshotmode" (PlayerController.ToggleScreenShotMode): the HUD, the crosshair and the weapon are hidden, or shown again.
-- The HUD goes with the game's photo mode, which is what hides it while emoting (the HUD's "emote_photomode" group shows nothing, and the
-- outlines are hidden too, as UT hides its team beacons). The arms and the weapon go with the game's own switch for the first person
-- units. A new character (after dying, or in the next level) is hidden too.
-- "/hud 1" hides everything but the arms and the weapon.
-- What is hidden: nil for nothing, "all", or "hud" for all but the weapon.
local hud_hidden
local hud_unit

local function set_photomode(enabled)
	local game_mode = Managers.state.game_mode and Managers.state.game_mode:game_mode()

	if game_mode then
		game_mode:set_photomode_enabled(enabled)
	end
end

local function show_first_person_units(unit, show)
	local first_person_extension = unit and Unit.alive(unit) and ScriptUnit.has_extension(unit, "first_person_system")

	if first_person_extension and first_person_extension:first_person_units_visible() ~= show then
		first_person_extension:toggle_first_person_units_visibility("dev_tools_hud")
	end
end

mod:command("hud", "[1] - toggles the HUD, crosshair and weapon. 1 keeps the weapon", function (argument)
	local _, unit = local_player_and_unit()
	local hide = argument == "1" and "hud" or "all"

	-- The same command again shows everything; the other one switches to what it hides.
	if hud_hidden == hide then
		hud_hidden = nil
	else
		hud_hidden = hide
	end

	set_photomode(hud_hidden ~= nil)
	show_first_person_units(unit, hud_hidden ~= "all")

	hud_unit = hud_hidden and unit or nil
end)

mod.update_callbacks[#mod.update_callbacks + 1] = function ()
	if not hud_hidden then
		return
	end

	local _, unit = local_player_and_unit()

	if unit and unit ~= hud_unit then
		hud_unit = unit

		set_photomode(true)
		show_first_person_units(unit, hud_hidden ~= "all")
	end
end

-- UT's "freecamera" (CheatManager.FreeCamera): the camera is behind the character and the mouse turns it around them, while the
-- character keeps facing the way they did, and moves and shoots that way. The camera is the game's emote camera (the third person
-- follow camera with allow_camera_movement, which turns with the look input itself, and the "emotes" node), at the distance an emote
-- settles at. The character's own turning is taken away, and the game's changes of camera back to the first person view are turned
-- into this camera, as the game does for its third person debug mode (CharacterStateHelper.change_camera_state).
local free_camera_unit

local FREE_CAMERA_PARAMS = {
	allow_camera_movement = true,
	camera_node = "emotes",
	force_state_change = true,
	override_node_name = "camera_attach",
}

-- (PlayerCharacterStateEmote: its zoom goes to 0.7, and the camera's variable is 1 minus that)
local FREE_CAMERA_ZOOM = 0.3

-- How far the free camera is, as the emote camera's zoom. A smaller number brings it closer.
local free_camera_zoom = FREE_CAMERA_ZOOM

local function start_free_camera(player, unit)
	local params = table.clone(FREE_CAMERA_PARAMS)

	params.override_follow_unit = unit

	Managers.state.entity:system("camera_system"):external_state_change(player, "follow_third_person", params)
	Managers.state.camera:set_variable(player.viewport_name, "emote_zoom", free_camera_zoom)
	ScriptUnit.extension(unit, "first_person_system"):set_first_person_mode(false)
end

mod:command("freecamera", "[distance] - toggles a third person camera you move around yourself with the mouse. The distance is 0.3 by default", function (distance)
	local player, unit = local_player_and_unit()

	if not unit then
		return
	end

	-- With a distance, the free camera stays on and moves to it
	if tonumber(distance) then
		free_camera_zoom = tonumber(distance)

		if free_camera_unit then
			Managers.state.camera:set_variable(player.viewport_name, "emote_zoom", free_camera_zoom)

			return
		end
	end

	if free_camera_unit then
		free_camera_unit = nil

		CharacterStateHelper.change_camera_state(player, "follow")
		ScriptUnit.extension(unit, "first_person_system"):set_first_person_mode(true)
	else
		free_camera_unit = unit

		start_free_camera(player, unit)
	end
end)

-- The free camera is the character's. It ends with that character (a death, a new level).
mod.update_callbacks[#mod.update_callbacks + 1] = function ()
	if free_camera_unit then
		local _, unit = local_player_and_unit()

		if unit ~= free_camera_unit then
			free_camera_unit = nil
		end
	end
end

-- A shot's recoil sets the character's look to the camera's rotation, which is their own view without the free camera
-- (PlayerUnitFirstPerson.apply_recoil). With it, the camera looks elsewhere, so that is not done. While the camera's recoil plays, the
-- game takes the recoil from the character's own look instead, which is kept.
mod:hook(PlayerUnitFirstPerson, "apply_recoil", function (func, self, ...)
	if self.unit == free_camera_unit then
		local is_recoiling, recoil_offset = Managers.state.camera:is_recoiling()

		if not (is_recoiling and recoil_offset) then
			return
		end
	end

	return func(self, ...)
end)

-- The game's aim (a bow's or a gun's zoom) sets the camera's node to its zoom, and to the first person view's after the shot
-- (GenericStatusExtension.set_zooming and switch_variable_zoom). With the free camera that zoomed it and put it back behind the character
-- after every shot, so the free camera's node is set again.
for _, function_name in ipairs({ "set_zooming", "switch_variable_zoom" }) do
	mod:hook_safe(GenericStatusExtension, function_name, function (self)
		local camera_unit = self.player and self.player.camera_follow_unit

		if self.unit == free_camera_unit and camera_unit and Unit.alive(camera_unit) then
			Unit.set_data(camera_unit, "camera", "settings_node", FREE_CAMERA_PARAMS.camera_node)
		end
	end)
end

-- The character being turned to the camera (see below), while the inspection starts
local turning_unit

mod:hook(CharacterStateHelper, "change_camera_state", function (func, player, state, params)
	local unit = player and player.player_unit

	-- (the inspection's own camera is not used: the free camera stays)
	if unit and unit == turning_unit then
		return
	end

	if state == "follow" and unit and unit == free_camera_unit then
		return start_free_camera(player, unit)
	end

	return func(player, state, params)
end)

-- With the free camera, the game's inspect key turns the character to look the way the camera looks, sideways and up and down, with the
-- game's own turn to a rotation (PlayerUnitFirstPerson.force_look_rotation, which also keeps the pitch within the game's limits).
mod:hook(PlayerCharacterStateInspecting, "on_enter", function (func, self, unit, ...)
	if unit ~= free_camera_unit then
		return func(self, unit, ...)
	end

	turning_unit = unit

	local ok, error_message = pcall(func, self, unit, ...)

	turning_unit = nil

	if not ok then
		error(error_message, 0)
	end

	local camera_rotation = Managers.state.camera:camera_rotation(self.player.viewport_name)
	local yaw = Quaternion(Vector3.up(), Quaternion.yaw(camera_rotation))
	local pitch = Quaternion(Vector3.right(), Quaternion.pitch(camera_rotation))

	self.first_person_extension:force_look_rotation(Quaternion.multiply(yaw, pitch))
end)

mod:hook(PlayerUnitFirstPerson, "set_first_person_mode", function (func, self, active, ...)
	if self.unit == free_camera_unit then
		active = false
	end

	return func(self, active, ...)
end)

mod:hook(PlayerUnitFirstPerson, "set_look_delta", function (func, self, look_delta, ...)
	if self.unit == free_camera_unit then
		look_delta = Vector3.zero()
	end

	return func(self, look_delta, ...)
end)
