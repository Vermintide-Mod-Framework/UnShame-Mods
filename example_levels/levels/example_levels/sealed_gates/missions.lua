-- Sealed Gates's missions. The level's flow starts one by its name with Start Mission. text is a text id in the mod's
-- localization file.
return {
	sealed_gates_investigate_gate = {
		mission_template_name = "goal",
		text = "sealed_gates_investigate_gate",
	},
	-- A collect mission also makes the objective barrels show their markers
	sealed_gates_collapse_gates = {
		mission_template_name = "collect",
		collect_amount = 4,
		text = "sealed_gates_collapse_gates",
	},
	-- Shown from the second gate's collapse until the ritual's bar is full
	sealed_gates_open_portal = {
		mission_template_name = "goal",
		text = "sealed_gates_open_portal",
	},
	sealed_gates_reach_portal = {
		mission_template_name = "goal",
		text = "sealed_gates_reach_portal",
	},
}
