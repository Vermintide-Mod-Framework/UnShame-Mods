local mod = get_mod("pre_release_test")

-- Adds the mod's levels
local levels = mod:dofile("scripts/mods/pre_release_test/levels")

if not levels then
	return
end

mod.on_all_mods_loaded = function ()
	-- The level's in-game tests, for the Developer Tools mod's test runner when that mod is loaded
	local dev_tools = get_mod("dev_tools")

	if dev_tools then
		mod:dofile("scripts/mods/pre_release_test/tests/spawners")(dev_tools.test_runner, levels.pre_release_test.key)
	end
end

-- Sends the level flow event pre_release_test_barrel_picked_up when a player picks up an item from its limited item
-- spawner. Runs on the host. Only the first pickup from the spawner sends it, not a pickup of a dropped item.
mod:hook(LimitedItemTrackSystem, "on_remove_extension", function (func, self, unit, extension_name)
	local picked_up_from_spawner = false

	if self.is_server and extension_name == "LimitedItemExtension" then
		local marked_id = self.marked_items[unit]
		local item_extension = self.items[unit]
		local spawner_extension = item_extension and self.spawners[item_extension.spawner_unit]

		picked_up_from_spawner = marked_id and spawner_extension and not spawner_extension:is_transformed(marked_id)
	end

	func(self, unit, extension_name)

	if picked_up_from_spawner then
		LevelHelper:flow_event(self.world, "pre_release_test_barrel_picked_up")
	end
end)
