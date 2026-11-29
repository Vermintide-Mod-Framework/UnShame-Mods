local mod = get_mod("red_moon_inn")

-- The heroes' rooms, as in Vermintide 1. Each hero's room is a separate level, spawned at one of the inn's room anchors.
-- A player's room uses the anchor with the same number as their party slot. The game already syncs slots and heroes, so
-- every machine spawns the same rooms by itself, without any network messages.
local rooms = {}

-- A room is spawned facing away from its anchor, as the game's RoomHandler does it
local anchors = nil

-- The door's pivot is on its hinge, so rotating the door swings it
local DOOR = "units/architecture/generic/doors/generic_wood_door_01"
local DOOR_DISTANCE = 1.5
local DOOR_OPEN_SOUND = "Play_props_generic_wooden_door_open"
local DOOR_CLOSE_SOUND = "Play_props_generic_wooden_door_close"

-- How each room's door swings, by room id, taken from Vermintide 1's animations. Each entry is: the door's angle at the
-- start and at the end in radians, relative to its closed position, the curve's tangent at the start and at the end, and
-- how long the swing takes in seconds.
local DOOR_SWINGS = {
	{
		open = { 0, -2.1740, 0, -1.1148, 1 },
		close = { -2.1641, -0.0119, 0, 2.2604, 0.9975 },
	},
	{
		open = { 0, 1.4915, 0, 4.6429, 1 },
		close = { 1.4915, -0.0414, 0, -0.9474, 1 },
	},
	{
		open = { 0, -1.7660, 0, -1.5708, 1 },
		close = { -1.7660, -0.0570, 0, 1.7091, 1 },
	},
	{
		open = { 0, 1.4776, 0, 0, 1 },
		close = { 1.4776, 0, 0, 0, 1 },
	},
}

local function find_door(units, anchor)
	local position = anchor.position:unbox()
	local nearest, nearest_distance = nil, DOOR_DISTANCE

	for _, unit in ipairs(units) do
		if Unit.is_a(unit, DOOR) then
			local distance = Vector3.distance(Unit.world_position(unit, 0), position)

			if distance < nearest_distance then
				nearest, nearest_distance = unit, distance
			end
		end
	end

	if not nearest then
		return nil
	end

	return {
		unit = nearest,
		closed = QuaternionBox(Unit.local_rotation(nearest, 0)),
		open = false,
	}
end

