local M = {}
local WALL, BOTH, GATE = 1, 2, 3
-- The gate has 100 points. A Bomb Rat that detonates at the doors takes 25, one that blows up within four metres
-- of them (shot on the last stretch) takes 10, and each enemy door-strike takes that breed's own strike damage.
-- A defender's own weapon no longer harms the gate: a swing that touched a door leaf used to take 25, and in both
-- playtests of November 20 the gate fell within 50 seconds with no enemy strike on it and at most two Bomb Rats.
-- Set PLAYER_HIT back to 25 to restore that.
local GATE_HEALTH, PLAYER_HIT = 100, 0
-- Since 2026-11-23 the gate's Bomb Rats come in an unbroken stream, about twice as many as the waves before on
-- Cataclysm (siege_army.lua, GATE_STREAMS; the user: "Need a ton more bomb rats for the front gate expicelally on
-- cata"). Every loss of the gate is divided by its toughness for the difficulty being played, about the factor the
-- Bomb Rats were multiplied by, so the fight at the doors lasts about as long as before, without its gaps.
-- By difficulty rank: 2 Recruit, 3 Veteran, 4 Champion, 5 Legend, 6 any Cataclysm.
local GATE_TOUGHNESS = {[2] = 1.1, [3] = 1.1, [4] = 1.2, [5] = 1.3, [6] = 1.7}
local function gate_toughness()
    local difficulty = Managers.state.difficulty
    local name = difficulty and difficulty.get_difficulty and difficulty:get_difficulty()
    if type(name) == "string" and name:find("cataclysm", 1, true) then return GATE_TOUGHNESS[6] end
    local rank = difficulty and difficulty.get_difficulty_rank and difficulty:get_difficulty_rank() or 4
    return GATE_TOUGHNESS[math.max(2, math.min(5, rank))]
end
local CARRIER_BLAST, NEAR_BLAST = 25, 10
-- Eight fighters strike the doors at once since 2026-11-23 (siege_patrols.lua, front), the second row a metre further
-- back: a door strike reaches DOOR_REACH metres further than the breed's own weapon, and each takes STRIKE_SHARE of the
-- breed's strike damage, so eight wear the doors down about as fast as four did (on Cataclysm a strike took 3 points
-- before the toughness; unopposed, eight at full damage would break the gate in about twenty seconds).
local DOOR_REACH, STRIKE_SHARE = 1.0, .5
-- On Cataclysm a Bomb Rat's blast takes a little less from the gate (the user, 2026-11-23: "also on cata since more
-- bomb rats make them do a tiny bit less dmg to the door"): CATA_BOMB_SHARE of its points, before the toughness, so at
-- the doors 25 x .85 / 1.7 = 12.5 points (eight break the gate where seven did) and beside them 5.0. 1 restores it.
local CATA_BOMB_SHARE = .85
local function bomb_share()
    local difficulty = Managers.state.difficulty
    local name = difficulty and difficulty.get_difficulty and difficulty:get_difficulty()
    return type(name) == "string" and name:find("cataclysm", 1, true) and CATA_BOMB_SHARE or 1
end
-- The gate gives way GATE_DEADLINE seconds into its fight, whatever is left of it (the user, 2026-11-23, passing on a
-- friend's feedback: "make the gate break no matter what after 1:30", since a Huntsman, Bounty Hunter or Engineer in
-- the nests can shoot every Bomb Rat for no ammunition). It was 6:22. Holding it that long is rewarded (the same
-- feedback: "if the gate breaks automatically, they get a heal by the respawns ... makes them fall back"): healing
-- draughts are put out on the porch outside the Great Hall doors, where heroes come back during the gate's stages
-- (siege_supply_layout.lua, group gate_reward), and everyone is told.
-- On Cataclysm it holds for 3:00 (the user, 2026-11-25: "for cata make it 3 min please"). Read by the host when the
-- gate's fight starts; guests are told when it gives way.
local GATE_DEADLINE, CATA_GATE_DEADLINE = 90, 180
local function gate_deadline()
    local difficulty = Managers.state.difficulty
    local name = difficulty and difficulty.get_difficulty and difficulty:get_difficulty()
    return type(name) == "string" and name:find("cataclysm", 1, true) and CATA_GATE_DEADLINE or GATE_DEADLINE
