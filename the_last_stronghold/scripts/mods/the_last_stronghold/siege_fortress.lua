local M = {}
local stages = {"stairs", "hallway", "gate_approach", "gate_defense", "gate_breached", "hall_retreat", "hall_defense",
    "upper_retreat", "upper_defense", "horn", "returning", "hall_horn", "boss_ready", "boss_fighting", "boss_defeated"}
local ordinal = {}
for index, name in ipairs(stages) do ordinal[name] = index end
-- How long each hold lasts, in seconds, by the mission's difficulty: the breach after the timber gate falls, the
-- Great Hall's defence, and the upstairs hold counted from the moment the upstairs passage opens. The harder
-- settings hold for longer (the user's ask of 2026-11-21, "on higher difficulties - less healing and more time";
-- the Cataclysm times are the user's own, the Legend times are the ones they first asked for on every setting).
-- Nothing else is timed from these: each stage's monster comes a fixed time after its own stage starts and the
-- reinforcements keep coming for as long as a stage lasts.
local holds = {
    default = {85, 85, 120},     -- Recruit, Veteran, Champion: 1:25, 1:25, 2:00 (as before)
    hardest = {175, 120, 150},   -- Legend: 2:55, 2:00, 2:30
    cataclysm = {180, 180, 210}, -- Cataclysm: 3:00, 3:00, 3:30
}
holds.cataclysm_2, holds.cataclysm_3 = holds.cataclysm, holds.cataclysm
local function hold(index)
    local difficulty = Managers.state and Managers.state.difficulty
    local name = difficulty and difficulty.get_difficulty and difficulty:get_difficulty()
    return (holds[name] or holds.default)[index]
end
local function breach_seconds() return hold(1) end
local function hall_seconds() return hold(2) end
local function tower_seconds() return hold(3) end
local horn_seconds, fade_out_seconds = 20, 3
local arrival_grace, max_arrival_wait, fade_in_seconds = 3, 5, 1.5
-- The longest a guest's screen stays black waiting for the horn's recall to land its hero in the Great Hall, counted
-- from the guest's own start of the hall stage. The host sends the move again every 2 s until the guest confirms it,
-- so a free hero lands within a few seconds; one still not landed by then is shown the hall all the same.
local guest_wait_limit = 15

local checkpoints = {
    stairs = {-26.185, -71.935, 2.845, -17.983, -65.049, 14.757},
    cliff_arch = {-34.60, -79.60, 18.10, -29.18, -74.71, 24.00},
    hallway = {-45.923, -45.593, 18.746, -39.827, -35.966, 25.298},
    gate = {-68.00, -16.50, 6.10, -59.20, -4.80, 10.65},
    -- The Great Hall, from 0.8 m inside its doors (which hang at y = -62.12) to its back wall: the defence starts
    -- the moment a player has stepped through the doorway. It used to wait for a player at the centre of the hall.
    main_hall = {-77.00, -101.00, 18.15, -53.00, -62.90, 21.20},
    -- The upper room, from wall to wall. The stair's top step is at y = -62.75 and its landing runs to y = -61, where
    -- the room opens; a player still on the stair or the landing is outside the box. It used to wait for a player
    -- at the Horn Room door at the far end of the passage. (The name is kept for the stage logic below.)
    horn_door = {-77.80, -60.60, 27.30, -49.00, -50.50, 30.20},
}

local challenge_mod
-- Siege Challenge's team kill target for each defense, by difficulty (Recruit, Veteran, Champion, Legend, Cataclysm).
-- Sized for the waves in siege_army.lua (challenge_sizes: 60, 75, 90, 110, 130, every 45 s): the Deeping Wall is its
-- 173-strong opening charge and part of the next wave, the wall's breach about three quarters of a wave, every later
-- hold about a wave and a half. The user's friend, 2026-11-28, after playing the first values (20 to 110, with waves of
-- 18 to 38): "make more enemies spawn in the starting rounds"; the user chose Classic-sized waves. Cataclysm's wall was
-- 250 until the user, 2026-11-30, after the tally fix: "maybe raise form 250 to 300 ... seems to easy", "set it to 300".
local kill_targets = {
    outer_wall    = {150, 170, 190, 220, 300},
    wall_breached = {45, 55, 70, 85, 100},
    gate_defense  = {90, 110, 135, 165, 195},
    gate_breached = {90, 110, 135, 165, 195},
    hall_defense  = {90, 110, 135, 165, 195},
    upper_defense = {90, 110, 135, 165, 195},
}

