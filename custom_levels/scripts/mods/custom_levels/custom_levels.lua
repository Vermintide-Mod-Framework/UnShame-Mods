local mod = get_mod("custom_levels")

-- Adds the levels that other mods declare to the game, and keeps their network indices the same as the host's.
--
-- A level mod declares its levels in mod.custom_levels, a table of level settings by level key:
--
--   mod.custom_levels = {
--     my_level = { display_name = "level_name_my_level", level_name = "levels/my_level/world" },
--   }
--
-- The levels are collected once all mods have loaded, so the load order of the mods doesn't matter.

local registry = mod:dofile("scripts/mods/custom_levels/registry")
local lookups = mod:dofile("scripts/mods/custom_levels/lookups")

mod.on_all_mods_loaded = function ()
	lookups.save_base_lengths()
	registry.register_all()
	lookups.use_own_order()
end