end
local HELD_MESSAGE = "The gate gives way, but you held it long enough: healing waits on the porch by the Great Hall doors."
local FILTER = "filter_player_ray_projectile_static_only"
local mod, presentation, current_visit, harm_gate

local function game_time()
    return Managers.time:time("game")
end

-- Return the authoritative visit for hostile AI, timers and accepted player damage.
local function authoritative()
    local s, network = current_visit()
    if network and network.is_server then return s end
end

-- Arm the wall blast when the opening charge starts.
function M.start(s)
    if s.wall_due then return end
    -- Endless times the wall from its rounds (siege_endless.lua sets wall_due as the fourth round begins).
    if not s.helms_challenge and not s.helms_endless then s.wall_due = s.timer_started_at + 180 end
    s.gate_health = s.gate_health or GATE_HEALTH
end

-- Encode the two independent destroyed sites while retaining the original wall-first protocol values.
local function stage_of(s)
    if s.gate_at then return s.wall_at and BOTH or GATE end
    return s.wall_at and WALL or 0
end

-- Supply elapsed motion time and the first site destroyed when both sites are already open.
function M.snapshot(s)
    local now = game_time()
    return stage_of(s), s.wall_at and math.max(0,now-s.wall_at) or 0,
        s.gate_at and math.max(0,now-s.gate_at) or 0,
        s.wall_at ~= nil and s.gate_at ~= nil and s.gate_at < s.wall_at
end

local function valid_age(age)
    return type(age) == "number" and age >= 0 and age < math.huge
end

-- Merge only newly destroyed sites; restore a missed earlier animation silently before the live impact.
function M.receive(s, stage, wall_age, gate_age, live, gate_first)
    if (stage ~= WALL and stage ~= BOTH and stage ~= GATE) or not valid_age(wall_age) or not valid_age(gate_age)
            or stage == BOTH and gate_age > wall_age and gate_first ~= true then return end
    local wall = (stage == WALL or stage == BOTH) and not s.wall_at
    local gate = (stage == GATE or stage == BOTH) and not s.gate_at
    if not wall and not gate then return end
    local now = game_time()
    if wall then s.wall_at = now-wall_age end
    if gate then s.gate_at, s.gate_health = now-gate_age, 0 end
    s.breach_stage = stage_of(s)
    if live then
        if wall and gate then
            presentation.update(s.world,0,gate_first == true,gate_first ~= true,gate_age,wall_age)
            if gate_first then presentation.breach_wall(s.world) else presentation.breach_gate(s.world) end
        elseif wall then presentation.breach_wall(s.world)
        else presentation.breach_gate(s.world) end
    end
end

-- Publish the full state after a single transition, permitting a dropped earlier packet to recover.
local function broadcast(s, site, age)
    local _,wall_age,gate_age = M.snapshot(s)
    local stage
    if site == WALL then
        stage,wall_age = s.gate_at and BOTH or WALL,age
    else
        stage,gate_age = s.wall_at and BOTH or GATE,age
    end
    local first = stage == BOTH and gate_age > wall_age
    M.receive(s,stage,wall_age,gate_age,true,first)
    mod:network_send("helms_siege_breach","others",s.epoch,stage,wall_age,gate_age,first)
end

-- Open the timber gate to damage only after defenders reach the Workshop checkpoint and its siege arrives.
local function gate_under_siege(s)
    return s and s.fort_stage == "gate_defense" and s.wall_at and s.helms_gate_assault_enabled and not s.gate_at
