return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`Vermintide 1 Mini-Missions` mod must be lower than Vermintide Mod Framework in your launcher's load order.")

		new_mod("mini_missions_v1_port", {
			mod_script       = "scripts/mods/mini_missions_v1_port/mini_missions_v1_port",
			mod_data         = "scripts/mods/mini_missions_v1_port/mini_missions_v1_port_data",
			mod_localization = "scripts/mods/mini_missions_v1_port/mini_missions_v1_port_localization",
		})
	end,
	packages = {
		"resource_packages/mini_missions_v1_port/mini_missions_v1_port",
	},
}
