return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`Custom Missions Testing` mod must be lower than Vermintide Mod Framework in your launcher's load order.")

		new_mod("custom_levels_testing", {
			mod_script       = "scripts/mods/custom_levels_testing/custom_levels_testing",
			mod_data         = "scripts/mods/custom_levels_testing/custom_levels_testing_data",
			mod_localization = "scripts/mods/custom_levels_testing/custom_levels_testing_localization",
		})
	end,
	packages = {
		"resource_packages/custom_levels_testing/custom_levels_testing",
	},
}
