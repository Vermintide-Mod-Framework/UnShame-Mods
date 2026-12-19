local M = {}
local mod, moving_unit

local landings = {
    {1, -81, 2.81}, {3, -81, 2.78},
    {1, -83, 2.81}, {3, -83, 2.64},
}
local hall = {
    {-64.60, -82.00, 18.82}, {-62.60, -82.00, 18.82},
    {-64.60, -84.00, 18.82}, {-62.60, -84.00, 18.82},
}

-- A hero who dies comes back the way the game brings them back: bound, at the back of the section the party is in
-- (the end farthest from where the enemy comes in), until a teammate frees them. The game ties a returning hero to a
-- prop placed in the level, and this level has none, so its own respawning never found a place and the dead stayed
-- dead. Here the host picks a berth and each hero's own game ties them to a small unseen helper it puts there; the
-- waiting, the rescue, the health on return and the rule that the mission is lost when every player is dead or bound
-- are all the game's own. Each berth was checked on the map's navigation mesh (work/map-respawn/survey): walkable all
-- round, a path to the party, no prop within a metre. The wait is the game's own too (RespawnHandler's RESPAWN_TIME).
local respawn_seconds = 30
-- Twelve berths in each place, the first four the ones nearest the middle. A party of more than four (mods that
-- raise the player limit) can have many down at once; the user (2026-11-25): "if 6 people die or 10 we need the
-- respawns points to have enough for those people". Twelve each, so up to twelve tied up in one place each have
-- their own; only past that do two share one. The four added that day were checked the same three ways as the
-- first eight (work/map-respawn-carry/survey: walking mesh, props, rendered pillars and walls).
local respawn_berths = {
    -- The rear courtyard, where the lever puts the party: the Deeping Wall and its breach are 54 m away.
    courtyard = {yaw = 2, landings[1], landings[2], landings[3], landings[4],
        {-1.0, -81.0, 2.78}, {5.0, -81.0, 2.28}, {-1.0, -83.0, 3.00}, {5.0, -82.8, 2.59},
        {-3.0, -81.0, 2.64}, {-1.0, -79.0, 2.41}, {1.0, -79.0, 2.44}, {3.0, -79.0, 2.32}},
    -- The first room of the cliff passage, just past the arch at the top of the cliff stair. No enemy may enter it.
    -- Three across the passage (1.5 m apart) and four along it.
    passage = {yaw = 23, {-35.25, -74.5, 21.56}, {-33.75, -74.5, 21.56}, {-35.25, -72.6, 21.56}, {-33.75, -72.6, 21.56},
        {-35.25, -70.7, 21.56}, {-33.75, -70.7, 21.56}, {-35.25, -68.8, 21.56}, {-33.75, -68.8, 21.56},
        {-32.25, -74.5, 21.56}, {-32.25, -72.6, 21.56}, {-32.25, -70.7, 21.56}, {-32.25, -68.8, 21.56}},
    -- The front gate's stages (the rally, the Bomb Rats, the breach): the vaulted porch outside the Great Hall doors,
    -- two and a half metres out from them and to either side of the doorway, between the pillars. The user chose the
    -- place: a hero bound down by the gate could not be reached. It is 78 m back from the gate along the party's
    -- way to the hall, and it is used until those doors open. (The navigation mesh does not show the porch's
    -- pillars; work/map-respawn/survey/clearance.py reads them from the rendered map.)
    -- The second four are one bay further out, between the next pillars. The last four stand in the gaps in line
    -- with the outer pillars (x -67.4 and -59.8), one in each of those two bays; the porch's far end is where the
    -- enemy comes on to it, so nothing goes further out.
    porch = {yaw = 0, {-66.0, -58.2, 18.82}, {-64.8, -58.2, 18.82}, {-62.2, -58.2, 18.82}, {-61.0, -58.2, 18.82},
        {-66.0, -52.9, 18.82}, {-64.8, -52.9, 18.82}, {-62.2, -52.9, 18.82}, {-61.0, -52.9, 18.82},
        {-67.4, -58.2, 18.82}, {-59.8, -58.2, 18.82}, {-67.4, -52.9, 18.82}, {-59.8, -52.9, 18.82}},
    -- Along the Great Hall's back wall, 37 m from its doors. The benches fill the rest of the back of the hall, so
    -- the last four are in the alcove at its east end and on the open floor in front of the benches.
    hall = {yaw = 0, {-65.8, -97.9, 18.82}, {-64.2, -97.9, 18.82}, {-62.6, -97.9, 18.82}, {-61.0, -97.9, 18.82},
        {-67.4, -97.9, 18.82}, {-59.4, -97.9, 18.82}, {-63.4, -95.6, 18.82}, {-63.4, -93.8, 18.82},
        {-56.6, -95.6, 18.82}, {-56.6, -94.0, 18.82}, {-65.0, -91.0, 18.82}, {-62.0, -91.0, 18.82}},
    -- The upper room's east end, by the passage to the Horn Tower: the stair the enemy climbs is at the west end.
    -- The last four are a row in from each wall, leaving the way to the Horn Tower passage (y -55 to -57) open.
    upper = {yaw = 90, {-51.6, -52.4, 27.86}, {-53.2, -52.4, 27.86}, {-51.6, -59.6, 27.86}, {-53.2, -59.6, 27.86},
        {-54.8, -52.4, 27.86}, {-56.4, -52.4, 27.86}, {-54.8, -59.6, 27.86}, {-56.4, -59.6, 27.86},
        {-51.6, -54.0, 27.86}, {-53.2, -54.0, 27.86}, {-51.6, -58.0, 27.86}, {-53.2, -58.0, 27.86}},
}
-- The section the party is in at each stage. On a retreat it is the one the party is falling back to, so nobody
-- returns alone in a room that is being given up. The upstairs passage opening is the exception: the party is
-- still in the Great Hall until someone walks into the upper room (that starts the upstairs hold), so until then
-- the dead come back in the hall with them. Then they are carried up with the party.
local respawn_sections = {
    stairs = "courtyard", hallway = "passage",
    gate_approach = "porch", gate_defense = "porch", gate_breached = "porch",
    hall_retreat = "hall", hall_defense = "hall",
    upper_retreat = "hall", upper_defense = "upper", horn = "upper",
    returning = "hall", hall_horn = "hall", boss_ready = "hall", boss_fighting = "hall", boss_defeated = "hall",
}


