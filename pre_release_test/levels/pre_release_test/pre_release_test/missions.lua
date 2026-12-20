-- Pre Release Test's missions. The level's flow starts one by its name with Start Mission. text is a text id in the mod's
-- localization file.
return {
	pre_release_test_investigate_gate = {
		mission_template_name = "goal",
		text = "pre_release_test_investigate_gate",
	},
	-- A collect mission also makes the objective barrels show their markers
	pre_release_test_collapse_gates = {
		mission_template_name = "collect",
		collect_amount = 4,
		text = "pre_release_test_collapse_gates",
	},
	-- Shown from the second gate's collapse until the ritual's bar is full
	pre_release_test_open_portal = {
		mission_template_name = "goal",
		text = "pre_release_test_open_portal",
	},
	pre_release_test_reach_portal = {
		mission_template_name = "goal",
		text = "pre_release_test_reach_portal",
	},
	-- Example: an objective shown until the flow ends it with End Mission
	-- my_level_find_gate = {
	-- 	mission_template_name = "goal",
	-- 	text = "my_level_find_gate",
	-- },
	-- Example: an objective with a count, like "0/4 Barrels". Each Update Mission adds one.
	-- my_level_barrels = {
	-- 	mission_template_name = "collect",
	-- 	collect_amount = 4,
	-- 	text = "my_level_barrels",
	-- },
}
