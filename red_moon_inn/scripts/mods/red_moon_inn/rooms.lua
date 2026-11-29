local mod = get_mod("red_moon_inn")

-- The heroes' rooms, as in Vermintide 1: each player's hero has a room, a level of its own that is spawned at one of the inn's
-- room anchors. A player's room is the anchor with the number of their slot in the party. The game syncs the slots and each
-- player's hero, so every machine spawns the same rooms by itself.
--
-- The rooms' state is kept through a reload of the mods, as their levels stay in the world.
local state = mod:persistent_table("rooms")

state.rooms = state.rooms or {}

local rooms = state.rooms

-- The anchors by room id: the inn's units with room_id script data. A room faces away from its anchor, as the game's
-- RoomHandler places it.
local anchors = state.anchors

-- A room's door is the inn's door nearest its anchor. It opens when the room comes and closes when it goes, as Vermintide 1's
-- stories swing it. The door's pivot is on its hinge, so it swings by turning about its pivot.
local DOOR = "units/architecture/generic/doors/generic_wood_door_01"
-- How far from its anchor a room's door can be, in meters
local DOOR_DISTANCE = 1.5
local DOOR_OPEN_SOUND = "Play_props_generic_wooden_door_open"
local DOOR_CLOSE_SOUND = "Play_props_generic_wooden_door_close"

-- Vermintide 1's stories for each room's door, by room id: the door's turn from its place in the level, in radians, from the
-- start to the end of the story, the curve's tangents at its start and end, and the story's length in seconds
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
	state.anchors = anchors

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

	-- Each doorway has a blocker that stops players, and black fog planes behind the door, which start on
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

-- The doorway is blocked while the room is gone, so no one walks in while the door closes, and black fog hides that
-- the room isn't there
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

-- A hero's mover is a capsule with this radius (chr_third_person_base.physics), so a player this close to the blocker is
-- caught in it when it comes back, and can walk through it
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

-- A cubic Hermite curve from a to b with tangents ta and tb, at t from 0 to 1
local function hermite(a, b, ta, tb, t)
	local t2, t3 = t * t, t * t * t

	return (2 * t3 - 3 * t2 + 1) * a + (t3 - 2 * t2 + t) * ta + (-2 * t3 + 3 * t2) * b + (t3 - t2) * tb
end

-- A door starts its story when its room comes or goes, with the sound of a wooden door opening or closing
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

-- Each hero's room profile names Vermintide 1's level, which the mod has under its own folder
local function room_level_name(profile_index)
	local profile = SPProfiles[profile_index]
	local room_profile = profile and profile.room_profile

	if room_profile then
		return (room_profile.level_name:gsub("^levels/inn/", "levels/red_moon_inn/"))
	end
end

-- For testing, with the extras mod's /rmi_rooms: when on, every anchor has a room, each with a different hero's
local show_all = state.show_all or false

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

-- The room each slot should have: the level of the hero of the player in it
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

-- How far in front of a room's anchor players are moved out to, in meters: past the door frame, which reaches about 0.6 m out,
-- by a mover's radius
local MOVE_OUT_DISTANCE = 0.6 + MOVER_RADIUS

-- A player in a room that goes would fall through it. As in Vermintide 1, the players in the room's volume are moved out first:
-- here to just in front of the room's anchor, away from its door. So are players in the doorway, who the blocker would catch.
-- Each machine moves the players it controls, and the server its bots.
local function move_out(room, anchor)
	local is_server = Managers.player.is_server
	-- (a room faces away from its anchor)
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

-- Each room's level has Vermintide 1's spawn point for its player
local SPAWN_POINT = "units/hub_elements/coop_spawnpoint"

-- Whether a room's level is being spawned, for its units' flow that runs while it is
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

			-- Effects such as the candles' flames stay in the world when their unit goes. The units turn them off, as when
			-- the game hides them in an object set.
			for _, unit in ipairs(Level.units(room.level)) do
				Unit.flow_event(unit, "unit_object_set_disabled")
			end

			World.destroy_level(world, room.level)
			-- (the inn's flow can follow the rooms, as with the game's RoomHandler)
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

-- The inn's world, with the anchors found, while the game is in the inn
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

-- Every frame in the inn: rooms come and go with the players and the heroes they play
Rooms.update = function (inn_key, dt)
	local world = inn_world(inn_key)

	if world then
		update_rooms(world)
		swing_doors(world, dt)
	end
end

-- A player spawns in their room, at its spawn point. The room may not be there yet, as the player's slot and hero can
-- come in the same frame as their spawn, so the rooms are brought up to date first. The server picks the spawn point,
-- and each client brings its rooms up to date before it spawns its player there.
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

-- Whether a unit is one of the rooms'. Its flow may run while its room is spawned, or later.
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

-- The rooms go with the inn's world when the game leaves it
Rooms.forget = function ()
	table.clear(rooms)
	anchors = nil
	state.anchors = nil
	show_all = false
	state.show_all = false
end

-- For testing, with the extras mod's /rmi_rooms: turns every anchor's room on or off
Rooms.toggle_all = function ()
	show_all = not show_all
	state.show_all = show_all

	return show_all
end

return Rooms