end

-- Preserve the Workshop fallback interval from the arrival of the siege at the gate.
function M.update(s, dt, is_host, on_wall_breach)
    local now = game_time()
    if is_host then
        local timed_wall = not s.helms_challenge and s.wall_due and now >= s.wall_due
        if not s.wall_at and (timed_wall or s.helms_challenge and s.timer_started_at
                and mod.helms_challenge_complete(s, "outer_wall")) then
            if s.helms_challenge then s.wall_due = now end
            if on_wall_breach then on_wall_breach(s,now) end
            broadcast(s,WALL,now-s.wall_due)
        end
        if gate_under_siege(s) then
            -- Endless has no deadline: its gate falls to the Bomb Rats and the door strikes, or to a boss round.
            if not s.helms_challenge and not s.helms_endless then
                s.gate_due = s.gate_due or (s.helms_gate_assault_at or now) + gate_deadline()
            end
            if s.gate_health == 0 then broadcast(s,GATE,0)
            elseif s.helms_challenge and mod.helms_challenge_complete(s, "gate_defense")
                    or not s.helms_challenge and s.gate_due and now >= s.gate_due then
                s.helms_gate_held = now
                if mod.info then
                    mod:info("HD_GATE_HELD epoch=%s health=%.0f",tostring(s.epoch),s.gate_health or GATE_HEALTH)
                end
                mod:echo(HELD_MESSAGE)
                mod:network_send("helms_siege_gate_held","others",s.epoch)
                broadcast(s,GATE,s.helms_challenge and 0 or now-s.gate_due)
            end
        end
    end
    local _,wall_age,gate_age = M.snapshot(s)
    presentation.update(s.world,dt,s.gate_at ~= nil,s.wall_at ~= nil,gate_age,wall_age)
end

-- Endless (host): the gate and keep arenas begin with the Deeping Wall already down, and the keep's with the timber gate
-- too, shown as long fallen (no blast). Returns what to send the guests (helms_endless_sites).
local ENDLESS_AGE = 600
function M.endless_sites(s, gate_too)
    local stage = gate_too and BOTH or WALL
    local gate_age = gate_too and ENDLESS_AGE or 0
    M.receive(s, stage, ENDLESS_AGE, gate_age, false, false)
    s.wall_due = s.wall_due or game_time() - ENDLESS_AGE
    return stage, ENDLESS_AGE, gate_age
end

-- Tell every player how much of the gate is left each time it loses another quarter.
local function report_gate(s)
    local quarter = math.ceil(s.gate_health/25)
    if s.gate_health > 0 and quarter < (s.gate_reported or 4) then
        s.gate_reported = quarter
        local percent = quarter*25
        mod:echo("The gate is breaking! %d%% left.",percent)
        mod:network_send("helms_siege_gate_health","others",s.epoch,percent)
    end
end

-- Take points off the gate, record the cause in the host's log and report each quarter lost.
function harm_gate(s, amount, cause)
    amount = amount / gate_toughness()
    local before = s.gate_health or GATE_HEALTH
    s.gate_health = math.max(0,before-amount)
    s.gate_harm = s.gate_harm or {}
    s.gate_harm[cause] = (s.gate_harm[cause] or 0)+before-s.gate_health
    if mod.info and (cause ~= "strike" or math.floor(before/10) ~= math.floor(s.gate_health/10) or s.gate_health == 0) then
        mod:info("HD_GATE epoch=%s health=%.0f cause=%s amount=%.1f rats=%.0f strikes=%.0f players=%.0f",tostring(s.epoch),
            s.gate_health,cause,amount,s.gate_harm.bomb_rat or 0,s.gate_harm.strike or 0,s.gate_harm.player or 0)
    end
    report_gate(s)
end