-- The unseen helper a bound hero is tied to, with the two values the game reads from its own hogtie prop
-- (units/gameplay/respawn/respawn_hogtie: the pose, and the seconds a freed hero takes to stand up).
local respawn_prop = "units/hub_elements/objective_unit"
local respawn_pose, respawn_recovery = "respawn_floor_loop", 1.5
-- A level unit every peer has under the same number: the game's "this hero is bound" message carries one.
local respawn_anchor = "levels/the_last_stronghold/units/helms_deep_architecture"
local bound_props = {}      -- hero unit -> {prop, world}: this peer's helpers, one under each bound hero it owns
local respawn_places = {}   -- player -> {x, y, z, yaw}: where the host said this peer's hero returns

local function warn(reason)
    if mod and mod.warning then mod:warning("Ready lever deployment: %s", tostring(reason)) end
end

-- Keep the fall-height override bound to the unit being moved, even if a native call raises.
local function attempt_teleport(unit, func, ...)
    local previous = moving_unit
    moving_unit = unit
    local ok, reason = pcall(func, ...)
    moving_unit = previous
    if not ok then warn(reason) end
    return ok
end

-- Match the four wire positions with tolerance for native network coordinate quantization.
local function landing_slot(points, position)
    for i, point in ipairs(points) do
        if math.abs(position.x - point[1]) <= .02 and math.abs(position.y - point[2]) <= .02
                and math.abs(position.z - point[3]) <= .02 then return i end
    end
    return false
end

-- Before the lever the party is shut in the Great Hall; from the lever to the first fortress order it holds the
-- courtyard behind the Deeping Wall.
-- Endless: each arena's own place, all run long (siege_endless.lua ARENAS).
local endless_sections = {wall = "courtyard", gate = "porch", keep = "hall"}
function M.respawn_section(state)
    if state.helms_endless and endless_sections[state.helms_endless] then return endless_sections[state.helms_endless] end
    if state.fort_stage then return respawn_sections[state.fort_stage] or "hall" end
    return (state.phase or 0) >= 1 and "courtyard" or "hall"
end

-- Stand the berth on the floor the game's physics has there (the listed height is the fallback).
local function seat(world, point)
    local position = Vector3(point[1], point[2], point[3])
    local hit, ground = PhysicsWorld.immediate_raycast(World.physics_world(world), Vector3(point[1], point[2], point[3] + 1),
        Vector3(0, 0, -1), 2, "closest", "collision_filter", "filter_player_ray_projectile_static_only")
    if hit and math.abs(ground.z - point[3]) <= .6 then position.z = ground.z + .02 end
    return position
end

local function berth_free(point)
    for _, player in pairs(Managers.player:human_and_bot_players()) do
        local unit = player.player_unit
        if unit and ALIVE[unit] then
            local p = Unit.world_position(unit, 0)
            if (p.x - point[1])^2 + (p.y - point[2])^2 < 1.2^2 and math.abs(p.z - point[3]) < 2 then return false end
        end
    end
    return true
end

-- Take the section's berths in turn, passing over one that a living hero is standing on.
local function respawn_place(state)
    local section = M.respawn_section(state)
    local berths = respawn_berths[section]
    -- The first berth in the list with nobody on it. One just given out is held for five seconds, because a guest's
    -- hero is not there to be seen until the guest's game has spawned it.
    local now = Managers.time:time("game")
    local held = state.respawn_held or {}
    state.respawn_held = held
    local berth
    for index = 1, #berths do
        if (held[section .. index] or 0) <= now and berth_free(berths[index]) then
            berth = index
            break
        end
    end
    -- All taken (more down at once than the place has berths): they are shared in turn.
    if not berth then
        state.respawn_turn = (state.respawn_turn or 0) % #berths + 1
        berth = state.respawn_turn
    end
    held[section .. berth] = now + 5
    return section, berth, seat(state.world, berths[berth]), math.rad(berths.yaw)
end

local function level_world()
    return Managers.world and Managers.world:has_world("level_world") and Managers.world:world("level_world") or nil
end

-- Take away the helper under a hero who has been freed, has died or has left.
local function release(hero)
    local entry = bound_props[hero]
    bound_props[hero] = nil
    if entry and entry.world == level_world() and Unit.alive(entry.prop) then World.destroy_unit(entry.world, entry.prop) end
end

local function anchor_index(world)
    local ok, index = pcall(function()
        local unit = World.units_by_resource(world, respawn_anchor)[1]
        return unit and Managers.state.network:level_object_id(unit)
    end)
    return ok and index or 0
end

