return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`Example Mission` mod must be lower than Vermintide Mod Framework in your launcher's load order.")

		new_mod("example_level", {
			mod_script       = "scripts/mods/example_level/example_level",
			mod_data         = "scripts/mods/example_level/example_level_data",
			mod_localization = "scripts/mods/example_level/example_level_localization",
		})
	end,
	packages = {
		"resource_packages/example_level/example_level",
	},
}