-- Check a position against a box given as {x0, y0, z0, x1, y1, z1}.
local function inside(box, p)
    return p.x >= box[1] and p.y >= box[2] and p.z >= box[3]
        and p.x <= box[4] and p.y <= box[5] and p.z <= box[6]
end

-- Each defense's whole fighting area, measured on the installed walking mesh (2026-11-29). The first areas were a
-- 15 m band along the Deeping Wall, a box round the breach and the Classic checkpoint boxes in the keep, which left out
-- the wall's foot, the Great Hall's west aisle and its porch (the user's friend: "kills dont count ... also the zones
-- could be bigger"; the user: Siege Challenge keeps Classic's waypoints and rally points).
local wall_area = {-47, -46, -12, 50, 2, 14}      -- the whole wall and its breach, 20 m of ground on either side
local gate_area = {-86, -42, -2, -44, 22, 22}      -- the ramp, the gate's towers and court, the road to the keep stair
local challenge_areas = {
    outer_wall = wall_area, wall_breached = wall_area,
    gate_defense = gate_area, gate_breached = gate_area,
    hall_defense = {-83, -104, 16, -50, -42, 25.5},  -- the Great Hall, its west aisle, doorway, porch and steps
    upper_defense = {-83, -70, 22, -44, -45, 33},    -- the upper room, its window ladders and the top of the hall stair
}

-- Whether a position lies in the given defense's fighting area.
local function challenge_area(stage, p)
    local area = p and challenge_areas[stage]
    return area and inside(area, p) or false
end

-- Return the objective that can currently earn credit, including both sides of the Deeping Wall explosion.
local function challenge_stage(s)
    if not s or not s.helms_challenge or not s.timer_started_at then return end
    if s.fort_stage then return kill_targets[s.fort_stage] and s.fort_stage end
    if not s.wall_at then return "outer_wall" end
    if not s.balrog_spawned_at then return "wall_breached" end
end

-- Resolve projectiles, fire, pets with a native owner, and direct blows to the party member credited by VT2.
local function hero_for_attacker(attacker)
    if not attacker or not Unit.alive(attacker) then return end
    local player = AiUtils.get_actual_attacker_player(attacker)
    local hero = player and player.player_unit
    if hero and Unit.alive(hero) then return hero end
end

local function challenge_hero(killer, blow)
    return hero_for_attacker(killer) or blow and (
        hero_for_attacker(blow[DamageDataIndex.SOURCE_ATTACKER_UNIT]) or hero_for_attacker(blow[DamageDataIndex.ATTACKER]))
end

-- A hero tied up waiting for a teammate to free them (the game's assisted respawn).
local function tied(unit)
    local status = ScriptUnit.has_extension(unit, "status_system")
    return status and status.is_ready_for_assisted_respawn and status:is_ready_for_assisted_respawn() and true or false
end

-- Select a native difficulty's kill quota; the higher Cataclysm variants share Cataclysm's target.
local function challenge_target(stage)
    local rank = Managers.state.difficulty:get_difficulty_rank()
    return kill_targets[stage][math.max(1, math.min(5, rank - 1))]
end

-- Return the authoritative tally and the required native monster deaths for one defense.
local function challenge_progress(s)
    local stage = challenge_stage(s)
    if not stage then return end
    local monsters, required = challenge_mod.helms_challenge_monsters(s, stage)
    return stage, s.helms_challenge_kills and s.helms_challenge_kills[stage] or 0, challenge_target(stage), monsters, required
end

local function challenge_complete(s, stage)
    local current, kills, target, monsters, required = challenge_progress(s)
    return current == stage and kills >= target and monsters >= required
end

-- Record hostile deaths once on the mission host. Director retirement and off-area kills never increase the quota.
function M.install_challenge(owner, visit)
    challenge_mod = owner
    owner.helms_challenge_progress = challenge_progress
    owner.helms_challenge_complete = challenge_complete
    owner.helms_challenge_hero = challenge_hero
    owner.helms_challenge_area = function(s, p, stage)
        return challenge_area(stage or challenge_stage(s), p)
    end
    -- No marker of its own during a defense: Siege Challenge shows Classic's waypoints (siege_sequence.lua falls back
    -- to the stage's own objective position, and the holds have none). The user, 2026-11-28: "i dont know why it
    -- changed the waypoint and meet up".
    owner.helms_challenge_marker = function() return nil end
    -- A party kill counts when the hero who made it stands inside the defense's area; where the enemy falls does not
    -- matter, so a defender inside may shoot out at the field, and one outside earns nothing for an enemy inside. The
    -- user, 2026-11-29: "the kills should count as long as only the players are in the area not enimies".
    owner.helms_challenge_killed = function(director, victim, bb, killer, blow)
        local s, network = visit()
        local stage = challenge_stage(s)
        if not stage or not network or not network.is_server or director ~= Managers.state.conflict then return end
        local side = Managers.state.side
        if not bb or not bb.side or not side:is_enemy_by_side(side:get_side_from_name("heroes"), bb.side) then return end
        local hero = challenge_hero(killer, blow)
        if not hero or not HEALTH_ALIVE[hero] or tied(hero) then return end
        if not challenge_area(stage, Unit.world_position(hero, 0)) then return end
        -- One death counts once: only the same death reported again within the same moment is refused. The game
        -- reuses an enemy's unit and its blackboard for a later spawn, so keying on the pair (as this did) refused every
        -- kill of a reused enemy: live on Cataclysm the tally stalled near 190 with the host inside the area (a duo,
        -- 2026-11-29: "after reaching about 192 kills on the tracker, it just stopped counting any kills").
        local counted = s.helms_challenge_counted
        if not counted then
            counted = setmetatable({}, {__mode = "k"})
            s.helms_challenge_counted = counted
        end
        local now = Managers.time:time("game")
        if counted[victim] and now - counted[victim] < 1 then return end
        counted[victim] = now
        local kills = s.helms_challenge_kills or {}
        s.helms_challenge_kills = kills
        kills[stage] = math.min((kills[stage] or 0) + 1, challenge_target(stage))
    end
end

-- Check a living human's feet against the checkpoint on the correct storey. A tied-up hero does not count: they were
-- put there by the respawn, they did not walk there. (The user, 2026-11-25: the party stayed in the Great Hall when
-- its hold ended, a friend died, came back tied up in the upper room, and that started the upstairs hold.)
local function occupied(box)
    for _, player in pairs(Managers.player:human_players()) do
        local unit = player.player_unit
        if unit and HEALTH_ALIVE[unit] and Unit.alive(unit) and not tied(unit) then
            local p = Unit.world_position(unit, 0)
            if inside(box, p) then return true end
        end
    end
    return false
end

-- Discard stale network updates and accept an authoritative snapshot that skips past missed stages.
function M.is_newer(current, stage)
    return ordinal[stage] ~= nil and ordinal[stage] > (ordinal[current] or 0)
end

-- Open the Great Hall entrance for the retreat, then rebuild it when the summit horn sounds.
function M.hall_open(stage)
    local index = ordinal[stage] or 0
    return (index >= ordinal.hall_retreat and index < ordinal.returning) or index >= ordinal.boss_fighting
end

-- Restore the scene clock from a snapshot without replaying the tower horn.
function M.sync_horn_age(s, stage, now, age)
    if (stage == "returning" or stage == "hall_horn") and type(age) == "number" and age >= 0 and age < math.huge then
        s.fort_since = math.min(s.fort_since, now - age)
        if stage == "hall_horn" then s.fort_hall_started = s.fort_since end
    end
end

-- A hero tied up waiting for a teammate to free them (the game's assisted respawn) is not moved by the horn's recall:
-- the respawn has already carried them to a berth at the back of the Great Hall, and the tie holds them there.
function M.bound(unit)
    local status = unit and ScriptUnit.has_extension(unit, "status_system")
    return status and status.is_ready_for_assisted_respawn and status:is_ready_for_assisted_respawn() and true or false
end

-- Time the local entrance from this defender's confirmed Hall landing, even if the native teleport RPC was delayed.
-- A guest waits for that landing only with a free hero, and not for ever. Two guests tied up when the horn was blown
-- never landed (the tie holds a hero in place, so the move never reached the hall), and their screens stayed black
-- with Sauron hidden from them (the user, 2026-11-24: "they died and i blew the horn and sauron is invisble for them").
-- A tied-up hero is in the hall already, so for one the hall is shown at once, as on the host.
function M.update_arrival(s, network, now)
    if not s.fort_hall_started or s.fort_local_arrived_at then return end
    local player = Managers.player:local_player()
    local unit = player and player.player_unit
    local ticket = network.is_server and s.fort_returns and s.fort_returns[player]
    local arrived = unit and ((ticket and ticket.arrived and ticket.unit == unit)
        or (s.fort_landings_received and s.fort_landings_received[unit]))
    local waiting = not arrived and not network.is_server and unit and ALIVE[unit] and HEALTH_ALIVE[unit]
    if waiting and (M.bound(unit) or now >= s.fort_hall_started + guest_wait_limit) then
        arrived, waiting = true, false
    end
    if arrived then s.fort_local_arrived_at = now end
    s.fort_wait_for_local_arrival = waiting or nil
    s.fort_local_screech_at = (s.fort_local_arrived_at or s.fort_hall_started + max_arrival_wait) + arrival_grace
end

-- Release the local overlay only while its original UI world still exists.
function M.reset_fade(s)
    if s.horn_fade_gui and Managers.world and Managers.world:has_world("top_ingame_view")
            and Managers.world:world("top_ingame_view") == s.horn_fade_world then
        World.destroy_gui(s.horn_fade_world, s.horn_fade_gui)
    end
    s.horn_fade_gui, s.horn_fade_world = nil, nil
end

-- Draw over the HUD during recall without taking control of the game's loading or cutscene transitions.
function M.draw_fade(s, now)
    local opacity = 0
    if s.fort_stage == "returning" then
        local age = now - s.fort_since
        opacity = math.min((age - horn_seconds + fade_out_seconds) / fade_out_seconds, 1,
            (horn_seconds + max_arrival_wait + fade_in_seconds - age) / fade_in_seconds)
    elseif s.fort_stage == "hall_horn" or s.fort_stage == "boss_ready" then
        local arrived = s.fort_local_arrived_at or (s.fort_hall_started and s.fort_hall_started + max_arrival_wait)
        if s.fort_wait_for_local_arrival then opacity = 1
        elseif arrived then opacity = math.min(1, 1 - (now - arrived) / fade_in_seconds) end
    end
    if opacity <= 0 then
        if s.horn_fade_gui then M.reset_fade(s) end
        return
    end
    if not Managers.world:has_world("top_ingame_view") then return end
    local world = Managers.world:world("top_ingame_view")
    if world ~= s.horn_fade_world then
        s.horn_fade_world = world
        s.horn_fade_gui = World.create_screen_gui(world, "immediate")
    end
    local w, h = Application.resolution()
    Gui.rect(s.horn_fade_gui, Vector3(0, 0, 1000), Vector2(w, h), Color(math.floor(255 * opacity + .5), 0, 0, 0))
end

-- Anchor each event to the host mission clock when it starts.
function M.enter(s, stage, now)
    local prior, since = s.fort_stage, s.fort_since
    s.fort_stage, s.fort_since = stage, now
    if stage == "gate_breached" and not s.helms_challenge then
        s.fort_since = s.gate_at or now
    elseif stage == "upper_retreat" then
        s.fort_upper_opened_at = not s.helms_challenge and prior == "hall_defense" and since + hall_seconds() or now
    elseif stage == "hall_horn" then
        s.fort_hall_started = now
    end
end

-- Determine at most one eligible transition from the host's current objective.
function M.next_stage(s, now, return_party)
    local stage = s.fort_stage
    if s.helms_challenge then
        if stage == "gate_defense" then
            if s.gate_at and challenge_complete(s, stage) then return "gate_breached" end
            return
        elseif stage == "gate_breached" then
            if challenge_complete(s, stage) then return "hall_retreat" end
            return
        elseif stage == "hall_defense" then
            if challenge_complete(s, stage) then return "upper_retreat" end
            return
        elseif stage == "upper_retreat" then
            if occupied(checkpoints.horn_door) then return "upper_defense" end
            return
        elseif stage == "upper_defense" then
            if challenge_complete(s, stage) then return "horn" end
            return
        end
    end
    if not stage then
        if s.wall_at and s.balrog_defeated then return "stairs" end
    elseif stage == "stairs" then
        if occupied(checkpoints.stairs) or occupied(checkpoints.cliff_arch) then
            return "hallway"
        end
    elseif stage == "hallway" then
        if occupied(checkpoints.hallway) then return "gate_approach" end
    elseif stage == "gate_approach" then
        if occupied(checkpoints.gate) then return "gate_defense" end
    elseif stage == "gate_defense" then
        if s.gate_at then return "gate_breached" end
    elseif stage == "gate_breached" then
        if now >= s.fort_since + breach_seconds() then return "hall_retreat" end
    elseif stage == "hall_retreat" then
        if occupied(checkpoints.main_hall) then return "hall_defense" end
    elseif stage == "hall_defense" then
        if now >= s.fort_since + hall_seconds() then return "upper_retreat" end
    elseif stage == "upper_retreat" or stage == "upper_defense" then
        if now >= (s.fort_upper_opened_at or s.fort_since) + tower_seconds() then return "horn" end
        if stage == "upper_retreat" and occupied(checkpoints.horn_door) then return "upper_defense" end
    elseif stage == "returning" then
        if now >= s.fort_since + horn_seconds then return "hall_horn" end
    elseif stage == "hall_horn" then
        if return_party() and not s.fort_party_arrived_at then s.fort_party_arrived_at = now end
        local arrived = math.min(s.fort_party_arrived_at or math.huge, s.fort_since + max_arrival_wait)
        if now >= arrived + arrival_grace then return "boss_ready" end
    elseif stage == "boss_ready" or stage == "boss_fighting" then
        return_party()
    end
end

-- The way out after Sauron falls: the game's own end-of-mission dome, standing on the field in the middle of the
-- ground where the army formed. The game's unit is shown as it is, but the game's exit logic is not attached to it
-- (that expects a unit placed in the level, with its own type, shading set and navigation volume). This module
-- opens the dome and decides when the party has left, with the game's own numbers (EndZoneSettings: a 5 m dome
-- that opens in half a second and ends the mission after three seconds with everyone inside).
local EXIT = {5.90, 26.00, -5.85}
local EXIT_UNIT = "units/gameplay/end_zone/end_zone_01"
local EXIT_RADIUS = 5
-- The game opens its dome at 20 m. This one opens from 30 m, so it is open by the time the party steps off the
-- causeway on to the field.
local EXIT_OPEN_RANGE = 30
local EXIT_ANIMATION = .5
local EXIT_HOLD = 3
-- As in the game, one player waiting in the dome ends the mission after a minute even if another stays behind.
local EXIT_LONG_HOLD = 60
local EXIT_FILTER = "filter_player_ray_projectile_static_only"

local function set_dome(x, scale)
    if x.node then Unit.set_local_scale(x.unit, x.node, Vector3(scale, scale, scale)) end
    for i = 0, Unit.num_lights(x.unit) - 1 do
        Light.set_intensity(Unit.light(x.unit, i), scale * scale * scale)
    end
end

-- Stand the dome on the ground found at the spot, closed, exactly as EndZoneExtension.init leaves it.
local function place_exit(s)
    local x = {world = s.world, z = EXIT[3], timer = 0, open = false, held = 0, waited = 0}
    s.exit = x
    local hit, ground = PhysicsWorld.immediate_raycast(World.physics_world(s.world), Vector3(EXIT[1], EXIT[2], EXIT[3] + 4),
        Vector3(0, 0, -1), 8, "closest", "collision_filter", EXIT_FILTER)
    if hit then x.z = ground.z end
    -- Spawning a unit whose package is not loaded stops the game, so a missing dome is skipped. The mission can
    -- still be finished at the marker.
    if not Application.can_get("unit", EXIT_UNIT) then
        x.missing = true
        return x
    end
    local unit = World.spawn_unit(s.world, EXIT_UNIT, Vector3(EXIT[1], EXIT[2], x.z), Quaternion.identity())
    x.unit = unit
    x.node = Unit.has_node(unit, "ap_dome_scaler") and Unit.node(unit, "ap_dome_scaler") or nil
    x.dome = Unit.has_visibility_group(unit, "dome") or nil
    set_dome(x, 0)
    if x.dome then Unit.set_visibility(unit, "dome", false) end
    return x
end

local function distance_to_exit(x, unit)
    local p = Unit.world_position(unit, 0)
    local dx, dy, dz = p.x - EXIT[1], p.y - EXIT[2], p.z - x.z
    return dx * dx + dy * dy + dz * dz
end

-- Every peer shows the dome for itself: it swells open while any hero or bot is near and closes when they leave.
-- Only the two events the game's own script sends at those moments are sent to the unit. Its "activate" event is
-- never sent, because the unit answers that one by asking for the exit logic that is not attached here.
-- Returns true once, on the frame the dome could not be shown, so the caller can say so.
function M.update_exit(s, dt)
    if s.fort_stage ~= "boss_defeated" or not s.world then return end
    local x = s.exit
    local report = false
    if not x or x.world ~= s.world then
        x = place_exit(s)
        report = x.missing == true
    end
    local unit = x.unit
    if not unit or not Unit.alive(unit) then return report end
    local near = false
    for _, player in pairs(Managers.player:human_and_bot_players()) do
        local hero = player.player_unit
        if hero and Unit.alive(hero) and distance_to_exit(x, hero) <= EXIT_OPEN_RANGE * EXIT_OPEN_RANGE then
            near = true
            break
        end
    end
    if near ~= x.open then
        x.open = near
        Unit.flow_event(unit, near and "opening_end_zone" or "closing_end_zone")
        if near and x.dome then Unit.set_visibility(unit, "dome", true) end
    end
    local timer = math.max(0, math.min(EXIT_ANIMATION, x.timer + (near and dt or -dt)))
    if timer ~= x.timer then
        x.timer = timer
        local t = timer / EXIT_ANIMATION
        set_dome(x, t * t * (3 - 2 * t))
        if timer == 0 and x.dome then Unit.set_visibility(unit, "dome", false) end
    end
    return report
end

-- Host: the party has left once every living human player who can still walk has stood in the dome together for
-- three seconds. Bots do not count, and neither does a player who is dead or lying wounded outside it.
function M.party_in_exit(s, dt)
    local x = s.exit
    if s.fort_stage ~= "boss_defeated" or not x then return false end
    local inside, outside = 0, 0
    for _, player in pairs(Managers.player:human_players()) do
        local unit = player.player_unit
        if unit and Unit.alive(unit) and HEALTH_ALIVE[unit] then
            if distance_to_exit(x, unit) <= EXIT_RADIUS * EXIT_RADIUS then
                inside = inside + 1
            else
                local status = ScriptUnit.has_extension(unit, "status_system")
                local down = status and status.is_disabled_non_temporarily and status:is_disabled_non_temporarily()
                if not down then outside = outside + 1 end
            end
        end
    end
    x.held = inside > 0 and outside == 0 and x.held + dt or 0
    x.waited = inside > 0 and x.waited + dt or 0
    return x.held >= EXIT_HOLD or x.waited >= EXIT_LONG_HOLD
end

-- Remove the dome while the level it stands in still exists.
function M.reset_exit(s)
    local x = s.exit
    s.exit = nil
    if x and x.unit and Managers.world and Managers.world:has_world("level_world")
            and Managers.world:world("level_world") == x.world and Unit.alive(x.unit) then
        World.destroy_unit(x.world, x.unit)
    end
end

return M
