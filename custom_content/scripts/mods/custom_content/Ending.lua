local mod = get_mod("custom_content")

require("scripts/settings/end_zone_settings")

-- In a custom level, players in the end areas complete the level after a countdown, like the game's portal end zones.
-- The game would win at once. An end area only counts once the level's flow turns it on, such as when a coach's door
-- closes. Completing the level also sends the areas their "lua_level_completed_triggered" flow event.
local Ending = {}

Ending.__index = Ending

-- Hooks the adventure mode's end check. The registry has the custom levels.
function Ending.new(registry)
	local self = setmetatable({}, Ending)

	mod:hook("GameModeAdventure", "evaluate_end_conditions", function (func, self, round_started, dt, t, ...)
		if not registry:find(self._level_key) or script_data.disable_gamemode_end then
			return func(self, round_started, dt, t, ...)
		end

		if not self._level_completed then
			if self:update_end_level_areas() then
				self.custom_content_end_timer = (self.custom_content_end_timer or EndZoneSettings.end_zone_timer) - dt

				if self.custom_content_end_timer <= 0 then
					Managers.state.game_mode:complete_level()
				end
			else
				self.custom_content_end_timer = nil
			end
		end

		-- The game's own check would win at once, so it sees no end areas.
		local end_level_areas = self._end_level_areas

		self._end_level_areas = {}

		local ended, reason, reason_data = func(self, round_started, dt, t, ...)

		self._end_level_areas = end_level_areas

		return ended, reason, reason_data
	end)

	return self
end

return Ending
