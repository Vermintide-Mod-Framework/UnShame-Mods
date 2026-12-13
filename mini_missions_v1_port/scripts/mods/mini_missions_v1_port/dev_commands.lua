local mod = get_mod("mini_missions_v1_port")

-- Chat commands for testing the levels alone, added when the Developer Tools mod is loaded. They do what the players
-- would, through the game's own systems, so the level's flow counts it as it does in play.

local WEAK_POINT = "levels/mini_missions_v1_port/waterfront/units/weak_point"

-- How much a hit takes off a weak point at most (damage_cap_per_hit in weak_point.unit)
local WEAK_POINT_HIT = 5

-- Breaks the shipyard's support pillars: hits each of its weak points until it dies, as a player's attacks would, so
-- each one sends both of its broken events.
local function break_shipyard_pillars(level, player_unit)
	local count = 0

	for _, unit in ipairs(Level.units(level)) do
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

-- Completes Waterfront's shipyard from the warehouse, so one player can test Coordinated Assault: its pillars break,
-- and it collapses. The level's flow collapses it when the last player walks out of it, which a shipyard completed
-- from elsewhere never has, so the command sends the collapse event.
local function complete_shipyard(waterfront_key)
	if Managers.state.game_mode == nil or Managers.state.game_mode:level_key() ~= waterfront_key then
		mod:echo("Only on Waterfront.")
		return
	end

	if not Managers.player.is_server then
		mod:echo("Only the host can do this.")
		return
	end

	local level = LevelHelper:current_level(Managers.world:world("level_world"))
	local count = break_shipyard_pillars(level, Managers.player:local_player().player_unit)

	Level.trigger_event(level, "docks_shipyard_collapse")
	mod:echo("Broke %d of the shipyard's weak points, and collapsed it.", count)
end

return function (waterfront_key)
	mod:command("waterfront_objective", "- completes Waterfront's shipyard: breaks its support pillars and collapses it. "
		.. "Host only", function ()
			complete_shipyard(waterfront_key)
		end)
end
