return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`The Last Stronghold` mod must be lower than Vermintide Mod Framework in your launcher's load order.")

		new_mod("the_last_stronghold", {
			mod_script       = "scripts/mods/the_last_stronghold/the_last_stronghold",
			mod_data         = "scripts/mods/the_last_stronghold/the_last_stronghold_data",
			mod_localization = "scripts/mods/the_last_stronghold/the_last_stronghold_localization",
		})
	end,
	packages = {
		"resource_packages/the_last_stronghold/the_last_stronghold",
	},
}
