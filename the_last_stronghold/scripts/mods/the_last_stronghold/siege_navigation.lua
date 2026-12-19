local mod = get_mod("the_last_stronghold")
local Navigation = {}
local visited
local BREACH_LINKS = "lotr_culvert_climbs"
local SETTLED_RUBBLE = "levels/the_last_stronghold/units/deeping_wall_settled_collision"
local bounds = {
    wall = {13.0175, -23.7744, -5.65, 4.72, 2.34, 2.20},
    missing_deck = {13.0175, -23.7744, 0, 4.72, 2.45, 1.10},
    gate = {-63.60, -9.322, 9.976, 2.52, 0.38, 2.85},
    hall_doors = {-63.60, -62.116, 20.62, 1.44, 0.24, 1.92},
    west_stairs = {-4.88,-26.30,-6.45,3.07,1.10,.68},
    east_stairs = {30.52,-26.38,-6.46,3.34,1.12,.69},
    west_foundation_1 = {-6.12,-22.87,-6.05,3.38,1.87,1.95},
    west_foundation_2 = {0,-23.48,-6.05,2.85,1.87,1.95},
    west_foundation_3 = {6.77,-23.82,-6.05,4.08,1.87,1.95},
    east_foundation_1 = {19.24,-23.82,-6.05,3.79,1.87,1.95},
    east_foundation_2 = {25.75,-23.50,-6.05,2.87,1.87,1.95},
    east_foundation_3 = {32.04,-22.89,-6.05,3.60,1.87,1.95},
}
-- World-space bounds of the seven individual rocks in deeping_wall_settled_collision.
local rubble = {
    {6.825,-17.025,-5.00,1.15,1.00,1.75}, {21.045,-15.465,-5.25,.83,.97,1.65},
    {6.29,-31.125,-5.57,.86,.76,1.60}, {20.02,-32.39,-5.70,.89,1.02,1.55},
    {5.315,-13.68,-5.20,.84,1.15,1.60}, {22.385,-28.755,-5.63,1.01,1.00,1.60},
    {8.775,-34.39,-6.00,.83,.81,1.60},
}

-- The climbs onto stairs and ramps and over the courtyard well's wall are climb_unit_edge units in the level. The
-- level editor generates their ledges.

