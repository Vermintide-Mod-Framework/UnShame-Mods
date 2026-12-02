local mod = get_mod("unreal_tournament_extras")
local ut = get_mod("unreal_tournament")

-- The Unreal Tournament mod's functions in the tests' context t (see the Developer Tools mod's runner.lua):
--   t.projectiles(filter)   the units of the player's projectiles whose action the filter accepts
--   t.explosions()          a list that is filled with the names of the explosions that happen from now on, and names.positions[i]
--                           is where explosion i was, as { x, y, z }

local runner = mod.test_runner

-- The list t.explosions fills, until the next scenario
local explosion_watch

runner.context_extensions[#runner.context_extensions + 1] = function (t)
	function t.projectiles(filter)
		local found = {}

		for _, projectile in ipairs(ut.utils.flying_projectiles() or {}) do
			local action = projectile.extension._current_action

			if projectile.own and action and filter(action) then
				found[#found + 1] = projectile.unit
			end
		end

		return found
	end

	function t.explosions()
		explosion_watch = {
			positions = {},
		}

		return explosion_watch
	end
end

runner.scenario_resets[#runner.scenario_resets + 1] = function ()
	explosion_watch = nil
end

ut.any_explosion_callbacks.ut_test = function (explosion_template, position)
	if explosion_watch then
		explosion_watch[#explosion_watch + 1] = explosion_template.name
		explosion_watch.positions[#explosion_watch] = { Vector3.x(position), Vector3.y(position), Vector3.z(position) }
	end
end

mod.unload_callbacks[#mod.unload_callbacks + 1] = function ()
	ut.any_explosion_callbacks.ut_test = nil
end
