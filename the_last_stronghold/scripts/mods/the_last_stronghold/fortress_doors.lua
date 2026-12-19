local Doors = {}
local mod = get_mod("the_last_stronghold")
local prefix = "levels/the_last_stronghold/units/"
local visit
local courtyard_flame = "fx/prop_brazier"
local courtyard_light = "units/lights/flickering_light_fire_small_intense"
local wagon_resource = "units/props/helmgart_props/helmgart_prop_carriage_01"
local wagon = {x=-63.00,y=-21.25,z=7.31964,yaw=math.pi/2}
local burn_sites = {
    {x=-60.84,y=-13.84,z=8.03, scale=.86, light_dx=-.24,radius=4.2},
    {x=-67.44,y=-20.64,z=7.61, scale=.82, light_dx=.24,radius=4.2},
    {x=wagon.x+.45,y=wagon.y,z=wagon.z+.62, scale=.72, light_dx=0,radius=2.8,wagon=true},
}

-- Seat each leaf in the measured masonry opening, with its navigation volume across the threshold.
local gates = {
    fallback = {
        resource = prefix .. "siege_cliff_arch_door",
        leaves = {{-29.14239,-76.01761,18.17,135}},
        bounds = {-29.80,-75.36,19.35,1.05,.25,1.62,135},
    },
    upper = {
        resource = prefix .. "siege_upper_arch_leaf",
        leaves = {{-77.67,-75.42,19.19,0},{-73.89,-75.42,19.19,180}},
        bounds = {-75.78,-75.42,22.99,1.96,.30,4.30,0},
    },
    tower = {
        resource = prefix .. "siege_tower_arch_door",
        leaves = {{-35.80,-58.005,27.80,90}},
        bounds = {-35.80,-56.905,29.61,.31,1.15,2.08,0},
    },
}

-- Rasterize the first forbidden tile at the flat landing, then follow the hallway to gate_event.
local passage = {
    {-32.34558,-77.90558,20.83140}, {-33.11,-78.68,21.54}, {-34.4,-78.54,21.54},
    {-37.4,-65.9,21.54}, {-41.6,-60.71,21.54}, {-41.73,-47.83,21.54},
}

-- Split the long incline into short volumes so each follows its own storey and leaves lower rooms open.
local function passage_bounds()
    local shapes = {}
    for i=2,#passage do
        local a,b = passage[i-1],passage[i]
        local dx,dy,dz = b[1]-a[1],b[2]-a[2],b[3]-a[3]
        local length = math.sqrt(dx*dx+dy*dy)
        local pieces = math.max(1,math.ceil(math.abs(dz)/1.6))
        for j=1,pieces do
            local t = (j-.5)/pieces
            shapes[#shapes+1] = {a[1]+t*dx,a[2]+t*dy,a[3]+t*dz+.27,
                length/(2*pieces)+.32,i==2 and 1.42 or 2.40,math.abs(dz)/(2*pieces)+.88,
                math.deg(math.atan2(dy,dx)),axis_x=dx/length,axis_y=dy/length}
        end
    end
    return shapes
end

local corridor = passage_bounds()

-- Limit the hurt brush to the hallway volumes owned by this event.
local function in_hallway(p)
    local landing,corner = passage[2],passage[3]
    if p.x > corner[1] then
        local slope = corridor[1]
        local past_lip = (p.x-landing[1])*slope.axis_x + (p.y-landing[2])*slope.axis_y
        if past_lip <= .10 then return false end
    end
    for _,s in ipairs(corridor) do
        if math.abs(p.z-s[3]) <= s[6] then
            local x,y = p.x-s[1],p.y-s[2]
            if math.abs(x*s.axis_x+y*s.axis_y) <= s[4] and math.abs(y*s.axis_x-x*s.axis_y) <= s[5] then
                return true
            end
        end
    end
    return false
end

-- Mirror the native door-tag volume lifecycle; end_zone permits allied bots and forbids hostile breeds.
local function obstacle(nav,s,enemy_only)
    local p = Vector3(s[1],s[2],s[3])
    local extent = Vector3(s[4],s[5],s[6])
    local handle
    if enemy_only then
        handle = GwNavBoxObstacle.create(nav,p,Vector3.zero(),extent,false,Color(255,200,64,0),
            LAYER_ID_MAPPING.end_zone,0)
    else
        handle = GwNavBoxObstacle.create_exclusive(nav,p,Vector3.zero(),extent)
    end
    GwNavBoxObstacle.add_to_world(handle)
    local rotation = Quaternion.axis_angle(Vector3.up(),math.rad(s[7]))
    GwNavBoxObstacle.set_transform(handle,Matrix4x4.from_quaternion_position(rotation,p))
    GwNavBoxObstacle.set_does_trigger_tagvolume(handle,true)
    return handle
