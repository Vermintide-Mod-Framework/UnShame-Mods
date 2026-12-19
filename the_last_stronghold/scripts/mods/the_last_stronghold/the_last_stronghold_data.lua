local mod = get_mod("the_last_stronghold")

return {
	name = "The Last Stronghold",
	description = mod:localize("mod_description"),
	-- As in the shipped mod, it can't be switched off in the game
	is_togglable = false,
	options = {
		widgets = {
			{ setting_id = "show_siege_timer", type = "checkbox", default_value = true },
			{ setting_id = "siege_rules", type = "dropdown", default_value = "classic", options = {
				{ text = "siege_rules_classic", value = "classic" },
				{ text = "siege_rules_challenge", value = "challenge" },
				-- Endless: rounds in one arena until the party falls
				{ text = "siege_rules_endless_wall", value = "endless_wall" },
				{ text = "siege_rules_endless_gate", value = "endless_gate" },
				{ text = "siege_rules_endless_keep", value = "endless_keep" },
			} },
			-- The bosses' own sounds, in percent of how they were made. Each player sets their own.
			{ setting_id = "balrog_volume", type = "numeric", default_value = 100, range = { 0, 100 } },
			{ setting_id = "sauron_volume", type = "numeric", default_value = 100, range = { 0, 100 } },
		},
	},
}
