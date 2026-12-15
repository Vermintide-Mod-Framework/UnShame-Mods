local M = {}
local IDLE, MARCHING, CRYING, ATTACKING = 0, 1, 2, 3
local PHASE_NAMES = {[IDLE] = "idle", [MARCHING] = "marching", [CRYING] = "war_cry", [ATTACKING] = "attacking"}
local BANK = "wwise/the_last_stronghold/helms_deep_siege"
local HORDE = "enemy_horde_stinger"
local WAYPOINT = "units/hub_elements/objective_unit"
local CRY_SECONDS = 7.5
local AUDIO_GRACE_SECONDS = .5
local mod, running, lever, breaches, army, navigation, state
local ready_door, deployment, fortress, fort_doors, objectives, finale, balrog, preview_approach, endless
local march_enabled
local relink_due, relink_wait = false, 0
-- A guest's questions to the host slow down while nothing answers them (2026-11-25: a friend whose game could not get
-- anything through to the host had 541 mod messages queued after 78 s, then his game's queue overflowed and it
-- crashed; all that time this map's guest had been saying hello every second and re-linking every 3 s). Each
-- unanswered hello doubles the wait before the next, up to HELLO_CAP; an answer brings back the usual pace (1 s before
-- the first answer, 5 s after it). Re-linking on silence slows the same way, from 3 s of silence before the first
-- answer or 12 s after it, up to RELINK_CAP; a removed player still re-links at once.
local HELLO_FIRST, HELLO_KEEP, HELLO_CAP = 1, 5, 10
local RELINK_FIRST, RELINK_KEEP, RELINK_CAP = 3, 12, 60

local function alive_player(player)
    local unit = player and not player.bot_player and player.player_unit
    return unit and ALIVE[unit] and HEALTH_ALIVE[unit] and unit
end

local function in_reach(unit)
    if not unit or not ALIVE[unit] or not HEALTH_ALIVE[unit] then return false end
    local feet = Unit.world_position(unit, 0)
    local grip = lever.target()
    return feet.y < grip.y + .12 and math.abs(feet.z - 18.90) < .85
        and Vector3.distance(feet, grip) <= 2.60
end

local function aiming(unit)
    if not state or not state.world or not state.epoch or state.phase ~= IDLE
            or not state.lever_ready or not in_reach(unit) then return false end
    local interact = ScriptUnit.has_extension(unit, "interactor_system")
    local view = ScriptUnit.has_extension(unit, "first_person_system")
    if not view or not interact or interact:is_interacting() or interact:can_interact() then return false end
    local direction = lever.target() - view:current_position()
    return Vector3.dot(Quaternion.forward(view:current_rotation()), Vector3.normalize(direction)) > .80
end

-- Feed the established horn HUD hook so the bound use key works at either location.
function M.interaction_text(unit, channeling)
    if running() and not channeling and aiming(unit) then
        return "lotr_siege_lever_title", "lotr_siege_lever_pull", "interact"
    end
end

-- Place the voices at head height over the five northern arrival spawns in the source map.
local function arrival_position()
    return Vector3(6.836, 50.155, -4.02)
end

-- Measure the path to the fixed army and the roof over the listener only after the listener moves.
local function sample_chant_shelter(listener)
    local physics = World.physics_world(state.world)
    local path = arrival_position() - listener
    local distance = Vector3.length(path)
    local filter = "filter_player_ray_projectile_static_only"
    local blocked = distance > 1 and PhysicsWorld.immediate_raycast(physics, listener, Vector3.normalize(path),
        distance - .5, "any", "collision_filter", filter)
    local roof = PhysicsWorld.immediate_raycast(physics, listener, Vector3.up(), 12, "any", "collision_filter", filter)
    if roof and blocked then return 1 end
    if roof then return .42 end
    return blocked and .34 or 0
end

-- Follow only this listener's moving exposure and ease the private Wwise filter across doorways.
local function update_chant_acoustics()
    local mix = state.chant_mix
    if not mix then return end
    if state.phase ~= MARCHING then
        state.chant_mix = nil
        return
    end
    local now = Application.time_since_launch()
    if now < mix.next_update then return end
    mix.next_update = now + .05
    local world = Managers.world:wwise_world(state.world)
    local player = Managers.player:local_player()
    local camera = Managers.state.camera
    if not player or not player.viewport_name or not camera or not camera:has_viewport(player.viewport_name) then return end
    if now >= mix.next_sample then
        mix.next_sample = now + .24
        local listener = Matrix4x4.translation(camera:listener_pose(player.viewport_name))
        local x,y,z = listener.x,listener.y,listener.z
        if not mix.x or (x-mix.x)^2 + (y-mix.y)^2 + (z-mix.z)^2 >= .25 then
            mix.target = sample_chant_shelter(listener)
            mix.x,mix.y,mix.z = x,y,z
        end
    end
    if mix.target ~= nil then
        local first = mix.value == nil
        local blend = 1 - math.exp(-(now - mix.last_update) / .55)
        mix.value = first and mix.target or mix.value + (mix.target - mix.value) * blend
        if first or math.abs(mix.sent - mix.value) >= .003 then
            WwiseWorld.set_source_parameter(world, mix.source, "lotr_helms_deep_chant_shelter", mix.value)
            mix.sent = mix.value
        end
    end
    mix.last_update = now
end

-- Sample the retail outdoor reverb send on the automatic Wwise object already owned by the playing chant.
local function attach_chant_acoustics(source)
    local entity = Managers.state.entity
    local environment = entity and entity:system("sound_environment_system")
    local now = Application.time_since_launch()
    state.chant_mix = {source = source, next_update = now, next_sample = now, last_update = now}
    if environment then environment:set_source_environment(source, arrival_position()) end
end

local function post_event(event)
    if event ~= HORDE and not state.bank then
        Wwise.load_bank(BANK)
        state.bank = true
    end
    local id, source = WwiseWorld.trigger_event(Managers.world:wwise_world(state.world), event, arrival_position())
    if event == "lotr_siege_march" and id and id ~= 0 and source and source ~= 0 then
        local ok, reason = pcall(attach_chant_acoustics, source)
        if not ok and mod.warning then mod:warning("Siege chant environment unavailable: %s", tostring(reason)) end
    end
    return id
end

-- Keep a peer's audio-device failure local while its authoritative phase still reaches the party.
local function play(event)
    local ok, id = pcall(post_event, event)
    if ok and id and id ~= 0 then return id end
    if mod.warning then mod:warning("Siege audio could not play %s: %s", event, tostring(id)) end
end

local function sound_is_playing(id)
    if not id then return false end
    local ok, playing = pcall(function()
        return WwiseWorld.is_playing(Managers.world:wwise_world(state.world), id)
    end)
    return ok and playing
end

local function stop_sound(id)
    if id then pcall(function() WwiseWorld.stop_event(Managers.world:wwise_world(state.world), id) end) end
end

-- Let the complete local yell play, with a bounded fallback for an unresponsive device.
local function cry_finished()
    local elapsed = Application.time_since_launch() - state.cry_ends_at
    return elapsed >= 0 and (elapsed >= AUDIO_GRACE_SECONDS or not sound_is_playing(state.cry_id))
end

-- Post the game's incoming Skaven horde once when both host and local playback are ready.
local function finish_attack_audio()
    if state.horde_pending and (not state.cry_ends_at or cry_finished()) then
        state.horde_pending = nil
        state.horde_id = play(HORDE)
    end
end

-- Spawn the same networked mission marker that VT2 uses at an active end zone.
local function show_waypoint(position)
    if not position or state.waypoint and Unit.alive(state.waypoint) then return end
    local spawner = Managers.state.unit_spawner
    if not spawner or spawner.world ~= state.world or not spawner.game_session
            or not Application.can_get("unit", WAYPOINT) then return end
    local marker = spawner:spawn_network_unit(WAYPOINT, "objective_unit", nil, position)
    state.waypoint = marker
    ScriptUnit.extension(marker, "tutorial_system"):set_active(true)
end

-- Hide the objective on every peer before the host retires the marker from its level.
local function remove_waypoint()
    local marker = state.waypoint
    state.waypoint = nil
    if not marker then return end
    local spawner = Managers.state and Managers.state.unit_spawner
    if spawner and spawner.world == state.world and spawner.game_session and Managers.world
            and Managers.world:has_world("level_world") and Managers.world:world("level_world") == state.world
            and Unit.alive(marker) then
        ScriptUnit.extension(marker, "tutorial_system"):set_active(false)
        spawner:mark_for_deletion(marker)
    end
end