-- Bound player contacts to the two fitted timber leaves and the game's melee reach from the hero.
local function near_gate(x,y,z)
    return type(x) == "number" and math.abs(x+63.6) <= 2.55
        and type(y) == "number" and math.abs(y+9.322) <= .31
        and type(z) == "number" and z >= 7.17 and z <= 12.79
end

-- Confirm the identified player's unobstructed strike against the host's actual closed gate collider.
local function accept_player(s, player, sequence, x, y, z)
    local unit = player and not player.bot_player and player.player_unit
    if not gate_under_siege(s) or not unit or not ALIVE[unit] or not HEALTH_ALIVE[unit] or s.gate_health == 0
            or not valid_age(sequence) or sequence%1 ~= 0 or sequence < 1
            or not near_gate(x,y,z) then return end
    local contact = Vector3(x,y,z)
    local feet = Unit.world_position(unit,0)
    local origin = Vector3(feet.x,feet.y,feet.z+1.35)
    local reach = Vector3.distance(contact,origin)
    if reach <= .001 or reach > 3.5 then return end
    s.gate_player_hits = s.gate_player_hits or {}
    local previous = s.gate_player_hits[unit]
    local now = game_time()
    if previous and (sequence <= previous.sequence or now-previous.time < .12) then return end
    local hit,_,_,_,actor = PhysicsWorld.immediate_raycast(World.physics_world(s.world),origin,
        Vector3.normalize(contact-origin),reach+.18,"closest","collision_filter",FILTER)
    if not hit or not actor or not presentation.is_gate_unit(Actor.unit(actor)) then return end
    s.gate_player_hits[unit] = {sequence=sequence,time=now}
    if PLAYER_HIT > 0 then harm_gate(s,PLAYER_HIT,"player") end
end

-- Report one verified contact per owner-side attack; the authority alone decides health and destruction.
local function report_player(action, started, unit, contact)
    local s, network = current_visit()
    if not s or not s.epoch or s.gate_at or not started or not contact then return end
    local player = Managers.player:local_player()
    if not player or player.bot_player or player.player_unit ~= unit or not HEALTH_ALIVE[unit] then return end
    if s.gate_last_action == action and s.gate_last_start == started then return end
    s.gate_last_action, s.gate_last_start = action,started
    s.gate_local_sequence = (s.gate_local_sequence or 0)+1
    if network.is_server then
        accept_player(s,player,s.gate_local_sequence,contact.x,contact.y,contact.z)
    else
        mod:network_send("helms_siege_gate_hit",network.network_transmit.server_peer_id,
            s.epoch,s.gate_local_sequence,contact.x,contact.y,contact.z)
    end
end

-- Consume the environment hit selected by the player's three native weapon sweeps.
local function on_player_sweep(action, _, _, unit, contact, _, actor)
    if actor and presentation.is_gate_unit(unit) and Actor.unit(actor) == unit then
        report_player(action,action._action_time_started,action.owner_unit,contact)
    end
end

-- Include static doors in the shield's real directional strike volume, which ordinarily queries only dynamics.
local function on_player_slam(action, world, _, unit, settings)
    local s = current_visit()
    if not s or s.world ~= world or not s.epoch or s.gate_at or not settings.push_radius then return end
    local player = Managers.player:local_player()
    if not player or player.bot_player or player.player_unit ~= unit or not HEALTH_ALIVE[unit] then return end
    local view = ScriptUnit.extension(unit,"first_person_system")
    local origin = view:current_position()
    if math.abs(origin.x+63.6)>6 or math.abs(origin.y+9.322)>4 or math.abs(origin.z-9.97)>5 then return end
    local forward = Quaternion.forward(Unit.local_rotation(action.first_person_unit,0))
    local offset = settings.forward_offset or 1
    local radius = settings.push_radius
    local center = Vector3(origin.x+forward.x*offset,origin.y+forward.y*offset,origin.z+forward.z*offset)
    local x = math.max(-65.995,math.min(-61.205,center.x))
    local y = origin.y > -9.322 and -9.176 or -9.468
    local z = math.max(7.33,math.min(12.62,center.z))
    local contact = Vector3(x,y,z)
    if Vector3.distance(center,contact)>radius or not action:_is_infront_player(origin,forward,contact,settings.push_dot) then return end
    local hit,_,_,_,actor = PhysicsWorld.immediate_raycast(World.physics_world(world),origin,
        Vector3.normalize(contact-origin),Vector3.distance(origin,contact)+.18,"closest","collision_filter",FILTER)
    if hit and actor and presentation.is_gate_unit(Actor.unit(actor)) then
        report_player(action,action.time_to_hit,unit,contact)
    end
