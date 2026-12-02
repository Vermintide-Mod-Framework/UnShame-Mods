local mod = get_mod("unreal_tournament_extras")

-- What the Unreal Tournament mod (unreal_tournament) leaves out: its development commands, and the in-game tests of the weapons. The
-- chat commands and the test runner are the Developer Tools mod's (dev_tools), so the tests and this mod's part of those commands are
-- only added when that mod is there. They use the Unreal Tournament mod's weapons and code, which they reach through
-- get_mod("unreal_tournament").

-- The mod framework calls the mod when it is unloaded. That call goes to every function in this list.
mod.unload_callbacks = {}

mod.on_unload = function (...)
	for i = 1, #mod.unload_callbacks do
		local ok, error_message = pcall(mod.unload_callbacks[i], ...)

		if not ok then
			mod:error("%s", tostring(error_message))
		end
	end
end

-- /ut_skin, and what the Unreal Tournament mod adds to the Developer Tools' commands
mod:dofile("scripts/mods/unreal_tournament_extras/ut_commands")

local dev_tools = get_mod("dev_tools")

if not dev_tools then
	return
end

-- The in-game tests, run with /test. Each weapon's file adds its suite to the Developer Tools' runner, and ut_context.lua adds the
-- Unreal Tournament mod's own functions to the tests' context.
mod.test_runner = dev_tools.test_runner
mod:dofile("scripts/mods/unreal_tournament_extras/tests/ut_context")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/flak")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/lightning")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/sniper")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/minigun")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/shield")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/redeemer")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/assault")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/movement")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/shock")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/rocket")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/bio")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/announcer")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/adrenaline")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/combos")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/effects")
mod:dofile("scripts/mods/unreal_tournament_extras/tests/link")