-- The windows of the upper room (the user, 2026-11-22: "these windows should have enemies climbing over them ...
-- make them push a ladder to the window and we press E to throw the ladder down"). Each is a one-way climb over the
-- sill, from the ground below the window up the ladder and down into the room; map_props.lua draws the ladders and
-- runs the push, and switches a ladder's climb off while it lies on the ground. {window x}; the sill is at 28.75,
-- the wall's outer face at y -49.75, the ground outside at 18.80 (mesh 19.20), the room's floor at 27.84 (mesh 28.24).
local function window_ladder(x)
    return { group = "window", foot = {x, -48.30, 18.797}, toward = {0, -1}, lean = math.atan2(1.45, 9.85),
        aim = {x, -49.6, 29.2}, zone = {27.3, 29.8}, low = {x, -48.9, 19.2}, high = {x, -52.4, 28.24},
        ledge = {x, -49.86, 28.75} }
end
-- The two sniper nests over the gate (the user, 2026-11-22: "hav enimies start putting latters up to sniper nests
-- where caos warriors climb up too and players can knock the latters down but they come back up"; the nests are "the
-- took places playerers go to above th4e  front doors and shoot down"). Each nest stands on one splayed wall of the
-- gate's recess (it faces 45 degrees off the causeway); its ladder stands on the causeway 1.4 m out from that wall
-- and rests on the nest's parapet at y -8.8. The climb runs from under the ladder (mesh 7.72) over the parapet
-- (16.62) into the nest (mesh 16.28 and 16.30). map_props.lua keeps them up while the gate's assault runs.
-- work/map-gate-waves/solve_fixes.py measured every point.
-- foot: where the ladder stands; toward: from the foot to its wall; lean: radians from upright; aim: where a player
-- looks to throw it, from a floor between zone[1] and zone[2]; low, high, ledge: the climb.
local LADDERS = {
    window_ladder(-68.9), window_ladder(-63.6), window_ladder(-58.4),
    { group = "nest", foot = {-66.000, -7.410, 7.315}, toward = {-0.7071, -0.7071}, lean = 0.1478,
      aim = {-66.99, -8.40, 17.22}, zone = {15.3, 17.9},
      low = {-66.212, -7.622, 7.714}, high = {-68.500, -9.200, 16.278}, ledge = {-67.047, -8.457, 16.770} },
    { group = "nest", foot = {-61.210, -7.410, 7.315}, toward = {0.7071, -0.7071}, lean = 0.1478,
      aim = {-60.22, -8.40, 17.22}, zone = {15.3, 17.9},
      low = {-61.104, -7.516, 7.715}, high = {-59.200, -9.200, 16.297}, ledge = {-60.163, -8.457, 16.767} },
}
local ladder_wanted = {}

-- Follow the retail Flow obstacle lifecycle at the actual world-space centre of the closed structure.
local function block(nav_world, shape)
    local position = Vector3(shape[1], shape[2], shape[3])
    local half_extents = Vector3(shape[4], shape[5], shape[6])
    local obstacle = GwNavBoxObstacle.create_exclusive(nav_world, position, Vector3.zero(), half_extents)
    GwNavBoxObstacle.add_to_world(obstacle)
    GwNavBoxObstacle.set_transform(obstacle, Matrix4x4.from_translation(position))
    GwNavBoxObstacle.set_does_trigger_tagvolume(obstacle, true)
    return obstacle
end

-- Remove an exclusive obstruction while its owning native navigation database is alive.
local function release(visit, key)
    local obstacle = visit[key]
    if obstacle then
        GwNavBoxObstacle.remove_from_world(obstacle)
        GwNavBoxObstacle.destroy(obstacle)
        visit[key] = nil
    end
end

-- Keep the two portals independent, including an already-broken gate on the first siege tick.
local function sync(visit, key, open)
    if open then
        release(visit, key)
    elseif not visit[key] then
        visit[key] = block(visit.world, bounds[key])
    end
end

-- Retire this visit's ledges before the native navigation database or its query tables are destroyed.
local function release_climbs(visit)
    visit.pending_climbs = nil
    local climbs = visit.climbs
    if not climbs then return end
    for _, handle in ipairs(climbs.navgraphs) do GwNavGraph.destroy(handle) end
    for _, row in ipairs(climbs.routes) do
        local id = row.smart_object_index
        climbs.system.smart_object_types[id] = nil
        climbs.system.smart_object_data[id] = nil
    end
    if climbs.system.initialized_unit_nav_graphs then
        climbs.system.initialized_unit_nav_graphs[climbs.rubble] = nil
    end
    visit.climbs = nil
end

-- Attach ordinary one-way ledges to the settled rubble after all seven flying pieces land.
local function sync_climbs(visit, open)
    if not open then
        release_climbs(visit)
        return
    end
    if visit.climbs or visit.pending_climbs then return end
    local entity = Managers.state.entity
    local system = entity and entity:system("nav_graph_system")
    if not system or system.nav_world ~= visit.world then return end
    local routes = system.smart_objects[BREACH_LINKS]
    if not routes then return end
    local rubble = World.units_by_resource(system.world, SETTLED_RUBBLE)[1]
    if not rubble then return end
    local climbs = {system = system, rubble = rubble, routes = routes, navgraphs = {}}
    visit.pending_climbs = climbs
    entity:system("ai_navigation_system"):add_safe_navigation_callback(function()
        if visited ~= visit or visit.pending_climbs ~= climbs then return end
        visit.pending_climbs = nil
        if not Unit.alive(rubble) then return end
        system:init_nav_graphs(rubble, BREACH_LINKS, climbs)
        visit.climbs = climbs
    end)
end

local function graph_system(visit)
    local entity = Managers.state.entity
    local system = entity and entity:system("nav_graph_system")
    if system and system.nav_world == visit.world and LAYER_ID_MAPPING then return entity, system end
end

-- The climb_unit_edge in the level that carries each thrown ladder's ledges, by its index in LADDERS.
local CLIMB_UNIT = "units/navigation/climb_units/climb_unit_edge"

local function ladder_units(system)
    local units = {}
    for _, unit in ipairs(World.units_by_resource(system.world, CLIMB_UNIT)) do
        local index = Unit.get_data(unit, "lotr_window_ladder")
        if index and system.unit_extension_data[unit] then units[index] = unit end
    end
    return units
end

-- Whether the unit's ledges are in the navigation world.
local function ladder_up(system, unit)
    local extension = system.unit_extension_data[unit]
    return extension ~= nil and not extension.nav_graph_removed
end

-- A thrown ladder's ledges are in the navigation world only while map_props.lua reports the ladder standing against
-- the wall.
local function sync_window_ladders(visit)
    if visit.ladder_pending then return end
    local entity, system = graph_system(visit)
    if not system then return end
    visit.ladder_units = visit.ladder_units or ladder_units(system)
    for i, unit in pairs(visit.ladder_units) do
        local want = ladder_wanted[i] and true or false
        if Unit.alive(unit) and want ~= ladder_up(system, unit) then
            visit.ladder_pending = true
            entity:system("ai_navigation_system"):add_safe_navigation_callback(function()
                visit.ladder_pending = nil
                if visited ~= visit or not Unit.alive(unit) then return end
                if want then system:add_nav_graph(unit) else system:remove_nav_graph(unit) end
            end)
            return
        end
    end
end

local function release_added(visit)
    visit.ladder_pending, visit.ladder_units = nil, nil
end

-- map_props.lua (on the host) reports whether each ladder stands against its wall.
function mod.helms_window_ladder_link(index, standing)
    ladder_wanted[index] = standing and true or nil
end

-- Whether a ladder stands and its climb is in the navigation world now (siege_army.lua sends fighters up it).
function mod.helms_window_ladder_ready(index)
    if ladder_wanted[index] ~= true or not visited or not visited.ladder_units then return false end
    local _, system = graph_system(visited)
    local unit = visited.ladder_units[index]
    return system ~= nil and unit ~= nil and Unit.alive(unit) and ladder_up(system, unit)
end
mod.helms_window_ladders = LADDERS

-- Give the siege controller the exact entrances and exits registered in its live navigation world.
function mod.helms_breach_climbs()
    return visited and visited.climbs and visited.climbs.routes
end

-- Maintain host navigation only when AISystem has installed this visit's real navmesh.
function Navigation.update(wall_open, gate_open, hall_open)
    if not (Managers.player and Managers.player.is_server) then return end
    local conflict = Managers.state.conflict
    local world = conflict and conflict.nav_world
    if not world then return end
    if not visited or visited.world ~= world then
        visited = {world = world}
        -- Cover the buried floor below the intact sidewalls and stairs while keeping every battlement above open.
        for key,shape in pairs(bounds) do
            if key ~= "wall" and key ~= "gate" and key ~= "missing_deck" and key ~= "hall_doors" then
                visited[key] = block(world,shape)
            end
        end
    end
    sync(visited, "wall", wall_open)
    sync(visited, "missing_deck", not wall_open)
    sync(visited, "gate", gate_open)
    sync(visited, "hall_doors", hall_open)
    if wall_open and not visited[1] then
        for i, shape in ipairs(rubble) do visited[i] = block(world, shape) end
    elseif not wall_open and visited[1] then
        for i = 1, #rubble do release(visited, i) end
    end
    sync_climbs(visited, wall_open)
    sync_window_ladders(visited)
end

local function release_all(visit)
    release_climbs(visit)
    release_added(visit)
    for key in pairs(bounds) do release(visit, key) end
    for i=1,#rubble do release(visit, i) end
end

-- Release handles during an ordinary active visit and discard any references left from an old world.
function Navigation.reset()
    local conflict = Managers.state and Managers.state.conflict
    if visited and conflict and conflict.nav_world == visited.world then
        release_all(visited)
    end
    visited = nil
    ladder_wanted = {}
end

-- The ledgelator makes a ledge taller than the game's 5.1 m limit one way, from the top down. On this level a climb
-- unit's tall ledge also gets the climb up, from the bottom to the top. The new edge goes on the unit's list, so
-- add_nav_graph and remove_nav_graph switch it with the rest.
local UP_INDEX_OFFSET = 100000

mod:hook_safe("NavGraphSystem", "init_nav_graphs", function(self, unit, smart_object_id, extension)
    local game_mode = Managers.state and Managers.state.game_mode
    if not (game_mode and game_mode:level_key() == mod.helms_level_key and Unit.is_a(unit, CLIMB_UNIT)) then return end
    for _, entry in ipairs(self.smart_objects[smart_object_id] or {}) do
        local kind = entry.smart_object_type or "ledges"
        if not entry.data.is_bidirectional and kind ~= "teleporters" then
            local index = entry.smart_object_index + UP_INDEX_OFFSET
            local data = table.clone(entry.data)
            self.smart_object_types[index] = kind
            self.smart_object_data[index] = data
            local points = {Vector3Aux.unbox(entry.pos2), Vector3Aux.unbox(entry.pos1)}
            local graph = GwNavGraph.create(self.nav_world, false, points, Colors.get("orange"), LAYER_ID_MAPPING[kind], index)
            if not script_data.disable_crowd_dispersion then
                GwNavWorld.register_all_navgraphedges_for_crowd_dispersion(self.nav_world, graph, 1, 100)
            end
            GwNavGraph.add_to_database(graph)
            extension.navgraphs[#extension.navgraphs + 1] = graph
        end
    end
end)

-- Release before the game's AISystem removes the loaded NavData and destroys its GwNavWorld.
local shared_hook = mod.helms_hook or function(...) return mod:hook(...) end
shared_hook("AISystem", "destroy", function(original, self, ...)
    if mod.helms_siege_release_approach then
        mod.helms_siege_release_approach(self._nav_world)
    end
    if visited and self._nav_world == visited.world then
        release_all(visited)
        visited = nil
    end
    return original(self, ...)
end)

return Navigation
