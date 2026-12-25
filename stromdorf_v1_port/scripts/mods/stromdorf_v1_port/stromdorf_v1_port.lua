local mod = get_mod("stromdorf_v1_port")

-- This mod adds Vermintide 1's two Stromdorf missions to the game. Each level's definition, missions, terror events and
-- settings are Lua files in the mod's levels folder.

-- Adds the mod's levels
local levels = mod:dofile("scripts/mods/stromdorf_v1_port/levels")

if not levels then
	return
end

-- The names of the level settings of the mod's levels
local is_mod_level = {
	["levels/stromdorf_v1_port/the_courier/world"] = true,
	["levels/stromdorf_v1_port/reaching_out/world"] = true,
}

-- The heroes say other lines once the player has finished the level a few times. Vermintide 1 tells the dialogue how
-- many times that is, and Vermintide 2 doesn't.
mod:hook_safe(DialogueSystem, "extensions_ready", function (self, world, unit)
	local player = Managers.player:local_player()

	if not player or not ScriptUnit.has_extension(unit, "status_system") then
		return
	end

	local level_key = Managers.level_transition_handler:get_current_level_key()

	if is_mod_level[LevelSettings[level_key].level_name] then
		self:set_global_context("completed_times", Managers.player:statistics_db():get_persistent_stat(player:stats_id(),
			"completed_levels", level_key) or 0)
	end
end)