end

-- Filter combat callbacks down to living hostile AI on the approach to the actual Hornburg gate.
local function attacker_at_gate(unit, bb)
    local s = authoritative()
    if not gate_under_siege(s) or not bb or not bb.breed or bb.is_illusion
            or bb.attack_aborted or not HEALTH_ALIVE[unit] or not bb.action or not bb.action.damage then return end
    local pos = Unit.world_position(unit,0)
    if math.abs(pos.x + 63.6) > 9 or pos.y < -9.64 or pos.y > .7 or math.abs(pos.z-9.2) > 6 then return end
    local sides = Managers.state.side
    local attacker_side = sides.side_by_unit[unit]
    local heroes = sides:get_side_from_name("heroes")
    if not attacker_side or not heroes then return end
    for _, enemy in ipairs(heroes:get_enemy_sides()) do
        if enemy == attacker_side then return s,pos end
    end
end

-- Apply the breed's real difficulty-adjusted melee damage to the source gate's 100 hit points.
local function damage_gate(s, attacker, gate, action)
    local amount = DamageUtils.calculate_damage(action.damage,gate,attacker)
    if type(amount) ~= "number" or not (amount > 0) then return end
    harm_gate(s,amount*STRIKE_SHARE,"strike")
    if s.gate_health == 0 then broadcast(s,GATE,0) end
end

-- Apply one assigned patrol's native door-smash callback only when its weapon faces a closed gate leaf in reach.
local function patrol_impact(unit)
    local bb = BLACKBOARDS[unit]
    if not bb or not bb.helms_gate_attack or bb.helms_gate_attack.spent then return end
    bb.helms_gate_attack.spent = true
    local s, pos = attacker_at_gate(unit,bb)
    if not s or not s.wall_due or bb.action ~= bb.helms_gate_attack.action then return end
    local reach = (bb.breed.weapon_reach or bb.breed.radius) + DOOR_REACH
    local direction = Quaternion.forward(Unit.local_rotation(unit,0))
    local origin = Vector3(pos.x,pos.y,pos.z+1)
    local hit,_,_,_,actor = PhysicsWorld.immediate_raycast(bb.physics_world or World.physics_world(s.world),
        origin,direction,reach,"closest","collision_filter",FILTER)
    if hit and actor then
        local leaf = Actor.unit(actor)
        if presentation.is_gate_unit(leaf) then damage_gate(s,unit,leaf,bb.action) end
    end
end

-- Sample the same oriented melee volume the retail action uses and count a gate hit once per swing.
local function on_overlap(_, unit, bb, physics, t, action, attack, position, rotation, size, hit_units)
    local s = attacker_at_gate(unit,bb)
    if not s or not hit_units then return end
    if hit_units.helms_gate_hit then return end
    s.gate_swings = s.gate_swings or setmetatable({},{__mode="k"})
    if bb.attack_rotation and s.gate_swings[unit] == bb.attack_rotation then return end
    local actors, count = PhysicsWorld.immediate_overlap(physics,"position",position,"rotation",rotation,
        "size",size,"shape","oobb","types","both","collision_filter",FILTER)
    for i=1,count do
        local gate = Actor.unit(actors[i])
        if presentation.is_gate_unit(gate) then
            hit_units.helms_gate_hit = true
            s.gate_swings[unit] = bb.attack_rotation
            damage_gate(s,unit,gate,action)
            return
        end
    end