-- Host: nothing may be left to attack the party on its walk out to the field. The army's spawners were shut down
-- when the horn recalled the party; this shuts them again in case, and once a second removes any enemy that is
-- still alive, through the director that owns it (the same release siege_army.lua uses for stragglers).
local function clear_enemies(now)
    if now < (state.exit_sweep_at or 0) then return end
    state.exit_sweep_at = now + 1
    army.finish(state)
    local director, spawner = Managers.state.conflict, Managers.state.unit_spawner
    if not director or not director.spawned_enemies or not spawner or spawner.world ~= state.world
            or not spawner.game_session then return end
    local doomed = {}
    for _, unit in ipairs(director:spawned_enemies()) do
        local bb = HEALTH_ALIVE[unit] and Unit.alive(unit) and BLACKBOARDS[unit]
        if bb and not bb.about_to_be_destroyed and director._all_spawned_units_lookup[unit] then
            doomed[#doomed + 1] = unit
        end
    end
    for _, unit in ipairs(doomed) do director:destroy_unit(unit, BLACKBOARDS[unit], "deactivate_area") end
    if #doomed > 0 and mod.info then
        mod:info("HD_EXIT epoch=%s removed_enemies=%d", tostring(state.epoch), #doomed)
    end
end

-- Restore physical leaves on every peer and pair the host's navigation with the same door state.
local function apply_doors(network,live)
    local stage = state.fort_stage
    local hall_open = fortress.hall_open(stage)
    local breached = stage == "boss_fighting" or stage == "boss_defeated"
    local hall_ready = ready_door.set_closed(state.world, not hall_open, breached, live and stage == "boss_fighting")
    -- Endless's keep arena opens the castle's doors as far as the Horn Room (siege_endless.lua ARENAS.keep.doors).
    local arena = state.helms_endless and endless.arenas[state.helms_endless]
    local gates_ready = fort_doors.update(state.world, arena and stage and arena.doors or stage, state.phase ~= IDLE)
    if network.is_server then
        navigation.update(state.wall_at ~= nil, state.gate_at ~= nil, hall_open)
    end
    state.fort_doors_ready = hall_ready and gates_ready
end

-- Present a stage once per visit and play the full tower horn only for defenders already present.
local function receive_stage(stage, live, network, age)
    local now=Managers.time:time("game")
    if not fortress.is_newer(state.fort_stage, stage) then
        if stage == state.fort_stage then fortress.sync_horn_age(state,stage,now,age) end
        return
    end
    if not network.is_server and stage=="boss_fighting" and (state.fort_stage=="boss_ready" or state.fort_stage=="hall_horn") then
        if live then state.sauron_live_reveal=true end
        if (live or state.fort_wait_for_local_arrival) and not state.sauron_stage_wait then state.sauron_stage_wait=now+2.5 end
        if state.fort_wait_for_local_arrival then return end
        if state.sauron_intro_generation and finale.waiting_for_reveal(state,now) then return end
        if state.sauron_stage_wait and now<state.sauron_stage_wait and not state.sauron_intro_generation then return end
        live=live or state.sauron_live_reveal
    end
    if stage=="boss_fighting" or stage=="boss_defeated" then state.sauron_stage_wait,state.sauron_live_reveal=nil,nil end
    if stage=="boss_defeated" and state.fort_wait_for_local_arrival then
        state.fort_wait_for_local_arrival,state.sauron_hold_for_arrival,state.sauron_voice_pending=nil,nil,nil
        state.sauron_reveal_at=now
    end
    local previous = state.fort_stage
    fortress.enter(state, stage, now)
    if not network.is_server and state.helms_challenge then
        state.helms_challenge_key, state.helms_challenge_objective = nil, nil
        state.sync_in = math.min(state.sync_in or 0, .25)
    end
    fortress.sync_horn_age(state,stage,now,age)
    if network.is_server then remove_waypoint() end
    -- The horn's enemies fight on while it sounds and leave as the screen goes black (siege_army.lua M.update; the user,
    -- 2026-11-24: "once horn is blown they still try attacking and only go away once fade to black fo rnew sections").
    if stage ~= "returning" and (stage == "hall_horn" or previous == "returning") then army.finish(state) end
    apply_doors(network,live)
    if not state.helms_endless then mod:echo(objectives.announcement(stage)) end
    if stage == "returning" and live then
        mod.helms_fort_horn_sound(state.world, false)
    elseif stage == "hall_horn" then
        if network.is_server and deployment.return_party(state,network) then state.fort_party_arrived_at=now end
        fortress.update_arrival(state,network,now)
    end
end

-- Serialize progression on the host before distributing a stage to the rest of the party.
local function broadcast_stage(stage, network)
    receive_stage(stage, true, network)
    mod:network_send("helms_fort_stage", "others", state.epoch, stage)
end

-- Keep polling for late or respawned party members after the horn has moved the first group.
local function return_party()
    return deployment.return_party(state, Managers.state.network)
end

-- Read the charge clock from pausable game time, including the host's final result after combat ends.
local function elapsed_at(now)
    if state.timer_final ~= nil then return state.timer_final end
    if state.timer_started_at then return math.max(state.timer_floor or 0, now - state.timer_started_at) end
end

-- Translate an authoritative age into this peer's game clock without rewinding a running display.
local function receive_clock(age, finished)
    if state.phase ~= ATTACKING or state.timer_final ~= nil or type(finished) ~= "boolean"
            or type(age) ~= "number" or not (age >= 0 and age < math.huge) then return end
    if finished then
        state.timer_final = age
    elseif age > (state.timer_sample or -1) then
        local now = Managers.time:time("game")
        state.timer_floor = elapsed_at(now)
        state.timer_started_at, state.timer_sample = now - age, age
    end
end

-- Restore the ongoing chant for late arrivals while reserving the finite cry for the live attack cue.
local function advance(phase, live)
    if phase <= state.phase then return end
    local previous = state.phase
    state.phase = phase
    if live and phase == ATTACKING and not state.timer_started_at then
        state.timer_started_at = Managers.time:time("game")
    end
    if previous == IDLE then
        remove_waypoint()
    end
    if not lever.pull(state.world, not live or phase ~= MARCHING) then state.restore_lever = true end
    if phase == MARCHING and march_enabled then
        state.march_id = play("lotr_siege_march")
    elseif live and phase == CRYING then
        state.cry_ends_at = Application.time_since_launch() + CRY_SECONDS
        state.cry_id = play("lotr_siege_orc_cry")
        if not state.cry_id then stop_sound(state.march_id) end
    elseif march_enabled and previous == MARCHING and phase >= CRYING and state.march_id then
        if not play("lotr_siege_march_stop") then stop_sound(state.march_id) end
    end
    if phase == ATTACKING and previous == CRYING and (live or state.cry_ends_at) then
        state.horde_pending = true
        finish_attack_audio()
    end
end

local function broadcast(phase)
    advance(phase, true)
    mod:network_send("helms_siege_phase", "others", state.epoch, phase)
end

-- The horn waits for the whole party (the user, 2026-11-24: "all players must be at the top of the horn in order to blow
-- that are alive of course if one is dead or hog tied they dont need to be there and bots will teleport to the player at
-- the top and if they are dead its still fine to blow", then "Make sure when eople play a soloo run or duo run wiht no
-- bots the game knows it so they can play the horn"). It sounds only once every human player in the game whose hero is
-- still standing is at its top. A hero who is dead, or bound waiting to be freed (the game's hogtie), does not count,
-- nor a player who has left, so alone, or two with no bots, it is just whoever is playing; a hero knocked down counts
-- (alive). Bots never hold it up: while a player stands at the top every bot still standing is set down there beside
-- them (looked at each second, so one that wanders off is brought back); a dead or bound bot, or one held by an enemy,
-- is left where it is. Until everyone is up, a press of the horn tells every player the rule, with no names (the user:
-- "dont say waiting for(player) just say all party must be together to blow horn or osmehting liike that so people get
-- it right away"); the host's log names who was missing.
-- The top: the walk round the horn's pipe and the last steps up to it (installed walking mesh: floor at 71.93, x -34.2
-- to -27.3, y -60.4 to -53.4).
local HORN_TOP = {x = -30.8, y = -56.9, radius = 6, floor = 71.93, rise = 2.5}
-- Where bots are set down: four places on that walk, away from the horn's mouth on its west side.
local HORN_BOT_SPOTS = {{-31.0, -54.5}, {-29.5, -54.5}, {-28.75, -56.0}, {-31.5, -59.75}}
local HORN_MOUTH = {-32.334, -57.264}
local HORN_WAIT = "The whole party must be together at the top of the Horn Tower to blow the horn."
local ENDLESS_HORN_GAP = 20

local function at_horn_top(unit)
    local p = Unit.world_position(unit, 0)
    return math.abs(p.z - HORN_TOP.floor) < HORN_TOP.rise
        and (p.x - HORN_TOP.x)^2 + (p.y - HORN_TOP.y)^2 < HORN_TOP.radius^2
end

-- A hero still standing: alive, and not bound waiting to be freed.
local function standing(unit)
    if not unit or not ALIVE[unit] or not HEALTH_ALIVE[unit] or not Unit.alive(unit) then return false end
    local status = ScriptUnit.has_extension(unit, "status_system")
    return not (status and status.is_ready_for_assisted_respawn and status:is_ready_for_assisted_respawn())
end

-- The names of the human players still standing who are not at the top yet, or nil when there are none.
local function horn_missing()
    local names = {}
    for _, player in pairs(Managers.player:human_and_bot_players()) do
        local unit = not player.bot_player and player.player_unit
        if unit and standing(unit) and not at_horn_top(unit) then
            names[#names+1] = player.name and player:name() or "a player"
        end
    end
    if #names > 0 then
        table.sort(names)
        return table.concat(names, ", ")
    end
end

-- Host: tell every player the horn's rule (at most once every 3 s); the log names who was missing.
local function horn_wait(names, now)
    if now < (state.horn_wait_at or 0) then return end
    state.horn_wait_at = now + 3
    if mod.info then mod:info("HD_HORN epoch=%s waiting=%s", tostring(state.epoch), names) end
    mod:echo(HORN_WAIT)
    mod:network_send("helms_horn_wait", "others", state.epoch)
end

-- Host: while a player stands at the top, set every bot still standing down beside them there.
local function tend_horn_bots(network, now)
    if state.fort_stage ~= "horn" or now < (state.horn_bots_at or 0) then return end
    state.horn_bots_at = now + 1
    local players, up = Managers.player:human_and_bot_players(), false
    for _, player in pairs(players) do
        local unit = not player.bot_player and player.player_unit
        if unit and standing(unit) and at_horn_top(unit) then up = true end
    end
    if not up then return end
    local physics
    for _, player in pairs(players) do
        local unit = player.bot_player and player.player_unit
        local status = unit and ScriptUnit.has_extension(unit, "status_system")
        local mover = unit and ScriptUnit.has_extension(unit, "locomotion_system")
        if unit and mover and standing(unit) and not at_horn_top(unit) and not (status and status.is_disabled and status:is_disabled()) then
            state.horn_bot_spot = (state.horn_bot_spot or 0) % #HORN_BOT_SPOTS + 1
            local spot = HORN_BOT_SPOTS[state.horn_bot_spot]
            physics = physics or World.physics_world(state.world)
            local hit, ground = PhysicsWorld.immediate_raycast(physics, Vector3(spot[1], spot[2], HORN_TOP.floor + 1.5),
                Vector3(0, 0, -1), 3, "closest", "collision_filter", "filter_player_ray_projectile_static_only")
            if hit then
                local facing = Quaternion.look(Vector3(HORN_MOUTH[1] - spot[1], HORN_MOUTH[2] - spot[2], 0))
                if deployment.teleport_player(unit, mover, ground, facing) then
                    local navigation = ScriptUnit.has_extension(unit, "ai_navigation_system")
                    if navigation then navigation:teleport(ground) end
                    local id = network:unit_game_object_id(unit)
                    if id then network.network_transmit:send_rpc_clients("rpc_teleport_unit_to", id, ground, facing) end
                    if mod.info then mod:info("HD_HORN epoch=%s bot_to_top=%.1f,%.1f,%.2f", tostring(state.epoch),
                        ground.x, ground.y, ground.z) end
                end
            end
        end
    end
end

local function accept(player, action)
    local unit = alive_player(player)
    if not unit then return end
    if action == "pull" and state.phase == IDLE and state.lever_ready and in_reach(unit) and state.helms_endless then
        endless.start(state, Managers.state.network)
    elseif action == "pull" and state.phase == IDLE and state.lever_ready and in_reach(unit) then
        army.start(state)
        broadcast(MARCHING)
        deployment.start(state, Managers.state.network)
    elseif action == "attack" and state.phase == MARCHING then
        broadcast(CRYING)
    elseif action == "horn" and state.helms_endless == "keep" and mod.helms_fort_horn_reachable(unit) then
        -- Endless's keep arena: the horn only sounds, for everyone; nobody is moved and nothing else changes (the user,
        -- 2026-11-30: "the horn should be blown but not teleport users anywhere"). Once every ENDLESS_HORN_GAP seconds,
        -- the length of its recording, so a blast is never cut short.
        local now = Managers.time:time("game")
        if now >= (state.endless_horn_at or 0) then
            state.endless_horn_at = now + ENDLESS_HORN_GAP
            mod.helms_fort_horn_sound(state.world, false)
            mod:network_send("helms_endless_horn", "others", state.epoch)
            if mod.info then mod:info("HD_ENDLESS epoch=%s horn", tostring(state.epoch)) end
        end
    elseif action == "horn" and state.fort_stage == "horn" and state.fort_doors_ready
            and mod.helms_fort_horn_reachable(unit) then
        local missing = horn_missing()
        if missing then horn_wait(missing, Managers.time:time("game"))
        else broadcast_stage("returning", Managers.state.network) end
    end
end

local function active_network()
    if state and state.world and Managers.state and running() then return Managers.state.network end
end

-- Allow local equipment selection once this peer knows the current visit is still preparing.
function M.preparation_open()
    return active_network() ~= nil and state.epoch ~= nil and state.phase == IDLE
end

-- Expose the host's authoritative phase and permissions to future encounter scripts.
local function host_phase()
    local network = active_network()
    if network and network.is_server then return PHASE_NAMES[state.phase] end
end

local function request(player, action)
    local network = Managers.state.network
    if network.is_server then
        accept(player, action)
    else
        mod:network_send("helms_siege_use", network.network_transmit.server_peer_id, state.epoch, action)
    end
end

-- Only the owning client's committed action reports a release; the host serializes simultaneous reports.
local function released(unit)
    if not state or state.phase ~= MARCHING or not active_network() then return end
    local player = Managers.player:local_player()
    if unit == alive_player(player) and unit then request(player, "attack") end
end

-- Every released attack of the local player is also told to whoever listens (map_props.lua: the Great Hall's
-- furniture breaks under blows and shots), at any time in the mission.
local function attack_heard(action, melee)
    local heard = mod.helms_player_attack
    if heard then heard(action, melee) end
end

local function released_action(action)
    attack_heard(action, false)
    released(action.owner_unit)
end

local function released_melee(action)
    attack_heard(action, true)
    released(action.owner_unit)
end

local function released_projectile(unit)
    attack_heard({owner_unit = unit}, false)
    released(unit)
end

-- From the lever until a player's first blow, allied bots are given no enemy. With nothing to fight they cannot
-- swing, shoot or spend an ability on the waiting army, and only a living human can start the siege.
local function hold_bot_targets(func, bot, dt, t)
    if not (state and state.world and state.phase == MARCHING and running()) then return func(bot, dt, t) end
    local bb = bot._blackboard
    bb.target_unit, bb.slot_target_enemy, bb.proximity_target_enemy = nil, nil, nil
    bb.priority_target_enemy, bb.urgent_target_enemy, bb.opportunity_target_enemy = nil, nil, nil
    bb.proximity_target_distance, bb.priority_target_distance = math.huge, math.huge
    bb.urgent_target_distance, bb.opportunity_target_distance = math.huge, math.huge
    if bb.proximite_enemies then table.clear(bb.proximite_enemies) end
end

-- Any hurt done to an enemy by the heroes' side while the army waits is the first blow, whoever dealt it. The
-- hooks below catch a player's own swing or shot as it is released; this catches what they do not: a Necromancer's
-- raised skeletons (the user, 2026-11-21: "siennas skeletons can attack the seige befoer it starts and doesnt
-- trigger the event"), and any weapon whose release is not in the list. Host only; the blow is credited to the
-- attacker's player, to a skeleton's raiser, or failing those to any living player.
local function first_hurt(attacked, attacker, source)
    if not state or state.phase ~= MARCHING then return end
    local network = active_network()
    local sides = network and network.is_server and Managers.state.side and Managers.state.side.side_by_unit
    if not sides or not attacked then return end
    local players = Managers.player
    local credited, heroes
    for _, player in pairs(players:human_players()) do
        local unit = alive_player(player)
        if unit and sides[unit] then credited, heroes = player, sides[unit]; break end
    end
    if not heroes or not sides[attacked] or sides[attacked] == heroes then return end
    local dealer = source and sides[source] == heroes and source or attacker and sides[attacker] == heroes and attacker
    if not dealer then return end
    local owner = players:owner(dealer)
    if not owner then
        local entity = Managers.state.entity
        local commanders = entity and entity:system("ai_commander_system")
        local raiser = commanders and commanders:get_commander_unit(dealer)
        owner = raiser and players:owner(raiser)
    end
    accept(alive_player(owner) and owner or credited, "attack")
end

-- A player who walks up to the waiting army starts the siege as surely as a blow does (the user, 2026-11-21: "if
-- someone gets next to the enimies before the seig starts can you make it auto start?"). Host only, looked at
-- twice a second while the army waits: any living player within `near_start` metres of an enemy, on the same
-- level of the map, counts. Bots do not: they follow the party about.
local near_start, near_check = 6, .5
local function approached()
    if state.phase ~= MARCHING then return end
    local now = Managers.time:time("game")
    -- The game's clock starts again with every mission; a time left over from the last one must not hold this up.
    if state.near_at and now < state.near_at and state.near_at - now <= near_check then return end
    state.near_at = now + near_check
    local conflict = Managers.state.conflict
    local sides = Managers.state.side and Managers.state.side.side_by_unit
    if not conflict or not conflict.spawned_enemies or not sides or not Managers.player.human_players then return end
    local enemies = conflict:spawned_enemies()
    for _, player in pairs(Managers.player:human_players()) do
        local hero = alive_player(player)
        if hero and sides[hero] then
            local p = Unit.world_position(hero, 0)
            for _, enemy in ipairs(enemies) do
                if HEALTH_ALIVE[enemy] and Unit.alive(enemy) and sides[enemy] and sides[enemy] ~= sides[hero] then
                    local q = Unit.world_position(enemy, 0)
                    if math.abs(q.z - p.z) < 4 and (q.x - p.x)^2 + (q.y - p.y)^2 < near_start^2 then
                        if mod.info then mod:info("HD_START epoch=%s cause=approach distance=%.1f", tostring(state.epoch),
                            math.sqrt((q.x - p.x)^2 + (q.y - p.y)^2)) end
                        accept(player, "attack")
                        return
                    end
                end
            end
        end
    end
end

local function install_releases()
    mod:hook("PlayerBotBase", "_update_target_enemy", hold_bot_targets)
    mod:hook_safe("DamageUtils", "add_damage_network", function(attacked, attacker, _, _, _, _, _, _, _, source)
        first_hurt(attacked, attacker, source)
    end)
    mod:hook_safe("ActionSweep", "client_owner_start_action", released_melee)
    mod:hook_safe("ActionShieldSlam", "client_owner_start_action", released_melee)
    mod:hook_safe("ActionGeiser", "fire", released_action)
    mod:hook_safe("ActionWarpfireThrower", "fire", released_action)
    mod:hook_safe("ActionBulletSpray", "_select_targets", released_action)
    mod:hook_safe("ActionBountyHunterHandgun", "_shotgun_shoot", released_action)
    mod:hook_safe("ActionBountyHunterHandgun", "_railgun_shoot", released_action)
    mod:hook_safe("ActionUtils", "spawn_player_projectile", released_projectile)
    mod:hook_safe("ActionUtils", "spawn_true_flight_projectile", released_projectile)
    mod:hook_safe("ActionRangedBase", "shoot", function(action, shots)
        if shots > 0 then released_action(action) end
    end)
    for _, class in ipairs({"ActionShotgun", "ActionMultiShoot"}) do
        mod:hook_safe(class, "_shoot", function(action, total, shots)
            if shots > 0 then released_action(action) end
        end)
    end
    for _, class in ipairs({"ActionHandgun", "ActionFlamethrower", "ActionBeam"}) do
        mod:hook(class, "client_owner_post_update", function(func, action, dt, t, ...)
            local fires = state and state.phase == MARCHING and action.state == "waiting_to_shoot"
                and t >= action.time_to_shoot
            local result = func(action, dt, t, ...)
            if fires then released_action(action) end
            return result
        end)
    end
end

-- Advance the public siege clock and its wall deadline together for a requested event preview.
local function seek_clock(seconds, network)
    local now = Managers.time:time("game")
    local age = elapsed_at(now)
    if not age or age < seconds then
        state.timer_started_at = now-seconds
        state.timer_floor, state.timer_sample = seconds, seconds
        if not state.wall_at then state.wall_due = now-(seconds-180) end
        mod:network_send("helms_siege_seek","others",state.epoch,seconds)
    end
    if not state.wall_at then breaches.update(state,0,true,army.bomb_wall) end
    apply_doors(network)
end

-- Start real replicated deployment and charge phases when jumping ahead from the armory.
local function skip_opening(network, destination, skip_courtyard)
    if state.phase == IDLE then
        army.start(state)
        broadcast(MARCHING)
        if not skip_courtyard then deployment.start(state,network) end
    end
    if destination == MARCHING or state.phase >= ATTACKING then return end
    if destination == CRYING then
        if state.phase == MARCHING then broadcast(CRYING) end
        return
    end
    if state.phase == CRYING then stop_sound(state.cry_id); state.cry_ends_at=nil end
    broadcast(ATTACKING)
    if not state.wall_due then breaches.start(state) end
end

-- Open the timber gate through its normal host damage and replicated physics transition.
local function skip_gate(network)
    if state.gate_at then return end
    if fortress.is_newer(state.fort_stage,"gate_defense") then broadcast_stage("gate_defense",network) end
    if state.fort_stage=="gate_defense" then
        state.helms_gate_assault_enabled=true
        state.gate_health=0
        breaches.update(state,0,true,army.bomb_wall)
        apply_doors(network)
    end
end

-- Move the host to clear ground facing the actual field boss without moving another player's camera.
local function frame_balrog(network)
    local unit = alive_player(Managers.player:local_player())
    local boss = state.balrog_unit
    if not unit or not boss or not Unit.alive(boss) or not HEALTH_ALIVE[boss] then return false end
    local director=Managers.state.conflict
    local nav=director and director.nav_world
    local view=ScriptUnit.has_extension(unit,"first_person_system")
    local mover=ScriptUnit.has_extension(unit,"locomotion_system")
    if not view or not mover or not Unit.mover(unit) or not nav then return false end
    local feet=Unit.world_position(unit,0)
    local location=Unit.world_position(boss,0)
    local aim=Vector3(location.x,location.y,location.z+3)
    local physics=World.physics_world(state.world)
    local function visible(eye)
        local distance=Vector3.distance(aim,eye)
        return distance>1 and not PhysicsWorld.immediate_raycast(physics,eye,Vector3.normalize(aim-eye),
            distance-.6,"any","collision_filter","filter_player_ray_projectile_static_only")
    end
    local distance=Vector3.distance(feet,location)
    if distance>=9 and distance<=19 and visible(view:current_position()) then
        view:set_rotation(Quaternion.look(Vector3.normalize(aim-view:current_position())))
        return true
    end
    preview_approach=preview_approach or mod:dofile("scripts/mods/the_last_stronghold/siege_approach")
    local floor_check=preview_approach.supported_floor
    for _,offset in ipairs({{0,-14},{-2,-14},{2,-14},{0,-12},{-6,-10},{6,-10},{0,13}}) do
        local point=Vector3(location.x+offset[1],location.y+offset[2],location.z)
        local p=floor_check(state.world,nav,point,{height=1.9,bot_hitbox_radius_approximation=.38},2.5,2.5,true)
        local eye=p and Vector3(p.x,p.y,p.z+1.65)
        if eye and visible(eye) then
            local other=false
            for _,player in pairs(Managers.player:human_and_bot_players()) do
                local hero=player.player_unit
                if hero and hero~=unit and ALIVE[hero] and Vector3.distance_squared(Unit.world_position(hero,0),p)<1.5^2 then other=true;break end
            end
            if not other then
                local facing=Quaternion.look(Vector3(location.x-p.x,location.y-p.y,0))
                if not deployment.teleport_player(unit,mover,p,facing) then return false end
                local id=network:unit_game_object_id(unit)
                if id then network.network_transmit:send_rpc_clients("rpc_teleport_unit_to",id,p,facing) end
                view:set_rotation(Quaternion.look(Vector3.normalize(aim-eye)))
                return true
            end
        end
    end
    return false
end

-- Finish a skipped actor using VT2 damage so the director runs its native death, cleanup and replication.
local function skip_actor(unit)
    if unit and Unit.alive(unit) and HEALTH_ALIVE[unit] then
        AiUtils.kill_unit(unit)
        return true
    end
end

-- Recall the party through the horn transition and request the real finale as soon as doors and players are ready.
local function skip_to_sauron(network)
    state.skip_frame_sauron=true
    if state.fort_stage=="boss_ready" or state.fort_stage=="boss_fighting" then return end
    if state.fort_stage=="boss_defeated" then return end
    state.skip_frame_balrog=nil
    if not state.balrog_defeated then skip_actor(state.balrog_unit) end
    for unit,order in pairs(state.balrog_runners or {}) do
        if HEALTH_ALIVE[unit] and BLACKBOARDS[unit]==order.bb then
            army.retire(state.world,Managers.state.conflict,unit,order.bb,"deactivate_area")
        end
    end
    state.balrog_army_resumed=true
    skip_opening(network,ATTACKING,true)
    if not state.wall_at then seek_clock(180,network) end
    skip_gate(network)
    if fortress.is_newer(state.fort_stage,"returning") then broadcast_stage("returning",network) end
end

-- Request one real native entrance; repeated calls merely refocus the existing boss if still present.
local function skip_to_balrog(network)
    if state.balrog_defeated or state.fort_stage then return "The party has already passed the Balrog." end
    skip_opening(network,ATTACKING)
    seek_clock(balrog.arrival_age,network)
    state.skip_frame_balrog=true
    return "Balrog entrance."
end

local after_checkpoint={stairs="hallway",hallway="gate_approach",gate_approach="gate_defense",
    gate_breached="hall_retreat",hall_retreat="hall_defense",hall_defense="upper_retreat",
    upper_retreat="upper_defense",upper_defense="horn"}

-- Advance one chronological siege checkpoint while preserving genuine boss death and victory hooks.
local function skip_next(network)
    local stage=state.fort_stage
    if stage=="boss_defeated" then return "Sauron has fallen." end
    if stage=="boss_fighting" then
        skip_actor(state.sauron_unit)
        return "Resolving Sauron's defeat."
    end
    if stage=="boss_ready" or stage=="hall_horn" or stage=="returning" or stage=="horn" then
        skip_to_sauron(network)
        return "Sauron's entrance."
    end
    if stage=="gate_defense" then
        skip_gate(network)
        return "The timber gate is breached."
    end
    if after_checkpoint[stage] then
        broadcast_stage(after_checkpoint[stage],network)
        return objectives.announcement(after_checkpoint[stage])
    end
    if state.phase==IDLE then skip_opening(network,MARCHING); return "Deploying to the courtyard." end
    if state.phase==MARCHING then skip_opening(network,CRYING); return "The army sounds its war cry." end
    if state.phase==CRYING then skip_opening(network,ATTACKING); return "The army charges." end
    if not state.wall_at then seek_clock(180,network); return "The Deeping Wall is breached." end
    if not state.balrog_spawned_at then return skip_to_balrog(network) end
    if state.balrog_defeated then
        broadcast_stage("stairs",network)
        return objectives.announcement("stairs")
    end
    skip_actor(state.balrog_unit)
    return "Resolving the Balrog's defeat."
end

-- Accept event skips exclusively from the local host of an active Helm's Deep visit.
local function skip_command(target,...)
    target=type(target)=="string" and string.lower(target) or target
    if select("#",...)>0 or target and target~="" and target~="next" and target~="balrog" and target~="sauron" then
        return false,"Use /helms_skip next, /helms_skip balrog or /helms_skip sauron."
    end
    local network=active_network()
    if not network or not network.is_server or not state.epoch or not state.lever_ready
            or Managers.state.game_mode:is_game_mode_ended() then
        return false,"Only the host in an active Helm's Deep mission can skip an event."
    end
    if state.helms_challenge or state.helms_endless then return false,"Event skips are available in Classic mode." end
    if not alive_player(Managers.player:local_player()) then return false,"The host needs a living hero." end
    if target=="balrog" then return true,skip_to_balrog(network) end
    if target=="sauron" then skip_to_sauron(network);return true,"Sauron's entrance." end
    return true,skip_next(network)
end

-- A test of the front gate for the host (the user, 2026-11-24: "i want to test everything can you make it so i can
-- run a script to skip and teleport me to the front gate seige please and infinite health"). /helms_test_gate runs the
-- event skips one after another as /helms_skip next does (the army deploys and charges, the wall falls, the Balrog
-- comes and dies, the stairs, the passage, the gate's checkpoint), one every TEST_STEP seconds as the photo tours do,
-- until the gate's defence starts; then it puts the host on the walk over the doors (TEST_SPOT), facing the causeway.
-- It also turns on infinite health for the host's hero, which /helms_god turns on or off: the game's own invincible
-- mark on the hero's health, so no damage lands (a new hero after a rescue gets it too). Both end with the visit.
local TEST_SPOT, TEST_STEP, TEST_STEPS = {-63.6, -11.5, 14.53}, 4, 60

-- The host of an active visit, or nil and why not.
local function test_host()
    local network=active_network()
    if not network or not network.is_server or not state.epoch or not state.lever_ready
            or Managers.state.game_mode:is_game_mode_ended() then
        return nil,"Only the host in an active Helm's Deep mission can use this."
    end
    return network
end

-- Keep the host's hero invincible while infinite health is on.
local function tend_god()
    if state.helms_god~=state.epoch then return end
    local unit=alive_player(Managers.player:local_player())
    local health=unit and ScriptUnit.has_extension(unit,"health_system")
    if health then health.is_invincible=true end
end

local function set_god(on)
    state.helms_god=on and state.epoch or nil
    if on then return tend_god() end
    local unit=alive_player(Managers.player:local_player())
    local health=unit and ScriptUnit.has_extension(unit,"health_system")
    if health then health.is_invincible=false end
end

local function god_command(choice,...)
    choice=type(choice)=="string" and string.lower(choice) or nil
    if select("#",...)>0 or choice and choice~="" and choice~="on" and choice~="off" then
        return false,"Use /helms_god, /helms_god on or /helms_god off."
    end
    local network,why=test_host()
    if not network then return false,why end
    local on=choice=="on" or choice~="off" and state.helms_god~=state.epoch
    set_god(on)
    return true,on and "Infinite health is on." or "Infinite health is off."
end

local function test_gate_command(...)
    if select("#",...)>0 and (...)~="" then return false,"Use /helms_test_gate." end
    local network,why=test_host()
    if not network then return false,why end
    if state.helms_challenge or state.helms_endless then return false,"The front gate test is available in Classic mode." end
    if not alive_player(Managers.player:local_player()) then return false,"The host needs a living hero." end
    if state.gate_at or fortress.is_newer("gate_defense",state.fort_stage) then
        return false,"The front gate's fight is already over in this visit."
    end
    set_god(true)
    state.helms_test_gate={next_at=0,steps=0}
    return true,"Front gate test: skipping to the gate's defence, one event every "..TEST_STEP.." s. Infinite health is on."
end

-- Run the test's skips; once the gate's defence starts, place the host on the gate.
local function tend_test_gate(network,now)
    local test=state.helms_test_gate
    if not test or now<test.next_at then return end
    if state.fort_stage=="gate_defense" then
        state.helms_test_gate=nil
        local unit=alive_player(Managers.player:local_player())
        local mover=unit and ScriptUnit.has_extension(unit,"locomotion_system")
        if unit and mover then
            local p=Vector3(TEST_SPOT[1],TEST_SPOT[2],TEST_SPOT[3])
            local facing=Quaternion.look(Vector3(0,1,0))
            if deployment.teleport_player(unit,mover,p,facing) then
                local id=network:unit_game_object_id(unit)
                if id then network.network_transmit:send_rpc_clients("rpc_teleport_unit_to",id,p,facing) end
            end
        end
        if mod.info then mod:info("HD_TEST_GATE reached after %d skips",test.steps) end
        mod:echo("Front gate test: the gate's defence has begun and you are on the walk over the doors. Infinite health is %s.",
            state.helms_god==state.epoch and "on" or "off")
        return
    end
    if test.steps>=TEST_STEPS then
        state.helms_test_gate=nil
        mod:echo("Front gate test: stopped, the gate's defence did not start (stage %s).",tostring(state.fort_stage))
        return
    end
    test.steps,test.next_at=test.steps+1,now+TEST_STEP
    local message=skip_next(network)
    if message and message~=test.said then
        test.said=message
        mod:echo("Front gate test: %s",tostring(message))
    end
end

local function tend_tests(network)
    tend_god()
    tend_test_gate(network,Managers.time:time("game"))
end

-- Read the current defense from the host's kill tracker and cache its text for the HUD and snapshots.
local function update_challenge_objective()
    if not state.helms_challenge then return end
    local key, kills, target, monsters, required = mod.helms_challenge_progress(state)
    state.helms_challenge_key = key
    state.helms_challenge_objective = objectives.challenge_text(key, kills, target, monsters, required)
end

-- Move the shared waypoint to the active defense and restore the normal destination when it ends.
local function update_waypoint()
    local key = state.helms_challenge_key
    if state.marked_challenge ~= key then
        remove_waypoint()
        state.marked_challenge = key
    end
    if state.waypoint and Unit.alive(state.waypoint) then return end
    if key then
        show_waypoint(mod.helms_challenge_marker(key))
    elseif state.fort_stage then
        show_waypoint(objectives.position(state.fort_stage))
    end
end

-- Authenticate the server, bind packets to this visit, and only accept monotonic phase changes.
local function install_network()
    mod:network_register("helms_siege_seek",function(sender,epoch,age)
        local network=active_network()
        if network and not network.is_server and sender==network.network_transmit.server_peer_id
                and state.epoch and state.epoch==epoch and (age==180 or age==balrog.arrival_age) then
            receive_clock(age,false)
        end
    end)
    mod:network_register("helms_siege_hello", function(sender, nonce)
        local network = active_network()
        if network and network.is_server and type(nonce) == "string" then
            local stage, wall_age, gate_age, gate_first = breaches.snapshot(state)
            update_challenge_objective()
            state.challenge_snapshot = (state.challenge_snapshot or 0) + 1
            mod:network_send("helms_siege_sync", sender, nonce, state.epoch, state.phase,
                state.fort_stage or "", stage, wall_age, gate_age, gate_first,
                elapsed_at(Managers.time:time("game")) or -1, state.timer_final ~= nil,
                state.fort_since and math.max(0, Managers.time:time("game") - state.fort_since) or 0,
                state.helms_challenge == true, state.helms_challenge_objective or "", state.helms_challenge_key or "",
                state.challenge_snapshot, state.helms_endless or "")
            finale.sync(state,network,sender)
            balrog.sync(state,network,sender,false)
        end
    end)
    mod:network_register("helms_siege_time_end", function(sender, epoch, age)
        local network = active_network()
        if network and not network.is_server and sender == network.network_transmit.server_peer_id
                and state.epoch and epoch == state.epoch then
            receive_clock(age, true)
        end
    end)
    mod:network_register("helms_sauron_actor",function(sender,epoch,generation,id,opening,live,age)
        local network = active_network()
        if network and not network.is_server and sender==network.network_transmit.server_peer_id
                and state.epoch and epoch==state.epoch then finale.receive(state,generation,id,opening,live,age) end
    end)
    mod:network_register("helms_balrog_actor", function(sender, epoch, generation, id, lane, live, age, fighting)
        local network = active_network()
        if network and not network.is_server and sender == network.network_transmit.server_peer_id
                and state.epoch and state.epoch == epoch then
            balrog.receive(state,generation,id,lane,live,age,fighting)
            if state.helms_challenge_key == "wall_breached" and state.balrog_id then
                state.helms_challenge_key, state.helms_challenge_objective = nil, nil
            end
        end
    end)
    mod:network_register("helms_fort_stage", function(sender, epoch, stage)
        local network = active_network()
        if network and not network.is_server and sender == network.network_transmit.server_peer_id
                and state.epoch and epoch == state.epoch and type(stage) == "string" then
            receive_stage(stage, true, network)
        end
    end)
    mod:network_register("helms_siege_sync", function(sender, nonce, epoch, phase, fort_stage, stage, wall_age, gate_age, gate_first, age, finished, fort_age, challenge, challenge_objective, challenge_key, snapshot, endless_arena)
        local network = active_network()
        if not network or network.is_server or sender ~= network.network_transmit.server_peer_id
                or nonce ~= state.nonce or type(epoch) ~= "string" or state.epoch and epoch ~= state.epoch
                or type(phase) ~= "number" or phase % 1 ~= 0 or phase < IDLE or phase > ATTACKING then return end
        if snapshot ~= nil and (type(snapshot) ~= "number" or snapshot < 1 or snapshot % 1 ~= 0) then return end
        if state.challenge_snapshot and (not snapshot or snapshot <= state.challenge_snapshot) then return end
        state.challenge_snapshot = snapshot
        state.epoch = epoch
        if challenge == true and not state.helms_challenge then
            mod:echo("Siege Challenge. Fight inside each defense area and defeat its monsters.")
        end
        state.helms_challenge = challenge == true
        if type(endless_arena) == "string" and endless.arenas[endless_arena] then state.helms_endless = endless_arena end
        state.sync_silence = 0
        state.hello_answered, state.relink_after = true, nil
        state.sync_in = math.min(state.sync_in or 0, HELLO_KEEP)
        advance(phase, false)
        if phase == ATTACKING then receive_clock(age, finished) end
        breaches.receive(state,stage,wall_age,gate_age,false,gate_first)
        if type(fort_stage) == "string" and phase == ATTACKING then receive_stage(fort_stage, false, network,fort_age) end
        if phase < state.phase or fortress.is_newer(fort_stage, state.fort_stage)
                or challenge_key == "outer_wall" and state.wall_at
                or challenge_key == "wall_breached" and state.balrog_id then return end
        state.helms_challenge_objective = state.helms_challenge and type(challenge_objective) == "string"
            and #challenge_objective > 0 and #challenge_objective <= 160 and challenge_objective or nil
        state.helms_challenge_key = state.helms_challenge_objective and type(challenge_key) == "string"
            and challenge_key or nil
    end)
    mod:network_register("helms_siege_breach", function(sender, epoch, stage, wall_age, gate_age, gate_first)
        local network = active_network()
        if network and not network.is_server and sender == network.network_transmit.server_peer_id
                and state.epoch and epoch == state.epoch then
            breaches.receive(state,stage,wall_age,gate_age,true,gate_first)
            if state.helms_challenge_key == "outer_wall" and state.wall_at then
                state.helms_challenge_key, state.helms_challenge_objective = nil, nil
                state.sync_in = math.min(state.sync_in or 0, .25)
            end
        end
    end)
    mod:network_register("helms_siege_phase", function(sender, epoch, phase)
        local network = active_network()
        if network and not network.is_server and sender == network.network_transmit.server_peer_id
                and state.epoch and epoch == state.epoch and type(phase) == "number"
                and phase % 1 == 0 and phase >= MARCHING and phase <= ATTACKING then
            advance(phase, true)
        end
    end)
    mod:network_register("helms_siege_use", function(sender, epoch, action)
        local network = active_network()
        if network and network.is_server and epoch == state.epoch then
            accept(Managers.player:player_from_peer_id(sender), action)
        end
    end)
    mod:network_register("helms_endless_horn", function(sender, epoch)
        local network = active_network()
        if network and not network.is_server and network.network_transmit
                and sender == network.network_transmit.server_peer_id and state.epoch and state.epoch == epoch
                and state.helms_endless == "keep" then
            mod.helms_fort_horn_sound(state.world, false)
        end
    end)
    mod:network_register("helms_horn_wait", function(sender, epoch)
        local network = active_network()
        if network and not network.is_server and network.network_transmit
                and sender == network.network_transmit.server_peer_id and state.epoch and state.epoch == epoch then
            mod:echo(HORN_WAIT)
        end
    end)
end

-- Endless (siege_endless.lua): the run begins when the lever is pulled. The arena's world is set as Classic would have it
-- at that point of the siege: the wall arena as it stands at the start (the lever's move to the courtyard, the wall up);
-- the gate arena with the wall long fallen, the passage burning behind and the gate's assault on (the party is put in
-- the gate's court); the keep arena with the gate fallen too and the Great Hall's doors and the upper floor open (the
-- party is in the hall already). The rounds start after the countdown.
local function endless_begin(s, network, arena)
    army.start(s)
    local now = Managers.time:time("game")
    if arena.stage then
        local stage, wall_age, gate_age = breaches.endless_sites(s, s.helms_endless == "keep")
        mod:network_send("helms_endless_sites", "others", s.epoch, stage, wall_age, gate_age)
        s.helms_passage_lit = true
        s.helms_gate_assault_enabled, s.helms_gate_assault_at, s.helms_gate_event_triggered = true, now, true
        broadcast_stage(arena.stage, network)
    end
    if s.helms_endless == "gate" then s.helms_landing_points = arena.home end
    if s.helms_endless ~= "keep" then deployment.start(s, network) end
    broadcast(ATTACKING)
end

local function endless_api()
    -- The army's Endless spawning (siege_army.lua M.endless), looked up when called.
    local spawn = setmetatable({}, {__index = function(_, key) return army.endless[key] end})
    local function pass(key) return function(...) return spawn[key](...) end end
    return {
        begin = endless_begin,
        stage = function(stage) broadcast_stage(stage, Managers.state.network) end,
        receive_sites = function(s, stage, wall_age, gate_age) breaches.receive(s, stage, wall_age, gate_age, false, false) end,
        gate_left = pass("gate_left"), fighter = pass("fighter"), special = pass("special"), climber = pass("climber"),
        shield = pass("shield"), bomb = pass("bomb"), retire_tracked = pass("retire_tracked"), preload = pass("preload"),
        -- One Balrog and one Sauron at a time (each has one costume).
        monster = function(s, boss)
            local network = Managers.state.network
            if boss.balrog then
                if s.balrog_unit and HEALTH_ALIVE[s.balrog_unit] and not s.balrog_defeated then return end
                local position, hero, director = spawn.place(s, "beastmen_minotaur")
                if position then return balrog.endless_spawn(s, network, director, position, hero) end
            elseif boss.sauron then
                if s.sauron_unit and HEALTH_ALIVE[s.sauron_unit] and not s.sauron_killed then return end
                local position, hero, director = spawn.place(s, "chaos_exalted_champion_warcamp")
                if position then return finale.endless_spawn(s, network, director, position, hero) end
            else
                return spawn.monster(s, boss.breed)
            end
        end,
    }
end

function M.install(owner, level_running, audio)
    mod, running = owner, level_running
    march_enabled = not audio or audio.march ~= false
    lever = mod:dofile("scripts/mods/the_last_stronghold/siege_lever")
    ready_door = mod:dofile("scripts/mods/the_last_stronghold/siege_ready_door")
    deployment = mod:dofile("scripts/mods/the_last_stronghold/siege_deploy")
    deployment.install(mod, running, function() return active_network() and state end)
    fortress = mod:dofile("scripts/mods/the_last_stronghold/siege_fortress")
    fortress.install_challenge(owner, function() return state, active_network() end)
    fort_doors = mod:dofile("scripts/mods/the_last_stronghold/fortress_doors")
    objectives = mod:dofile("scripts/mods/the_last_stronghold/siege_fort_objective")
    objectives.install_timer(mod)
    finale = mod:dofile("scripts/mods/the_last_stronghold/sauron_encounter")
    finale.install(owner,function() return active_network() and state end)
    breaches = mod:dofile("scripts/mods/the_last_stronghold/siege_breaches")
    army = mod:dofile("scripts/mods/the_last_stronghold/siege_army")
    army.install(owner)
    balrog = mod:dofile("scripts/mods/the_last_stronghold/balrog_encounter")
    balrog.install(owner,function() return active_network() and state end,army)
    navigation = mod:dofile("scripts/mods/the_last_stronghold/siege_navigation")
    endless = mod:dofile("scripts/mods/the_last_stronghold/siege_endless")
    endless.install(owner, function() return active_network() and state end, endless_api())
    breaches.install(owner,function()
        local network = active_network()
        if network then return state, network end
    end)
    mod.helms_siege_interaction = M.interaction_text
    mod.helms_fort_horn_available = function()
        if active_network() ~= nil and state.epoch ~= nil and state.helms_endless == "keep" then
            return state.phase == ATTACKING and state.fort_doors_ready == true
        end
        return active_network() ~= nil and state.epoch ~= nil and state.fort_stage == "horn" and state.fort_doors_ready
    end
    mod.helms_fort_horn_request = function()
        if mod.helms_fort_horn_available() then request(Managers.player:local_player(), "horn") end
    end
    mod.helms_fortress_boss_ready = function()
        local network = active_network()
        return network ~= nil and network.is_server and state.fort_stage == "boss_ready" and state.fort_doors_ready
    end
    -- Seconds since Sauron fell on this peer's clock, for the storm script's daybreak (nil until then).
    mod.helms_daybreak_age = function()
        if active_network() and state.fort_stage == "boss_defeated" and state.fort_since then
            return math.max(0, Managers.time:time("game") - state.fort_since)
        end
    end
    mod.helms_siege_phase = host_phase
    mod.helms_challenge_active = function()
        if active_network() and state.epoch then return state.helms_challenge == true end
    end
    mod.helms_endless_active = function()
        return active_network() ~= nil and state.helms_endless ~= nil
    end
    mod.helms_challenge_hud = function()
        if active_network() and state.helms_endless then return endless.hud_text(state) end
        if not active_network() or not state.helms_challenge_objective then return end
        local unit = alive_player(Managers.player:local_player())
        if not unit then return state.helms_challenge_objective end
        local inside = mod.helms_challenge_area(state, Unit.world_position(unit, 0), state.helms_challenge_key)
        return state.helms_challenge_objective, inside
    end
    -- Whether this peer's messages reach the host: the host itself, or a guest the host has answered. The props
    -- script (map_props.lua) asks for the broken furniture and the ladders only once this is true.
    mod.helms_siege_linked = function()
        local network = active_network()
        return network ~= nil and (network.is_server or state.epoch ~= nil)
    end
    mod.helms_siege_elapsed = function()
        if active_network() and state.phase == ATTACKING then return elapsed_at(Managers.time:time("game")) end
    end
    mod.helms_siege_army_enabled = function()
        local phase = host_phase()
        return phase ~= nil and phase ~= "idle"
    end
    mod.helms_siege_attack_enabled = function() return host_phase() == "attacking" end
    install_network()
    install_releases()
    -- VMF forgets a peer whenever any player of that peer is removed, and the host's bots are players of the host:
    -- when the game takes a bot out to seat a guest, every guest's VMF drops the host and can no longer send it this
    -- map's messages (it then never hears the siege's state: no gates, no wall, and its first blow starts nothing).
    -- A removal on any peer therefore asks for the link to be made again (relink, below).
    mod:hook_safe("PlayerManager", "remove_player", function() relink_due = true end)
    -- On a guest a troll has no "current max health" until the host's first health message for it arrives, and the
    -- game's boss bar divides by it: a guest whose bar shows the troll before that message stops with a script
    -- error (a guest's crash on 2026-11-21, three seconds after the opening's troll appeared). Until the message
    -- comes the troll is at the health it was made with, so the bar is full.
    mod:hook("ChaosTrollHuskHealthExtension", "current_max_health_percent", function(original, self, ...)
        if not self.current_max_health then return 1 end
        return original(self, ...)
    end)
    mod.helms_skip=skip_command
    mod.helms_test_gate=test_gate_command
    mod.helms_god=god_command
    if mod.command then
        mod:command("helms_skip","Advance Helm's Deep: next, balrog, or sauron (mission host)",function(...)
            local _,message=skip_command(...)
            mod:echo("%s",message)
        end)
        mod:command("helms_test_gate","Test the front gate: skip to its siege, stand over the doors, infinite health (mission host)",
            function(...)
                local _,message=test_gate_command(...)
                mod:echo("%s",message)
            end)
        mod:command("helms_god","Infinite health for the host's hero: on or off (mission host)",function(...)
            local _,message=god_command(...)
            mod:echo("%s",message)
        end)
    end
end

-- Retain the phase, epoch and playing IDs across VMF script reloads in the same world.
local function prepare(world, network)
    if not state then
        state = mod:persistent_table("helms_siege_visit")
        if state.reset_lever then state.reset_lever() end
        if state.reset_ready_door then state.reset_ready_door() end
        if state.reset_breaches then state.reset_breaches() end
        if state.reset_navigation then state.reset_navigation() end
        if state.reset_fort_doors then state.reset_fort_doors() end
        if state.reset_finale then state.reset_finale() end
        if state.reset_balrog then state.reset_balrog(state.world) end
        state.reset_lever = lever.reset
        state.reset_ready_door = ready_door.reset
        state.reset_breaches = breaches.reset
        state.reset_navigation = navigation.reset
        state.reset_fort_doors = fort_doors.reset
        state.reset_finale = finale.reset
        state.reset_balrog = balrog.reset
        state.restore_lever = true
    end
    if state.world ~= world then
        if state.world then M.reset() end
        state.world = world
        state.phase = IDLE
        state.nonce = string.format("%.6f", Application.time_since_launch())
        state.epoch = network.is_server and state.nonce or nil
        local rules = network.is_server and mod.get and mod:get("siege_rules") or nil
        state.helms_challenge = rules == "challenge"
        local arena = type(rules) == "string" and rules:match("^endless_(%a+)$")
        state.helms_endless = arena and endless.arenas[arena] and arena or nil
        if state.helms_challenge then
            mod:echo("Siege Challenge. Fight inside each defense area and defeat its monsters.")
        end
        if state.helms_endless then
            mod:echo("Endless: %s. Choose your weapons and pull the lever to begin. /helms_board shows the leaderboard.",
                endless.arenas[state.helms_endless].label)
        end
        state.sync_in = 0
    end
    state.lever_ready = lever.ensure(world) ~= nil
    if state.lever_ready and state.restore_lever then
        if state.phase >= MARCHING then lever.pull(world, true) end
        state.restore_lever = nil
    end
end

-- Have VMF exchange its player lists again with every other player: its own handshake, both ways. A guest also
-- does it when the host has not answered its question for the siege's state for a while (3 s before the first
-- answer, 12 s after it, twice as long after each such re-link that brought no answer), so a link lost for any other
-- reason comes back by itself.
local function relink(dt, network)
    relink_wait = math.max(0, relink_wait - dt)
    if not network.is_server then
        state.sync_silence = (state.sync_silence or 0) + dt
        local limit = state.relink_after or (state.epoch and RELINK_KEEP or RELINK_FIRST)
        if state.sync_silence >= limit then
            relink_due = true
            state.relink_after = math.min(RELINK_CAP, limit * 2)
        end
    end
    if not relink_due or relink_wait > 0 then return end
    relink_due, relink_wait = false, 2
    if not network.is_server then
        state.sync_silence = 0
        -- The new handshake may have mended the link: say hello soon rather than after the slowed wait.
        state.sync_in = math.min(state.sync_in or 0, HELLO_FIRST)
    end
    local vmf = get_mod("VMF")
    if vmf and vmf.ping_vmf_users then
        local ok, reason = pcall(vmf.ping_vmf_users)
        if not ok and mod.warning then mod:warning("VMF link: %s", tostring(reason)) end
    end
end

function M.update(dt)
    local network = Managers.state and Managers.state.network
    if not network or not network.network_transmit or not Managers.world or not Managers.world:has_world("level_world") then return end
    prepare(Managers.world:world("level_world"), network)
    relink(dt, network)
    if not network.is_server then
        state.sync_in = state.sync_in - dt
        if state.sync_in <= 0 and network.network_transmit.server_peer_id then
            mod:network_send("helms_siege_hello", network.network_transmit.server_peer_id, state.nonce)
            -- The usual pace while the host answers; twice the last wait after a hello it left unanswered.
            local pace = state.epoch and HELLO_KEEP or HELLO_FIRST
            state.hello_gap = state.hello_answered ~= false and pace
                or math.min(HELLO_CAP, math.max(pace, state.hello_gap * 2))
            state.hello_answered = false
            state.sync_in = state.hello_gap
        end
        if not state.epoch then return end
    end
    if network.is_server and state.epoch then
        local ok, problem = pcall(tend_tests, network)
        if not ok then
            state.helms_test_gate = nil
            if mod.warning then mod:warning("Front gate test: %s", tostring(problem)) end
        end
    end
    if network.is_server and state.epoch and state.fort_stage == "horn" then
        local ok, problem = pcall(tend_horn_bots, network, Managers.time:time("game"))
        if not ok and state.horn_fault ~= problem then
            state.horn_fault = problem
            if mod.warning then mod:warning("Horn bots: %s", tostring(problem)) end
        end
    end
    if network.is_server and state.phase == MARCHING then
        local ok, problem = pcall(approached)
        if not ok and state.near_fault ~= problem then
            state.near_fault = problem
            if mod.warning then mod:warning("Siege start by approach: %s", tostring(problem)) end
        end
    end
    if network.is_server and state.phase == CRYING and cry_finished() then
        broadcast(ATTACKING)
    end
    if network.is_server and state.phase == ATTACKING and state.timer_started_at and not state.wall_due then
        breaches.start(state)
    end
    breaches.update(state,dt,network.is_server,army.bomb_wall)
    apply_doors(network)
    if network.is_server then
        if state.phase >= MARCHING then
            if state.phase == ATTACKING and dt > 0 and not Managers.state.game_mode:is_game_mode_ended() then
                local now = Managers.time:time("game")
                if state.helms_endless then
                    balrog.endless_tend(state,network)
                    finale.endless_tend(state,network,now)
                    local kept, why = pcall(deployment.keep_inside, state, network, now)
                    if not kept and state.arena_fault ~= why then
                        state.arena_fault = why
                        if mod.warning then mod:warning("Endless arena: %s", tostring(why)) end
                    end
                end
                if not state.helms_endless then balrog.advance(state,network,now) end
                if state.skip_frame_balrog and state.balrog_unit and now>=(state.skip_view_poll or 0) then
                    state.skip_view_poll=now+.25
                    if state.balrog_defeated or frame_balrog(network) then state.skip_frame_balrog=nil end
                end
                local stage = not state.helms_endless and fortress.next_stage(state, now, return_party)
                if stage then broadcast_stage(stage, network) end
                local boss_stage = not state.helms_endless and finale.advance(state, network, now)
                if boss_stage then broadcast_stage(boss_stage, network) end
                if state.fort_stage == "boss_defeated" then
                    -- Sauron's death no longer ends the mission. The party walks out to the dome on the field.
                    clear_enemies(now)
                    if not state.sauron_victory and fortress.party_in_exit(state, dt) then
                        state.sauron_victory = true
                        if mod.info then mod:info("HD_EXIT epoch=%s party_left age=%.1f", tostring(state.epoch), now - state.fort_since) end
                        Managers.state.game_mode:complete_level()
                    end
                end
                if state.skip_frame_sauron and state.fort_stage=="boss_fighting"
                        and state.sauron_unit and Unit.alive(state.sauron_unit) then
                    local hero=alive_player(Managers.player:local_player())
                    local view=hero and ScriptUnit.has_extension(hero,"first_person_system")
                    if view then
                        local p=Unit.world_position(state.sauron_unit,0)
                        view:set_rotation(Quaternion.look(Vector3.normalize(Vector3(p.x,p.y,p.z+2)-view:current_position())))
                        state.skip_frame_sauron=nil
                    end
                end
                if state.sauron_announce then finale.sync(state,network,"others") end
            end
            army.update(state, dt, state.phase == ATTACKING)
            -- Endless: the rounds, five times a second (also on the frame the mission is lost, to record the run).
            if state.helms_endless and state.phase == ATTACKING and dt > 0 then
                local now = Managers.time:time("game")
                if now >= (state.endless_tick_at or 0) then
                    state.endless_tick_at = now + .2
                    local ok, problem = pcall(endless.tick, state, now)
                    if not ok and state.endless_fault ~= problem then
                        state.endless_fault = problem
                        if mod.warning then mod:warning("Endless: %s", tostring(problem)) end
                    end
                end
            end
            if state.helms_challenge then
                local now = Managers.time:time("game")
                if now >= (state.challenge_hud_at or 0) then
                    update_challenge_objective()
                    state.challenge_hud_at = now + .25
                end
            end
            update_waypoint()
            deployment.update(state, network, not fortress.is_newer("gate_breached", state.fort_stage))
        end
        if state.phase == ATTACKING and state.timer_final == nil then
            -- Recover the original charge time when this mod is reloaded into an ongoing siege.
            state.timer_started_at = state.timer_started_at or (state.army and state.army.charge_at)
            if state.timer_started_at and (state.fort_stage == "boss_defeated" or Managers.state.game_mode:is_game_mode_ended()) then
                local ended_at = state.fort_stage == "boss_defeated" and state.fort_since or Managers.time:time("game")
                state.timer_final = elapsed_at(ended_at)
                mod:network_send("helms_siege_time_end", "others", state.epoch, state.timer_final)
            end
        end
    end
    if state.fort_stage == "hall_horn" or state.fort_stage == "boss_ready" then
        fortress.update_arrival(state,network,Managers.time:time("game"))
    end
    fortress.draw_fade(state, Managers.time:time("game"))
    if fortress.update_exit(state, dt) then
        mod:echo("The exit portal could not be shown. Stand at the marker on the field to finish the mission.")
    end
    if state.sauron_id or state.sauron_unit then finale.present(state,network,Managers.time:time("game")) end
    if state.sauron_stage_wait then receive_stage("boss_fighting",state.sauron_live_reveal,network) end
    if state.balrog_id or state.balrog_unit then balrog.present(state,network,Managers.time:time("game")) end
    finish_attack_audio()
    update_chant_acoustics()
    if state.helms_endless then
        local ok, problem = pcall(endless.present, state, dt)
        if not ok and state.ring_fault ~= problem then
            state.ring_fault = problem
            if mod.warning then mod:warning("Endless fire: %s", tostring(problem)) end
        end
    end
    if state.phase == IDLE then
        if network.is_server and state.lever_ready then show_waypoint(lever.target()) end
        local player = Managers.player:local_player()
        local unit = alive_player(player)
        if unit and aiming(unit) and ScriptUnit.extension(unit, "input_system"):get("interact", true) then
            request(player, "pull")
        end
    end
end

-- Retire the visit's playing IDs before releasing its custom bank.
function M.reset()
    if not state or not state.world then return end
    fortress.reset_fade(state)
    fortress.reset_exit(state)
    remove_waypoint()
    if Managers.world and Managers.world:has_world("level_world") and Managers.world:world("level_world") == state.world then
        for _, key in ipairs({"march_id", "cry_id", "horde_id"}) do
            stop_sound(state[key])
        end
    end
    if state.bank then
        pcall(Wwise.unload_bank, BANK)
    end
    if state.endless and Managers.state and Managers.state.network and Managers.state.network.is_server then
        pcall(endless.record_run, state, state.endless, "left")
    end
    endless.reset()
    lever.reset()
    ready_door.reset()
    breaches.reset()
    army.reset(state)
    navigation.reset()
    fort_doors.reset()
    finale.reset()
    balrog.reset(state.world)
    table.clear(state)
    state.reset_lever = lever.reset
    state.reset_ready_door = ready_door.reset
    state.reset_breaches = breaches.reset
    state.reset_navigation = navigation.reset
    state.reset_fort_doors = fort_doors.reset
    state.reset_finale = finale.reset
    state.reset_balrog = balrog.reset
end

return M

