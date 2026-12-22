return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`example_levels` mod must be lower than Vermintide Mod Framework in your launcher's load order.")

		new_mod("example_levels", {
			mod_script       = "scripts/mods/example_levels/example_levels",
			mod_data         = "scripts/mods/example_levels/example_levels_data",
			mod_localization = "scripts/mods/example_levels/example_levels_localization",
		})
	end,
	packages = {
		"resource_packages/example_levels/example_levels",
	},
}
