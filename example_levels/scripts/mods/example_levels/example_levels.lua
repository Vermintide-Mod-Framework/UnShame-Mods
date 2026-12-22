local mod = get_mod("example_levels")

-- Adds the mod's levels
local levels = mod:dofile("scripts/mods/example_levels/levels")

if not levels then
	return
end

mod.on_all_mods_loaded = function ()
	-- Adds the level's tests and chat commands when the Developer Tools mod is loaded
	local dev_tools = get_mod("dev_tools")

	if dev_tools then
		mod:dofile("scripts/mods/example_levels/tests/spawners")(dev_tools.test_runner, levels.sealed_gates.key)
		mod:dofile("scripts/mods/example_levels/dev_commands")(levels.sealed_gates.key)
	end
end

-- Sends the flow event barrel_picked_up when a player takes an item from a limited item spawner. Picking up a dropped
-- item doesn't send it. Runs on the host.

-- The items that limited item spawners made. A dropped or thrown item is a new unit with the same spawner, so it isn't
-- one of these.
local spawned_items = setmetatable({}, { __mode = "k" })

-- The game puts a dropped item back in its spawner's slot, which it marked as picked up. An item added while its slot
-- isn't marked is one the spawner made.
mod:hook(LimitedItemTrackSystem, "on_add_extension", function (func, self, world, unit, extension_name, extension_init_data)
	local spawner_extension = self.is_server and extension_name == "LimitedItemExtension" and
		self.spawners[extension_init_data.spawner_unit]
	local made_by_spawner = spawner_extension and not spawner_extension:is_transformed(extension_init_data.id or 0)

	local extension = func(self, world, unit, extension_name, extension_init_data)

	if made_by_spawner then
		spawned_items[unit] = true
	end

	return extension
end)

mod:hook(LimitedItemTrackSystem, "on_remove_extension", function (func, self, unit, extension_name)
	local picked_up_from_spawner = extension_name == "LimitedItemExtension" and spawned_items[unit] and
		self.marked_items[unit] ~= nil

	spawned_items[unit] = nil

	func(self, unit, extension_name)

	if picked_up_from_spawner then
		LevelHelper:flow_event(self.world, "barrel_picked_up")
	end
end)
