-- Well Watch's conflict director: the game's default one without pacing, bosses or hordes, as Vermintide 1's. The
-- hordes come from the level's terror events.
return {
	conflict_directors = {
		vt1_event_level_with_roaming = table.merge(table.shallow_copy(ConflictDirectors.default), {
			pacing = PacingSettings.disabled,
			boss = BossSettings.disabled,
			horde = HordeSettings.disabled,
		}),
	},
}
