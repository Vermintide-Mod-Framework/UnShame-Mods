local mod = get_mod("example_levels")

-- Chat commands for testing Sealed Gates alone, added when the Developer Tools mod is loaded. They do what the players
-- would, through the game's own systems, so the level's flow counts it as it does in play.

local BARREL_SOCKET = "units/gameplay/explosive_barrel_socket_01"
local BARREL_SPAWNER = "units/hub_elements/limited_item_track_spawner"

-- Where each gate's two sockets are, between their positions in world.level. A socket within GATE_RADIUS belongs to it.
local GATE_SOCKETS = {
	a = { -70.74, 15.26, 2.21 },
	b = { -6.82, -49.67, 0.91 },
}
local GATE_RADIUS = 10

local function level_units()
	local world = Managers.world:world("level_world")

	return Level.units(LevelHelper:current_level(world))
end

-- The barrels lying in the level for a socket type, which a player would carry to a socket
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

-- Fills the gates' barrel sockets with the barrels lying in the level, as the socket does when a barrel is carried or
-- thrown into it (flow_callback_objective_entered_socket_zone)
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
		mod:echo("Only on Sealed Gates.")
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
		mod:echo("Give a, b or nothing.")
		return
	end

	local filled, missing = fill_gate_sockets(gates)

	if missing > 0 then
		mod:echo("Put %d barrels in the sockets. %d sockets are still empty: the rest of the barrels aren't lying in "
			.. "the level.", filled, missing)
	else
		mod:echo("Put %d barrels in the sockets.", filled)
	end
end

return function (sealed_gates_key)
	mod:command("sealed_gates_barrels", "[a | b] - puts barrels in a gate's sockets on Sealed Gates, or in both gates' "
		.. "sockets. Host only", function (gate)
		fill_sealed_gates_barrels(sealed_gates_key, gate)
	end)
end
