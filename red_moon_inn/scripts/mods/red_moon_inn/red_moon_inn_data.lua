local mod = get_mod("red_moon_inn")

return {
	name = "The Red Moon Inn",
	description = mod:localize("mod_description"),
	is_togglable = true,
	options = {
		widgets = {
			{
				setting_id = "replace_keep",
				type = "checkbox",
				default_value = true,
			},
		},
	},
	-- VMF names a UI after the script that created it. It's unclear which of these names the in-game UI gets, so the
	-- material is added to both.
	custom_gui_textures = {
		textures = {
			"level_image_red_moon_inn",
		},
		ui_renderer_injections = {
			{ "ingame_ui_settings", "materials/ui/level_images/red_moon_inn" },
			{ "ingame_ui", "materials/ui/level_images/red_moon_inn" },
		},
	},
}
