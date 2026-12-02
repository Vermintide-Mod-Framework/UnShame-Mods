local mod = get_mod("dev_tools")

-- Helpers that the commands and the test runner use (mod.utils)
local utils = {}
mod.utils = utils

-- Calls a game function that looks at where units are.
-- The game works out what an explosion hits, and the positions of units in a stagger or a hit, from POSITION_LOOKUP. The mod's update
-- runs before the game's own, when those positions are still last frame's and have gone stale (a "Stale Vector3", which breaks the
-- call). So for the length of the call, every stale position is replaced with the unit's real one.
function utils.with_valid_positions(func, ...)
	local fixed = {}

	for unit, position in pairs(POSITION_LOOKUP) do
		if Script.type_name(position) ~= "Vector3" then
			fixed[unit] = position
		end
	end

	for unit in pairs(fixed) do
		POSITION_LOOKUP[unit] = Unit.alive(unit) and Unit.world_position(unit, 0) or nil
	end

	local ok, error_message = pcall(func, ...)

	for unit, position in pairs(fixed) do
		POSITION_LOOKUP[unit] = Unit.alive(unit) and position or nil
	end

	if not ok then
		error(error_message, 0)
	end
end

-- The unit of a game object id from a network message, or nil. A message can arrive while a level is left, when the unit storage is
-- already gone.
function utils.unit_of_go_id(go_id)
	local unit_storage = Managers.state.unit_storage

	return unit_storage and unit_storage:unit(go_id) or nil
end

-- The template name of the weapon a unit is wielding, if any
function utils.wielded_template_name(unit)
	local inventory_extension = ScriptUnit.has_extension(unit, "inventory_system")
	local equipment = inventory_extension and inventory_extension:equipment()
	local wielded = equipment and equipment.wielded

	-- The item data is either the item master list entry, or has it as .data
	return wielded and (wielded.template or wielded.data and wielded.data.template)
end
