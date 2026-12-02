return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`Vermintide 1 Man the Ramparts` mod must be lower than Vermintide Mod Framework in your launcher's load order.")

		new_mod("man_the_ramparts_v1_port", {
			mod_script       = "scripts/mods/man_the_ramparts_v1_port/man_the_ramparts_v1_port",
			mod_data         = "scripts/mods/man_the_ramparts_v1_port/man_the_ramparts_v1_port_data",
			mod_localization = "scripts/mods/man_the_ramparts_v1_port/man_the_ramparts_v1_port_localization",
		})
	end,
	packages = {
		"resource_packages/man_the_ramparts_v1_port/man_the_ramparts_v1_port",
	},
}
