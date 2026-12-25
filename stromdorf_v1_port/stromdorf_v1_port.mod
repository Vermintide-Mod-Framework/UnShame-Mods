return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`Stromdorf (Vermintide 1)` mod must be lower than Vermintide Mod Framework in your launcher's load order.")

		new_mod("stromdorf_v1_port", {
			mod_script       = "scripts/mods/stromdorf_v1_port/stromdorf_v1_port",
			mod_data         = "scripts/mods/stromdorf_v1_port/stromdorf_v1_port_data",
			mod_localization = "scripts/mods/stromdorf_v1_port/stromdorf_v1_port_localization",
		})
	end,
	packages = {
		"resource_packages/stromdorf_v1_port/stromdorf_v1_port",
	},
}
