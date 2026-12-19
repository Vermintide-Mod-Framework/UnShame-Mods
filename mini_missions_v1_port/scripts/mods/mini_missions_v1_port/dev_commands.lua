local mod = get_mod("mini_missions_v1_port")

-- Chat commands for testing the levels alone, added when the Developer Tools mod is loaded. They do what the players
-- would, through the game's own systems, so the level's flow counts it as it does in play.

local WEAK_POINT = "levels/mini_missions_v1_port/waterfront/units/weak_point"
local BARREL_SOCKET = "units/gameplay/explosive_barrel_socket_01"
local BARREL_SPAWNER = "units/hub_elements/limited_item_track_spawner"

-- How much a hit takes off a weak point at most (damage_cap_per_hit in weak_point.unit)
local WEAK_POINT_HIT = 5

local function level_units()
	local world = Managers.world:world("level_world")

	return Level.units(LevelHelper:current_level(world))
end

-- Breaks the shipyard's support pillars: hits each of its weak points until it dies, as a player's attacks would, so
-- each one sends both of its broken events.
local function break_shipyard_pillars(player_unit)
	local count = 0

	for _, unit in ipairs(level_units()) do
		local health_extension = Unit.is_a(unit, WEAK_POINT) and ScriptUnit.has_extension(unit, "health_system")

		if health_extension and health_extension:is_alive() then
			for _ = 1, math.ceil(health_extension:get_max_health() / WEAK_POINT_HIT) do
				DamageUtils.add_damage_network(unit, player_unit, WEAK_POINT_HIT, "full", "forced", nil,
					Vector3(0, 0, -1), "dot_debuff")
			end

			count = count + 1
		end
	end

	return count
end

-- The barrels lying in the level for a socket type: the ones the warehouse's barrel spawners put out, which a player
-- would carry to a socket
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

-- Fills the warehouse's barrel sockets with the barrels lying in the level, as the socket does when a barrel is
-- carried or thrown into it (flow_callback_objective_entered_socket_zone)
local function fill_warehouse_sockets()
	local filled, missing = 0, 0

	for _, socket_unit in ipairs(level_units()) do
		local socket_extension = Unit.is_a(socket_unit, BARREL_SOCKET) and
			ScriptUnit.has_extension(socket_unit, "objective_socket_system")

		if socket_extension then
			local barrels = barrels_lying_around(Unit.get_data(socket_unit, "socket_type") or "none")

			-- The socket's num_open_sockets starts at 0 and only goes down as sockets fill, so the open ones are counted
			-- from all and the filled ones.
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

local function complete_waterfront_objective(waterfront_key, area)
	if Managers.state.game_mode == nil or Managers.state.game_mode:level_key() ~= waterfront_key then
		mod:echo("Only on Waterfront.")
		return
	end

	if not Managers.player.is_server then
		mod:echo("Only the host can do this.")
		return
	end

	if area == "shipyard" then
		local player_unit = Managers.player:local_player().player_unit
		local count = break_shipyard_pillars(player_unit)

		-- The level's flow collapses the shipyard when the last player walks out of it, which a shipyard completed from
		-- outside never has, so the command collapses it.
		Level.trigger_event(LevelHelper:current_level(Managers.world:world("level_world")), "docks_shipyard_collapse")
		mod:echo("Broke %d of the shipyard's weak points, and collapsed it.", count)
	elseif area == "warehouse" then
		local filled, missing = fill_warehouse_sockets()

		if missing > 0 then
			mod:echo("Put %d barrels in the warehouse's sockets. %d sockets are still empty: the rest of the barrels "
				.. "aren't lying in the level.", filled, missing)
		else
			mod:echo("Put %d barrels in the warehouse's sockets.", filled)
		end
	else
		mod:echo("Give shipyard or warehouse.")
	end
end

return function (waterfront_key)
	mod:command("waterfront_objective", "shipyard | warehouse - completes that area's objective on Waterfront: breaks "
		.. "the shipyard's support pillars and collapses it, or puts the barrels in the warehouse's sockets. Host only",
		function (area)
		complete_waterfront_objective(waterfront_key, area)
	end)
end
