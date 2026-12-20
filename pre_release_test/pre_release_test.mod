return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`pre_release_test` mod must be lower than Vermintide Mod Framework in your launcher's load order.")

		new_mod("pre_release_test", {
			mod_script       = "scripts/mods/pre_release_test/pre_release_test",
			mod_data         = "scripts/mods/pre_release_test/pre_release_test_data",
			mod_localization = "scripts/mods/pre_release_test/pre_release_test_localization",
		})
	end,
	packages = {
		"resource_packages/pre_release_test/pre_release_test",
	},
}