-- This peer's hero returns. Called in place of RespawnHandler._respawn_player on this level, for the host's own
-- hero and bots and, on a guest, for the guest's hero: the same steps, with the helper where the game uses a prop.
function M.respawn_bound(state, player, profile_index, career_index, health_kit, potion, grenade, additional_items)
    for hero in pairs(bound_props) do
        if not Unit.alive(hero) then release(hero) end
    end
    local world = level_world()
    local place = respawn_places[player]
    respawn_places[player] = nil
    local position, rotation
    if place then
        position, rotation = Vector3(place[1], place[2], place[3]), Quaternion(Vector3.up(), place[4])
    else
        -- The host's word has not arrived: the back of the section this peer knows the party to be in.
        local _, _, at, yaw = respawn_place(state or {world = world})
        position, rotation = at, Quaternion(Vector3.up(), yaw)
    end
    player:set_profile_index(profile_index)
    player:set_career_index(career_index)
    local settings = Managers.state.difficulty:get_difficulty_settings().respawn
    local prop
    if Application.can_get("unit", respawn_prop) then
        prop = World.spawn_unit(world, respawn_prop, position, rotation)
        Unit.set_data(prop, "on_enter_loop_anim", respawn_pose)
        Unit.set_data(prop, "recovery_time", respawn_recovery)
    end
    local hero = player:spawn(position, rotation, false, settings.ammo_melee, settings.ammo_ranged, health_kit, potion,
        grenade, 0, additional_items, nil, prop)
    local network = Managers.state.network
    if prop then
        bound_props[hero] = {prop = prop, world = world}
        network.network_transmit:send_rpc_server("rpc_status_change_bool", NetworkLookup.statuses.ready_for_assisted_respawn,
            true, network:unit_game_object_id(hero), anchor_index(world))
    else
        -- Without the helper the hero returns on their feet, and their camera is turned back from the spectator view.
        warn("the respawn helper unit is not loaded; a hero returned unbound")
        CharacterStateHelper.change_camera_state(player, "follow")
    end
    network.network_transmit:send_rpc_server("rpc_respawn_confirmed", player:local_player_id())
end

-- Carry this peer's bound hero to another berth: the helper moves and the hero is tied to it.
-- The hero's mover goes too. While tied up the game sets only the hero's drawn position from the helper's; the mover
-- (the body's physics capsule) stays where the hero first appeared, and once freed the hero walks on from the mover.
-- Without this a hero carried to another room stood up back where they had first returned (the user, 2026-11-25: a
-- friend carried upstairs "when revived ... teleport[ed] to the main hall room").
function M.move_bound(player, x, y, z, yaw)
    local hero = player and player.player_unit
    local entry = hero and bound_props[hero]
    if not entry or entry.world ~= level_world() or not Unit.alive(entry.prop) then return false end
    local position = Vector3(x, y, z)
    Unit.set_local_position(entry.prop, 0, position)
    Unit.set_local_rotation(entry.prop, 0, Quaternion(Vector3.up(), yaw))
    World.update_unit(entry.world, entry.prop)
    local mover = Unit.alive(hero) and Unit.mover(hero)
    if mover then
        Mover.set_position(mover, position)
        Unit.set_local_position(hero, 0, position)
        POSITION_LOOKUP[hero] = Unit.world_position(hero, 0)
    end
    local navigation = player.bot_player and ScriptUnit.has_extension(hero, "ai_navigation_system")
    if navigation then navigation:teleport(position) end
    return true
end

local function known_berth(x, y, z)
    for _, berths in pairs(respawn_berths) do
        for _, spot in ipairs(berths) do
            if math.abs(x - spot[1]) < .05 and math.abs(y - spot[2]) < .05 and math.abs(z - spot[3]) < 1 then return true end
        end
    end
    return false
end

-- Host: the dead hero's slot is marked as returning and its owner is told where. The owner's game spawns the hero
-- bound (M.respawn_bound); from there the game's own status pass and rescue take over.
local function revive(state, handler, status, data, player, slot)
    local section, berth, position, yaw = respawn_place(state)
    local settings = Managers.state.difficulty:get_difficulty_settings().respawn
    data.health_state = "respawning"
    data.health_percentage = settings.health_percentage
    data.temporary_health_percentage = settings.temporary_health_percentage
    data.respawn_timer, data.respawn_unit = nil, nil
    data.helms_bound_section = section
    -- During the fight with Sauron the horn's recall is still watching for late arrivals and would try to move this
    -- hero to the middle of the hall. They have a place already.
    local tickets = state.fort_returns
    if tickets and (state.fort_stage == "boss_fighting" or state.fort_stage == "boss_defeated") then
        local ticket = tickets[player] or {slot = 1}
        ticket.arrived = true
        tickets[player] = ticket
    end
    if mod.info then
        mod:info("HD_RESPAWN epoch=%s slot=%s bot=%s section=%s berth=%d x=%.2f y=%.2f z=%.2f stage=%s",
            tostring(state.epoch), tostring(status.slot_id), tostring(status.is_bot == true), section, berth,
            position.x, position.y, position.z, tostring(state.fort_stage or state.phase))
    end
    local consumables = data.consumables or {}
    if status.peer_id == Network.peer_id() then
        respawn_places[player] = {position.x, position.y, position.z, yaw}
        handler:_respawn_player(player, status.profile_index, status.career_index, false, consumables.slot_health_kit,
            consumables.slot_potion, consumables.slot_grenade, data.additional_items)
    else
        mod:network_send("helms_respawn_place", status.peer_id, state.epoch, status.local_player_id,
            position.x, position.y, position.z, yaw, false)
        -- The game sends the party slot's number in this message and nothing reads it. A party of more than four
        -- has slot numbers the game's four-player message was never sent, so the number sent is always 1.
        local kit, potion, grenade = unpack(SpawningHelper.netpack_consumables(consumables))
        Managers.state.network.network_transmit:send_rpc("rpc_to_client_respawn_player", status.peer_id,
            status.local_player_id, status.profile_index, status.career_index, anchor_index(state.world), 1,
            kit, potion, grenade, SpawningHelper.netpack_additional_items(data.additional_items or {}))
    end
end

-- Host: a bound hero goes with the party. When the party's section changes (a retreat, the lever, the horn's
-- recall) the hero is carried to the back of the new one, so nobody is left tied up in a room that was given up.
local function follow_party(state, status, data, player, section)
    local _, berth, position, yaw = respawn_place(state)
    data.helms_bound_section = section
    if mod.info then
        mod:info("HD_RESPAWN epoch=%s slot=%s moved_to=%s berth=%d stage=%s", tostring(state.epoch),
            tostring(status.slot_id), section, berth, tostring(state.fort_stage or state.phase))
    end
    if status.peer_id == Network.peer_id() then
        M.move_bound(player, position.x, position.y, position.z, yaw)
    else
        mod:network_send("helms_respawn_place", status.peer_id, state.epoch, status.local_player_id,
            position.x, position.y, position.z, yaw, true)
    end
