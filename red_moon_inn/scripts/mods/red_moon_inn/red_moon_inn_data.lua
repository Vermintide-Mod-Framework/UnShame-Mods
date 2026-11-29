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
	-- The level's image, a texture of its own (red_moon_inn.lua), in a material given to the in-game UI. The framework
	-- names a UI by the script that made it, which may be either of these.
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
