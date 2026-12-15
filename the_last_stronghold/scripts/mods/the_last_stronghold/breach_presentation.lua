local Presentation = {}
local fragments = get_mod("the_last_stronghold"):dofile("scripts/mods/the_last_stronghold/breach_fragments")
local PREFIX = "levels/the_last_stronghold/units/"
local CLOSED_GATE = PREFIX .. "siege_ramp_gate_leaf"
local FALLEN_GATE = PREFIX .. "siege_ramp_gate_fallen_leaf"
local WALL = PREFIX .. "deeping_wall_section"
local BROKEN_FACES = PREFIX .. "deeping_wall_broken_faces"
local SETTLED = PREFIX .. "deeping_wall_settled_collision"
local GRAVITY = 13.3
local peaks = {5.8, 7.2, 4.9, 6.3, 7.8, 5.7, 6.9}
local spins = {1, -1, 1, -1, -2, 1, 2}
local gates = {
    {hinge = {-66.002, -9.322, 7.312}, landed = {-65.075, -10.78, 7.403},
     tilt = {.31622777, -.63245553, .63245553, .31622777}, side = 1, delay = 0, duration = .98},
    {hinge = {-61.198, -9.322, 7.312}, landed = {-62.125, -11.04, 7.403},
     tilt = {.63245553, -.31622777, .31622777, .63245553}, side = -1, delay = .126, duration = 1.075},
}
local state

-- Recreate an engine vector where it is consumed so a script frame never retains temporary math objects.
local function vec(a)
    return Vector3(a[1], a[2], a[3])
end

-- Return a live unit that is owned by this level visit and loaded in the current world.
local function spawn(world, resource, position, rotation)
    if Application.can_get("unit", resource) then
        return World.spawn_unit(world, resource, position, rotation)
    end
end

-- Discard a local presentation unit and its native collider together.
local function remove(world, unit)
    if unit and Unit.alive(unit) then World.destroy_unit(world, unit) end
end

-- Keep offline-reconstructed or animated objects on the precise authored world transform.
local function place(unit, position, rotation)
    if unit and Unit.alive(unit) then
        Unit.set_local_position(unit, 0, position)
        Unit.set_local_rotation(unit, 0, rotation)
    end
end

