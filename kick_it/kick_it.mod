return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`Kick It` mod must be lower than Vermintide Mod Framework in your launcher's load order.")

		new_mod("kick_it", {
			mod_script       = "scripts/mods/kick_it/kick_it",
			mod_data         = "scripts/mods/kick_it/kick_it_data",
			mod_localization = "scripts/mods/kick_it/kick_it_localization",
		})
	end,
	packages = {
		"resource_packages/kick_it/kick_it",
	},
}