end

-- For basic melee animations, require the first solid surface within the actual weapon reach to be our gate.
local function on_animation(system, unit, event)
    if not system.is_server or event ~= "anim_cb_damage" then return end
    local bb = BLACKBOARDS[unit]
    if not bb or not bb.anim_cb_damage or not bb.attacking_target or not Unit.alive(bb.attacking_target)
            or bb.active_node and bb.active_node.anim_cb_damage then return end
    local s, pos = attacker_at_gate(unit,bb)
    if not s then return end
    local reach = bb.attack_range_flat or bb.action.weapon_reach or bb.breed.weapon_reach or bb.breed.radius
    if not reach or reach <= 0 then return end
    local origin = Vector3(pos.x,pos.y,pos.z + 1)
    local forward = Quaternion.forward(Unit.local_rotation(unit,0))
    local hit, _, _, _, actor = PhysicsWorld.immediate_raycast(bb.physics_world or World.physics_world(s.world),
        origin,forward,reach,"closest","collision_filter",FILTER)
    if hit and actor then
        local gate = Actor.unit(actor)
        if presentation.is_gate_unit(gate) then damage_gate(s,unit,gate,bb.action) end
    end
end

-- Attach to verified retail melee contact paths; the persistent visit owns deadlines and gate health.
function M.install(owner, visit)
    mod, current_visit = owner, visit
    presentation = owner:dofile("scripts/mods/the_last_stronghold/breach_presentation")
    owner.helms_siege_patrol_impact = patrol_impact
    -- A Bomb Rat's blast: at the doors, or (near = true) within a few metres of them.
    owner.helms_bomb_gate = function(visit, near)
        local s = authoritative()
        if s == visit and gate_under_siege(s) and s.gate_health ~= 0 then
            harm_gate(s,(near and NEAR_BLAST or CARRIER_BLAST)*bomb_share(),"bomb_rat")
            if s.gate_health == 0 then broadcast(s,GATE,0) end
        end
    end
    owner:network_register("helms_siege_gate_health",function(sender,epoch,percent)
        local s,network = current_visit()
        if s and network and not network.is_server and s.epoch and s.epoch == epoch and network.network_transmit
                and sender == network.network_transmit.server_peer_id and type(percent) == "number" then
            mod:echo("The gate is breaking! %d%% left.",percent)
        end
    end)
    owner:network_register("helms_siege_gate_held",function(sender,epoch)
        local s,network = current_visit()
        if s and network and not network.is_server and s.epoch and s.epoch == epoch and network.network_transmit
                and sender == network.network_transmit.server_peer_id then
            mod:echo(HELD_MESSAGE)
        end
    end)
    owner:hook_safe("ActionSweep","_play_environmental_effect",on_player_sweep)
    owner:hook_safe("ActionShieldSlam","_hit",on_player_slam)
    owner:network_register("helms_siege_gate_hit",function(sender,epoch,sequence,x,y,z)
        local s = authoritative()
        if s and s.epoch and s.epoch == epoch then
            accept_player(s,Managers.player:player_from_peer_id(sender),sequence,x,y,z)
        end
    end)
    owner:hook_safe("AnimationSystem","animation_callback",on_animation)
    owner:hook_safe("BTMeleeOverlapAttackAction","overlap_checks",on_overlap)
    owner.helms_siege_breaches = function()
        local s = authoritative()
        if not s then return end

        local now = game_time()
        return s.wall_at ~= nil,s.gate_at ~= nil,s.wall_due and math.max(0,s.wall_due-now),
            s.gate_at and 0 or s.gate_due and math.max(0,s.gate_due-now),s.gate_health or GATE_HEALTH
    end
end

function M.reset()
    presentation.reset()
end

return M

