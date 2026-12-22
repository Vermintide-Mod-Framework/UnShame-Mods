return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`Developer Tools` mod must be lower than Vermintide Mod Framework in your launcher's load order.")

		new_mod("dev_tools", {
			mod_script       = "scripts/mods/dev_tools/dev_tools",
			mod_data         = "scripts/mods/dev_tools/dev_tools_data",
			mod_localization = "scripts/mods/dev_tools/dev_tools_localization",
		})
	end,
	packages = {
		"resource_packages/dev_tools/dev_tools",
	},
}
