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
	-- "ingame_ui" is the name VMF's own options menu uses for the in-game UI, which also draws the lobby browser
	custom_gui_textures = {
		textures = {
			"level_image_red_moon_inn",
		},
		ui_renderer_injections = {
			{ "ingame_ui", "materials/ui/level_images/red_moon_inn" },
		},
	},
}
