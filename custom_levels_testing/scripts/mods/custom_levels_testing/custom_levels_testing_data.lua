local mod = get_mod("custom_levels_testing")

return {
	name = "Custom Missions Testing",
	description = mod:localize("mod_description"),
	is_togglable = true,
	custom_gui_textures = {
		atlases = {
			{
				"scripts/mods/custom_levels_testing/icon_atlas",
				"custom_levels_testing_medal",
				"custom_levels_testing_medal_masked",
			},
		},
		ui_renderer_injections = {
			{ "ingame_ui", "materials/ui/icons/custom_levels_testing_medal" },
		},
	},
}
