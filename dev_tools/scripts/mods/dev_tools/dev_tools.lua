local mod = get_mod("dev_tools")

-- Chat commands for testing (Unreal Tournament's cheats, and the development commands), and the in-game test runner that other mods
-- add their tests to: get_mod("dev_tools").test_runner.add_suite, see runner.lua.

-- The mod framework calls the mod when it is updated or unloaded, and when a level is left. Each of those calls goes to every function in
-- the matching list below. The level_exit_callbacks list is for what runs inside a level. It is called before the game takes the level's
-- world down.
mod.update_callbacks = {}
mod.unload_callbacks = {}
mod.level_exit_callbacks = {}

-- Calls every function in the list. An error in one of them is reported, and the others are still called.
local function call_all(callbacks, ...)
	for i = 1, #callbacks do
		local ok, error_message = pcall(callbacks[i], ...)

		if not ok then
			mod:error("%s", tostring(error_message))
		end
	end
end

mod.update = function (...)
	call_all(mod.update_callbacks, ...)
end

mod.on_unload = function (...)
	call_all(mod.unload_callbacks, ...)
end

mod.on_game_state_changed = function (status, state_name)
	if status == "exit" and state_name == "StateIngame" then
		call_all(mod.level_exit_callbacks)
	end
end

mod:dofile("scripts/mods/dev_tools/utils")

-- /fly, /ghost and /walk, which cheats.lua has the commands of
mod:dofile("scripts/mods/dev_tools/flight")

-- Unreal Tournament's cheats as chat commands
mod:dofile("scripts/mods/dev_tools/cheats")

-- The in-game tests, run with /test, and the development commands (/level, /spawn, /equip and the others)
mod.test_runner = mod:dofile("scripts/mods/dev_tools/runner")
