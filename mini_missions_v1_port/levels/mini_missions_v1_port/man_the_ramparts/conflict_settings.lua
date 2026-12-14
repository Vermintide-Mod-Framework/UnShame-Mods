-- Man the Ramparts' conflict director: Vermintide 1's for the level (its conflict_settings.lua), which Vermintide 2
-- doesn't have. It's the game's default one with the level's own pacing, and a rat ogre at one of the level's boss
-- gizmos. Vermintide 1 could send a storm vermin patrol from a gizmo instead, but Vermintide 2's patrols walk the
-- level's patrol routes, which it doesn't have, so that is left out.
return {
	conflict_directors = {
		vt1_city_wall = table.merge(table.shallow_copy(ConflictDirectors.default), {
			pacing = PacingSettings.city_wall,
			boss = {
				disabled = false,
				boss_events = {
					chance_of_encampment = 0,
					debug_color = "deep_sky_blue",
					name = "boss_events",
					terror_events_using_packs = false,
					events = {
						"event_boss",
						"nothing",
					},
					event_lookup = {
						event_boss = {
							"boss_event_rat_ogre",
						},
					},
				},
				rare_events = BossSettings.default.rare_events,
			},
		}),
	},
}
