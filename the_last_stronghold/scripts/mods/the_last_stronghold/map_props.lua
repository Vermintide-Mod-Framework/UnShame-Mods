-- Native Vermintide 2 set dressing at the original Helm's Deep prop positions.
-- The layout (prop_layout.lua) is generated and fit-tested against the installed geometry by
-- work/map-props-v1/build_prop_layout.py. Every unit is a plain static native prop: its own meshes and
-- collision, no flow, no lights, all resources in packages the map loads (several only with this level, such as
-- Castle Drachenfels's, so they are not available in the Keep).
local MapProps = {}
local mod = get_mod and get_mod("the_last_stronghold")

local state = nil

-- The Great Hall's furniture can be broken (the user, 2026-11-21: "make the tables in the great hall breakable by
-- players and enimies"): its five long tables and the benches beside them. A player's blow or shot that lands on
-- one counts against it; so does every enemy that pushes past it, and a monster smashes it at once. The host keeps
-- the count and tells everyone when a piece breaks; the piece is then removed on every player's game with a burst
-- of splinters and the game's door-breaking sound. The walkable mesh was built around the furniture, so enemies
-- still walk round the place where a piece stood; players can cross it.
--   hits       player blows or shots a piece takes
--   trample    enemy-seconds of pushing past a piece takes (one enemy beside it for a second is one)
--   half       half the size of its solid box (across, along, up) and where the box's centre lies from the unit's origin
local BREAKABLE = {
    ["units/props/farmlands/farmlands_prop_wooden_table_01"] = {
        hits = 4, trample = 10, half = {.475, .888, .5}, centre = {0, 0, .47} },
    ["units/props/generic/generic_prop_wood_bench_01"] = {
        hits = 2, trample = 5, half = {1.51, .28, .26}, centre = {0, .27, .24} },
}
-- Only furniture standing in the Great Hall (its floor is at 18.8; the armory's tables carry the supplies and stay).
local HALL = { x = {-71, -55}, y = {-100.5, -74}, z = {18.5, 19.5} }
local MELEE_REACH, MELEE_CONE = 2.4, .5
local SHOT_REACH = 40
local ENEMY_REACH = .9
local MONSTER_REACH = 2.2
local TRAMPLE_INTERVAL = .25
local SPLINTERS = "fx/hit_wood_hollow_slash"
local BREAK_SOUND = "Play_props_break_door_pieces_fall"
-- The plates and tankards laid on the tables are the level's own units: when a table breaks they fall to the floor
-- instead of hanging in the air (the user, 2026-11-22: "please fix the plates and cups form floating when a table is
-- destroyed"). Each falls under gravity from where it stood, drifting a little off the table's line, and comes to
-- rest on the hall floor: a plate flat, a tankard on its side (as the level's own fallen tankards lie). The drift
-- and turn come from each dish's own position, so every player sees the same fall; a late joiner finds them on
-- the floor. {resource, height of its origin above the floor when at rest, lies on its side}
local DISHES = {
    { "levels/the_last_stronghold/units/hornburg_dinner_plate", .015, false },
    { "levels/the_last_stronghold/units/keep_tankard", .072, true },
}
-- The level does not name its tankards as above: it places the Keep's own tankard unit, known to the script only by
-- the hash of its name (8BD9862700357CEA), so World.units_by_resource cannot find them (the first in-game test found
-- the plates and no tankard). They are found instead as the level's units standing exactly where the dining layout put
-- the ten tankards on the breakable tables (work/map-castle-polish/props/dining-layout.json). {x, y, z}
local LEVEL_TANKARDS = {
    {-66.4234, -94.8971, 19.7187}, {-67.3334, -95.1371, 19.7196}, {-59.5549, -95.1551, 19.7190}, {-60.4549, -94.9351, 19.7170},
    {-59.7267, -78.9179, 19.7191}, {-60.5567, -79.2079, 19.7887}, {-67.1607, -78.6651, 19.7194}, {-66.2751, -78.9797, 19.7176},
    {-66.0462, -87.3847, 19.7192}, {-67.0369, -87.6694, 19.7196},
}
local DISH_FLOOR, DISH_GRAVITY = 18.80, 9.81
local DISH_DRIFT = { .12, .38 }
-- The south-east corner of the terrace in front of the Great Hall: the east wall is drawn 0.35 m longer than its
-- collision, which left a pocket a hero could step through and fall out of the map (2026-11-21). Three of the
-- game's invisible one-metre blocks stand in the pocket, from the floor up. They take up no walkable floor: they
-- start where the east wall's own collision ends (y = -60.92) and reach past the drawn corner.
local BLOCK = "units/whitebox/whitebox_cube_1x1_invis_mover_blocker"
local PLUGS = { {-49.2, -61.42, 19.3}, {-49.2, -61.42, 20.3}, {-49.2, -61.42, 21.3} }
-- The pillars of the terrace in front of the Great Hall are drawn but were never given collision: "the puillars
-- outside the hallroom arent solid players walk right htrough them" (the user, 2026-11-21). The survey in
-- work/map-hall-tables/pillars.py compares the drawn map with its collision at body height and finds eighteen,
-- in six rows of three. Each gets three of the same invisible blocks, floor to three metres. A block is a metre
-- across and the pillars are 0.5 to 0.9 m, so a pillar is solid a little beyond what is seen. Enemies do not use
-- collision and still pass through them.
local PILLAR_ROWS = {
    { -77.90, {-50.50, -55.75, -60.65} },
    { -72.75, {-50.35, -55.65, -60.80} },
    { -67.50, {-50.35, -55.65, -60.80} },
    { -59.75, {-50.35, -55.65, -60.80} },
    { -54.50, {-50.35, -55.65, -60.80} },
    { -49.35, {-50.40, -55.70, -60.60} },
}
local PILLAR_FLOOR = 18.8

local function server()
    local network = Managers.state and Managers.state.network
    return network and network.is_server, network
end

-- A guest's question to the host for what it missed (the broken furniture, the ladders' states). It is first asked
-- once the siege's own handshake has an answer (siege_sequence.lua, mod.helms_siege_linked: before that nothing gets
-- through), then, while unanswered, after 3 s and twice as long each time up to every 30 s. They had been asked every
-- 3 s for good (slowed on 2026-11-25 with the siege's own retries, so a guest whose messages are stuck does not keep
-- adding to the queue).
local ASK_FIRST, ASK_CAP = 3, 30
local function ask_host(record, name, now, network)
    if record.told or now < (record.ask_at or 0) or not network or not network.network_transmit
            or not network.network_transmit.server_peer_id then return end
    if mod.helms_siege_linked and not mod.helms_siege_linked() then return end
    record.ask_gap = record.ask_gap and math.min(ASK_CAP, record.ask_gap * 2) or ASK_FIRST
    record.ask_at = now + record.ask_gap
    mod:network_send(name, network.network_transmit.server_peer_id)
end

-- A point in a piece's own frame: across, along, up from the centre of its box.
local function into_box(piece, x, y, z)
    local dx, dy = x - piece.cx, y - piece.cy
    return dx * piece.cos + dy * piece.sin, -dx * piece.sin + dy * piece.cos, z - piece.cz
end

-- How far a point is from a piece's box (0 inside), and the nearest point of the box in the piece's frame.
local function box_distance(piece, x, y, z)
    local lx, ly, lz = into_box(piece, x, y, z)
    local h = piece.kind.half
    local nx = math.max(-h[1], math.min(h[1], lx))
    local ny = math.max(-h[2], math.min(h[2], ly))
    local nz = math.max(-h[3], math.min(h[3], lz))
    return math.sqrt((lx - nx)^2 + (ly - ny)^2 + (lz - nz)^2), nx - lx, ny - ly, nz - lz
end

-- Where a ray from the eye first meets a piece's box, as a distance along the ray, or nothing.
local function ray_distance(piece, ex, ey, ez, fx, fy, fz, reach)
    local ox, oy, oz = into_box(piece, ex, ey, ez)
    local dx, dy = fx * piece.cos + fy * piece.sin, -fx * piece.sin + fy * piece.cos
    local near, far = 0, reach
    local origin, direction, half = {ox, oy, oz}, {dx, dy, fz}, piece.kind.half
    for axis = 1, 3 do
        local o, d, h = origin[axis], direction[axis], half[axis] + .12
        if math.abs(d) < 1e-6 then
            if o < -h or o > h then return end
        else
            local a, b = (-h - o) / d, (h - o) / d
            if a > b then a, b = b, a end
            near, far = math.max(near, a), math.min(far, b)
            if near > far then return end
        end
    end
    return near
end

-- The level's dishes resting on each breakable piece, found once when the furniture is spawned.
local function gather_dishes(world)
    -- Every candidate unit with the row (DISHES) that says how it lies once fallen.
    local candidates, seen = {}, {}
    for _, dish in ipairs(DISHES) do
        for _, unit in ipairs(World.units_by_resource(world, dish[1])) do
            if not seen[unit] then seen[unit] = true; candidates[#candidates + 1] = { unit, dish } end
        end
    end
    local tankards = 0
    -- Only the level's own placed units, as the game's LevelHelper reads them: the whole world's list (World.units)
    -- holds handles the engine asserts on when asked for a position, which no pcall catches (the second in-game test
    -- crashed there on entering the map).
    local ok, level = pcall(LevelHelper.current_level, LevelHelper, world)
    if ok and level then
        for _, unit in ipairs(Level.units(level)) do
            if not seen[unit] and Unit.alive(unit) then
                local p = Unit.world_position(unit, 0)
                for _, t in ipairs(LEVEL_TANKARDS) do
                    if math.abs(p.x - t[1]) < .02 and math.abs(p.y - t[2]) < .02 and math.abs(p.z - t[3]) < .02 then
                        seen[unit] = true
                        candidates[#candidates + 1] = { unit, DISHES[2] }
                        tankards = tankards + 1
                        break
                    end
                end
            end
        end
    end
    local found = 0
    for _, candidate in ipairs(candidates) do
        local unit, dish = candidate[1], candidate[2]
        local p = Unit.world_position(unit, 0)
        for _, piece in pairs(state.pieces) do
            local lx, ly, lz = into_box(piece, p.x, p.y, p.z)
            local h = piece.kind.half
            if math.abs(lx) <= h[1] + .1 and math.abs(ly) <= h[2] + .1 and lz > h[3] - .25 and lz < h[3] + .35 then
                local q = Unit.world_rotation(unit, 0)
                local qx, qy, qz, qw = Quaternion.to_elements(q)
                piece.dishes = piece.dishes or {}
                piece.dishes[#piece.dishes + 1] = { unit = unit, x = p.x, y = p.y, z = p.z, q = { qx, qy, qz, qw },
                    rest = dish[2], side = dish[3] }
                found = found + 1
                break
            end
        end
    end
    state.dish_count, state.level_tankards = found, tankards
end

-- A number in [0, 1) that depends only on a position, the same on every player's game.
local function position_noise(x, y, salt)
    local s = math.sin(x * 12.9898 + y * 78.233 + salt * 37.719) * 43758.5453
    return s - math.floor(s)
end

local function dish_landing(dish)
    local turn = position_noise(dish.x, dish.y, 1) * 2 * math.pi
    local reach = DISH_DRIFT[1] + (DISH_DRIFT[2] - DISH_DRIFT[1]) * position_noise(dish.x, dish.y, 2)
    local spin = position_noise(dish.x, dish.y, 3) * 2 * math.pi
    local upright = Quaternion.axis_angle(Vector3.up(), spin)
    local rest = dish.side and Quaternion.multiply(upright, Quaternion.axis_angle(Vector3(1, 0, 0), math.pi / 2)) or upright
    local rx, ry, rz, rw = Quaternion.to_elements(rest)
    return dish.x + math.cos(turn) * reach, dish.y + math.sin(turn) * reach, DISH_FLOOR + dish.rest, { rx, ry, rz, rw }
end

-- Let a broken piece's dishes fall (quiet: put them straight on the floor, for a late joiner).
local function drop_dishes(piece, quiet)
    if not piece.dishes then return end
    local now = Managers.time and Managers.time:time("game") or 0
    for _, dish in ipairs(piece.dishes) do
        if Unit.alive(dish.unit) and not dish.falling then
            for i = 1, Unit.num_actors(dish.unit) do
                local actor = Unit.actor(dish.unit, i)
                if actor then
                    Actor.set_collision_enabled(actor, false)
                    Actor.set_scene_query_enabled(actor, false)
                end
            end
            local x, y, z, q = dish_landing(dish)
            dish.to, dish.to_q = { x, y, z }, q
            dish.falling = { start = quiet and -math.huge or now, time = math.sqrt(2 * math.max(.05, dish.z - z) / DISH_GRAVITY) }
            state.falling = state.falling or {}
            state.falling[#state.falling + 1] = dish
        end
    end
end

-- Every frame on every player's game: move the falling dishes; a dish that has landed is left where it lies.
local function tend_dishes(now)
    if not state.falling or #state.falling == 0 then return end
    for i = #state.falling, 1, -1 do
        local dish = state.falling[i]
        local t = now - dish.falling.start
        local u = math.min(1, t / dish.falling.time)
        if Unit.alive(dish.unit) then
            local to = dish.to
            local z = math.max(to[3], dish.z - .5 * DISH_GRAVITY * math.min(t, dish.falling.time) ^ 2)
            if u >= 1 then z = to[3] end
            Unit.set_local_position(dish.unit, 0, Vector3(dish.x + (to[1] - dish.x) * u, dish.y + (to[2] - dish.y) * u, z))
            local a = Quaternion.from_elements(dish.q[1], dish.q[2], dish.q[3], dish.q[4])
            local b = Quaternion.from_elements(dish.to_q[1], dish.to_q[2], dish.to_q[3], dish.to_q[4])
            Unit.set_local_rotation(dish.unit, 0, Quaternion.lerp(a, b, u))
        end
        if u >= 1 or not Unit.alive(dish.unit) then table.remove(state.falling, i) end
    end
end

local function remove_piece(index, quiet)
    local piece = state and state.pieces[index]
    if not piece or piece.broken then return end
    piece.broken = true
    local world = state.world
    if piece.unit and Unit.alive(piece.unit) then
        World.destroy_unit(world, piece.unit)
    end
    piece.unit, state.units[index] = nil, nil
    drop_dishes(piece, quiet)
    if quiet then return end
    if Application.can_get("particles", SPLINTERS) then
        local h = piece.kind.half
        for _, along in ipairs({-.6, 0, .6}) do
            local lx, ly = 0, along * h[2]
            if h[1] > h[2] then lx, ly = along * h[1], 0 end
            World.create_particles(world, SPLINTERS, Vector3(piece.cx + lx * piece.cos - ly * piece.sin,
                piece.cy + lx * piece.sin + ly * piece.cos, piece.cz + .2), Quaternion.identity())
        end
    end
    local wwise = Managers.world and Managers.world:wwise_world(world)
    if wwise then WwiseWorld.trigger_event(wwise, BREAK_SOUND, Vector3(piece.cx, piece.cy, piece.cz)) end
end

-- The host's decision that a piece is broken: everyone is told, late joiners are told when they ask.
local function break_piece(index)
    local piece = state and state.pieces[index]
    if not piece or piece.broken then return end
    remove_piece(index)
    mod:network_send("helms_prop_break", "others", index)
    if mod.info then mod:info("HD_PROP broken index=%d x=%.1f y=%.1f blows=%d trample=%.1f", index, piece.cx, piece.cy,
        piece.blows, piece.trampled) end
end

local function blow(index)
    local piece = state and state.pieces[index]
    if not piece or piece.broken then return end
    piece.blows = piece.blows + 1
    if piece.blows >= piece.kind.hits then break_piece(index) end
end

-- A local player's swing or shot (called by the siege script for every released attack of this player).
local function player_attack(action, melee)
    if not state or not next(state.pieces) then return end
    local player = Managers.player and Managers.player:local_player()
    local unit = player and player.player_unit
    if not unit or action.owner_unit ~= unit or not Unit.alive(unit) then return end
    local view = ScriptUnit.has_extension(unit, "first_person_system")
    if not view then return end
    -- One shot can be reported twice (the weapon's own release and its projectile); it counts once.
    local clock = Application.time_since_launch()
    if state.last_attack and clock - state.last_attack < .12 then return end
    state.last_attack = clock
    local eye, forward = view:current_position(), Quaternion.forward(view:current_rotation())
    local best, best_distance
    for index, piece in pairs(state.pieces) do
        if not piece.broken and (piece.cx - eye.x)^2 + (piece.cy - eye.y)^2 < (SHOT_REACH + 3)^2 then
            local distance
            if melee then
                local away, nx, ny, nz = box_distance(piece, eye.x, eye.y, eye.z)
                if away <= MELEE_REACH then
                    -- The nearest point of the box, turned back into the world, must lie within the swing's arc.
                    local wx, wy = nx * piece.cos - ny * piece.sin, nx * piece.sin + ny * piece.cos
                    local facing = away < .05 and 1 or (wx * forward.x + wy * forward.y + nz * forward.z) / away
                    if facing >= MELEE_CONE then distance = away end
                end
            else
                distance = ray_distance(piece, eye.x, eye.y, eye.z, forward.x, forward.y, forward.z, SHOT_REACH)
            end
            if distance and (not best_distance or distance < best_distance) then best, best_distance = index, distance end
        end
    end
    if not best then return end
    local host, network = server()
    if host then
        blow(best)
    elseif network and network.network_transmit and network.network_transmit.server_peer_id then
        mod:network_send("helms_prop_hit", network.network_transmit.server_peer_id, best)
    end
end

-- Host: enemies pushing past the furniture wear it down; a monster breaks it outright.
local function trample(now)
    if now < state.next_trample then return end
    local elapsed = math.min(1, now - (state.last_trample or now))
    state.next_trample, state.last_trample = now + TRAMPLE_INTERVAL, now
    local conflict = Managers.state.conflict
    if not conflict or not conflict.spawned_enemies or elapsed <= 0 then return end
    for _, unit in ipairs(conflict:spawned_enemies()) do
        if HEALTH_ALIVE[unit] and Unit.alive(unit) then
            -- Read from the unit itself: the game's position table holds last frame's vector at this point of
            -- the frame, and reading that stops with "Vector3 expected, got userdata" (a host's warning, 2026-11-21).
            local p = Unit.world_position(unit, 0)
            if p.y < HALL.y[2] + 3 and p.y > HALL.y[1] - 3 and p.z > HALL.z[1] - 1 and p.z < HALL.z[2] + 2 then
                local bb = BLACKBOARDS[unit]
                local monster = bb and bb.breed and bb.breed.boss
                for index, piece in pairs(state.pieces) do
                    if not piece.broken then
                        local away = box_distance(piece, p.x, p.y, piece.cz)
                        if monster and away <= MONSTER_REACH then
                            piece.trampled = piece.kind.trample
                        elseif away <= ENEMY_REACH then
                            piece.trampled = piece.trampled + elapsed
                        end
                        if piece.trampled >= piece.kind.trample then break_piece(index) end
                    end
                end
            end
        end
    end
end

local function broken_list()
    local list = {}
    for index, piece in pairs(state.pieces) do
        if piece.broken then list[#list + 1] = tostring(index) end
    end
    table.sort(list)
    return table.concat(list, ",")
end

-- Every frame after the props stand: the host counts the trampling; a guest asks once what is already broken.
local function tend()
    if not next(state.pieces) then return end
    local host, network = server()
    local now = Managers.time and Managers.time:time("game")
    if now then tend_dishes(now) end
    if not network or not now then return end
    if host then
        trample(now)
    else
        ask_host(state, "helms_prop_ask", now, network)
    end
end


-- ===================================================================================================================
-- The siege polish of 2026-11-22 (the user's list of fourteen screenshots). Everything below is spawned on every
-- player's game from the same tables; the window ladders' state is decided by the host and sent to the others.
-- ===================================================================================================================

-- Standing torches up the cliff stair (the user: "add some more torches to make it more obvious you need to go this
-- way"). The game's wooden torch stand with the flame and flickering light the map's wall torches use. One stands at
-- the foot, six alternate sides along the two flights, and one marks the top landing.
-- On the flights each stand sits on the stair's rim, its middle 5 cm beyond the edge of the 1.9 m treads, and the
-- stands have no collision (the user, after the first in-game pictures: "some are in the way like in the middle of the
-- steps make sure they are on the left and right side of each step out of the way of the player so they dont get
-- stuck"). {x, y, tread z}
local TORCH_UNIT = "units/props/standing_torch/standing_torch_wood_04"
local TORCH_FLAME = "fx/torch_06"
local TORCH_LIGHT = "units/lights/flickering_light_fire_small_intense"
local TORCH_FLAME_HEIGHT, TORCH_LIGHT_HEIGHT, TORCH_LIGHT_SCALE = 1.5, 1.8, 1.4
-- At the foot a single stand now stands on the second step at its far right (seen climbing), 0.2 m in from the rim
-- (the user, on the second pictures: remove the stand on the ground right of the stair foot, move the one on the left
-- of the bottom steps "to the far right of the steps").
local STAIR_TORCHES = {
    {-11.20, -57.20, 0.588},
    {-11.99, -60.51, 2.726}, {-16.81, -62.49, 5.981}, {-18.79, -67.31, 9.144},
    {-24.31, -68.59, 12.601}, {-26.28, -73.17, 15.784}, {-30.83, -75.04, 18.676},
    {-33.00, -76.40, 21.547},
}

-- A burning cart and crates across the dead end south of the cliff-stair top (the user: "add a big rock in this empty
-- space (Or a burning carage from vermintide 2 assets thats on fire) so people dont accidentally go the wrong way").
-- The way there is 4.5 m wide at y = -81.2 (x -36.5 to -32.0, floor 21.55). The game's own cart, crates and a
-- barricade, the Balrog's large flames and smoke, ground fires, a fire light and the lamp-oil fire sound. A row of the
-- game's invisible one-metre blocks two metres high behind it, and two on the rock shelf to its west, keep players from
-- climbing over; enemies have no business in the dead end and are not blocked. {unit, x, y, z, yaw degrees}
local BARRICADE_PROPS = {
    {"units/props/helmgart_props/helmgart_prop_carriage_01", -34.25, -81.25, 21.547, 95},
    {"units/props/generic/generic_prop_crate_01", -35.98, -81.05, 21.62, 12},
    {"units/props/generic/generic_prop_crate_01", -32.62, -81.45, 21.547, -20},
    {"units/props/generic/generic_prop_crate_01", -32.70, -81.30, 22.547, 35},
    {"units/props/helmgart_props/helmgart_wood_barrier_01", -35.10, -80.55, 21.547, 80},
}
local BARRICADE_FLAMES = { {-34.70, -81.25, 21.75}, {-33.45, -81.30, 21.85}, {-35.95, -81.05, 22.62} }
local BARRICADE_GROUND = { {-35.40, -80.90, 21.56}, {-32.95, -81.00, 21.56} }
local BARRICADE_SMOKE = { {-34.30, -81.30, 23.10} }
local BARRICADE_LIGHT = {-34.30, -80.40, 22.90}
local BARRICADE_LIGHT_SCALE = 1.6
local BARRICADE_BLOCKS = {
    {-36.0, -81.75, 22.05}, {-35.0, -81.75, 22.05}, {-34.0, -81.75, 22.05}, {-33.0, -81.75, 22.05}, {-32.5, -81.75, 22.05},
    {-36.0, -81.75, 23.05}, {-35.0, -81.75, 23.05}, {-34.0, -81.75, 23.05}, {-33.0, -81.75, 23.05}, {-32.5, -81.75, 23.05},
    {-39.6, -81.2, 22.22}, {-38.6, -81.2, 22.22}, {-39.6, -81.2, 23.22}, {-38.6, -81.2, 23.22},
}
local FIRE_LARGE = "fx/environment_fire_1m"
local FIRE_GROUND = "fx/environment_fire_1m"
local FIRE_SMOKE = "fx/environment_smoke_rising_02"
local FIRE_LIGHT = "units/lights/flickering_light_fire_big_calm"
local FIRE_SOUND = "Play_props_lamp_oil_fire"

-- The west gate tower's room. Once the fallen leaf of the timber gate lies solid across its doorway the room can trap
-- a player (the user: "that wall should have a ramp and a 1 way exit higher up so if someone is trapped in here they
-- can leave"). Since 2026-11-22 the way out is a ladder against the room's north wall, in place of the stair and the
-- ceiling hatch (the user: "in the bottom left room need the front gate you put stares please remove those stairs",
-- then "jaust make it so its a latter that goes up to the atop no need for a hatch you know make it a room wiht a
-- latter to escape"), standing up through an opening in the vault (the user: "theres no hole are latter shaft just
-- goes straifgh thtourgh concrete"). work/map-gate-waves/build_shaft.py opens the vault's strip from x -70.19 to
-- -69.38 between the north wall and y -9.33 and lines a stone shaft from there up to the floor of the nest over the
-- room (15.85). The ladder (three of the game's ladders stretched to TOWER_LADDER.stretch, 8.5 m) stands upright 3 cm
-- off the north wall, between the shaft's west side and the window niche (x -69.69 to -69.06), up to TOWER_HATCH: two
-- boards lying on the nest floor over the shaft, which close its top as seen from the room and from the nest. A player
-- at its foot looking at it gets "Climb up onto the gate", which lifts them onto the boards in the nest; there is no
-- way back down. It is solid at its foot like the siege ladders. The room: x -71.13 to -67.25, y -14.98 to the north
-- wall at -8.33, floor 7.316, vault crown 12.24, its doorway in the east wall (work/map-gate-waves/survey/rays.py).
local TOWER_LADDER = { foot = {-69.94, -8.36, 7.316}, toward = {0, 1}, lean = 0, segments = 3, stretch = .955,
    reach = 1.6, blocks = 2 }
local TOWER_HATCH = { unit = "units/architecture/generic/generic_wood_scaffold_plank_single_01", yaw = 90,
    scale = {.27, 1.08, .5}, boards = { {-69.99, -8.83, 15.8871}, {-69.575, -8.83, 15.8921} } }
local HATCH_EXIT = {-69.78, -9.0, 15.87}
local HATCH_EXIT_YAW = 180
-- The gate's two nest ladders climbed by a hero too (the user, 2026-11-23: "make the seig ladders on that section
-- climable for players as well incase they fall", "make these ladders climable incase a player falls"). At the foot of
-- one that stands (raised and solid), looking at it, the prompt reads Ladder / Climb up onto the gate, as at the tower
-- room's ladder, and lifts that player into the nest it leans on, beside its top (a place to stand reached from the
-- walk, work/map-rock-climbs/nest_exits.py); facing into the gate. A thrown-down ladder cannot be climbed.
-- {foot x of the ladder, exit x, y, z, yaw degrees}
local NEST_EXITS = { {-66.00, -68.45, -9.15, 15.88, 180}, {-61.21, -59.25, -9.15, 15.88, 180} }
local NEST_CLIMB_REACH = 1.8
-- The room burns once the gate is down (the user, 2026-11-23: "when the barrel rats brake down the front gates if someone
-- is in that room with the escape hatch they get blocked in and can just hang in there and avoid enimies can oyu make it
-- so when they brake through the door the floor catches fires and the hero takes dmg only in that room? so it makes htem
-- have to get out through the hatch"). From the moment the gate falls, on every game, ground fires burn over the room's
-- floor (the spot in front of the ladder left clear, so the way out shows), with a fire light, smoke under the vault and
-- the fire's sound. The host hurts every player standing in the room: damage every period seconds, from delay seconds
-- after the fall, with the level's own damage, as the game's flow damage node deals it (hit zone "full", type "level").
-- Not a downed player and not a bot (bots cannot take the ladder); nobody outside the room. room: {x0, y0, z0, x1, y1, z1}
local TOWER_FIRE = { room = {-71.13, -14.98, 7.0, -67.25, -8.33, 12.24}, delay = 2, period = .5, damage = 5,
    fires = { {-70.5, -14.2, 7.33}, {-69.2, -14.2, 7.33}, {-67.9, -14.2, 7.33}, {-70.5, -12.0, 7.33},
              {-69.2, -12.0, 7.33}, {-67.9, -12.0, 7.33}, {-67.9, -9.8, 7.33} },
    smoke = {-69.2, -11.6, 9.8}, light = {-69.2, -11.6, 8.4} }
-- The Horn of Magnus mouthpiece on the Hornburg's horn (the user, 2026-11-23: "the mouth peice to the horn is not the
-- in game vermintide 2 mouth peice horn from horn of magnus maybe can use that", "to calrify just the horn of magnus
-- mouth peice", and for its finish "Plain iron, safer"). The horn's mouth, where the "Blow the horn" prompt is, is the
-- west end of a small five-sided stone tube; the mouthpiece's collar goes over it with its lips pointing west at the
-- player. The unit is the Horn of Magnus horn cut down to its mouthpiece, in plain iron
-- (work/map-magnus-horn/build_mouthpiece.py). Its origin is the Magnus horn's own, far from the mouthpiece, so the
-- spawn point is out in the rock (work/map-magnus-horn/place_mouthpiece.py: 1.3 times the Magnus size, collar 6 cm
-- over the tube's end, lips at (-32.71, -57.27, 73.23)). It has no collision.
local HORN_MOUTHPIECE = { unit = "levels/the_last_stronghold/units/magnus_mouthpiece", position = {-22.4365, -51.9647, 67.1269},
    forward = {0.98202, 0.18736, 0.02328}, up = {-0.02370, 0.00000, 0.99972}, scale = 1.30 }

-- The carving beside the siege lever (the user, 2026-12-07: a carving "where everyone can see their names" for Ren and
-- Voidyll, who held the whole map as a duo three times on Cataclysm; "Straight into the armorys stone like someone took a
-- sharp knife", "TWO HELD THE DEEP" / "REN & VOIDYLL", on "the wall next to the lever"; built from the pale thin-cut
-- mockup they chose). A projected decal: the game's own stone-scratch decal unit with our picture
-- (work/map-carving/build_carving.py), on the armory wall left of the lever's pillar, where that mockup put it: on the line
-- of sight from the photo's eye (-71.35, -87.72, 20.40) through the mockup's middle, which meets the wall at `at`, and as
-- large as it looked there. That wall is 1.52 m behind the lever's face (the lever hangs on a deep pier; measured in the
-- game 2026-12-07: y -84.404 there, -85.928 on the pier), 3.316 m from the eye, so the picture (1.746 x 0.437 m on a wall
-- 1.786 m away) is 1.857 times larger: about 3.06 m of words, letters 20 and 24 cm tall. The box's y runs up the wall and
-- its z out of it, as the game lays its own scratches (Quaternion.look(along, normal)); `box` is how far the projection
-- reaches, half in front of the wall and half behind.
local DUO_CARVING = { unit = "levels/the_last_stronghold/units/duo_carving", at = {-73.760, -84.404, 21.673}, normal = {0, -1, 0},
    size = {3.2423, 0.8106}, box = 0.2 }

-- The upper room's windows (the user: "these windows should have enemies climbing over them if possible maybe make
-- them push a ladder to the window and we press E to throw the ladder down") and, since 2026-11-22, the two sniper
-- nests over the gate (the user: "hav enimies start putting latters up to sniper nests where caos warriors climb up
-- too and players can knock the latters down but they come back up"). Where each ladder stands and leans, where a
-- player aims to throw it and its climb are siege_navigation.lua's LADDERS (mod.helms_window_ladders); enemies climb
-- a standing ladder and drop in over the sill or the parapet. A player at the top can throw a ladder down: anyone
-- on it falls to their death, and the enemy raises it again after its group's `down` seconds.
-- Each siege ladder is three of the game's ladders made into one: a ladder is 3.02 m long with ten rungs about 0.29 m
-- apart, 0.19 m in from either end. Stretched to LADDER_STRETCH along their length and overlapping by 9 cm, the
-- three keep the same rung spacing across the joints and make one 10.4 m ladder whose top rests on the sill (the
-- user, on the first pictures: "the latters [are not] connected properly connect them please jsut shows two latters
-- on top of eachother").
local LADDER_UNIT = "units/props/helmgart_props/helmgart_prop_ladder_01"
local LADDER_STRETCH = 1.164
local LADDER_LENGTH, LADDER_SEGMENT = 3.019 * LADDER_STRETCH, 2.94 * LADDER_STRETCH
local LADDER_DOWN_ANGLE = math.rad(78)
local LADDER_FALL, LADDER_RAISE = .9, 1.6
local LADDER_REACH = 3.0
local LADDER_BREAK_SOUND = "Play_props_break_door_pieces_fall"
-- The two kinds of ladder. stages: the fortress stages in which the enemy keeps them up; assault: only while the
-- gate's assault runs and the gate stands; down: seconds a thrown ladder lies before it is raised again; hide_down:
-- a thrown ladder is not drawn once it has fallen (a nest ladder lying flat would stick out over the causeway's edge
-- into the air); drop: thrown down for good when its stages end (the nest ladders, when the doors fall).
-- down_cataclysm: `down` on Cataclysm (the user, 2026-11-23: "on cata have more nemies use the latters").
-- hold: seconds a player holds interact to throw one down (the user, 2026-11-23, passing on a friend's feedback:
-- "ladders should require holding E for at least 3-12 seconds", "main gate ladders 7 seconds or so", "window ladders
-- 5"; then for the gate's, 2026-11-24: "instead of 7 seconds make the latter fall in 5 seconds on cata and 3 seconds
-- on legend and below"; then for all, the same day: "also to push a ladder it takes to long make it 2 seconds for all
-- difficulties", and after trying it: "latter toss still takes a 1 second too long"). Letting go, attacking or blocking,
-- looking away, or being knocked down or grabbed starts it over. Once thrown a ladder takes LADDER_FALL to topple.
-- The gate's ladders come back `down` seconds after they are thrown on every difficulty (the user, 2026-11-24: "all
-- ladder come back times should be the same on the seige doors thos eloadders com eback way to quick make it 15 seconds
-- on cata"; it was 8 s on Cataclysm).
local LADDER_GROUPS = {
    window = { stages = { upper_retreat = true, upper_defense = true, horn = true }, down = 20, down_cataclysm = 10, hold = 1 },
    nest = { stages = { gate_defense = true }, assault = true, down = 15, hide_down = true, drop = true, hold = 1 },
}
-- A standing ladder is solid at its foot (the user, 2026-11-22: "when walking out of the great hall to end the game
-- the latters have no collision so players walk through it please add colision"), and since 2026-11-23 a player can
-- walk right up to it (the user: "the latters when walking out at the end ... have too much occlusion cant get close to
-- it make it so i can at least get e a little closer"). The game's invisible blocks are a metre across whatever their
-- scale; three used to stand astride the foot, 0.25 m in front of it and 0.75 m behind it, with a gap behind them. Now
-- they fill the space between the ladder and its wall: a column of `levels` blocks centred `at` metres in from the foot
-- towards the wall. The first column's face is 5 cm behind the foot, the second reaches the wall, so nobody stands in
-- behind the ladder either. They come and go with the ladder; enemies are not blocked by them and climb as before.
local LADDER_BLOCK_COLUMNS = { { at = .55, levels = 3 }, { at = 1.05, levels = 2 } }
local LADDER_BLOCK_COUNT = 5
-- The tower room's upright ladder keeps its blocks a quarter metre in from its foot (TOWER_LADDER.blocks).
local TOWER_BLOCK_IN = .25

-- Whether the game is played on any Cataclysm setting.
local function cataclysm()
    local difficulty = Managers.state and Managers.state.difficulty
    local name = difficulty and difficulty.get_difficulty and difficulty:get_difficulty()
    return type(name) == "string" and name:find("cataclysm", 1, true) ~= nil
end

-- A way into the courtyard well (the user: "theres still no way to get into that well as well"). The well is a hollow
-- six-sided stone box (centre 12.99, -46.74): its rim stands at -1.83, the trench beside its south face at -4.34 and
-- its floor inside at -3.96, where the ammunition bags lie. The game's stone stair climbs north from the courtyard to
-- the rim against the south face; inside, a narrower copy of it (drawn only, its steps are invisible blocks) leads
-- down to the floor and back up. {unit, x, y, z, yaw degrees[, scale]}
local WELL_STAIR = {"units/architecture/hub/hub_stairs_01", 12.98, -53.01, -3.90, 0}
local WELL_INNER = {"units/architecture/hub/hub_stairs_01", 12.98, -46.10, -3.963, 180, {.55, .6, 1.04}}
local WELL_FLOOR, WELL_RISE, WELL_RUN, WELL_FRONT = -3.963, .3046, .3678, -45.986
local WELL_STEP_X = {12.53, 13.43}

-- The walkway from the terrace's north-west corner to the west wall's tower (the user, 2026-11-22: "people are
-- falling throught he floor here"). At its south-west end, by the west torch, and along the terrace's north-west
-- corner the collision floor simply stops at the edge of the void, with no wall, while the drawn rock and a drawn
-- parapet carry on past it: a player who walks into that corner drops through what looks solid and out of the
-- world (work/map-siege-polish/survey/walk_boundary.py). The game's invisible one-metre blocks, WALK_BLOCK_LEVELS
-- high, now stand just outside that edge: they take no floor and nothing visible changes.
-- {x1, y1, x2, y2, floor}: the walkable floor lies on the left walking from 1 to 2.
local WALK_EDGES = {
    {-87.45, -38.75, -84.25, -42.20, 18.03},
    {-84.25, -42.20, -82.10, -42.20, 18.03},
    {-82.10, -42.20, -82.10, -43.50, 17.88},
    {-82.10, -43.50, -78.60, -46.20, 17.88},
}
local WALK_BLOCK_SPACING, WALK_BLOCK_LEVELS = .9, 3

-- Columns of the game's invisible one-metre blocks where the drawn map has no collision (the user's list of
-- 2026-11-22). Measured by work/map-gate-waves/solve_fixes.py. {x, y, yaw radians, {centre heights}}
-- The horn tower's stair foot (screenshot 6: "theres a wall where im looking at the buttom of the staires of the horn
-- tower that you can walk through needs to be solid theres no collision"): the drawn wall that closes the space under
-- the first flight, from the pillar's north-east corner to the outer wall. Each column stands on the wall's line and
-- reaches up to the steps' collision over it, never above it.
local TOWER_WALL = {
    {-29.327, -56.015, 0.3985, {28.777, 27.777}},
    {-28.577, -55.699, 0.3985, {28.811, 27.811}},
    {-27.826, -55.383, 0.3985, {28.857, 27.857}},
    {-27.076, -55.067, 0.3985, {28.882, 27.882}},
}
-- The corner beside the cliff stair's foot, by the two stacks of crates. On 2026-11-22 (screenshot 10: "near the
-- staires goign up to the next section after killing the balrog sitting where the drawf is in that picture enimies dont
-- attack you and stand aand just look") columns were stood in its deepest part, and on 2026-11-23 ("i mean the just put
-- a burning cart in that corner so no once can go there its blocked off?") a burning cart and more columns. Why it was
-- weird: on 2026-11-20 the build "exterior stair clearance" trimmed an invisible yard boundary there out of the
-- collision, but the enemies' walking mesh had been baked with it and was not baked again, so a band along the stair's
-- east wall was ground a hero stands on and enemies could not reach. The user then: "can just jump ontop the invisble
-- wall or the mountain - why not just make enimes be able to real you in that little pocket?", "can also stand on the
-- right to the right of it on the mountain and thety cant come up". Since the build "Helm's Deep crate corner re-bake"
-- the walking mesh is baked from the collision as it is (work/map-navmesh-rebake), enemies walk the band, climb from it
-- onto the stair and up the rock beside it (siege_navigation.lua), so the columns and the cart are gone.
local STAIR_POCKET = {
}
-- A block on each crate's lid, turned with the crate, so nobody stands on top of a stack out of reach. The west stack
-- stands 3 to 4 m from the cliff stair's flight, high enough there to jump down onto it: its blocks rise in columns to
-- 11.5 m or more, above any ground within 8 m, so a jump from the stair slides off them. {x, y, z centre, rotation
-- x, y, z, w}
local CRATE_CAPS = {
    {-13.624, -68.878, 2.891, 0.00504808, 0.05451967, 0.80848533, 0.58596379},
    {-13.958, -67.867, 2.832, 0.00504808, 0.05451967, 0.80848533, 0.58596379},
    {-13.719, -68.290, 3.856, 0.00504808, 0.05451967, 0.80848533, 0.58596379},
    {-9.742, -68.862, 2.952, 0.01731288, 0.05308824, 0.34431887, 0.93719077},
    {-8.935, -68.172, 2.859, 0.01731288, 0.05308824, 0.34431887, 0.93719077},
    {-9.227, -68.513, 3.899, 0.01731288, 0.05308824, 0.34431887, 0.93719077},
    {-13.624, -68.878, 3.891, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.624, -68.878, 4.891, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.624, -68.878, 5.891, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.624, -68.878, 6.891, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.624, -68.878, 7.891, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.624, -68.878, 8.891, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.624, -68.878, 9.891, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.624, -68.878, 10.891, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.624, -68.878, 11.891, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.958, -67.867, 3.832, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.958, -67.867, 4.832, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.958, -67.867, 5.832, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.958, -67.867, 6.832, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.958, -67.867, 7.832, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.958, -67.867, 8.832, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.958, -67.867, 9.832, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.958, -67.867, 10.832, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.958, -67.867, 11.832, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.719, -68.290, 4.856, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.719, -68.290, 5.856, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.719, -68.290, 6.856, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.719, -68.290, 7.856, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.719, -68.290, 8.856, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.719, -68.290, 9.856, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.719, -68.290, 10.856, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
    {-13.719, -68.290, 11.856, 0.00000000, 0.00000000, 0.80969994, 0.58684410},
}
-- The rock south of the crate corner (the user, 2026-11-23, on it after the re-bake: "much better but on that rock from
-- the photo i sent you they dont hit me just keep climbing up and down", then "just makean invisble wall on that rock/.
-- just right on that rock only because everywher eelse i think they can get too", "just on the rock only please"). The
-- shelf a hero climbs south of the crates (x -21.4..-14, y -84.4..-76.4, above the courtyard) is filled with the
-- game's invisible blocks wherever a body could stand 1.0 m or more from the ground enemies walk to, never over ground
-- within 0.6 m of it, so the courtyard's edge stays open. Each column rises until nowhere a hero can stand around
-- reaches its top, by a jump (0.82 m) or a running jump down (from the cliff stair and the rock tops beside it); by
-- the cliff the columns run up under its overhang. work/map-rock-climbs/rock_fill.py (--check): no place left, no top
-- within reach. {x, y, yaw radians, {centre heights}}
local ROCK_SHELF = {
    {-19.400, -78.400, 0.0000, {6.796, 5.796}},
    {-19.400, -82.900, 0.0000, {19.587, 18.587, 17.587, 16.587, 15.587, 14.587, 13.587, 12.587, 11.587, 10.587, 9.587, 8.587, 7.587, 6.587}},
    {-17.400, -80.400, 0.0000, {13.231, 12.231, 11.231, 10.231, 9.231, 8.231, 7.231, 6.231, 5.231, 4.231}},
    {-18.400, -81.900, 0.0000, {16.625, 15.625, 14.625, 13.625, 12.625, 11.625, 10.625, 9.625, 8.625, 7.625, 6.625, 5.625}},
    {-16.900, -78.650, 0.0000, {9.626, 8.626, 7.626, 6.626, 5.626, 4.626}},
    {-16.400, -82.400, 0.0000, {4.064}},
    {-20.650, -82.900, 0.0000, {19.031, 18.031, 17.031, 16.031, 15.031, 14.031, 13.031, 12.031, 11.031, 10.031, 9.031, 8.031, 7.031}},
    {-18.400, -77.900, 0.0000, {6.111, 5.111, 4.111}},
    {-19.650, -81.400, 0.0000, {15.597, 14.597, 13.597, 12.597, 11.597, 10.597, 9.597, 8.597, 7.597, 6.597}},
    {-19.900, -83.900, 0.0000, {21.564, 20.564, 19.564, 18.564, 17.564, 16.564, 15.564, 14.564, 13.564, 12.564, 11.564, 10.564, 9.564, 8.564, 7.564}},
    {-14.650, -78.400, 0.0000, {8.451, 7.451, 6.451, 5.451, 4.451, 3.451}},
    {-16.900, -77.400, 0.0000, {9.129, 8.129, 7.129, 6.129, 5.129, 4.129, 3.129}},
    {-15.900, -78.900, 0.0000, {10.839, 9.839, 8.839, 7.839, 6.839, 5.839, 4.839}},
    {-18.900, -79.400, 0.0000, {12.323, 11.323, 10.323, 9.323, 8.323, 7.323, 6.323, 5.323}},
    {-18.900, -80.900, 0.0000, {13.267, 12.267, 11.267, 10.267, 9.267, 8.267, 7.267, 6.267, 5.267}},
    {-19.900, -78.150, 0.0000, {13.836, 12.836, 11.836, 10.836, 9.836, 8.836}},
    {-20.650, -81.650, 0.0000, {16.105, 15.105, 14.105, 13.105, 12.105, 11.105, 10.105, 9.105, 8.105, 7.105}},
    {-19.150, -77.150, 0.0000, {6.474, 5.474}},
    {-18.650, -83.400, 0.0000, {20.999, 19.999, 18.999, 17.999, 16.999, 15.999, 14.999, 13.999, 12.999, 11.999, 10.999, 9.999, 8.999, 7.999, 6.999}},
    {-17.150, -81.400, 0.0000, {16.108, 15.108, 14.108, 13.108, 12.108, 11.108, 10.108, 9.108, 8.108, 7.108, 6.108, 5.108}},
    {-17.900, -79.150, 0.0000, {11.034, 10.034, 9.034, 8.034, 7.034, 6.034, 5.034, 4.034}},
    {-16.150, -80.400, 0.0000, {14.198, 13.198, 12.198, 11.198, 10.198, 9.198, 8.198, 7.198, 6.198, 5.198, 4.198}},
    {-18.400, -80.650, 0.0000, {13.346, 12.346, 11.346, 10.346, 9.346, 8.346, 7.346, 6.346, 5.346, 4.346}},
    {-18.900, -83.900, 0.0000, {21.498, 20.498, 19.498, 18.498, 17.498, 16.498, 15.498, 14.498, 13.498, 12.498, 11.498, 10.498, 9.498, 8.498, 7.498}},
    {-16.150, -82.150, 0.0000, {4.941, 3.941}},
    {-20.900, -83.150, 0.0000, {19.308, 18.308, 17.308, 16.308, 15.308, 14.308, 13.308, 12.308, 11.308, 10.308, 9.308, 8.308, 7.308}},
    {-20.150, -79.400, 0.0000, {13.851, 12.851, 11.851, 10.851, 9.851, 8.851, 7.851, 6.851}},
    {-18.900, -82.650, 0.0000, {19.318, 18.318, 17.318, 16.318, 15.318, 14.318, 13.318, 12.318, 11.318, 10.318, 9.318, 8.318, 7.318, 6.318}},
    {-15.900, -77.900, 0.0000, {9.094, 8.094, 7.094, 6.094, 5.094, 4.094, 3.094}},
    {-18.150, -78.400, 0.0000, {6.604, 5.604, 4.604}},
    {-15.900, -80.150, 0.0000, {14.246, 13.246, 12.246, 11.246, 10.246, 9.246, 8.246, 7.246, 6.246, 5.246, 4.246}},
    {-20.150, -82.650, 0.0000, {18.816, 17.816, 16.816, 15.816, 14.816, 13.816, 12.816, 11.816, 10.816, 9.816, 8.816, 7.816, 6.816}},
    {-20.150, -81.150, 0.0000, {4.947}},
    {-17.400, -79.900, 0.0000, {12.051, 11.051, 10.051, 9.051, 8.051, 7.051, 6.051, 5.051, 4.051}},
    {-20.900, -82.900, 0.0000, {19.308, 18.308, 17.308, 16.308, 15.308, 14.308, 13.308, 12.308, 11.308, 10.308, 9.308, 8.308, 7.308}},
    {-18.650, -83.150, 0.0000, {19.715, 18.715, 17.715, 16.715, 15.715, 14.715, 13.715, 12.715, 11.715, 10.715, 9.715, 8.715, 7.715, 6.715}},
    {-16.650, -77.650, 0.0000, {9.129, 8.129, 7.129, 6.129, 5.129, 4.129, 3.129}},
    {-20.900, -83.900, 0.0000, {21.603, 20.603, 19.603, 18.603, 17.603, 16.603, 15.603, 14.603, 13.603, 12.603, 11.603, 10.603, 9.603, 8.603, 7.603}},
    {-20.900, -81.400, 0.0000, {14.614, 13.614, 12.614, 11.614, 10.614, 9.614, 8.614, 7.614}},
    {-19.650, -76.900, 0.0000, {6.596, 5.596}},
}
-- The parapet over the doors (screenshots 3 and 4: "that gap in that same spot still makes you fall through if oyu
-- jump in it"): between its four stone slabs, and at either end, the parapet is open straight down to the causeway,
-- 9 m below. A block in each slot, its top level with the front of the slabs (15.75), is a floor there; shots still
-- pass. Then the four holes in the nests' corners that drop a player to the field or into the tower, each closed
-- level with the floor round it. {x, y, top}
local GATE_SLOTS = {
    {-66.40, -7.95, 15.75}, {-64.50, -7.95, 15.75}, {-62.70, -7.95, 15.75}, {-60.85, -7.95, 15.75},
    {-67.50, -8.70, 15.85}, {-70.95, -8.35, 15.85}, {-71.20, -7.80, 16.66}, {-55.15, -8.65, 16.66},
}
-- The parapet over the doors once more (the user, 2026-11-23: "along the wall where the sniper nest it you can fall
-- through as well if you crouch", with pictures). Each of its three middle slabs hangs out over the causeway as a hood;
-- under it a stone sill 0.5 m up from the walk and 0.3 m deep, with 1.25 to 1.45 m of room up to the hood. Too low to
-- stand in, room enough crouching: past the sill a hero drops 7.7 m to the causeway. GATE_SLOTS closes the gaps
-- between the slabs, not the room under them (0.9 m of it was left open under each). A block under each hood, on the
-- sill, closes it; its top stays 0.35 m under the hood and under the hood's own top surface. {x, y, z centre}
local GATE_HOODS = { {-65.425, -8.55, 15.44}, {-63.60, -8.55, 15.44}, {-61.775, -8.55, 15.44} }
-- Under the walk over the doors (the user, 2026-11-23, with a friend's video: "watch the video happens on the wall
-- where i said yoj can crouch and fall trhough before"). Between the nests the walk is a single surface at 14.53 over a
-- hollow: the gate passage's arch rises under it to 13.13 and nothing fills the space between, from the walk's edge
-- over the parapet (y -8.84) back to y -10.26..-10.35. In the video a hero is down in it, eyes level with the walk,
-- while a bot and the two ammunition bags stand on it. Twelve blocks fill it, two rows of six, their tops 3 cm under the
-- walk, so a hero who slips through the walk's surface has nowhere to go, and the walk is unchanged (work/map-gate-pit).
-- {x, y, z centre}
local GATE_HOLLOW = {}
for _, y in ipairs({-9.76, -9.35}) do
    for _, x in ipairs({-66.15, -65.15, -64.15, -63.15, -62.15, -61.05}) do GATE_HOLLOW[#GATE_HOLLOW + 1] = {x, y, 14.0} end
end
-- The keep stair up to the Great Hall's porch (the user, 2026-11-23: "im falling through the staires that lead up to
-- the to the hall room", then "i circled wher ei fell through the staires dodging up the staires"; the host's log has
-- HD_FALL from (-64.70, -44.92, 11.12), put back at the west foot of the flight). The flight's collision is one smooth
-- 31-degree ramp with nothing under it, and for its first 1.8 m, before its side walls begin, it has no sides: the
-- drawn stone sides there are not solid. A hero who dodges into the side of the flight from the platform beside it
-- goes in under the ramp (it only holds what comes down on it from above) and, once past the platform's edge 2.4 m
-- in, falls out of the world. Two of the game's invisible blocks along each open side close it: tilted to the ramp
-- with their tops 2 cm under it and turned along its edge, 15 cm in from it, so nothing on the stair changes
-- (make_scripts.py keep_stair_blocks; work/map-magnus-horn/verification/falls.py checks them). {x, y, z, rotation}
-- The stair from the Deeping Wall's walk up to the bastion with the brazier (the user, 2026-11-24: "can still dodge
-- under there satires here", with pictures). Its collision is one 35-degree ramp from the walk (y -20.75, 0) to 1.13 m
-- (y -19.15) across x -25.40 to -21.13, with nothing under it: the walk runs under it, and past y -19.51 there is no
-- floor under the bastion at all. Its sides are open on the east below y -19.51 and on the west below y -20.20, so a hero
-- who dodges into its side goes in under the ramp (it only holds what comes down on it from above). Eight of the game's
-- blocks, tilted to the ramp with their tops 2 cm under it and 15 cm in from its sides, fill the space under it; the
-- stair, the walk and the bastion are walked exactly as before (work/map-gate-pit/bastion_blocks.py computes and checks
-- them). {x, y, z, rotation}
local BASTION_STAIR_BLOCKS = {
    {-24.7500, -20.0407, -0.1369, 0.302258, 0.000000, 0.000000, 0.953226},
    {-24.7500, -19.2610, 0.4129, 0.302258, 0.000000, 0.000000, 0.953226},
    {-23.7500, -20.0407, -0.1369, 0.302258, 0.000000, 0.000000, 0.953226},
    {-23.7500, -19.2610, 0.4129, 0.302258, 0.000000, 0.000000, 0.953226},
    {-22.7500, -20.0407, -0.1369, 0.302258, 0.000000, 0.000000, 0.953226},
    {-22.7500, -19.2610, 0.4129, 0.302258, 0.000000, 0.000000, 0.953226},
    {-21.7830, -20.0407, -0.1369, 0.302258, 0.000000, 0.000000, 0.953226},
    {-21.7830, -19.2610, 0.4129, 0.302258, 0.000000, 0.000000, 0.953226},
}
local KEEP_STAIR_BLOCKS = {
    {-66.3212, -40.6913, 14.4483, 0.030660, 0.265167, 0.957337, -0.110691},
    {-66.0930, -41.5261, 14.9493, 0.030660, 0.265167, 0.957337, -0.110691},
    {-60.8788, -40.6913, 14.4483, -0.030660, 0.265167, 0.957337, 0.110691},
    {-61.1070, -41.5261, 14.9493, -0.030660, 0.265167, 0.957337, 0.110691},
}
-- The courtyard well (screenshot 1 of 2026-11-22: "the well thing with you added stairs is great but enemies can go in
-- there to attack"). I read that as a complaint and had the host put any enemy found inside it back on the courtyard
-- at the nearest of WELL_EXITS, every WELL_CHECK seconds. It was a request: on 2026-11-23, standing by the well, the
-- user wrote "make sure enemies and bosses can get in here though please confirm". So WELL_KEEP_OUT_ON is false and
-- enemies get in and out by three climbs over the wall (climb_unit_edge units in the level); the rule is kept, off.
-- {x min, y min, z min, x max, y max, z max}; {x, y, z} on the walkable mesh.
local WELL_KEEP_OUT = {11.55, -48.35, -4.6, 14.45, -45.35, -1.0}
local WELL_EXITS = {
    {8.90, -46.70, -4.160},
    {17.10, -46.70, -4.194},
    {12.98, -42.40, -4.609},
}
local WELL_CHECK = .5
local WELL_KEEP_OUT_ON = false

local polish = nil

-- Where the walkway's blocks stand: {x, y, floor, yaw radians}, one column per entry, centred half a metre outside
-- each edge, with one more at each corner.
local function walk_edge_blocks()
    local blocks, previous = {}, nil
    for _, e in ipairs(WALK_EDGES) do
        local dx, dy = e[3] - e[1], e[4] - e[2]
        local length = math.sqrt(dx * dx + dy * dy)
        dx, dy = dx / length, dy / length
        local ox, oy = dy, -dx
        local count = math.ceil(length / WALK_BLOCK_SPACING)
        for i = 0, count do
            local t = length * i / count
            blocks[#blocks + 1] = { e[1] + dx * t + ox * .5, e[2] + dy * t + oy * .5, e[5], math.atan2(dy, dx) }
        end
        if previous then
            local mx, my = previous[1] + ox, previous[2] + oy
            local ml = math.sqrt(mx * mx + my * my)
            if ml > 1e-3 then
                blocks[#blocks + 1] = { e[1] + mx / ml * .5, e[2] + my / ml * .5, e[5], math.atan2(my, mx) + math.pi / 2 }
            end
        end
        previous = { ox, oy }
    end
    return blocks
end

local function particles_ok(name)
    return name and Application.can_get("particles", name)
end

local function spawn_static(world, unit_name, x, y, z, yaw)
    if not Application.can_get("unit", unit_name) then return nil end
    return World.spawn_unit(world, unit_name, Vector3(x, y, z), Quaternion.axis_angle(Vector3.up(), math.rad(yaw or 0)))
end

-- Let players and shots pass through a prop, as the game does for a dropped inventory item.
local function without_collision(unit)
    if not unit then return nil end
    for i = 1, Unit.num_actors(unit) do
        local actor = Unit.actor(unit, i)
        if actor then
            Actor.set_collision_enabled(actor, false)
            Actor.set_scene_query_enabled(actor, false)
        end
    end
    return unit
end

-- The same, counting a unit's actors from 0 as the game does (Unit.actor(unit, 0) is the first). without_collision
-- above starts at 1, so it never reached a one-actor prop's only actor: the two boards over the tower ladder's shaft kept
-- their collision, which is a whole plank's length (the scale shrinks only the drawn board), and it lay across the west
-- nest stair from its 2nd step up (the user, 2026-11-23: "a recent fix made it so its hard to get up those stares to
-- that spot", "this spot get stuck on 2nd step"; found in the game by work/map-ingame-photos/photo_probe_stair.lua).
-- The torches, the well's inner stair and the falling dishes still go through without_collision, as they have been
-- played (the well's inner stair keeps its first actor solid).
local function without_any_collision(unit)
    if not unit then return nil end
    for i = 0, Unit.num_actors(unit) - 1 do
        local actor = Unit.actor(unit, i)
        if actor then
            Actor.set_collision_enabled(actor, false)
            Actor.set_scene_query_enabled(actor, false)
        end
    end
    return unit
end

-- A spawned fire light with the game's own flicker (as PropsSystem.on_add_extension does) and no shadows.
local function fire_light(world, unit_name, x, y, z, scale)
    if not Application.can_get("unit", unit_name) then return nil end
    local unit = World.spawn_unit(world, unit_name, Vector3(x, y, z), Quaternion.identity())
    if Unit.num_lights(unit) > 0 then
        local light = Unit.light(unit, 0)
        if Unit.has_data(unit, "flicker_config") then Light.set_flicker_type(light, Unit.get_data(unit, "flicker_config")) end
        Light.set_casts_shadows(light, false)
        Light.set_intensity(light, Light.intensity(light) * (scale or 1))
    end
    return unit
end

-- Keep a looping effect alive: start it, and start it again if the game ever stopped it.
local function keep_burning(world, effects)
    for _, e in ipairs(effects) do
        if not e.id or not World.are_particles_playing(world, e.id) then
            e.id = World.create_particles(world, e.name, Vector3(e.x, e.y, e.z), Quaternion.identity())
        end
    end
end

-- A ladder's direction from its foot at angle a (radians from upright; negative leans toward its wall), its face
-- (away from the wall) and its width.
local function ladder_axes(ladder, a)
    local tx, ty = ladder.spec.toward[1], ladder.spec.toward[2]
    local along = Vector3(-tx * math.sin(a), -ty * math.sin(a), math.cos(a))
    local face = Vector3(-tx * math.cos(a), -ty * math.cos(a), -math.sin(a))
    return along, face, Vector3(-ty, tx, 0)
end

local function ladder_foot(ladder)
    local f = ladder.spec.foot
    return Vector3(f[1], f[2], f[3])
end

local function place_ladder(ladder, angle)
    local along, face, width = ladder_axes(ladder, angle)
    local rotation = Quaternion.look(width, face)
    local foot = ladder_foot(ladder)
    for k, unit in ipairs(ladder.units) do
        if Unit.alive(unit) then
            Unit.set_local_position(unit, 0, foot + along * (LADDER_LENGTH / 2 + LADDER_SEGMENT * (k - 1)))
            Unit.set_local_rotation(unit, 0, rotation)
        end
    end
    ladder.angle = angle
end

local function game_now()
    return Managers.time and Managers.time:time("game")
end

local function siege_visit()
    return mod and mod:persistent_table("helms_siege_visit")
end

-- The pose a ladder should have now: standing, lying, or partway through its fall or its raising.
local function ladder_pose(ladder, now)
    local since = now - (ladder.changed or -100)
    if ladder.up then
        if since >= LADDER_RAISE then return ladder.up_angle end
        local u = since / LADDER_RAISE
        u = u * u * (3 - 2 * u)
        return ladder.from + (ladder.up_angle - ladder.from) * u
    end
    if since >= LADDER_FALL then return LADDER_DOWN_ANGLE end
    local u = since / LADDER_FALL
    return ladder.from + (LADDER_DOWN_ANGLE - ladder.from) * u * u
end

-- Every player's game: show a ladder's new state (the host decided it). age is how long ago it changed.
local function set_ladder(index, up, age, quiet)
    local ladder = polish and polish.ladders[index]
    if not ladder then return end
    local now = game_now()
    if not now then return end
    if ladder.up == up and ladder.shown then return end
    ladder.from = ladder.angle or (up and LADDER_DOWN_ANGLE or ladder.up_angle)
    ladder.up, ladder.changed, ladder.shown = up, now - (age or 0), true
    if not up and not quiet then
        local wwise = Managers.world:wwise_world(polish.world)
        if wwise then
            local f, w = ladder.spec.foot, ladder.spec.toward
            WwiseWorld.trigger_event(wwise, LADDER_BREAK_SOUND, Vector3(f[1] - w[1] * 6, f[2] - w[2] * 6, f[3] + .5))
        end
    end
end

local function ladder_state_list()
    local list = {}
    local now = game_now() or 0
    for i, ladder in ipairs(polish.ladders) do
        if ladder.shown then
            list[#list + 1] = string.format("%d:%d:%.2f", i, ladder.up and 1 or 0, now - (ladder.changed or now))
        end
    end
    return table.concat(list, ",")
end

-- The host: throw a standing ladder down, kill whoever is climbing it, and plan its raising.
local function push_ladder(index)
    local ladder = polish and polish.ladders[index]
    local now = game_now()
    if not ladder or not ladder.up or not now or not ladder.active then return end
    set_ladder(index, false, 0)
    local group = LADDER_GROUPS[ladder.group]
    ladder.raise_at = now + (cataclysm() and group.down_cataclysm or group.down)
    if mod.helms_window_ladder_link then mod.helms_window_ladder_link(index, false) end
    local fallen = 0
    local conflict = Managers.state.conflict
    if conflict and conflict.spawned_enemies then
        for _, unit in ipairs(conflict:spawned_enemies()) do
            local bb = BLACKBOARDS[unit]
            local data = bb and bb.is_climbing and bb.smart_object_data
            if data and data.lotr_window_ladder == index and HEALTH_ALIVE[unit] and Unit.alive(unit) then
                AiUtils.kill_unit(unit, nil, nil, "forced", Vector3(0, 1, -.2))
                fallen = fallen + 1
            end
        end
    end
    mod:network_send("helms_ladder_state", "others", index, 0, 0)
    if mod.info then mod:info("HD_LADDER pushed=%d fallen=%d", index, fallen) end
end

-- Whether the enemy keeps a group's ladders up now.
local function ladder_group_active(group, visit)
    if not visit or not group.stages[visit.fort_stage] then return false end
    if group.assault and (not visit.helms_gate_assault_enabled or visit.gate_at) then return false end
    return true
end

-- The host keeps each group's ladders standing during its stages, raises a thrown ladder again after its delay and
-- throws the nest ladders down for good when the doors fall.
local function tend_ladders_host(now, visit)
    for i, ladder in ipairs(polish.ladders) do
        local group = LADDER_GROUPS[ladder.group]
        local active = ladder_group_active(group, visit)
        if active and not ladder.active then
            ladder.raise_at = nil
            if not ladder.up then
                set_ladder(i, true, 0)
                mod:network_send("helms_ladder_state", "others", i, 1, 0)
            end
        elseif not active and ladder.active and group.drop and ladder.up then
            ladder.raise_at = nil
            set_ladder(i, false, 0)
            mod:network_send("helms_ladder_state", "others", i, 0, 0)
        end
        ladder.active = active
        if active and not ladder.up and ladder.raise_at and now >= ladder.raise_at then
            ladder.raise_at = nil
            set_ladder(i, true, 0)
            mod:network_send("helms_ladder_state", "others", i, 1, 0)
        end
        if mod.helms_window_ladder_link then
            mod.helms_window_ladder_link(i, active and ladder.up and now - (ladder.changed or 0) >= LADDER_RAISE)
        end
    end
end

local function local_unit()
    local player = Managers.player and Managers.player:local_player()
    local unit = player and player.player_unit
    if unit and Unit.alive(unit) and HEALTH_ALIVE[unit] then return unit end
end

-- What the local player is aiming at: a standing ladder at a window, or the tower room's hatch.
local function aimed_target(unit)
    local interact = ScriptUnit.has_extension(unit, "interactor_system")
    local view = ScriptUnit.has_extension(unit, "first_person_system")
    if not interact or not view or interact:is_interacting() or interact:can_interact() then return nil end
    local eye, forward = view:current_position(), Quaternion.forward(view:current_rotation())
    local p = Unit.world_position(unit, 0)
    for i, ladder in ipairs(polish.ladders) do
        local spec = ladder.spec
        if ladder.up and ladder.shown and p.z > spec.zone[1] and p.z < spec.zone[2] then
            local top = Vector3(spec.aim[1], spec.aim[2], spec.aim[3])
            local to = top - eye
            if Vector3.length(to) < LADDER_REACH and Vector3.dot(forward, Vector3.normalize(to)) > .55 then
                return "ladder", i
            end
        end
    end
    -- At the foot of a standing nest ladder (its blocks stand only while it does), looking up it.
    for i, ladder in ipairs(polish.ladders) do
        local foot = ladder.spec.foot
        if ladder.group == "nest" and ladder.up and ladder.blocks and p.z > foot[3] - .3 and p.z < foot[3] + 1.2
                and (p.x - foot[1])^2 + (p.y - foot[2])^2 < NEST_CLIMB_REACH^2 then
            local mid = Vector3(foot[1] + (ladder.spec.aim[1] - foot[1]) * .25, foot[2] + (ladder.spec.aim[2] - foot[2]) * .25,
                foot[3] + (ladder.spec.aim[3] - foot[3]) * .25)
            if Vector3.dot(forward, Vector3.normalize(mid - eye)) > .45 then return "nest_climb", i end
        end
    end
    local f = TOWER_LADDER.foot
    if p.z > f[3] - .3 and p.z < f[3] + 1.0 and (p.x - f[1])^2 + (p.y - f[2])^2 < TOWER_LADDER.reach^2 then
        local w, lean = TOWER_LADDER.toward, TOWER_LADDER.lean
        local to = Vector3(f[1] + w[1] * 2.4 * math.sin(lean), f[2] + w[2] * 2.4 * math.sin(lean), f[3] + 2.4 * math.cos(lean)) - eye
        if Vector3.dot(forward, Vector3.normalize(to)) > .45 then return "hatch" end
    end
end

-- Lift the local player up the tower room's ladder shaft into the nest over it (their own game moves their hero).
local function climb_hatch(unit)
    local locomotion = ScriptUnit.has_extension(unit, "locomotion_system")
    if not locomotion or not locomotion.teleport_to then return end
    POSITION_LOOKUP[unit] = Unit.world_position(unit, 0)
    local e = HATCH_EXIT
    locomotion:teleport_to(Vector3(e[1], e[2], e[3]), Quaternion.axis_angle(Vector3.up(), math.rad(HATCH_EXIT_YAW)))
    if mod.info then mod:info("HD_TOWER_LADDER climbed") end
end

-- Lift the local player up a standing nest ladder into its nest (their own game moves their hero).
local function climb_nest(unit, index)
    local ladder = polish.ladders[index]
    local locomotion = ScriptUnit.has_extension(unit, "locomotion_system")
    if not ladder or not locomotion or not locomotion.teleport_to then return end
    for _, e in ipairs(NEST_EXITS) do
        if math.abs(e[1] - ladder.spec.foot[1]) < .1 then
            POSITION_LOOKUP[unit] = Unit.world_position(unit, 0)
            locomotion:teleport_to(Vector3(e[2], e[3], e[4]), Quaternion.axis_angle(Vector3.up(), math.rad(e[5])))
            if mod.info then mod:info("HD_NEST_LADDER climbed %d", index) end
            return
        end
    end
end

-- Whether the local hero is knocked down, grabbed, pinned or otherwise held (a throw being held starts over).
local function held_down(unit)
    local status = ScriptUnit.has_extension(unit, "status_system")
    return status ~= nil and status.is_disabled ~= nil and status:is_disabled() == true
end

-- Throw a ladder down: the host does it at once, a guest asks the host.
local function request_push(index)
    local host, network = server()
    if host then
        push_ladder(index)
    elseif network and network.network_transmit and network.network_transmit.server_peer_id then
        mod:network_send("helms_ladder_push", network.network_transmit.server_peer_id, index)
    end
end

-- A siege ladder is thrown by holding interact for its group's `hold` seconds (LADDER_GROUPS): a press starts it;
-- letting go, attacking or blocking, or being knocked down or grabbed ends it, and so does looking away from that
-- ladder (tend_interaction). The game's own interaction bar shows how far along it is (the InteractionUI hook below).
local function tend_ladder_hold(unit, input, index, pressed)
    local now = game_now()
    local hold = polish.hold
    local fighting = input:get("action_one") or input:get("action_two")
    if hold and (not input:get("interacting") or fighting or held_down(unit) or not now) then
        hold, polish.hold = nil, nil
    end
    if not hold then
        if not pressed or fighting or not now or held_down(unit) then return end
        hold = { index = index, started = now, progress = 0 }
        polish.hold = hold
    end
    local group = LADDER_GROUPS[polish.ladders[index].group]
    local seconds = cataclysm() and group.hold_cataclysm or group.hold
    hold.progress = math.min(1, math.max(0, now - hold.started) / seconds)
    hold.seen = Application.time_since_launch()
    if hold.progress >= 1 then
        polish.hold = nil
        if mod.info then mod:info("HD_LADDER held=%d seconds=%.1f", index, seconds) end
        request_push(index)
    end
end

local function tend_interaction()
    local unit = local_unit()
    local target, index = nil, nil
    if unit then target, index = aimed_target(unit) end
    polish.target, polish.target_index = target, index
    if target ~= "ladder" or (polish.hold and polish.hold.index ~= index) then polish.hold = nil end
    if not target then
        polish.requested = false
        return
    end
    local input = ScriptUnit.has_extension(unit, "input_system")
    if not input then
        polish.hold = nil
        return
    end
    local pressed = input:get("interact", true)
    if target == "ladder" then
        tend_ladder_hold(unit, input, index, pressed and not polish.requested)
    elseif pressed and not polish.requested then
        if target == "hatch" then
            climb_hatch(unit)
        elseif target == "nest_climb" then
            climb_nest(unit, index)
        end
    end
    polish.requested = pressed
end

-- The prompt for the two new interactions, ahead of the map's other prompts.
local function interaction_text()
    if not polish or not polish.target then return nil end
    if polish.target == "hatch" or polish.target == "nest_climb" then
        return "lotr_tower_ladder_title", "lotr_tower_ladder_climb", "interact"
    end
    return "lotr_window_ladder_title", "lotr_window_ladder_push", "interact"
end

local function wrap_interaction()
    if polish.wrapper and mod.helms_siege_interaction == polish.wrapper then return end
    local base = mod.helms_siege_interaction
    polish.wrapper = function(unit, channeling)
        if not channeling or polish.hold then
            local title, action, binding = interaction_text()
            if title then return title, action, binding end
        end
        if base then return base(unit, channeling) end
    end
    mod.helms_siege_interaction = polish.wrapper
end

-- Spawn the new dressing once per level world.
local function place_carving(world, keep)
    local c = DUO_CARVING
    if not Application.can_get("unit", c.unit) then return end
    local at, normal = Vector3(c.at[1], c.at[2], c.at[3]), Vector3(c.normal[1], c.normal[2], c.normal[3])
    local carving = keep(World.spawn_unit(world, c.unit, at, Quaternion.look(Vector3.up(), normal)))
    Unit.set_local_scale(carving, 0, Vector3(c.size[1], c.size[2], c.box))
    if mod and mod.info then mod:info("HD_CARVING at=%.3f,%.3f,%.3f", at.x, at.y, at.z) end
end

local function build_polish(world)
    polish = { world = world, units = {}, effects = {}, sounds = {}, ladders = {} }
    local units = polish.units
    local function keep(unit) if unit then units[#units + 1] = unit end return unit end
    for _, t in ipairs(STAIR_TORCHES) do
        keep(without_collision(spawn_static(world, TORCH_UNIT, t[1], t[2], t[3], 0)))
        if particles_ok(TORCH_FLAME) then
            polish.effects[#polish.effects + 1] = { name = TORCH_FLAME, x = t[1], y = t[2], z = t[3] + TORCH_FLAME_HEIGHT }
        end
        keep(fire_light(world, TORCH_LIGHT, t[1], t[2], t[3] + TORCH_LIGHT_HEIGHT, TORCH_LIGHT_SCALE))
    end
    for _, p in ipairs(BARRICADE_PROPS) do keep(spawn_static(world, p[1], p[2], p[3], p[4], p[5])) end
    local flame = particles_ok(FIRE_LARGE) and FIRE_LARGE or particles_ok("fx/environment_fire_camp") and "fx/environment_fire_camp"
    for _, f in ipairs(BARRICADE_FLAMES) do
        if flame then polish.effects[#polish.effects + 1] = { name = flame, x = f[1], y = f[2], z = f[3] } end
    end
    for _, f in ipairs(BARRICADE_GROUND) do
        if particles_ok(FIRE_GROUND) then polish.effects[#polish.effects + 1] = { name = FIRE_GROUND, x = f[1], y = f[2], z = f[3] } end
    end
    for _, f in ipairs(BARRICADE_SMOKE) do
        if particles_ok(FIRE_SMOKE) then polish.effects[#polish.effects + 1] = { name = FIRE_SMOKE, x = f[1], y = f[2], z = f[3] } end
    end
    local l = BARRICADE_LIGHT
    keep(fire_light(world, FIRE_LIGHT, l[1], l[2], l[3], BARRICADE_LIGHT_SCALE))
    local audio = Managers.world:wwise_world(world)
    if audio then
        local source = WwiseWorld.make_manual_source(audio, Vector3(-34.3, -81.2, 22.4))
        polish.sounds[#polish.sounds + 1] = { source = source, id = WwiseWorld.trigger_event(audio, FIRE_SOUND, false, source) }
    end
    if Application.can_get("unit", BLOCK) then
        for _, b in ipairs(BARRICADE_BLOCKS) do keep(World.spawn_unit(world, BLOCK, Vector3(b[1], b[2], b[3]), Quaternion.identity())) end
        -- The steps of the stair inside the well: each block's north face is a riser, its top a tread.
        for k = 1, 7 do
            local top, front = WELL_FLOOR + WELL_RISE * k, WELL_FRONT - WELL_RUN * (k - 1)
            for _, x in ipairs(WELL_STEP_X) do
                keep(World.spawn_unit(world, BLOCK, Vector3(x, front - .5, top - .5), Quaternion.identity()))
            end
        end
        -- The wall along the walkway's open edge.
        for _, b in ipairs(walk_edge_blocks()) do
            for level = 0, WALK_BLOCK_LEVELS - 1 do
                keep(World.spawn_unit(world, BLOCK, Vector3(b[1], b[2], b[3] + .4 + level), Quaternion.axis_angle(Vector3.up(), b[4])))
            end
        end
        -- The horn tower's stair foot, the pocket beside the cliff stair and the rock south of the crates.
        for _, list in ipairs({TOWER_WALL, STAIR_POCKET, ROCK_SHELF}) do
            for _, c in ipairs(list) do
                local rotation = Quaternion.axis_angle(Vector3.up(), c[3])
                for _, z in ipairs(c[4]) do keep(World.spawn_unit(world, BLOCK, Vector3(c[1], c[2], z), rotation)) end
            end
        end
        -- The slots of the parapet over the doors and the nests' corner holes.
        for _, s in ipairs(GATE_SLOTS) do
            keep(World.spawn_unit(world, BLOCK, Vector3(s[1], s[2], s[3] - .5), Quaternion.identity()))
        end
        -- Under the hoods over the doors, and along the keep stair's open sides.
        for _, h in ipairs(GATE_HOODS) do
            keep(World.spawn_unit(world, BLOCK, Vector3(h[1], h[2], h[3]), Quaternion.identity()))
        end
        -- In the hollow under the walk over the doors.
        for _, h in ipairs(GATE_HOLLOW) do
            keep(World.spawn_unit(world, BLOCK, Vector3(h[1], h[2], h[3]), Quaternion.identity()))
        end
        for _, b in ipairs(KEEP_STAIR_BLOCKS) do
            keep(World.spawn_unit(world, BLOCK, Vector3(b[1], b[2], b[3]), Quaternion.from_elements(b[4], b[5], b[6], b[7])))
        end
        -- Under the bastion stair's ramp on the Deeping Wall.
        for _, b in ipairs(BASTION_STAIR_BLOCKS) do
            keep(World.spawn_unit(world, BLOCK, Vector3(b[1], b[2], b[3]), Quaternion.from_elements(b[4], b[5], b[6], b[7])))
        end
        -- The caps on the crates by the cliff stair.
        for _, b in ipairs(CRATE_CAPS) do
            keep(World.spawn_unit(world, BLOCK, Vector3(b[1], b[2], b[3]), Quaternion.from_elements(b[4], b[5], b[6], b[7])))
        end
    end
    local w = WELL_STAIR
    keep(spawn_static(world, w[1], w[2], w[3], w[4], w[5]))
    local inner = WELL_INNER
    local inside = without_collision(spawn_static(world, inner[1], inner[2], inner[3], inner[4], inner[5]))
    if inside then
        Unit.set_local_scale(inside, 0, Vector3(inner[6][1], inner[6][2], inner[6][3]))
        keep(inside)
    end
    -- The tower room's ladder: its sections along its slope, and blocks at its foot.
    if Application.can_get("unit", LADDER_UNIT) then
        local t = TOWER_LADDER
        local tx, ty = t.toward[1], t.toward[2]
        local along = Vector3(tx * math.sin(t.lean), ty * math.sin(t.lean), math.cos(t.lean))
        local face = Vector3(-tx * math.cos(t.lean), -ty * math.cos(t.lean), math.sin(t.lean))
        local rotation = Quaternion.look(Vector3(-ty, tx, 0), face)
        local foot = Vector3(t.foot[1], t.foot[2], t.foot[3])
        local length, step = 3.019 * t.stretch, 2.94 * t.stretch
        for k = 1, t.segments do
            local unit = keep(World.spawn_unit(world, LADDER_UNIT, foot + along * (length / 2 + step * (k - 1)), rotation))
            Unit.set_local_scale(unit, 0, Vector3(t.stretch, 1, 1))
        end
        if Application.can_get("unit", BLOCK) then
            local at = Vector3(t.foot[1] + tx * TOWER_BLOCK_IN, t.foot[2] + ty * TOWER_BLOCK_IN, t.foot[3])
            local turn = Quaternion.axis_angle(Vector3.up(), math.atan2(ty, tx))
            for level = 0, t.blocks - 1 do keep(World.spawn_unit(world, BLOCK, at + Vector3(0, 0, .5 + level), turn)) end
        end
        -- The boards over the shaft's top, lying on the nest floor (which is solid under them already).
        local h = TOWER_HATCH
        if Application.can_get("unit", h.unit) then
            for _, b in ipairs(h.boards) do
                local board = without_any_collision(World.spawn_unit(world, h.unit, Vector3(b[1], b[2], b[3]),
                    Quaternion.axis_angle(Vector3.up(), math.rad(h.yaw))))
                Unit.set_local_scale(board, 0, Vector3(h.scale[1], h.scale[2], h.scale[3]))
                keep(board)
            end
        end
    end
    local m = HORN_MOUTHPIECE
    if Application.can_get("unit", m.unit) then
        local mouthpiece = without_any_collision(World.spawn_unit(world, m.unit, Vector3(m.position[1], m.position[2], m.position[3]),
            Quaternion.look(Vector3(m.forward[1], m.forward[2], m.forward[3]), Vector3(m.up[1], m.up[2], m.up[3]))))
        Unit.set_local_scale(mouthpiece, 0, Vector3(m.scale, m.scale, m.scale))
        keep(mouthpiece)
    end
    if Application.can_get("unit", LADDER_UNIT) and mod.helms_window_ladders then
        for i, spec in ipairs(mod.helms_window_ladders) do
            local ladder = { spec = spec, group = spec.group, units = {}, up = false, angle = LADDER_DOWN_ANGLE,
                up_angle = -spec.lean }
            local f = spec.foot
            for k = 1, 3 do
                ladder.units[k] = keep(World.spawn_unit(world, LADDER_UNIT, Vector3(f[1], f[2], f[3]), Quaternion.identity()))
                Unit.set_local_scale(ladder.units[k], 0, Vector3(LADDER_STRETCH, 1, 1))
                Unit.set_unit_visibility(ladder.units[k], false)
            end
            polish.ladders[i] = ladder
        end
    end
    -- Last, and on its own, so the carving can never stop the dressing above.
    local ok, problem = pcall(place_carving, world, keep)
    if not ok and mod and mod.warning then mod:warning("The carving could not be placed: %s", tostring(problem)) end
end

-- Blocks at a standing ladder's foot (LADDER_BLOCK_COLUMNS), spawned or taken away with its state.
local function set_ladder_blocks(ladder, on)
    local world = polish.world
    for _, unit in ipairs(ladder.blocks or {}) do
        if Unit.alive(unit) then World.destroy_unit(world, unit) end
    end
    ladder.blocks = nil
    if not on then return end
    ladder.blocks = {}
    if not Application.can_get("unit", BLOCK) then return end
    local f, w = ladder.spec.foot, ladder.spec.toward
    local rotation = Quaternion.axis_angle(Vector3.up(), math.atan2(w[2], w[1]))
    for _, column in ipairs(LADDER_BLOCK_COLUMNS) do
        local x, y = f[1] + w[1] * column.at, f[2] + w[2] * column.at
        for level = 0, column.levels - 1 do
            ladder.blocks[#ladder.blocks + 1] = World.spawn_unit(world, BLOCK, Vector3(x, y, f[3] + .5 + level), rotation)
        end
    end
end

-- The host: put any enemy found inside the courtyard well back on the courtyard at the nearest exit.
local function keep_out_of_well()
    local conflict = Managers.state.conflict
    if not conflict or not conflict.spawned_enemies then return end
    local box = WELL_KEEP_OUT
    for _, unit in ipairs(conflict:spawned_enemies()) do
        if HEALTH_ALIVE[unit] and Unit.alive(unit) then
            local p = Unit.world_position(unit, 0)
            if p.x > box[1] and p.y > box[2] and p.z > box[3] and p.x < box[4] and p.y < box[5] and p.z < box[6] then
                local bb = BLACKBOARDS[unit]
                local locomotion, navigation = bb and bb.locomotion_extension, bb and bb.navigation_extension
                if locomotion and navigation and locomotion.teleport_to and not bb.is_climbing and not bb.spawn then
                    local best, distance
                    for _, e in ipairs(WELL_EXITS) do
                        local d = (e[1] - p.x) ^ 2 + (e[2] - p.y) ^ 2
                        if not distance or d < distance then best, distance = e, d end
                    end
                    local ground = Vector3(best[1], best[2], best[3])
                    POSITION_LOOKUP[unit] = p
                    locomotion:teleport_to(ground, Unit.local_rotation(unit, 0))
                    navigation:set_navbot_position(ground)
                    navigation:reset_destination(ground)
                    bb.target_outside_navmesh = nil
                    if mod.info then mod:info("HD_WELL moved=%s", tostring(bb.breed and bb.breed.name)) end
                end
            end
        end
    end
end

-- The west gate tower's room on fire from the gate's fall (TOWER_FIRE): lit on every game, its damage dealt by the host.
local function tend_tower_fire(now, visit, host)
    local fire = polish.tower_fire
    if not fire then
        if not (visit and visit.gate_at) then return end
        fire = { since = now, hits = 0 }
        polish.tower_fire = fire
        local world = polish.world
        if particles_ok(FIRE_GROUND) then
            for _, f in ipairs(TOWER_FIRE.fires) do
                polish.effects[#polish.effects + 1] = { name = FIRE_GROUND, x = f[1], y = f[2], z = f[3] }
            end
        end
        local m, l = TOWER_FIRE.smoke, TOWER_FIRE.light
        if particles_ok(FIRE_SMOKE) then polish.effects[#polish.effects + 1] = { name = FIRE_SMOKE, x = m[1], y = m[2], z = m[3] } end
        local light = fire_light(world, FIRE_LIGHT, l[1], l[2], l[3], BARRICADE_LIGHT_SCALE)
        if light then polish.units[#polish.units + 1] = light end
        local audio = Managers.world:wwise_world(world)
        if audio then
            local source = WwiseWorld.make_manual_source(audio, Vector3(l[1], l[2], l[3]))
            polish.sounds[#polish.sounds + 1] = { source = source, id = WwiseWorld.trigger_event(audio, FIRE_SOUND, false, source) }
        end
        keep_burning(world, polish.effects)
        if mod and mod.info then mod:info("HD_TOWER_FIRE lit") end
    end
    if not host or now < fire.since + TOWER_FIRE.delay or now < (fire.next or 0) then return end
    fire.next = now + TOWER_FIRE.period
    local r = TOWER_FIRE.room
    for _, player in pairs(Managers.player:human_players()) do
        local unit = player.player_unit
        if unit and Unit.alive(unit) and HEALTH_ALIVE[unit] then
            local p = Unit.world_position(unit, 0)
            if p.x > r[1] and p.x < r[4] and p.y > r[2] and p.y < r[5] and p.z > r[3] and p.z < r[6] then
                local status = ScriptUnit.has_extension(unit, "status_system")
                if status and not status:is_knocked_down() and not status:is_dead() then
                    DamageUtils.add_damage_network(unit, unit, TOWER_FIRE.damage, "full", "level", p, Vector3.up(),
                        nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 0)
                    fire.hits = fire.hits + 1
                    if fire.hits == 1 and mod and mod.info then mod:info("HD_TOWER_FIRE burning a player") end
                end
            end
        end
    end
end

local function tend_polish()
    local world = polish.world
    local now = game_now()
    if not now then return end
    if now >= (polish.next_fire or 0) then
        polish.next_fire = now + 2
        keep_burning(world, polish.effects)
    end
    local visit = siege_visit()
    local host, network = server()
    tend_tower_fire(now, visit, host)
    if host then
        tend_ladders_host(now, visit)
        if WELL_KEEP_OUT_ON and now >= (polish.next_well or 0) then
            polish.next_well = now + WELL_CHECK
            keep_out_of_well()
        end
    else
        ask_host(polish, "helms_ladder_ask", now, network)
    end
    -- A ladder is drawn once it has been raised for its hold (a fallen nest ladder is not), and is solid at its foot
    -- while it stands.
    for _, ladder in ipairs(polish.ladders) do
        local group = LADDER_GROUPS[ladder.group]
        local fallen = not ladder.up and now - (ladder.changed or -100) >= LADDER_FALL
        local visible = ladder.shown and not (group.hide_down and fallen) and true or false
        if visible ~= (ladder.visible or false) then
            for _, unit in ipairs(ladder.units) do if Unit.alive(unit) then Unit.set_unit_visibility(unit, visible) end end
            ladder.visible = visible
        end
        if ladder.shown then
            local pose = ladder_pose(ladder, now)
            if pose ~= ladder.angle then place_ladder(ladder, pose) end
        end
        local standing = ladder.shown and ladder.up and now - (ladder.changed or 0) >= LADDER_RAISE or false
        if standing ~= (ladder.blocks ~= nil) then set_ladder_blocks(ladder, standing) end
    end
    wrap_interaction()
    tend_interaction()
end

function MapProps.reset()
    -- The level world destroys the spawned units together with itself; only references are dropped here.
    state = nil
    polish = nil
end

-- Called only while this level's own StateIngame runs (the_last_stronghold.lua checks that). Returns the unit
-- names it had to skip, once per level world, so the caller can report them.
function MapProps.update(layout)
    local world_manager = Managers.world
    if not world_manager or not world_manager:has_world("level_world") or not Managers.state.event then
        state = nil
        return nil
    end
    local world = world_manager:world("level_world")
    if state and state.world == world then
        local ok, problem = pcall(tend)
        if not ok and state.fault ~= problem then
            state.fault = problem
            if mod and mod.warning then mod:warning("Hall furniture: %s", tostring(problem)) end
        end
        if polish and polish.world == world then
            ok, problem = pcall(tend_polish)
            if not ok and polish.fault ~= problem then
                polish.fault = problem
                if mod and mod.warning then mod:warning("Siege dressing: %s", tostring(problem)) end
            end
        end
        return nil
    end
    -- Spawn once per level world (a re-entered level has a new world).
    state = { world = world, units = {}, pieces = {}, next_trample = 0 }
    local missing = {}
    for i, prop in ipairs(layout.props) do
        -- Spawning a unit whose package is not loaded is a fatal engine assert ("Unit not found"), which no Lua
        -- error handler catches; check like the game's own PickupSystem does before spawning.
        if Application.can_get("unit", prop.unit) then
            local p, r = prop.position, prop.rotation
            state.units[i] = World.spawn_unit(world, prop.unit, Vector3(p[1], p[2], p[3]),
                Quaternion.from_elements(r[1], r[2], r[3], r[4]))
            local kind = BREAKABLE[prop.unit]
            if kind and p[1] > HALL.x[1] and p[1] < HALL.x[2] and p[2] > HALL.y[1] and p[2] < HALL.y[2]
                    and p[3] > HALL.z[1] and p[3] < HALL.z[2] then
                -- The layout's props are turned about the upright axis only.
                local yaw = 2 * math.atan2(r[3], r[4])
                local cos, sin = math.cos(yaw), math.sin(yaw)
                local c = kind.centre
                state.pieces[i] = { unit = state.units[i], kind = kind, cos = cos, sin = sin, blows = 0, trampled = 0,
                    cx = p[1] + c[1] * cos - c[2] * sin, cy = p[2] + c[1] * sin + c[2] * cos, cz = p[3] + c[3] }
            end
        elseif not missing[prop.unit] then
            missing[prop.unit] = true
            missing[#missing + 1] = prop.unit
        end
    end
    local dishes_ok, dish_problem = pcall(gather_dishes, world)
    if not dishes_ok and mod and mod.warning then mod:warning("Hall dishes: %s", tostring(dish_problem)) end
    if Application.can_get("unit", BLOCK) then
        state.plugs = {}
        for i, p in ipairs(PLUGS) do
            state.plugs[i] = World.spawn_unit(world, BLOCK, Vector3(p[1], p[2], p[3]), Quaternion.identity())
        end
        for _, row in ipairs(PILLAR_ROWS) do
            for _, y in ipairs(row[2]) do
                for level = 0, 2 do
                    state.plugs[#state.plugs + 1] = World.spawn_unit(world, BLOCK,
                        Vector3(row[1], y, PILLAR_FLOOR + .5 + level), Quaternion.identity())
                end
            end
        end
    end
    local ok, problem = pcall(build_polish, world)
    if not ok then
        polish = nil
        if mod and mod.warning then mod:warning("Siege dressing could not be placed: %s", tostring(problem)) end
    end
    return missing
end

function MapProps.debug_state()
    return state
end

function MapProps.polish_state()
    return polish
end

-- For the offline replay.
MapProps.player_attack = player_attack
MapProps.settings = { breakable = BREAKABLE, hall = HALL, plugs = PLUGS, block = BLOCK, pillar_rows = PILLAR_ROWS,
    stair_torches = STAIR_TORCHES, barricade = BARRICADE_PROPS, barricade_blocks = BARRICADE_BLOCKS, tower_ladder = TOWER_LADDER, tower_hatch = TOWER_HATCH,
    hatch_exit = HATCH_EXIT, tower_fire = TOWER_FIRE, nest_exits = NEST_EXITS, ladder_groups = LADDER_GROUPS, horn_mouthpiece = HORN_MOUTHPIECE,
    ladder_block_columns = LADDER_BLOCK_COLUMNS, ladder_block_count = LADDER_BLOCK_COUNT, tower_block_in = TOWER_BLOCK_IN,
    tower_wall = TOWER_WALL,
    stair_pocket = STAIR_POCKET, rock_shelf = ROCK_SHELF, crate_caps = CRATE_CAPS, gate_slots = GATE_SLOTS, gate_hoods = GATE_HOODS, gate_hollow = GATE_HOLLOW,
    keep_stair_blocks = KEEP_STAIR_BLOCKS, bastion_stair_blocks = BASTION_STAIR_BLOCKS, well_keep_out = WELL_KEEP_OUT, well_exits = WELL_EXITS,
    well_stair = WELL_STAIR, well_inner = WELL_INNER, walk_edges = WALK_EDGES, walk_blocks = walk_edge_blocks(),
    walk_levels = WALK_BLOCK_LEVELS, dishes = DISHES, dish_floor = DISH_FLOOR, ladder_length = LADDER_LENGTH,
    ladder_segment = LADDER_SEGMENT, ladder_stretch = LADDER_STRETCH }
MapProps.break_piece = function(index) return break_piece(index) end
MapProps.dish_landing = dish_landing
MapProps.push_ladder = function(index) return push_ladder(index) end
MapProps.keep_out_of_well = function() return keep_out_of_well() end
MapProps.ladder_group_active = ladder_group_active
MapProps.interaction_text = interaction_text
MapProps.hold_state = function() return polish and polish.hold end

if mod then
    -- The siege script calls this for every attack the local player releases (siege_sequence.lua, install_releases).
    mod.helms_player_attack = function(action, melee)
        local ok, problem = pcall(player_attack, action, melee)
        if not ok and mod.warning and state and state.fault ~= problem then
            state.fault = problem
            mod:warning("Hall furniture: %s", tostring(problem))
        end
    end
    if mod.network_register then
        mod:network_register("helms_prop_hit", function(sender, index)
            if state and server() and type(index) == "number" then blow(index) end
        end)
        mod:network_register("helms_prop_break", function(sender, index)
            if state and not server() and type(index) == "number" then remove_piece(index) end
        end)
        mod:network_register("helms_prop_ask", function(sender)
            if state and server() then mod:network_send("helms_prop_state", sender, broken_list()) end
        end)
        -- The window ladders: a guest's push goes to the host; the host tells everyone a ladder's new state.
        mod:network_register("helms_ladder_push", function(sender, index)
            if polish and server() and type(index) == "number" then push_ladder(index) end
        end)
        mod:network_register("helms_ladder_state", function(sender, index, up, age)
            if polish and not server() and type(index) == "number" then
                set_ladder(index, up == 1, type(age) == "number" and age or 0)
            end
        end)
        mod:network_register("helms_ladder_ask", function(sender)
            if polish and server() then mod:network_send("helms_ladder_list", sender, ladder_state_list()) end
        end)
        mod:network_register("helms_ladder_list", function(sender, list)
            if not polish or server() or type(list) ~= "string" then return end
            polish.told = true
            for i, up, age in list:gmatch("(%d+):(%d):([%d%.]+)") do
                set_ladder(tonumber(i), up == "1", tonumber(age), true)
            end
        end)
        mod:network_register("helms_prop_state", function(sender, list)
            if not state or server() or type(list) ~= "string" then return end
            state.told = true
            -- Pieces broken before this player arrived are simply gone, with no splinters or sound.
            for index in list:gmatch("%d+") do remove_piece(tonumber(index), true) end
        end)
    end
end

-- ===================================================================================================================
-- Steam's friends list (the user, 2026-11-22: "when people are playing the custom map in modded realm in steam it
-- doesnt say the map"). The game tells Steam the level by its key, and Steam words the line from the game's own
-- token list, which has no entry for this map's key, so the whole line was dropped and friends saw only "Warhammer:
-- Vermintide 2". That list has one line meant for mods that takes plain text, "[Modded] %custom_presence_string%";
-- on Helm's Deep it now reads in the official lines' style, e.g. "[Modded] (4/4) Custom Game | Cataclysm | Helm's
-- Deep". Set after the game's own update and again every PRESENCE_REFRESH seconds, so the party size stays current.
-- ===================================================================================================================
local PRESENCE_LEVEL, PRESENCE_NAME, PRESENCE_REFRESH = mod and mod.helms_level_key, "Helm's Deep", 10
-- The game's own wording for its modes and difficulties, from the same token list.
local PRESENCE_MODES = { gamemode_custom = "Custom Game", gamemode_quick_play = "Quick Play", gamemode_twitch = "Twitch",
    gamemode_deed = "Heroic Deed", gamemode_event = "Weekly Event" }
local PRESENCE_DIFFICULTY = { normal = "Recruit", hard = "Veteran", harder = "Champion", hardest = "Legend",
    cataclysm = "Cataclysm", cataclysm_2 = "Cataclysm 2", cataclysm_3 = "Cataclysm 3" }
local presence = { next_at = 0 }

-- The line for this map, or nothing when the player is anywhere else.
local function presence_line()
    local handler = Managers.level_transition_handler
    if not handler or handler:in_hub_level() or handler:get_current_level_key() ~= PRESENCE_LEVEL then return nil end
    local players = PresenceHelper.lobby_num_players()
    local parts = {}
    local network = Managers.state and Managers.state.network
    local lobby = network and network:lobby()
    if lobby then
        local lobby_data = Managers.player.is_server and lobby:get_stored_lobby_data() or LobbyInternal.get_lobby_data_from_id(lobby:id())
        local ok, mode = pcall(PresenceHelper.lobby_gamemode, lobby_data or {})
        if ok and PRESENCE_MODES[mode] then parts[#parts + 1] = PRESENCE_MODES[mode] end
    end
    local difficulty = PRESENCE_DIFFICULTY[handler:get_current_difficulty()]
    if difficulty then parts[#parts + 1] = difficulty end
    parts[#parts + 1] = PRESENCE_NAME
    return string.format("(%d/%d) ", players, math.max(4, players)) .. table.concat(parts, " | ")
end

local function set_presence_line()
    if DEDICATED_SERVER or not rawget(_G, "Presence") or not rawget(_G, "PresenceHelper") then return end
    local line = presence_line()
    if not line then return end
    Presence.set_presence("steam_display", "#presence_modded_custom")
    Presence.set_presence("custom_presence_string", line)
    presence.line = line
end

MapProps.presence_line = function() return presence.line, presence_line() end

if mod and mod.helms_hook then
    mod.helms_hook("AccountManager", "update_presence", function(original, self, ...)
        local result = original(self, ...)
        local ok, problem = pcall(set_presence_line)
        if not ok and not presence.warned and mod.warning then
            presence.warned = true
            mod:warning("Steam status: %s", tostring(problem))
        end
        return result
    end)
    -- A ladder throw being held shows on the game's own interaction bar: while the interaction screen draws, the local
    -- hero's interactor reports it as an interaction in progress (tend_ladder_hold). Nothing else is read in between.
    mod.helms_hook("InteractionUI", "update", function(original, self, dt, t, my_player, ...)
        local hold = polish and polish.hold
        local unit = my_player and my_player.player_unit
        local interactor = hold and hold.progress and hold.progress > 0 and hold.seen
            and Application.time_since_launch() - hold.seen < .25 and unit and ScriptUnit.has_extension(unit, "interactor_system")
        if not interactor or rawget(interactor, "is_interacting") ~= nil then return original(self, dt, t, my_player, ...) end
        local progress = hold.progress
        interactor.is_interacting = function() return true, "lotr_siege_ladder" end
        interactor.is_waiting_for_interaction_approval = function() return false end
        interactor.is_aborting_interaction = function() return false end
        interactor.get_progress = function() return progress end
        local ok, result = pcall(original, self, dt, t, my_player, ...)
        interactor.is_interacting, interactor.is_waiting_for_interaction_approval = nil, nil
        interactor.is_aborting_interaction, interactor.get_progress = nil, nil
        if not ok then error(result, 0) end
        return result
    end)
    -- Keep the party size current while the map runs (MapProps.update runs every frame on this level only).
    local update = MapProps.update
    MapProps.update = function(layout)
        local now = Application.time_since_launch()
        if now >= presence.next_at then
            presence.next_at = now + PRESENCE_REFRESH
            if Managers.account and Managers.account.update_presence then pcall(Managers.account.update_presence, Managers.account) end
        end
        return update(layout)
    end
end

return MapProps
