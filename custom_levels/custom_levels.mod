return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`Custom Levels` mod must be lower than Vermintide Mod Framework in your launcher's load order.")

		new_mod("custom_levels", {
			mod_script       = "scripts/mods/custom_levels/custom_levels",
			mod_data         = "scripts/mods/custom_levels/custom_levels_data",
			mod_localization = "scripts/mods/custom_levels/custom_levels_localization",
		})
	end,
	packages = {
		"resource_packages/custom_levels/custom_levels",
	},
}
