local mod = get_mod("custom_content")

-- A mod reload unloads every mod's packages, and a custom level is in its mod's package, so the level would be unloaded
-- while it's still running. A reload asked for in a custom level is called off. A level with on_reload gets that
-- called instead, to do the reload its own way.

-- Hooks the mod reload. The registry has the custom levels.
local function add_hooks(registry)
	mod:hook(ModManager, "_reload_mods", function (func, self, ...)
		local handler = Managers.level_transition_handler
		local level_key = handler and handler:get_current_level_key()
		local level = level_key and registry:find(level_key)

		if not level then
			return func(self, ...)
		end

		self._reload_requested = false

		if level.definition.on_reload then
			level.definition.on_reload()
		else
			mod:echo(mod:localize("reload_in_custom_mission"))
		end
	end)
end

return {
	add_hooks = add_hooks,
}
