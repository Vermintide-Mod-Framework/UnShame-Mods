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
}
