local mod = get_mod("test_level")

return {
	name = "Test Level",
	description = mod:localize("mod_description"),
	is_togglable = true,
	-- The level's picture on the map and the end screen. "ingame_ui" is the in-game UI, which draws both.
	custom_gui_textures = {
		textures = {
			"level_image_test_level",
		},
		ui_renderer_injections = {
			{ "ingame_ui", "materials/ui/level_images/test_level" },
		},
	},
}