local function find_anchors(level)
	anchors = {}

	local units = Level.units(level)

	for _, unit in ipairs(units) do
		if Unit.has_data(unit, "room_id") then
			local rotation = Unit.world_rotation(unit, 0)
			local anchor = {
				position = Vector3Box(Unit.world_position(unit, 0)),
				rotation = QuaternionBox(Quaternion.look(-Quaternion.forward(rotation))),
			}

			anchor.door = find_door(units, anchor)
			anchors[Unit.get_data(unit, "room_id")] = anchor
		end
	end

	-- The blockers and fog planes are on when the level loads
	for _, unit in ipairs(units) do
		local anchor = Unit.has_data(unit, "door_blocker_room_id") and anchors[Unit.get_data(unit, "door_blocker_room_id")]

		if anchor then
			anchor.blocker = unit
			anchor.blocked = true
		end

		anchor = Unit.has_data(unit, "door_void_room_id") and anchors[Unit.get_data(unit, "door_void_room_id")]

		if anchor then
			anchor.voids = anchor.voids or {}
			anchor.voids[#anchor.voids + 1] = unit
		end
	end
end

-- While a room is gone, its doorway is blocked so nobody walks in while the door is closing, and black fog hides the
-- empty space behind it.
local BLOCKER_ACTOR = "mover_blocker"

local function set_blocked(anchor, blocked)
	if anchor.blocker and anchor.blocked ~= blocked then
		anchor.blocked = blocked

		if blocked then
			Unit.create_actor(anchor.blocker, BLOCKER_ACTOR)
		else
			Unit.destroy_actor(anchor.blocker, BLOCKER_ACTOR)
		end
	end

	for _, void in ipairs(anchor.voids or {}) do
		Unit.set_unit_visibility(void, blocked)
	end
end

-- A hero's collision is a capsule with this radius, set in chr_third_person_base.physics. A player this close to the
-- blocker when it turns on ends up inside it, and can then walk through it.
local MOVER_RADIUS = 0.6
local BLOCKER_MARGIN = MOVER_RADIUS

local function in_doorway(anchor, position)
	local blocker = anchor.blocker

	if not blocker then
		return false
	end

	local offset = position - Unit.world_position(blocker, 0)
	local rotation = Unit.world_rotation(blocker, 0)
	local half_size = Unit.local_scale(blocker, 0) * 0.5

	return math.abs(Vector3.dot(offset, Quaternion.right(rotation))) < half_size.x + BLOCKER_MARGIN
		and math.abs(Vector3.dot(offset, Quaternion.forward(rotation))) < half_size.y + BLOCKER_MARGIN
		and math.abs(Vector3.dot(offset, Quaternion.up(rotation))) < half_size.z + BLOCKER_MARGIN
end

local function hermite(a, b, ta, tb, t)
	local t2, t3 = t * t, t * t * t

	return (2 * t3 - 3 * t2 + 1) * a + (t3 - 2 * t2 + t) * ta + (-2 * t3 + 3 * t2) * b + (t3 - t2) * tb
end

local function swing_doors(world, dt)
	for room_id, anchor in pairs(anchors) do
		local door = anchor.door
		local swings = DOOR_SWINGS[room_id]

		if door and swings then
			local open = rooms[room_id] ~= nil

			if open ~= door.open then
				door.open = open
				door.swing = open and swings.open or swings.close
				door.time = 0

				WwiseWorld.trigger_event(Wwise.wwise_world(world), open and DOOR_OPEN_SOUND or DOOR_CLOSE_SOUND, door.unit)
			end

			local swing = door.swing

			if swing then
				door.time = math.min(door.time + dt, swing[5])

				local turn = hermite(swing[1], swing[2], swing[3], swing[4], door.time / swing[5])

				Unit.set_local_rotation(door.unit, 0, Quaternion.multiply(door.closed:unbox(), Quaternion.axis_angle(Vector3.up(), turn)))

				if door.time >= swing[5] then
					door.swing = nil
				end
			end
		end
	end
end

-- The game's room profiles still name each hero's room level from Vermintide 1. The mod has those levels in its own folder.
local function room_level_name(profile_index)
	local profile = SPProfiles[profile_index]
	local room_profile = profile and profile.room_profile

	if room_profile then
		return (room_profile.level_name:gsub("^levels/inn/", "levels/red_moon_inn/"))
	end
end

-- For testing with the extras mod's /rmi_rooms. When on, every anchor gets a room, each for a different hero.
local show_all = false

local function all_rooms()
	local wanted = {}
	local room_id = 1

	for profile_index = 1, #SPProfiles do
		local level_name = room_level_name(profile_index)

		if level_name and anchors[room_id] then
			wanted[room_id] = level_name
			room_id = room_id + 1
		end
	end

	return wanted
end

local function wanted_rooms()
	if show_all then
		return all_rooms()
	end

	local wanted = {}
	local party_manager = Managers.party

	for _, player in pairs(Managers.player:human_players()) do
		local status = party_manager:get_player_status(player.peer_id, player:local_player_id())
		local slot_id = status and status.slot_id
		local level_name = room_level_name(player:profile_index())

		if slot_id and level_name and anchors[slot_id] then
			wanted[slot_id] = level_name
		end
	end

	return wanted
end

-- How far in front of a room's anchor players are moved, in meters. The door frame reaches about 0.6 m out, and a player
-- needs their collision radius of space beyond it.
local MOVE_OUT_DISTANCE = 0.6 + MOVER_RADIUS

-- Players inside a room would fall when it goes, so they are moved out first, as in Vermintide 1. They are moved to just
-- outside the room's door. Players standing in the doorway are moved too, so the blocker doesn't trap them. Each machine
-- moves only the players it controls.
local function move_out(room, anchor)
	local is_server = Managers.player.is_server
	-- The room faces away from its anchor, so "out" is backwards from the room's rotation
	local position = anchor.position:unbox() - Quaternion.forward(anchor.rotation:unbox()) * MOVE_OUT_DISTANCE

	for _, player in pairs(Managers.player:players()) do
		local unit = player.player_unit

		if (player.local_player or player.bot_player and is_server) and Unit.alive(unit) then
			local unit_position = Unit.world_position(unit, 0)

			if Level.is_point_inside_volume(room.level, "room_volume", unit_position) or in_doorway(anchor, unit_position) then
				ScriptUnit.extension(unit, "locomotion_system"):teleport_to(position)
			end
		end
	end
end

local SPAWN_POINT = "units/hub_elements/coop_spawnpoint"

-- A room's units' flow can run while its level is being spawned
local spawning_room = false

local function find_spawn_point(level)
	for _, unit in ipairs(Level.units(level)) do
		if Unit.is_a(unit, SPAWN_POINT) then
			return {
				position = Vector3Box(Unit.world_position(unit, 0)),
				rotation = QuaternionBox(Unit.world_rotation(unit, 0)),
			}
		end
	end
end

local function update_rooms(world)
	local wanted = wanted_rooms()

	for room_id, room in pairs(rooms) do
		if wanted[room_id] ~= room.level_name then
			move_out(room, anchors[room_id])
			set_blocked(anchors[room_id], true)

			-- Effects like candle flames stay in the world when their unit is destroyed. This event makes the units turn
			-- them off. The game sends the same event when it hides units.
			for _, unit in ipairs(Level.units(room.level)) do
				Unit.flow_event(unit, "unit_object_set_disabled")
			end

			World.destroy_level(world, room.level)
			-- Lets the inn's level flow react to rooms, as the game's RoomHandler does
			LevelHelper:flow_event(world, "room_" .. tostring(room_id) .. "_destroyed")

			rooms[room_id] = nil
		end
	end

	for room_id, level_name in pairs(wanted) do
		if not rooms[room_id] then
			local anchor = anchors[room_id]

			spawning_room = true

			local level = World.spawn_level(world, level_name, anchor.position:unbox(), anchor.rotation:unbox())

			set_blocked(anchor, false)

			Level.spawn_background(level)
			Level.trigger_level_loaded(level)

			spawning_room = false
			LevelHelper:flow_event(world, "room_" .. tostring(room_id) .. "_spawned")

			rooms[room_id] = {
				level = level,
				level_name = level_name,
				spawn_point = find_spawn_point(level),
			}
		end
	end
end

local function inn_world(inn_key)
	local handler = Managers.level_transition_handler

	if not Managers.state.game_mode or not handler or handler:get_current_level_key() ~= inn_key then
		return nil
	end

	local world = Managers.world:world("level_world")

	if not anchors then
		find_anchors(LevelHelper:current_level(world))
	end

	return world
end

local Rooms = {}

Rooms.update = function (inn_key, dt)
	local world = inn_world(inn_key)

	if world then
		update_rooms(world)
		swing_doors(world, dt)
	end
end

-- A player's slot and hero can arrive in the same frame as their spawn, so the room may not exist yet. The rooms are
-- updated first to make sure it does. Clients do the same before spawning their player.
Rooms.spawn_point = function (inn_key, slot_id)
	local world = inn_world(inn_key)

	if not world then
		return nil
	end

	update_rooms(world)

	local room = rooms[slot_id]
	local spawn_point = room and room.spawn_point

	if spawn_point then
		return spawn_point.position:unbox(), spawn_point.rotation:unbox()
	end
end

-- A unit's flow may run while its room is being spawned or later, so both cases are checked
Rooms.has_unit = function (unit)
	if spawning_room then
		return true
	end

	for _, room in pairs(rooms) do
		if Level.unit_index(room.level, unit) then
			return true
		end
	end

	return false
end

Rooms.bring_up_to_date = function (inn_key)
	local world = inn_world(inn_key)

	if world then
		update_rooms(world)
	end
end

-- The rooms are destroyed with the inn's world
Rooms.forget = function ()
	rooms = {}
	anchors = nil
	show_all = false
end

-- For the extras mod's /rmi_rooms
Rooms.toggle_all = function ()
	show_all = not show_all

	return show_all
end

return Rooms
