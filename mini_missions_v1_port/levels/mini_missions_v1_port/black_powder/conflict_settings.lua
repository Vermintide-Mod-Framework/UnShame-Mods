-- Black Powder's conflict director: the game's default one, except that a big fight doesn't hold back the specials. Below
-- Cataclysm, the default pacing sends none while the enemies fighting the players add up to too much, which each wave of
-- the main event does.
local pacing = table.shallow_copy(PacingSettings.default)

pacing.delay_specials_threat_value = nil

return {
	conflict_directors = {
		vt1_black_powder = table.merge(table.shallow_copy(ConflictDirectors.default), {
			pacing = pacing,
		}),
	},
}
