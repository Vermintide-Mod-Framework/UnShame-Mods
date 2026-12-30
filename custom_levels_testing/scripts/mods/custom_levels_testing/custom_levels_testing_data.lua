local mod = get_mod("custom_levels_testing")

return {
	name = "Custom Missions Testing",
	description = mod:localize("mod_description"),
	is_togglable = true,
	custom_gui_textures = {
		atlases = {
			{
				"scripts/mods/custom_levels_testing/icon_atlas",
				"level_image_custom_levels_testing_testing_level",
				"level_image_custom_levels_testing_testing_level_masked",
			},
		},
		ui_renderer_injections = {
			{ "ingame_ui", "levels/custom_levels_testing/testing_level/level_image" },
		},
	},
}