end

-- Host: the game's respawn clock for each dead hero, then the return. This takes the place of
-- RespawnHandler.server_update on this level (see M.install).
function M.update_respawns(state, handler, t, slots)
    handler._all_synced_checked, handler._all_synced = false, false
    if Managers.state.game_mode:is_game_mode_ended() then return end
    local section = M.respawn_section(state)
    for i = 1, #slots do
        local status = slots[i]
        local data = status.game_mode_data
        local health = data.health_state
        -- Endless counts every hero's death once (siege_endless.lua: the run's total deaths).
        if health == "dead" and not data.helms_death_counted then
            data.helms_death_counted = true
            if state.helms_endless and mod.helms_endless_died then mod.helms_endless_died() end
        elseif health ~= "dead" then
            data.helms_death_counted = nil
        end
        if health ~= "dead" then
            data.respawn_timer = nil
        elseif not data.ready_for_respawn then
            if not data.respawn_timer then
                data.respawn_timer = t + (handler._custom_game_respawn_time_override
                    or Managers.mechanism:setting("hero_respawn_time") or respawn_seconds)
            elseif data.respawn_timer < t then
                data.respawn_timer, data.ready_for_respawn = nil, true
            end
        end
        local player = status.peer_id and status.local_player_id and Managers.player:player(status.peer_id, status.local_player_id)
        if health == "dead" and data.ready_for_respawn and player then
            local body = player.player_unit
            local spawn_state = data.spawn_state
            -- The dead body is removed five seconds after the death; a spawn already asked for is left to finish.
            if not (body and Unit.alive(body)) and spawn_state ~= "spawn" and spawn_state ~= "spawning"
                    and spawn_state ~= "is_initial_spawn" and spawn_state ~= "initial_spawning"
                    and spawn_state ~= "force_respawn" and handler:_check_all_synced() then
                revive(state, handler, status, data, player, i)
            end
        elseif health == "respawn" and player and data.helms_bound_section and data.helms_bound_section ~= section
                and state.fort_stage ~= "hall_retreat" then
            -- (On the retreat to the Great Hall the party runs past the porch, so a hero bound there stays to be
            -- freed on the way in. Once a player is inside and the hall's defence starts, they are carried in.)
            follow_party(state, status, data, player, section)
        elseif health == "alive" and data.helms_bound_section then
            data.helms_bound_section = nil
        end
    end
end

-- The host's log of the horn's recall, one line per move, landing and second try (HD_RETURN), with where the host
-- sees the hero at that moment. Names go in the log only, never on screen.
local function who(player)
    local ok, name = pcall(function() return player:name() end)
    return ok and tostring(name) or "?"
end

local function report(state, event, player, ticket, unit, extra)
    if not (mod and mod.info) then return end
    local p = unit and Unit.alive(unit) and Unit.world_position(unit, 0)
    mod:info("HD_RETURN epoch=%s event=%s player=%s bot=%s slot=%s x=%s y=%s z=%s stage=%s%s", tostring(state.epoch),
        event, who(player), tostring(player.bot_player == true), tostring(ticket and ticket.slot),
        p and string.format("%.2f", p.x) or "nil", p and string.format("%.2f", p.y) or "nil",
        p and string.format("%.2f", p.z) or "nil", tostring(state.fort_stage), extra or "")
end

-- Apply the retail height override after mover separation on both host and remote owning clients.
function M.install(owner, running, current_visit)
    mod = owner
    mod:hook("RespawnHandler", "server_update", function(func, handler, dt, t, slots)
        if not running() then return func(handler, dt, t, slots) end
        local state = current_visit and current_visit()
        if not state or not state.world then return end
        local ok, reason = pcall(M.update_respawns, state, handler, t, slots)
        if not ok and state.respawn_fault ~= reason then
            state.respawn_fault = reason
            if mod.warning then mod:warning("Respawning: %s", tostring(reason)) end
        end
    end)
    mod:hook("RespawnHandler", "_respawn_player", function(func, handler, player, profile_index, career_index, prop, ...)
        if not running() then return func(handler, player, profile_index, career_index, prop, ...) end
        return M.respawn_bound(current_visit and current_visit() or nil, player, profile_index, career_index, ...)
    end)
    -- The game tells the other players which level prop a bound hero is tied to. The helper is this peer's alone, so
    -- for a hero tied to one the tie stays here; the others follow the hero's position, which is sent as always.
    mod:hook("PlayerUnitLocomotionExtension", "enable_linked_movement", function(func, locomotion, parent, node, offset)
        local entry = bound_props[locomotion.unit]
        if not entry or entry.prop ~= parent then return func(locomotion, parent, node, offset) end
        locomotion.state = "linked_movement"
        locomotion.link_data = {unit = parent, node = node, offset = Vector3Box(offset)}
    end)
    -- The game's "bound" message names a level unit; on the hero's own peer it must stay the helper. Freed, the
    -- hero is untied by the game before this is called with false, and the helper goes.
    mod:hook("GenericStatusExtension", "set_ready_for_assisted_respawn", function(func, status, ready, prop)
        local entry = bound_props[status.unit]
        if not entry then return func(status, ready, prop) end
        if ready then return func(status, ready, entry.prop) end
        func(status, ready, prop)
        release(status.unit)
    end)
    mod:hook("GenericStatusExtension", "set_falling_height", function(func, status, override, height)
        if moving_unit and status.unit == moving_unit and override == nil and height == nil then
            return func(status, true, Unit.world_position(moving_unit, 0).z)
        end
        return func(status, override, height)
    end)
    mod:hook("LocomotionSystem", "rpc_teleport_unit_to", function(func, system, channel, id, position, rotation)
        if not system.is_server and running() then
            local slot = landing_slot(hall, position)
            if not slot and not landing_slot(landings, position) then
                return func(system, channel, id, position, rotation)
            end
            local unit = system.unit_storage:unit(id)
            if unit then
                local state = slot and current_visit and current_visit()
                local arrivals = state and state.fort_landings_received
                if not arrivals or arrivals[unit] ~= slot then
                    local ok = attempt_teleport(unit, func, system, channel, id, position, rotation)
                    if not ok or not state then return end
                    if Vector3.distance_squared(Unit.world_position(unit, 0), position) > 1 then return end
                    arrivals = arrivals or {}
                    state.fort_landings_received = arrivals
                    arrivals[unit] = slot
                end
                local player = Managers.player:local_player()
                if state.epoch and player and player.player_unit == unit then
                    mod:network_send("helms_fort_arrived", Managers.state.network.network_transmit.server_peer_id,
                        state.epoch, id, slot)
                end
                return
            end
        end
        return func(system, channel, id, position, rotation)
    end)
    if current_visit then
        -- A guest is told where its hero returns, or that its bound hero is carried to another berth.
        mod:network_register("helms_respawn_place", function(sender, epoch, local_player_id, x, y, z, yaw, moving)
            local network = Managers.state.network
            local state = running() and current_visit()
            if not state or not network or network.is_server or sender ~= network.network_transmit.server_peer_id
                    or state.epoch ~= epoch or type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number"
                    or type(yaw) ~= "number" or not known_berth(x, y, z) then return end
            local player = Managers.player:local_player(local_player_id)
            if not player then return end
            -- The place can land after the game's own return message (they travel separately), when this peer has
            -- already tied its hero at its own guess: the hero is then carried to the host's place.
            if not M.move_bound(player, x, y, z, yaw) and not moving then respawn_places[player] = {x, y, z, yaw} end
        end)
        mod:network_register("helms_fort_arrived", function(sender, epoch, id, slot)
            local state = running() and current_visit()
            if not state or not state.fort_returns or state.epoch ~= epoch or not Managers.state.network.is_server then return end
            local owner_player = Managers.player:player_from_peer_id(sender)
            local ticket = owner_player and state.fort_returns[owner_player]
            if not ticket then return end
            local after = string.format(" after=%.1f", Managers.time:time("game") - (state.fort_hall_started or 0))
            if ticket.sent and ticket.slot == slot and ticket.unit == owner_player.player_unit
                    and ticket.id == id then
                if not ticket.arrived then report(state, "landed", owner_player, ticket, ticket.unit, after) end
                ticket.arrived = true
            elseif not ticket.arrived then
                report(state, "landing_ignored", owner_player, ticket, owner_player.player_unit,
                    string.format("%s reported_slot=%s", after, tostring(slot)))
            end
        end)
    end
end

-- Move the player with the native fall-height callback scoped to the final, separated mover position.
function M.teleport_player(unit,locomotion,position,rotation)
    return attempt_teleport(unit,locomotion.teleport_to,locomotion,position,rotation)
end

-- Move the host's mover, replicate to owners and husks, and reposition a bot's nav agent.
-- Where the lever puts the party: the rear courtyard, or an Endless arena's own places (state.helms_landing_points).
local deploy_points = landings
local function move_defender(player, unit, slot, network, returning)
    if not unit or not ALIVE[unit] or not HEALTH_ALIVE[unit] or not Unit.mover(unit) then return false end
    local id = network:unit_game_object_id(unit)
    local locomotion = ScriptUnit.has_extension(unit, "locomotion_system")
    local navigation = player.bot_player and ScriptUnit.has_extension(unit, "ai_navigation_system")
    if not id or not locomotion or (player.bot_player and not navigation) then return false end

    local point = (returning and hall or deploy_points)[slot]
    local position = Vector3(point[1], point[2], point[3])
    local facing = Quaternion(Vector3.up(), math.rad(returning and 0 or 2))
    local moved = M.teleport_player(unit,locomotion,position,facing)
    if not moved and Vector3.distance_squared(Unit.world_position(unit, 0), position) > 1 then return not returning end
    if navigation then navigation:teleport(position) end
    network.network_transmit:send_rpc_clients("rpc_teleport_unit_to", id, position, facing)
    return true
end

-- A hero tied up waiting for a teammate to free them (the game's assisted respawn).
local function bound(unit)
    local status = ScriptUnit.has_extension(unit, "status_system")
    return status and status.is_ready_for_assisted_respawn and status:is_ready_for_assisted_respawn() and true or false
end

-- A hero whose game said they had landed in the Great Hall but who is still up the Horn Tower is moved again. The
-- user, 2026-11-27, after a five-player game in which one player had dropped out earlier: "after the horn it didnt
-- teleport sienna down after blowing the horn". The host's log showed every hero reported as landed 4.4 s after the
-- recall, yet Sauron went up to the upper floor 50 s into the fight after a hero still coming down, and that
-- Battle Wizard first fired 2 min in. A guest's game reports the landing from where its hero stood the frame before
-- the move, and nothing looked again; what put the hero back on the tower is not in the host's log (one candidate:
-- the game's own leap, such as Fire Walk, ends by jumping the hero to the spot it was aimed at).
-- So for `recheck_seconds` after the recall the host watches the heroes it counted as landed. One seen inside the
-- tower (the circle round its stair, above the upper floor) for `recheck_hold` seconds is moved again, at most
-- `recheck_tries` times. Nobody walking back from the hall reaches the tower's stair that soon (about 75 m). The
-- move goes to the next of the four hall spots: a guest's game passes over a repeat of the spot it has already
-- reported landing on (the rpc_teleport_unit_to hook in M.install), so the same spot would not move them.
local horn_tower = {x = -30.8, y = -56.9, radius = 6.5, low = 29}
local recheck_seconds, recheck_hold, recheck_tries = 20, 1, 4

local function left_behind(state, player, unit, ticket, now)
    local started = state.fort_hall_started
    if not started or now > started + recheck_seconds or (ticket.rechecks or 0) >= recheck_tries or bound(unit) then
        ticket.behind_since = nil
        return
    end
    local p = Unit.world_position(unit, 0)
    if p.z < horn_tower.low or (p.x - horn_tower.x)^2 + (p.y - horn_tower.y)^2 >= horn_tower.radius^2 then
        ticket.behind_since = nil
        return
    end
    ticket.behind_since = ticket.behind_since or now
    if now - ticket.behind_since < recheck_hold then return end
    local from = ticket.slot
    ticket.slot = ticket.slot % #hall + 1
    ticket.rechecks = (ticket.rechecks or 0) + 1
    ticket.arrived, ticket.sent, ticket.id, ticket.behind_since = nil, nil, nil, nil
    report(state, "left_behind", player, ticket, unit, string.format(" from_slot=%d try=%d after=%.1f", from,
        ticket.rechecks, now - started))
end

-- Collect the live party in one host update and retain berths for loading or respawning members. There are four
-- berths; a party of more than four (mods that raise the player limit) shares them, the emptiest first, instead of
-- leaving the fifth hero and later ones behind on the tower.
-- A tied-up hero is not moved: the respawn carried them to the back of the Great Hall when the horn sounded, and the
-- tie holds them there, so a move never lands (2026-11-24: two guests tied up when the horn was blown were sent the
-- move every 2 s for the rest of the fight). They count as arrived where they are, and a freed hero stays where freed.
function M.return_party(state, network)
    if not network.is_server or not state.epoch then return false end
    local now = Managers.time:time("game")
    if state.fort_return_poll and now < state.fort_return_poll then return false end
    state.fort_return_poll = now + .2
    if not state.fort_returns then
        state.fort_returns = {}
        Managers.state.game_mode:teleport_despawned_players(Vector3(unpack(hall[1])))
    end
    local tickets = state.fort_returns
    local present, occupied = {}, {}
    for _, player in pairs(Managers.player:human_and_bot_players()) do present[player] = true end
    for player, ticket in pairs(tickets) do
        if present[player] then occupied[ticket.slot] = (occupied[ticket.slot] or 0) + 1 else tickets[player] = nil end
    end
    local complete, living = true, 0
    for player in pairs(present) do
        if not tickets[player] then
            local berth = 1
            for slot = 2, #hall do
                if (occupied[slot] or 0) < (occupied[berth] or 0) then berth = slot end
            end
            occupied[berth], tickets[player] = (occupied[berth] or 0) + 1, {slot = berth}
        end
        local ticket, unit = tickets[player], player.player_unit
        local living_unit = ticket and unit and ALIVE[unit] and HEALTH_ALIVE[unit]
        if living_unit then
            living = living + 1
            if ticket.unit ~= unit and (not ticket.arrived or state.fort_stage == "returning") then
                ticket.unit, ticket.id, ticket.sent, ticket.arrived = unit, nil, nil, nil
            end
            if not ticket.arrived and ticket.unit == unit and bound(unit) then ticket.arrived = true end
            if ticket.arrived and ticket.unit == unit then left_behind(state, player, unit, ticket, now) end
        end
        if living_unit and not ticket.arrived then
            ticket.id = network:unit_game_object_id(unit)
            if not ticket.sent then
                ticket.sent = now
                if not ticket.reported then report(state, "sent", player, ticket, unit) end
                local ok, moved = pcall(move_defender, player, unit, ticket.slot, network, true)
                if ok and moved then
                    ticket.reported = true
                    if player.bot_player or player == Managers.player:local_player() then
                        ticket.arrived = true
                        -- (Moved on this peer: the position would still read the one before the move this frame.)
                        report(state, "landed", player, ticket, nil, " after=0.0 here=true")
                    end
                else
                    ticket.sent = nil
                    if not ok then warn(moved) end
                end
            elseif ticket.id and now - ticket.sent >= 2 then
                ticket.sent = now
                report(state, "resent", player, ticket, unit)
                local position = Vector3(unpack(hall[ticket.slot]))
                network.network_transmit:send_rpc_clients("rpc_teleport_unit_to", ticket.id, position,
                    Quaternion.identity())
            end
            if not ticket.arrived then complete = false end
        end
    end
    return complete and living > 0
end

-- Catch a new party member who receives an original armory start while the Great Hall is locked.
local function collect_armory_arrivals(state, pending, roster)
    local now = Managers.time:time("game")
    if now < (state.armory_arrival_check or 0) then return end
    state.armory_arrival_check = now + .35
    for id, player in pairs(roster) do
        local unit = player.player_unit
        if not pending[id] and unit and ALIVE[unit] and HEALTH_ALIVE[unit] then
            local p = Unit.world_position(unit, 0)
            if p.x > -81 and p.x < -73 and p.y > -108 and p.y < -103 and math.abs(p.z-18.85) < 1 then
                state.next_guest_landing = (state.next_guest_landing or 0) % #(state.helms_landing_points or landings) + 1
                pending[id] = {player=player, unit=unit, slot=state.next_guest_landing}
            end
        end
    end
end

-- A hero who has left the floor is put back. A player fell out of the map "defending outside the hall ... jumping
-- up and down" (2026-11-21); the survey in work/map-fall-rescue/survey found one place there where the collision
-- lets a body through to nothing (the corner where the east wall of the terrace meets the Great Hall's front wall,
-- about (-49.1, -61.3, 18.8): the drawn wall is 0.35 m longer than its collision) and cannot rule out others, so
-- this does not depend on the place. The host follows every living hero. While a hero stands on the navigation
-- mesh the place is remembered, a new one every `rescue_age` seconds. A hero is put back on the one before the last
-- when either (a) they are below every floor of the map, or (b) they have dropped more than `rescue_drop` metres
-- under that place and, on two looks in a row, there is nothing solid anywhere beneath them. Jumps, ledges,
-- ladders, the drops inside the map (the wall walks, the terrace's open corner) and bound or hanging heroes are
-- left alone: all of those have ground beneath. The move is the one the lever uses (teleport on the host, the
-- game's own message to the owner), so no fall damage is taken. Each rescue is logged as HD_FALL.
local rescue_floor = -14          -- the lowest floor is the field's mud at about -7.6
local rescue_drop, rescue_age, rescue_every = 1.5, 1.0, .2
local rescue_reach = 80           -- metres searched for anything solid beneath a falling hero
local rescue_marks = setmetatable({}, {__mode = "k"}) -- hero unit -> {recent = place, older = place, misses}
local rescue_next = 0

local function solid_beneath(world, p)
    local hit = PhysicsWorld.immediate_raycast(World.physics_world(world), Vector3(p.x, p.y, p.z + .4), Vector3(0, 0, -1),
        rescue_reach, "closest", "collision_filter", "filter_player_ray_projectile_static_only")
    return hit and true or false
end

local function rescue_place(state, mark, now)
    local place = mark.older or mark.recent
    if place then return Vector3(place[1], place[2], place[3] + .05) end
    local berth = respawn_berths[M.respawn_section(state)][1]
    return seat(state.world, berth)
end

function M.rescue_fallen(state, network, now)
    -- The game's clock starts again with every mission; a time left over from the last one must not hold this up.
    if now < rescue_next and rescue_next - now <= rescue_every then return end
    rescue_next = now + rescue_every
    local conflict = Managers.state.conflict
    local nav = conflict and conflict.nav_world
    if not nav or not GwNavQueries or not Managers.player.human_and_bot_players then return end
    for _, player in pairs(Managers.player:human_and_bot_players()) do
        local unit = player.player_unit
        local status = unit and ALIVE[unit] and HEALTH_ALIVE[unit] and ScriptUnit.has_extension(unit, "status_system")
        local bound = status and status.is_ready_for_assisted_respawn and status:is_ready_for_assisted_respawn()
        if status and not bound and not bound_props[unit] then
            local p = Unit.world_position(unit, 0)
            local mark = rescue_marks[unit]
            if not mark then
                mark = {misses = 0}
                rescue_marks[unit] = mark
            end
            local on_mesh, z = GwNavQueries.triangle_from_position(nav, p, .5, .9)
            if on_mesh and math.abs(z - p.z) <= .6 then
                if not mark.recent or now - mark.recent[4] >= rescue_age then
                    mark.older, mark.recent = mark.recent, {p.x, p.y, math.max(z, p.z), now}
                end
                mark.misses = 0
            else
                local last = mark.recent
                local lost = p.z < rescue_floor
                if not lost and last and last[3] - p.z > rescue_drop then
                    mark.misses = solid_beneath(state.world, p) and 0 or mark.misses + 1
                    lost = mark.misses >= 2
                elseif not lost then
                    mark.misses = 0
                end
                if lost then
                    local position = rescue_place(state, mark, now)
                    local id = network:unit_game_object_id(unit)
                    local locomotion = ScriptUnit.has_extension(unit, "locomotion_system")
                    if id and locomotion then
                        local facing = Unit.local_rotation(unit, 0)
                        POSITION_LOOKUP[unit] = Unit.world_position(unit, 0)
                        if locomotion.teleport_to then M.teleport_player(unit, locomotion, position, facing) end
                        local navigation = player.bot_player and ScriptUnit.has_extension(unit, "ai_navigation_system")
                        if navigation then navigation:teleport(position) end
                        network.network_transmit:send_rpc_clients("rpc_teleport_unit_to", id, position, facing)
                        if mod and mod.info then
                            mod:info("HD_FALL epoch=%s bot=%s from x=%.2f y=%.2f z=%.2f to x=%.2f y=%.2f z=%.2f stage=%s",
                                tostring(state.epoch), tostring(player.bot_player == true), p.x, p.y, p.z,
                                position.x, position.y, position.z, tostring(state.fort_stage or state.phase))
                        end
                    end
                    mark.misses = 0
                    mark.recent = {position.x, position.y, position.z, now}
                    mark.older = mark.recent
                end
            end
        end
    end
end

-- Endless: a hero outside the arena is put back (the user, 2026-11-29: "make it so people cant leave the area you know
-- like through the fron gate or teleporting off or hjumping off"). The ways out on foot are closed by the ring of fire
-- (siege_endless.lua); this catches the rest: a jump off the wall or the gate's top, a career skill's leap or blink.
-- The host follows every living hero who is not bound: while one stands on the walking mesh inside the arena the place
-- is remembered, a new one every second, and one seen outside for `outside_wait` seconds is put back on the place
-- before the last (else on the arena's own), with the move the fall rescue uses, so no fall damage is taken. A hero
-- held by an enemy (dragged, pounced, grabbed) is left until let go. Each move is logged as HD_ARENA.
local outside_wait, outside_every = .3, .25
local arena_marks = setmetatable({}, {__mode = "k"})
local arena_next = 0
local seized_checks = {"is_grabbed_by_pack_master", "is_pounced_down", "is_grabbed_by_corruptor", "is_hanging_from_hook",
    "is_in_vortex", "is_grabbed_by_chaos_spawn", "is_grabbed_by_tentacle", "is_overpowered"}
local function seized(status)
    for _, name in ipairs(seized_checks) do
        local check = status[name]
        if check then
            local ok, held = pcall(check, status)
            if ok and held then return true end
        end
    end
    return false
end

function M.keep_inside(state, network, now)
    local inside, home = mod.helms_endless_inside, mod.helms_endless_home and mod.helms_endless_home(state)
    if not state.helms_endless or not inside or not home then return end
    if now < arena_next and arena_next - now <= outside_every then return end
    arena_next = now + outside_every
    local conflict = Managers.state.conflict
    local nav = conflict and conflict.nav_world
    if not nav or not GwNavQueries then return end
    for _, player in pairs(Managers.player:human_and_bot_players()) do
        local unit = player.player_unit
        local status = unit and ALIVE[unit] and HEALTH_ALIVE[unit] and ScriptUnit.has_extension(unit, "status_system")
        local bound = status and status.is_ready_for_assisted_respawn and status:is_ready_for_assisted_respawn()
        if status and not bound and not bound_props[unit] then
            local p = Unit.world_position(unit, 0)
            local mark = arena_marks[unit]
            if not mark then
                mark = {}
                arena_marks[unit] = mark
            end
            local within, wait = inside(state, p)
            if within then
                mark.out_since = nil
                local on_mesh, z = GwNavQueries.triangle_from_position(nav, p, .5, .9)
                if on_mesh and math.abs(z - p.z) <= .6 and (not mark.recent or now - mark.recent[4] >= 1) then
                    mark.older, mark.recent = mark.recent, {p.x, p.y, math.max(z, p.z), now}
                end
            elseif not seized(status) then
                mark.out_since = mark.out_since or now
                if now - mark.out_since >= (wait or outside_wait) then
                    local place = mark.older or mark.recent
                    local position
                    if place then
                        position = Vector3(place[1], place[2], place[3] + .05)
                    else
                        state.endless_home_turn = (state.endless_home_turn or 0) % #home + 1
                        position = seat(state.world, home[state.endless_home_turn])
                    end
                    local id = network:unit_game_object_id(unit)
                    local locomotion = ScriptUnit.has_extension(unit, "locomotion_system")
                    if id and locomotion then
                        local facing = Unit.local_rotation(unit, 0)
                        if locomotion.teleport_to then M.teleport_player(unit, locomotion, position, facing) end
                        local navigation = player.bot_player and ScriptUnit.has_extension(unit, "ai_navigation_system")
                        if navigation then navigation:teleport(position) end
                        network.network_transmit:send_rpc_clients("rpc_teleport_unit_to", id, position, facing)
                        if not player.bot_player then
                            local text = "The fire turns you back. Stay inside the arena."
                            if player == Managers.player:local_player() then mod:echo(text)
                            elseif player.peer_id then mod:network_send("helms_endless_note", player.peer_id, state.epoch, text) end
                        end
                        if mod.info then
                            mod:info("HD_ARENA epoch=%s bot=%s from x=%.2f y=%.2f z=%.2f to x=%.2f y=%.2f z=%.2f arena=%s",
                                tostring(state.epoch), tostring(player.bot_player == true), p.x, p.y, p.z,
                                position.x, position.y, position.z, tostring(state.helms_endless))
                        end
                    end
                    mark.out_since = nil
                    mark.recent = {position.x, position.y, position.z, now}
                    mark.older = mark.recent
                end
            end
        end
    end
end

-- Finish outdoor deployment while retaining the native starting room for new missions.
function M.update(state, network, exterior)
    if not network.is_server then return end
    local saved, reason = pcall(M.rescue_fallen, state, network, Managers.time:time("game"))
    if not saved and state.rescue_fault ~= reason then
        state.rescue_fault = reason
        warn(reason)
    end
    deploy_points = state.helms_landing_points or landings
    local pending = state.wall_deployment_pending
    if not pending and (not exterior or Managers.time:time("game") < (state.armory_arrival_check or 0)) then return end
    if state.wall_at and not exterior then
        state.wall_deployment_pending = nil
        return
    end
    local roster = Managers.player:human_and_bot_players()
    pending = pending or {}
    if exterior then collect_armory_arrivals(state, pending, roster) end
    state.wall_deployment_pending = pending
    for id, ticket in pairs(pending) do
        local player = roster[id]
        if player ~= ticket.player or (ticket.unit and player.player_unit ~= ticket.unit) then
            pending[id] = nil
        else
            ticket.unit = player.player_unit
            local ok, finished = pcall(move_defender, player, ticket.unit, ticket.slot, network)
            if not ok or finished then pending[id] = nil end
            if not ok then warn(finished) end
        end
    end
    if not next(pending) then state.wall_deployment_pending = nil end
end

-- Give each defender a spot on the rear courtyard mud facing the wall stairs. A party of more than four shares the
-- four spots in turn, so nobody is left in the armory when the lever is pulled.
function M.start(state, network)
    if state.wall_deployment_started or not network.is_server then return end
    state.wall_deployment_started = true
    local pending = {}
    local slot = 0
    local points = state.helms_landing_points or landings
    for id, player in pairs(Managers.player:human_and_bot_players()) do
        slot = slot % #points + 1
        pending[id] = {player = player, unit = player.player_unit, slot = slot}
    end
    state.wall_deployment_pending = pending
    M.update(state, network)
end

return M
