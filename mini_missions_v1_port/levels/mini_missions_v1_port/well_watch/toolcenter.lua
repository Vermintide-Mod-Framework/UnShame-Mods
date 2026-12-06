-- Well Watch's set-up for ToolCenter test runs
return {
	level_settings = function(settings)
		settings.conflict_settings = "well_watch"
	end,

	conflict_directors = function()
		local director = {}

		for key, value in pairs(ConflictDirectors.default) do
			director[key] = value
		end

		for key, value in pairs(require("levels/mini_missions_v1_port/well_watch/conflict_director")) do
			director[key] = value
		end

		ConflictDirectors.well_watch = director
	end,
}
