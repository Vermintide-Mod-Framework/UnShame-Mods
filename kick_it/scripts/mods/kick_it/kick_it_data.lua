local mod = get_mod("kick_it")

return {
	name = "Kick It",
	description = mod:localize("mod_description"),
	is_togglable = true,
	options = {
		widgets = {
			{
				setting_id = "kick_key",
				type = "keybind",
				default_value = { "g" },
				keybind_trigger = "pressed",
				keybind_type = "function_call",
				function_name = "kick",
			},
		},
	},
}