end

-- Remove each obstacle from its live database before destroying its native handle.
local function drop(handle)
    GwNavBoxObstacle.remove_from_world(handle)
    GwNavBoxObstacle.destroy(handle)
end

local function clear_nav(v)
    for _,handle in pairs(v.doors_nav) do drop(handle) end
    for _,handle in ipairs(v.hall_nav) do drop(handle) end
    v.nav,v.doors_nav,v.hall_nav = nil,{},{}
end

-- The original open Horn Tower planks share one mesh. Park both halves while the closed leaf is in its jamb.
local function tower_pose(v,shut)
    if v.tower_shut == shut then return true end
    local nodes = v.tower_nodes
    if nodes and not (Unit.alive(nodes[1][1]) and Unit.alive(nodes[2][1])) then
        v.tower_nodes,nodes = nil,nil
    end
    if not nodes then
        nodes = {}
        for _,part in ipairs({{"architecture","hd_door_tower"},{"collision","col_door_tower"}}) do
            for _,u in ipairs(World.units_by_resource(v.world,prefix.."helms_deep_"..part[1])) do
                if Unit.alive(u) and Unit.has_node(u,part[2]) then
                    nodes[#nodes+1] = {u,Unit.node(u,part[2])}
                    break
                end
            end
        end
        if #nodes ~= 2 then return false end
        v.tower_nodes = nodes
    end
    local pose = shut and Matrix4x4.from_translation(Vector3(0,0,-150)) or Matrix4x4.identity()
    for _,pair in ipairs(nodes) do
        Unit.teleport_local_pose(pair[1],pair[2],pose)
        World.update_unit(v.world,pair[1])
    end
    v.tower_shut = shut
    return true
end

-- Reconcile each local door once, retaining its visible wood and static player collider on the same unit.
local function set_leaves(v,key,shut)
    local units = v.leaves[key]
    if shut then
        local resource = gates[key].resource
        if not units then units = {}; v.leaves[key] = units end
        for i,p in ipairs(gates[key].leaves) do
            if not units[i] or not Unit.alive(units[i]) then
                if not Application.can_get("unit",resource) then return false end
                units[i] = World.spawn_unit(v.world,resource,Vector3(p[1],p[2],p[3]),
                    Quaternion.axis_angle(Vector3.up(),math.rad(p[4])))
                if not units[i] then return false end
            end
        end
    elseif units then
        for _,u in pairs(units) do if Unit.alive(u) then World.destroy_unit(v.world,u) end end
        v.leaves[key] = nil
    end
    return key ~= "tower" or tower_pose(v,shut)
end

-- Replicate the map's infected-only hurt brush for enemies that teleport or get knocked past the nav boundary.
local function eject_stragglers(v,director)
    local now = Managers.time:time("game")
    if now < v.next_guard then return end
    v.next_guard = now+.5
    for _,units in pairs(director:spawned_units_by_breed_table(director.default_enemy_side_id)) do
        for unit in pairs(units) do
            if HEALTH_ALIVE[unit] and Unit.alive(unit) then
                local p = Unit.world_position(unit,0)
                if p.z > 17 and p.x < -29 and in_hallway(p)
                        and NavTagVolumeUtils.inside_nav_tag_layer(v.nav,p,.40,.40,"end_zone") then
                    AiUtils.kill_unit(unit,nil,nil,"inside_forbidden_tag_volume",Vector3.zero())
                end
            end
        end
    end
end

-- Remove a site's particle system and light while their owning world is alive.
local function extinguish(v,i)
    local id,unit = v.fire_ids[i],v.fire_lights[i]
    if id and World.are_particles_playing(v.world,id) then World.destroy_particles(v.world,id) end
    if unit and Unit.alive(unit) then World.destroy_unit(v.world,unit) end
    v.fire_ids[i],v.fire_lights[i] = nil,nil
end

-- Illuminate just the exposed straw or wagon bed around each flame.
local function fire_light(world,site)
    local p = Vector3(site.x+site.light_dx,site.y,site.z+.52)
    local unit = World.spawn_unit(world,courtyard_light,p,Quaternion.identity())
    if unit and Unit.num_lights(unit)>0 then
        local light = Unit.light(unit,0)
        if Unit.has_data(unit,"flicker_config") then
            Light.set_flicker_type(light,Unit.get_data(unit,"flicker_config"))
        end
        Light.set_casts_shadows(light,true)
        Light.set_falloff_end(light,site.radius)
        Light.set_intensity(light,Light.intensity(light)*.55)
    end
    return unit
end

-- Reconcile the ongoing burn from the same absolute state as the cliff arch, including on late joins.
local function courtyard_fire(v,open)
    local now = Managers.time:time("game")
    if v.courtyard_open==open and now<v.fire_check_at then return end
    v.courtyard_open,v.fire_check_at = open,now+2
    if not v.wagon or not Unit.alive(v.wagon) then
        v.wagon = nil
        if Application.can_get("unit",wagon_resource) then
            v.wagon = World.spawn_unit(v.world,wagon_resource,Vector3(wagon.x,wagon.y,wagon.z),
                Quaternion.axis_angle(Vector3.up(),wagon.yaw))
            if v.wagon then Unit.disable_physics(v.wagon) end
        end
    end
    local have_flame = open and Application.can_get("particles",courtyard_flame)
    local have_light = open and Application.can_get("unit",courtyard_light)
    for i,site in ipairs(burn_sites) do
        if not open or (site.wagon and not v.wagon) then
            extinguish(v,i)
        elseif have_flame and (not v.fire_ids[i] or not World.are_particles_playing(v.world,v.fire_ids[i])) then
            local p = Vector3(site.x,site.y,site.z)
            v.fire_ids[i] = World.create_particles(v.world,courtyard_flame,p,Quaternion.identity(),
                Vector3(site.scale,site.scale,site.scale))
        end
        if v.fire_ids[i] and have_light and (not v.fire_lights[i] or not Unit.alive(v.fire_lights[i])) then
            v.fire_lights[i] = fire_light(v.world,site)
        end
    end
end

-- Restore the open tower and release every local actor and host obstacle owned by this map visit.
function Doors.reset()
    if not visit then return end
    local v = visit
    local manager = Managers.world
    if manager and manager:has_world("level_world") and manager:world("level_world") == v.world then
        for i=1,#burn_sites do extinguish(v,i) end
        if v.wagon and Unit.alive(v.wagon) then World.destroy_unit(v.world,v.wagon) end
        for key in pairs(v.leaves) do set_leaves(v,key,false) end
    end
    local director = Managers.state and Managers.state.conflict
    if director and director.nav_world == v.nav and v.nav then clear_nav(v) end
    visit = nil
end

-- Apply the host's absolute stage on every peer, including a peer joining in the middle of a defense.
function Doors.update(world,stage,siege_started)
    if not visit or visit.world ~= world then
        Doors.reset()
        if not world then return false end
        visit = {world=world,leaves={},doors_nav={},hall_nav={},next_guard=0,tower_shut=false,
            fire_ids={},fire_lights={}}
    end
    local v = visit
    local returned = stage=="returning" or stage=="hall_horn"
    local breached = stage=="boss_fighting" or stage=="boss_defeated"
    local finale = stage=="boss_ready" or breached
    local upper_open = stage=="upper_retreat" or stage=="upper_defense" or stage=="horn" or returned or finale
    local shut = {fallback=not stage,upper=not upper_open,tower=not (stage=="horn" or returned or finale)}
    local host = Managers.player and Managers.player.is_server
    local director = host and Managers.state.conflict
    local nav = director and director.nav_world
    if nav and v.nav ~= nav then v.nav,v.doors_nav,v.hall_nav = nav,{},{} end
    local ok = not host or nav ~= nil
    for key in pairs(gates) do
        if not set_leaves(v,key,shut[key]) then ok = false end
        if nav then
            if shut[key] and not v.doors_nav[key] then
                v.doors_nav[key] = obstacle(nav,gates[key].bounds,false)
            elseif not shut[key] and v.doors_nav[key] then
                drop(v.doors_nav[key]); v.doors_nav[key] = nil
            end
        end
    end
    courtyard_fire(v,not shut.fallback)
    if nav and (siege_started or stage) then
        if #v.hall_nav == 0 then
            for i,s in ipairs(corridor) do v.hall_nav[i] = obstacle(nav,s,true) end
        end
        eject_stragglers(v,director)
    elseif nav and #v.hall_nav > 0 then
        for _,handle in ipairs(v.hall_nav) do drop(handle) end
        v.hall_nav = {}
    end
    return ok
end

-- Drop native handles before AISystem destroys the level's navigation world.
local shared_hook = mod.helms_hook or function(...) return mod:hook(...) end
shared_hook("AISystem","destroy",function(original,self,...)
    if visit and visit.nav and visit.nav == self._nav_world then clear_nav(visit) end
    return original(self,...)
end)

return Doors
