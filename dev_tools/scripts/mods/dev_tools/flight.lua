local mod = get_mod("dev_tools")

-- UT's cheats "fly" and "walk" (CheatManager.Fly and Walk, and PlayerController's state PlayerFlying): the player flies the way they
-- look, forward, back and to the sides, with no gravity, and stops when no key is held. They still collide with the level. The speed is
-- the game's run speed. "walk" lands them again. The fall from where the flight ends is the only one that counts.
-- UT's cheat "ghost" (CheatManager.Ghost) is the same flight through walls: the player is moved by the game's own movement without the
-- mover (update_script_driven_no_mover_movement), which nothing blocks, and the mover is kept with them.
-- The chat commands /fly, /ghost and /walk are in cheats.lua. Another mod that changes the player's movement leaves a flying character
-- alone: mod.flight.unit is that character.
local ghost = false

-- The velocity of the flight now
local function flight_velocity(unit)
	local input_extension = ScriptUnit.extension(unit, "input_system")
	local first_person_extension = ScriptUnit.extension(unit, "first_person_system")
	local move = CharacterStateHelper.get_movement_input(input_extension)
	local rotation = first_person_extension:current_rotation()
	local direction = Quaternion.forward(rotation) * Vector3.y(move) + Quaternion.right(rotation) * Vector3.x(move)

	if Vector3.length(direction) < 0.01 then
		return Vector3.zero()
	end

	return Vector3.normalize(direction) * PlayerUnitMovementSettings.get_movement_settings_table(unit).move_speed
end

local function fly(unit)
	local locomotion_extension = ScriptUnit.extension(unit, "locomotion_system")
	local velocity = flight_velocity(unit)

	-- (a flight up from the ground leaves it, which makes the player fall: the falling state then keeps the flight going)
	if locomotion_extension:is_on_ground() and Vector3.z(velocity) > 0.01 then
		locomotion_extension:force_on_ground(false)
	end

	locomotion_extension:set_maximum_upwards_velocity(math.huge)

	-- (the movement without the mover takes only the wanted velocity, and a forced one would be left for the first move after the ghost)
	if not ghost then
		locomotion_extension:set_forced_velocity(velocity)
	end

	locomotion_extension:set_wanted_velocity(velocity)

	-- (the height a fall is measured from is where the flight is; on the ground it would also start a landing every frame)
	if not locomotion_extension:is_on_ground() then
		ScriptUnit.extension(unit, "status_system"):set_falling_height(true, POSITION_LOOKUP[unit].z)
	end
end

mod.flight = {
	-- The character that flies, or nil
	unit = nil,
	-- Starts the flight of the player's own character, through walls for a ghost. Returns whether there is a character to fly.
	start = function (as_ghost)
		local player = Managers.player:local_player_safe()
		local unit = player and player.player_unit

		if not unit or not Unit.alive(unit) then
			return false
		end

		mod.flight.unit = unit
		ghost = as_ghost

		return true
	end,
	stop = function ()
		mod.flight.unit = nil
		ghost = false
	end,
}

-- The flight is the player's own character's. It ends with that character (a death, a new level).
mod.update_callbacks[#mod.update_callbacks + 1] = function ()
	local flying_unit = mod.flight.unit

	if not flying_unit then
		return
	end

	local player = Managers.player:local_player_safe()

	if not player or player.player_unit ~= flying_unit or not Unit.alive(flying_unit) then
		mod.flight.stop()
	end
end

-- The flight goes on in the states of the character's movement, where the input of the frame is read (it is gone by the mod's update).
-- On the ground it is the walking and standing states, which it leaves when it goes up. In the air it is the falling state, after it
-- has set the speed it wants.
for _, state in ipairs({
	PlayerCharacterStateWalking,
	PlayerCharacterStateStanding,
	PlayerCharacterStateFalling,
}) do
	mod:hook_safe(state, "update", function (self, unit)
		if unit == mod.flight.unit then
			fly(unit)
		end
	end)
end

mod:hook(PlayerUnitLocomotionExtension, "update_script_driven_movement", function (func, self, unit, dt, t, ...)
	if unit ~= mod.flight.unit then
		return func(self, unit, dt, t, ...)
	end

	-- (a ghost moves without the mover, which is put where they are, see /ghost)
	if ghost then
		self:update_script_driven_no_mover_movement(unit, dt, t)
		Mover.set_position(Unit.mover(unit), Unit.local_position(unit, 0))

		return
	end

	-- (a flight has no gravity, see /fly)
	local gravity_scale = self._script_driven_gravity_scale

	self._script_driven_gravity_scale = 0

	func(self, unit, dt, t, ...)

	self._script_driven_gravity_scale = gravity_scale
end)
