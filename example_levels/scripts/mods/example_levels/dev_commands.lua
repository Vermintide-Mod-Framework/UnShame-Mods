local mod = get_mod("example_levels")

-- Chat commands for testing Sealed Gates. They fill sockets through the game's socket code, so the level's flow runs
-- as in play.

local BARREL_SOCKET = "units/gameplay/explosive_barrel_socket_01"
local BARREL_SPAWNER = "units/hub_elements/limited_item_track_spawner"

-- The point between each gate's two sockets in world.level. A socket within GATE_RADIUS of it belongs to that gate.
local GATE_SOCKETS = {
	a = { -70.74, 15.26, 2.21 },
	b = { -6.82, -49.67, 0.91 },
}
local GATE_RADIUS = 10

local function level_units()
	local world = Managers.world:world("level_world")

	return Level.units(LevelHelper:current_level(world))
end

-- Returns the loose barrels that fit a socket type
local function barrels_lying_around(socket_type)
	local world = Managers.world:world("level_world")
	local barrels = {}

	for _, unit in ipairs(World.units(world)) do
		if Unit.alive(unit) and not Unit.is_a(unit, BARREL_SPAWNER) and
			ScriptUnit.has_extension(unit, "limited_item_track_system") and
			Unit.get_data(unit, "socket_type") == socket_type then
			barrels[#barrels + 1] = unit
		end
	end

	return barrels
end

local function is_gate_socket(socket_unit, gate)
	local x, y, z = unpack(GATE_SOCKETS[gate])

	return Vector3.distance(Unit.local_position(socket_unit, 0), Vector3(x, y, z)) <= GATE_RADIUS
end

-- Fills the gates' barrel sockets with loose barrels, as when a player carries or throws one in
local function fill_gate_sockets(gates)
	local filled, missing = 0, 0

	for _, socket_unit in ipairs(level_units()) do
		local socket_extension = Unit.is_a(socket_unit, BARREL_SOCKET) and
			ScriptUnit.has_extension(socket_unit, "objective_socket_system")
		local of_a_gate = false

		for _, gate in ipairs(gates) do
			of_a_gate = of_a_gate or is_gate_socket(socket_unit, gate)
		end

		if socket_extension and of_a_gate then
			local barrels = barrels_lying_around(Unit.get_data(socket_unit, "socket_type") or "none")

			while socket_extension.num_closed_sockets < socket_extension.num_sockets do
				local barrel = table.remove(barrels)

				if not barrel then
					missing = missing + socket_extension.num_sockets - socket_extension.num_closed_sockets
					break
				end

				socket_extension:objective_entered_zone_server(barrel)
				filled = filled + 1
			end
		end
	end

	return filled, missing
end

local function fill_sealed_gates_barrels(sealed_gates_key, gate)
	if Managers.state.game_mode == nil or Managers.state.game_mode:level_key() ~= sealed_gates_key then
		mod:echo("This command only works on Sealed Gates.")
		return
	end

	if not Managers.player.is_server then
		mod:echo("Only the host can do this.")
		return
	end

	local gates

	if gate == "a" or gate == "b" then
		gates = { gate }
	elseif gate == nil then
		gates = { "a", "b" }
	else
		mod:echo("Type a or b for one gate, or nothing for both.")
		return
	end

	local filled, missing = fill_gate_sockets(gates)

	if missing > 0 then
		mod:echo("Put %d barrels in the sockets. %d sockets are still empty because there are no more barrels lying in "
			.. "the level.", filled, missing)
	else
		mod:echo("Put %d barrels in the sockets.", filled)
	end
end

return function (sealed_gates_key)
	mod:command("sealed_gates_barrels", "[a | b] - puts barrels in the sockets of gate A, gate B, or both on "
		.. "Sealed Gates. Host only", function (gate)
		fill_sealed_gates_barrels(sealed_gates_key, gate)
	end)
end
