return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`The Red Moon Inn Extras` mod must be lower than Vermintide Mod Framework in your launcher's load order.")
		-- The commands use The Red Moon Inn mod's code, so that mod must be loaded first
		fassert(get_mod("red_moon_inn"), "`The Red Moon Inn Extras` mod needs `The Red Moon Inn` mod, and must be lower than it in your launcher's load order.")

		new_mod("red_moon_inn_extras", {
			mod_script       = "scripts/mods/red_moon_inn_extras/red_moon_inn_extras",
			mod_data         = "scripts/mods/red_moon_inn_extras/red_moon_inn_extras_data",
			mod_localization = "scripts/mods/red_moon_inn_extras/red_moon_inn_extras_localization",
		})
	end,
	packages = {
		"resource_packages/red_moon_inn_extras/red_moon_inn_extras",
	},
}