-- Post a finite sound through the native positional Flow overload used by the game's breakable props.
local function sound(world, event, position)
    local handle = WwiseWorld.trigger_event(Managers.world:wwise_world(world), event, false, position)
    state.events[#state.events+1] = {event = event, id = handle}
end

-- Spawn a retail self-terminating impact effect with the scale of this particular contact.
local function particles(world, effect, position, size)
    if Application.can_get("particles", effect) then
        local id = World.create_particles(world, effect, position, Quaternion.identity(), Vector3(size, size, size))
        state.particles[#state.particles+1] = {effect = effect, id = id}
    end
end

-- Drop references or remove owned units when reloading while this level world is still alive.
function Presentation.reset()
    if state and Managers.world and Managers.world:has_world("level_world")
            and Managers.world:world("level_world") == state.world then
        remove(state.world, state.wall)
        remove(state.world, state.broken_faces)
        remove(state.world, state.landed_collision)
        for i = 1, #gates do remove(state.world, state.gates[i]) end
        for i = 1, #fragments do remove(state.world, state.fragments[i]) end
    end
    state = nil
end

-- Create a fresh visit on a world change while allowing unresolved resources to appear on later frames.
local function visit(world)
    if not world then return false end
    if not state or state.world ~= world then
        Presentation.reset()
        state = {world = world, gates = {}, fragments = {}, gate_contact = {}, landed = {}, solid = {},
                 events = {}, particles = {}, gate_age = 0, wall_age = 0}
    end
    return true
end

-- Return the pair of native gate units that may receive enemy weapon contacts before collapse.
function Presentation.is_gate_unit(unit)
    return unit ~= nil and state ~= nil and not state.gate_open
        and (unit == state.gates[1] or unit == state.gates[2])
end

-- Give both leaves distinct initial hinge yaws so their faces meet at the centre seam.
local function closed_rotation(g)
    return Quaternion.axis_angle(Vector3.up(), g.side == 1 and 0 or math.pi)
end

-- Compute the initial shudder, hinge release, accelerating fall and final short floor rebound.
local function gate_pose(g, age)
    local t = math.max(0, age - g.delay)
    local q0 = closed_rotation(g)
    local q1 = Quaternion.multiply(Quaternion.axis_angle(Vector3.up(), -.21*g.side), q0)
    local final = Quaternion.from_elements(g.tilt[1], g.tilt[2], g.tilt[3], g.tilt[4])
    local origin, finish = vec(g.hinge), vec(g.landed)
    local kick = .13
    local kicked = origin + Vector3(.04*g.side, -.22, .07)
    if t < kick then
        local u = t/kick
        return origin + (kicked-origin)*u, Quaternion.lerp(q0,q1,u)
    elseif t < g.duration then
        local u = (t-kick)/(g.duration-kick)
        local drop = .18*u + .82*u*u
        local position = kicked + (finish-kicked)*u + Vector3(0,0,.28*4*u*(1-u))
        return position, Quaternion.lerp(q1,final,drop)
    elseif t < g.duration+.22 then
        local u = (t-g.duration)/.22
        local lift = math.sin(math.pi*u)*(1-u)
        return finish+Vector3(0,0,.105*lift), Quaternion.multiply(Quaternion.axis_angle(Vector3(0,1,0),.055*g.side*lift),final)
    end
    return finish,final
end

-- Remove the entire native blockade before animating collision-free copies of the original two leaves.
local function open_gate(world, live, age)
    if state.gate_open then return end
    state.gate_open, state.gate_live, state.gate_age = true, live, age or 0
    for i=1,#gates do
        remove(world,state.gates[i])
        state.gates[i] = nil
    end
    if live then
        sound(world,"Play_props_break_door_break",Vector3(-63.60,-9.23,9.82))
        particles(world,"fx/hit_wood_hollow_slash",Vector3(-64.02,-9.12,9.26),2.2)
        particles(world,"fx/hit_wood_hollow_slash",Vector3(-63.19,-9.13,10.22),1.8)
        particles(world,"fx/hit_dirt_blunt",Vector3(-63.61,-9.05,7.52),1.5)
    end
end

-- Animate a wall fragment on its timed ballistic arc and end at its independently surveyed support pose.
local function fragment_pose(f, i, age)
    local start, finish = f.start, f.landing
    local vz = math.sqrt(2*GRAVITY*peaks[i])
    local duration = (vz+math.sqrt(vz*vz+2*GRAVITY*(start[3]-finish[3])))/GRAVITY
    local delay = (i-1)*.024
    local elapsed = math.max(0,age-delay)
    local progress = math.min(1,elapsed/duration)
    local yaw = Quaternion.axis_angle(Vector3.up(),math.rad(f.yaw_degrees)*progress)
    if progress >= 1 then return vec(finish),yaw,true end
    local from, to = vec(start), vec(finish)
    local position = from + (to-from)*progress
    position.z = start[3]+vz*elapsed-.5*GRAVITY*elapsed*elapsed
    local axis = Vector3.normalize(Vector3(.51+.075*i,(-1)^i*.72,.19))
    local tumble = Quaternion.axis_angle(axis,2*math.pi*spins[i]*progress)
    return position,Quaternion.multiply(yaw,tumble),false
end

-- Detach the actual wall section and start the one-shot grate explosion for present players.
local function open_wall(world, live, age)
    if state.wall_open then return end
    state.wall_open, state.wall_live, state.wall_age = true,live,age or 0
    remove(world,state.wall)
    state.wall = nil
    state.broken_faces = spawn(world,BROKEN_FACES,Vector3.zero(),Quaternion.identity())
    if live then
        sound(world,"Play_props_barrel_explosion",Vector3(13.0048,-24.9682,-5.5382))
        particles(world,"fx/wpnfx_barrel_explosion",Vector3(13.0048,-24.918,-5.40),1.85)
        particles(world,"fx/military_end_event_explosion_01",Vector3(13.00,-22.02,-4.07),1.35)
    end
end

-- Trigger the collapse once on a live encounter transition.
function Presentation.breach_gate(world)
    if visit(world) then open_gate(world,true,0) end
end

-- Trigger the timed wall blast once on a live encounter transition.
function Presentation.breach_wall(world)
    if visit(world) then open_wall(world,true,0) end
end

-- Once both fallen leaves lie still they become solid (the user, 2026-11-22: "when the gate is blown the doors have
-- no collision"). The falling copies have no collider so the fall cannot catch anyone; at rest each is swapped for
-- the closed leaf, the same model with its collision, at exactly the landed pose. The west leaf leans across the
-- doorway of the west gate tower's room, so that room now has its own way out (a stair and a hatch, map_props.lua).
-- Enemies do not use collision and still walk the passage as before.
local function settle_leaves(world)
    if not state.gate_done then return end
    for i, g in ipairs(gates) do
        if not state.solid[i] then
            local position, rotation = gate_pose(g, math.huge)
            local solid = spawn(world, CLOSED_GATE, position, rotation)
            if solid then
                remove(world, state.gates[i])
                state.gates[i], state.solid[i] = solid, true
            end
        end
    end
end

-- Keep the two authoritative gate leaves present and retain their final collapsed pose after impact.
local function update_gates(world)
    for i,g in ipairs(gates) do
        local unit = state.gates[i]

        if not unit or not Unit.alive(unit) or (state.gate_open and not state.gate_done) then
            local pos, rot
            if state.gate_open then pos,rot = gate_pose(g,state.gate_age)
            else pos,rot = vec(g.hinge),closed_rotation(g) end
            if not unit or not Unit.alive(unit) then
                state.solid[i] = nil
                state.gates[i] = spawn(world,state.gate_open and FALLEN_GATE or CLOSED_GATE,pos,rot)
            else place(unit,pos,rot) end
        end
        if state.gate_open and state.gate_age >= g.delay+g.duration and not state.gate_contact[i] then
            state.gate_contact[i] = true
            if state.gate_live then
                local position = vec(g.landed)+Vector3(0,-2.4,.18)
                particles(world,"fx/hit_wood_hollow_slash",position,1.65)
                particles(world,"fx/hit_dirt_blunt",position,2)
                sound(world,i==1 and "Play_props_break_door_pieces_fall" or "Play_props_break_door_bars_fall",position)
            end
        end
    end
    state.gate_done = state.gate_open and state.gate_age >= gates[2].delay+gates[2].duration+.24
    settle_leaves(world)
end

-- Rebuild the same intact wall or final rubble on each peer and activate the settled static collider once.
local function update_wall(world)
    if not state.wall_open then
        if not state.wall or not Unit.alive(state.wall) then
            state.wall = spawn(world,WALL,Vector3.zero(),Quaternion.identity())
        end
        return
    end
    if not state.broken_faces or not Unit.alive(state.broken_faces) then
        state.broken_faces = spawn(world,BROKEN_FACES,Vector3.zero(),Quaternion.identity())
    end
    local all_landed = true
    for i,f in ipairs(fragments) do
        local unit = state.fragments[i]
        if not state.landed[i] or not unit or not Unit.alive(unit) then
            local pos,rot,landed = fragment_pose(f,i,state.wall_age)
            if not unit or not Unit.alive(unit) then
                state.fragments[i] = spawn(world,f.resource,pos,rot)
            else place(unit,pos,rot) end
            if landed and not state.landed[i] then
                state.landed[i] = true
                if state.wall_live then
                    particles(world,"fx/hit_dirt_blunt",Vector3(pos.x,pos.y,pos.z-.52),2.15)
                end
            end
        end
        if not state.landed[i] then all_landed = false end
    end
    if all_landed and (not state.landed_collision or not Unit.alive(state.landed_collision)) then
        state.landed_collision = spawn(world,SETTLED,Vector3.zero(),Quaternion.identity())
    end
end

-- Apply live or snapshot time to both independent breach sites and catch joining players up silently.
function Presentation.update(world,dt,gate_open,wall_open,gate_age,wall_age)
    if not visit(world) then return end
    if gate_open and not state.gate_open then open_gate(world,false,gate_age or 10) end
    if wall_open and not state.wall_open then open_wall(world,false,wall_age or 10) end
    if state.gate_open then state.gate_age = math.max(state.gate_age,gate_age or (state.gate_age+dt)) end
    if state.wall_open then state.wall_age = math.max(state.wall_age,wall_age or (state.wall_age+dt)) end
    update_gates(world)
    update_wall(world)
end

-- Expose the actual spawned units and native effect handles to the in-game breach observer.
function Presentation.debug_state()
    return state
end

return Presentation


