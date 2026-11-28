local mod = get_mod("red_moon_inn")

-- The heroes' rooms, as in Vermintide 1: each player's hero has a room, a level of its own that is spawned at one of the inn's
-- room anchors. A player's room is the anchor with the number of their slot in the party. The game syncs the slots and each
-- player's hero, so every machine spawns the same rooms by itself.
local rooms = {}

-- The anchors by room id: the inn's units with room_id script data. A room faces away from its anchor, as the game's
-- RoomHandler places it.
local anchors = nil

local function find_anchors(level)
	anchors = {}

	for _, unit in ipairs(Level.units(level)) do
		if Unit.has_data(unit, "room_id") then
			local rotation = Unit.world_rotation(unit, 0)

			anchors[Unit.get_data(unit, "room_id")] = {
				position = Vector3Box(Unit.world_position(unit, 0)),
				rotation = QuaternionBox(Quaternion.look(-Quaternion.forward(rotation))),
			}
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

-- The room each slot should have: the level of the hero of the player in it
local function wanted_rooms()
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

-- A player in a room that goes would fall through it. As in Vermintide 1, the players in the room's volume are moved out first:
-- here to the room's anchor, in front of its door. Each machine moves the players it controls, and the server its bots.
local function move_out(room, anchor)
	local is_server = Managers.player.is_server

	for _, player in pairs(Managers.player:players()) do
		local unit = player.player_unit

		if (player.local_player or player.bot_player and is_server) and Unit.alive(unit)
				and Level.is_point_inside_volume(room.level, "room_volume", POSITION_LOOKUP[unit]) then
			ScriptUnit.extension(unit, "locomotion_system"):teleport_to(anchor.position:unbox())
		end
	end
end

local function update_rooms(world)
	local wanted = wanted_rooms()

	for room_id, room in pairs(rooms) do
		if wanted[room_id] ~= room.level_name then
			move_out(room, anchors[room_id])
			World.destroy_level(world, room.level)

			rooms[room_id] = nil
		end
	end

	for room_id, level_name in pairs(wanted) do
		if not rooms[room_id] then
			local anchor = anchors[room_id]
			local level = World.spawn_level(world, level_name, anchor.position:unbox(), anchor.rotation:unbox())

			Level.spawn_background(level)
			Level.trigger_level_loaded(level)

			rooms[room_id] = {
				level = level,
				level_name = level_name,
			}
		end
	end
end

local Rooms = {}

-- Every frame in the inn: rooms come and go with the players and the heroes they play
Rooms.update = function (inn_key)
	local handler = Managers.level_transition_handler

	if not Managers.state.game_mode or not handler or handler:get_current_level_key() ~= inn_key then
		return
	end

	local world = Managers.world:world("level_world")

	if not anchors then
		find_anchors(LevelHelper:current_level(world))
	end

	update_rooms(world)
end

-- The rooms go with the inn's world when the game leaves it
Rooms.forget = function ()
	rooms = {}
	anchors = nil
end

return Rooms
