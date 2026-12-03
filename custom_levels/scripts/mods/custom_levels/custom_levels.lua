local mod = get_mod("custom_levels")

-- Adds the levels that other mods declare to the game and the map, and keeps their network indices the same as the
-- host's.
--
-- A level mod adds each level with a method, like VMF's own, so this mod has to load before it:
--
--   local my_level_key = mod:add_custom_level("my_level", {
--     display_name = "my_level_name",
--     level_name = "levels/my_level/world",
--     group = "my_group_name",
--   })
--
-- It returns the key the game knows the level by: the mod's Workshop id and the given key, for example
-- "3846702734_my_level". The text ids are looked up in the level mod's localization file. The levels are registered
-- once all mods have loaded.

mod:dofile("scripts/mods/custom_levels/texts")

local registry = mod:dofile("scripts/mods/custom_levels/registry")
local lookups = mod:dofile("scripts/mods/custom_levels/lookups")
local map = mod:dofile("scripts/mods/custom_levels/map")
local progress = mod:dofile("scripts/mods/custom_levels/progress")

mod:dofile("scripts/mods/custom_levels/missing")
mod:dofile("scripts/mods/custom_levels/ending")

mod.on_all_mods_loaded = function ()
	progress.load()
	lookups.save_base_lengths()
	registry.register_all()
	lookups.use_own_order()
	map.setup()
end
