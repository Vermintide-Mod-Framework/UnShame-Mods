local mod = get_mod("unreal_tournament_extras")
local ut = get_mod("unreal_tournament")
local dev_tools = get_mod("dev_tools")

-- The Unreal Tournament mod's part of the Developer Tools' commands, when that mod is there: /allammo also fills the Assault Rifle's
-- grenades (its rounds are endless), and /recharge also fills the adrenaline when it is on (the host keeps it: adrenaline.lua).
if dev_tools then
	dev_tools.allammo_callbacks[#dev_tools.allammo_callbacks + 1] = function ()
		ut.assault.grenade_count = ut.assault.max_grenades
	end

	dev_tools.recharge_callbacks[#dev_tools.recharge_callbacks + 1] = function (unit)
		if ut.adrenaline then
			ut.adrenaline.fill(unit)
		end
	end
end

-- The weapon skins' development commands (weapon_skin.lua's command of each skin)
mod:command("ut_skin", "<weapon> debug | report | play <animation> | set <number> <value> | 3p <number> <value> - inspects and adjusts a weapon's model", function (id, ...)
	local skins = ut.weapon_skin.skins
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
