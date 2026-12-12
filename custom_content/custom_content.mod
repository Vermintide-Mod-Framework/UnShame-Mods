return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`Custom Missions Support` mod must be lower than Vermintide Mod Framework in your launcher's load order.")

		new_mod("custom_content", {
			mod_script       = "scripts/mods/custom_content/custom_content",
			mod_data         = "scripts/mods/custom_content/custom_content_data",
			mod_localization = "scripts/mods/custom_content/custom_content_localization",
		})
	end,
	packages = {
		"resource_packages/custom_content/custom_content",
	},
}
