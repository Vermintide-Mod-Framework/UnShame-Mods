local mod = get_mod("unreal_tournament")

-- The mod's development commands and in-game tests. unreal_tournament.lua loads this file only when the Developer Tools mod
-- (dev_tools) is there, and passes it that mod. Developer Tools has the chat commands and the test runner that this file adds to.
return function (dev_tools)
	-- /allammo also fills the Assault Rifle's grenades (its rounds are endless), and /recharge also fills the adrenaline when it is on
	-- (the host keeps it: adrenaline.lua).
	dev_tools.allammo_callbacks[#dev_tools.allammo_callbacks + 1] = function ()
		mod.assault.grenade_count = mod.assault.max_grenades
	end

	dev_tools.recharge_callbacks[#dev_tools.recharge_callbacks + 1] = function (unit)
		if mod.adrenaline then
			mod.adrenaline.fill(unit)
		end
	end

	-- The weapon skins' development commands (weapon_skin.lua's command of each skin)
	mod:command("ut_skin", "<weapon> debug | report | play <animation> | set <number> <value> | 3p <number> <value> - inspects and adjusts a weapon's model", function (id, ...)
		local skins = mod.weapon_skin.skins
		local skin = id and skins[id]

		if skin then
			skin.command(...)
		else
			local names = {}

			for name in pairs(skins) do
				names[#names + 1] = name
			end

			table.sort(names)
			mod:echo("ut_skin: one of %s", table.concat(names, ", "))
		end
	end)

	-- The in-game tests, run with /test. Each weapon's file adds its suite to the Developer Tools' runner, and ut_context.lua adds this
	-- mod's own functions to the tests' context.
	mod.test_runner = dev_tools.test_runner
	mod:dofile("scripts/mods/unreal_tournament/tests/ut_context")
	mod:dofile("scripts/mods/unreal_tournament/tests/flak")
	mod:dofile("scripts/mods/unreal_tournament/tests/lightning")
	mod:dofile("scripts/mods/unreal_tournament/tests/sniper")
	mod:dofile("scripts/mods/unreal_tournament/tests/minigun")
	mod:dofile("scripts/mods/unreal_tournament/tests/shield")
	mod:dofile("scripts/mods/unreal_tournament/tests/redeemer")
	mod:dofile("scripts/mods/unreal_tournament/tests/assault")
	mod:dofile("scripts/mods/unreal_tournament/tests/movement")
	mod:dofile("scripts/mods/unreal_tournament/tests/shock")
	mod:dofile("scripts/mods/unreal_tournament/tests/rocket")
	mod:dofile("scripts/mods/unreal_tournament/tests/bio")
	mod:dofile("scripts/mods/unreal_tournament/tests/announcer")
	mod:dofile("scripts/mods/unreal_tournament/tests/adrenaline")
	mod:dofile("scripts/mods/unreal_tournament/tests/combos")
	mod:dofile("scripts/mods/unreal_tournament/tests/effects")
	mod:dofile("scripts/mods/unreal_tournament/tests/link")
end
