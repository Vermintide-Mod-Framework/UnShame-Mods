local mod = get_mod("kick_it")

local KickMotion = mod:dofile("scripts/mods/kick_it/kick_motion")
local KickLeg = mod:dofile("scripts/mods/kick_it/kick_leg")

-- The leg is made at the first kick and kept until the player's unit is gone
local leg = nil
-- How long the current kick has lasted, or nil when the player isn't kicking
local kick_time = nil

local function destroy_leg()
	if leg then
		leg:destroy()
	end

	leg = nil
	kick_time = nil
end

local function stop_kick()
	leg:set_visible(false)

	kick_time = nil
end

-- Returns the player's first person extension if they can kick
local function kicking_extension()
	local player = Managers.player and Managers.player:local_player()
	local player_unit = player and player.player_unit

	if not player_unit or not Unit.alive(player_unit) then
		return nil
	end

	local status_extension = ScriptUnit.has_extension(player_unit, "status_system")
	local first_person_extension = ScriptUnit.has_extension(player_unit, "first_person_system")

	if not status_extension or status_extension:is_disabled() then
		return nil
	end

	if not first_person_extension or not first_person_extension:first_person_mode_active() then
		return nil
	end

	return first_person_extension
end

-- Called by the Kick keybind
mod.kick = function()
	local first_person_extension = kicking_extension()

	if kick_time or not first_person_extension then
		return
	end

	if leg and leg.first_person_extension ~= first_person_extension then
		destroy_leg()
	end

	leg = leg or KickLeg:new(first_person_extension)
	kick_time = 0

	leg:set_time(kick_time)
	leg:set_visible(true)
end

-- Runs once the player's view has turned, so that the leg isn't a frame behind it
mod:hook_safe("PlayerUnitFirstPerson", "update", function(self, unit, input, dt)
	if not kick_time or leg.first_person_extension ~= self then
		return
	end

	kick_time = kick_time + dt

	if kick_time >= KickMotion.DURATION or not kicking_extension() then
		stop_kick()
	else
		leg:set_time(kick_time)
	end
end)

mod:hook_safe("PlayerUnitFirstPerson", "destroy", function(self)
	if leg and leg.first_person_extension == self then
		destroy_leg()
	end
end)

mod.on_disabled = function()
	destroy_leg()
end

mod.on_unload = function()
	destroy_leg()
end
