-- Reaching Out's terror events, from Vermintide 1. Vermintide 2 has the hordes they use.
local count_event_breed = TerrorEventUtils.count_event_breed

return {
	terror_events = {
		stromdorf_pacing_off = {
			{
				"control_pacing",
				enable = false,
			},
			{
				"control_specials",
				enable = false,
			},
			-- Loads the boss before his fight
			{
				"force_load_breed_package",
				breed_name = "skaven_storm_vermin_champion",
			},
		},
		stromdorf_pacing_on = {
			{
				"control_pacing",
				enable = true,
			},
			{
				"control_specials",
				enable = true,
			},
		},
		-- The emissary in the tannery. The flow event tells the level he's dead.
		stromdorf_town_boss = {
			{
				"set_master_event_running",
				name = "stromdorf_boss",
			},
			{
				"event_horde",
				spawner_id = "stromdorf_boss",
				composition_type = "event_strom_boss",
			},
			{
				"delay",
				duration = 5,
			},
			{
				"continue_when",
				condition = function (t)
					return count_event_breed("skaven_storm_vermin_champion") == 0
				end,
			},
			{
				"flow_event",
				flow_event_name = "stromdorf_boss_killed",
			},
		},
		-- The skaven that come after the heroes on their way to the coach
		stromdorf_town_flee = {
			{
				"set_master_event_running",
				name = "stromdorf_town_flee",
			},
			{
				"event_horde",
				spawner_id = "tannery_door_spawner",
				composition_type = "event_smaller",
			},
			{
				"delay",
				duration = 1,
			},
			{
				"event_horde",
				spawner_id = "tannery_well_spawner",
				composition_type = "event_smaller",
			},
			{
				"event_horde",
				spawner_id = "tannery_well_spawner_2",
				composition_type = "event_small",
			},
		},
		stromdorf_town_flee_2 = {
			{
				"set_master_event_running",
				name = "stromdorf_town_flee_2",
			},
			{
				"event_horde",
				spawner_id = "tannery_flee_spawner_2",
				composition_type = "event_small",
			},
		},
	},
	weighted_random_terror_events = {},
}
