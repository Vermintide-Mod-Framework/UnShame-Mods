return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`Vermintide 1 Mini-Missions` mod must be lower than Vermintide Mod Framework in your launcher's load order.")

		new_mod("mini-missions-v1-port", {
			mod_script       = "scripts/mods/mini-missions-v1-port/mini-missions-v1-port",
			mod_data         = "scripts/mods/mini-missions-v1-port/mini-missions-v1-port_data",
			mod_localization = "scripts/mods/mini-missions-v1-port/mini-missions-v1-port_localization",
		})
	end,
	packages = {
		"resource_packages/mini-missions-v1-port/mini-missions-v1-port",
	},
}
