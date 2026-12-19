local M = {}
local visit, ladders, owner
local wall_offsets = {3.25,-1.3,4.9,-2.95,6.6,8.3,10,11.7,13.4}
local rally_slots = 216
local ramp = {
    {-63.6,-7.8,7.315},{-62.34785,17.73613,1.56599},{-61.02677,21.07823,.72632},
    {-55.76594,30.37291,-1.70412},{-54.31299,31.9235,-2.29407},{-51.17986,34.41311,-3.33846},
    {-45.96257,37.84326,-4.90492},{-42.9043,39.49433,-5.75462},{-41.4925,40.04197,-5.90184},
    {-36.5,42.2,-5.9551},{-27,40.8,-6.3595},{-22,37,-6.6092},{-16,31.2,-5.63602},
}
local ramp_length = 0
for i=2,#ramp do
    local p,q = ramp[i-1],ramp[i]
    ramp_length = ramp_length+math.sqrt((p[1]-q[1])^2+(p[2]-q[2])^2)
end
-- The ranks waiting for the gate to fall stand from gate_clear metres below the doors down. They used to begin
-- 1.5 m from the doors, right on the places of the fighters and patrols that strike them; in the playtest of
-- 2026-11-21 the strikes all but stopped once the ranks had filled the top of the ramp (31 points of damage in the
-- first half minute, 5 in the next eighty seconds), and the user saw the ramp standing still.
local gate_clear = 9
local ramp_stations = 2*math.floor((ramp_length-1.5-gate_clear)/1.5+1)
-- The road of the charge once the timber gate is down: from a point inside the doorway, down the ramp to its foot on
-- the field. Lengths along it are measured from the inside point, so a smaller number is further along the charge.
local charge = {{-63.6,-14.2,7.3}}
for i=1,#ramp do charge[#charge+1] = ramp[i] end
local charge_arc = {0}
for i=2,#charge do
    local p,q = charge[i-1],charge[i]
    charge_arc[i] = charge_arc[i-1]+math.sqrt((p[1]-q[1])^2+(p[2]-q[2])^2)
end
local charge_foot = 8 -- the first point of the road that lies at the field's level
-- The whole road is used (the user, 2026-11-21: "enimies need to take the ramp they run of the side of a rock right
-- now use all of the ramp"). The navigation mesh has a short cut: from the field south of the ramp's bend, at about
-- (-47.7,23.4), up the sloping side of the rock inside the bend to (-50.5,32.1), where it runs out onto the ramp a
-- third of the way up. The game's own path from almost anywhere on the field to the gate takes it (measured on the
-- installed mesh, work/map-ramp-defenders/survey), and so did the straight line to the road's nearest point that a
-- fighter on the field was sent along. Now a fighter on the field joins the road on its level stretch by the foot
-- (from the road's point number charge_join on; from charge_east on when it comes from the south, so that its line
-- passes east of the rock), a fighter in the pocket of field under the rock (`rock`) first walks round the rock's
-- east end, and on the road each heads for a point only charge_leg metres ahead (it was 14), given anew once it
-- is within charge_renew metres. The same road is walked before the gate falls, by the ranks going to their
-- places on the ramp.
local charge_join = 10
local charge_east = 13
local road_side = 3
local charge_leg = 8
local charge_renew = 4
local rock = {west=-60.5,east=-35.5,north=38,round={-33.5,25.5,-6.3}}
-- Outside the doorway: north of it, or down on the field before the Deeping Wall (whose ranks stand as far south as
-- the doorway does).
local function before_doorway(p) return p.y > -10.3 or p.z < -3.8 and p.y > -19 end

-- The main-gate ramp is a separate encounter from the outer Deeping Wall.
local function on_gate_ramp(p)
    return p.x > -68 and p.x < -58 and p.y > -13 and p.y < 18 and p.z > .8
end

-- Reject native paths which carry an opening attacker up the gate ramp to reach another floor.
local function crosses_gate_ramp(star)
    local count = GwNavAStar.node_count(star)
    local previous
    for i=1,count do
        local p = GwNavAStar.node_at_index(star,i)
        if on_gate_ramp(p) then return true end
        if previous and ((previous.y <= 2 and p.y > 2) or (previous.y > 2 and p.y <= 2)) then
            local t = (2-previous.y)/(p.y-previous.y)
            local x = previous.x + (p.x-previous.x)*t
            if x > -68 and x < -58 and previous.z + (p.z-previous.z)*t > .8 then return true end
        end
        previous = p
    end
    return false
end

local function free_path(probe)
    if probe.star then
        GwNavAStar.destroy(probe.star)
        probe.star = nil
    end
end

-- Release searches that use this fighter's native traversal data before its navigation bot is destroyed.
local function release_fighter_paths(routes, unit)
    local leg = routes.field_legs and routes.field_legs[unit]
    if leg then
        free_path(leg)
        routes.field_legs[unit] = nil
    end
    local record = routes.records and routes.records[unit]
    if record and record.island then
        free_path(record.island)
        record.island = nil
    end
    for _,probe in pairs(routes.probes or {}) do
        if probe.lender == unit then
            free_path(probe)
            probe.lender = nil
        end
    end
    if routes.lender == unit then routes.lender = nil end
end

-- An unobstructed downward ray identifies the exposed playing surface, including the new floor after the wall falls.
local function exterior_column(s,p)
    if s.wall_at and p.x > 8.41 and p.x < 17.63 and p.y > -26.01 and p.y < -21.54 then return true end
    if p.x >= 33.67 and p.x <= 46.58 and p.y > -21.09 and p.y < -1.44 then return true end
    if p.x >= -75 and p.x < -57 and p.y > 3 and p.y < 44 then return true end
    return p.x >= -57 and p.x <= 48 and p.y >= -15 and p.y < 70
end

-- The gate's leaves are neither ground nor wall to an enemy (the user, 2026-11-24: "check the pathing on the bridge i
-- notched the patrol or things getting stuck and standing there"). Since 2026-11-22 the fallen leaves are solid where
-- they lie in the doorway and the passage, for heroes; enemies walk through them as before, but this check measured
-- them, judged every fighter crossing the doorway after the breach to have lost its ground and put it back, over and
-- over (79 times in the user's test), and the doorway jammed.
local GATE_LEAF = "levels/the_last_stronghold/units/siege_ramp_gate_leaf"
-- The same holds for the invisible blocks behind Endless's ring of fire (siege_endless.lua registers each one in
-- helms_fire_block): they stop players only, and enemies walk through the fire.
local function gate_leaf(actor)
    local unit = actor and Actor.unit(actor)
    if unit ~= nil and owner and owner.helms_fire_block and owner.helms_fire_block[unit] then return true end
    return unit ~= nil and Unit.alive(unit) and Unit.is_a(unit,GATE_LEAF)
end

-- The nearest surface a downward ray meets for an enemy mover, the gate's leaves left out: hit, position, distance, normal.
-- The ray is the one this check always cast; only when what it meets first is a gate leaf is the next surface sought.
local function ground_ray(physics,from,length)
    local hit,position,distance,normal,actor = PhysicsWorld.immediate_raycast(physics,from,Vector3.down(),length,"closest",
        "collision_filter","filter_ai_mover","types","statics")
    if not hit or not gate_leaf(actor) then return hit,position,distance,normal end
    local hits = PhysicsWorld.immediate_raycast(physics,from,Vector3.down(),length,"all",
        "collision_filter","filter_ai_mover","types","statics")
    if type(hits) ~= "table" then return false end
    local best
    for i=1,#hits do
        local h = hits[i]
        if type(h) == "table" and not gate_leaf(h[4]) and (not best or h[2] < best[2]) then best = h end
    end
    if best then return true,best[1],best[2],best[3] end
    return false
end

-- Whether anything but the gate's leaves is among the overlapping actors.
local function blocked(actors)
    if type(actors) ~= "table" then return false end
    for i=1,#actors do
        if not gate_leaf(actors[i]) then return true end
    end
    return false
end

-- Require a walkable surface and body clearance from the same collision filter used by native enemy movers.
function M.supported_floor(world,nav,point,breed,above,below,open_field,feet_z)
    local valid,z = GwNavQueries.triangle_from_position(nav,point,above,below)
    if not valid then return end
    local physics = World.get_data(world,"physics_world")
    local lift = open_field and 42 or .65
    local hit,floor,_,normal = ground_ray(physics,Vector3(point.x,point.y,z+lift),lift+.35)
    if not hit or normal.z < .60 or math.abs(floor.z-z) > .35 then return end
    local height = breed.height or 1.6
    local radius = breed.bot_hitbox_radius_approximation or (breed.boss and 1 or .35)
    local sole = math.max(floor.z,z)
    local lower = radius * math.sqrt(math.max(0,1-normal.z^2))/normal.z + .08
    local half = math.max(.1,(height-lower)*.5)
    local shape,size,rotation = "oobb",Vector3(radius,radius,half),Quaternion.identity()
    if feet_z and math.abs(feet_z-sole) <= .38 then
        shape = half > radius and "capsule" or "sphere"
        size,rotation = Vector3(radius,half,radius),Quaternion.look(Vector3(0,0,1))
    end
    local actors = PhysicsWorld.immediate_overlap(physics,"shape",shape,
        "position",Vector3(point.x,point.y,sole+lower+half),"rotation",rotation,
        "size",size,"types","statics","collision_filter","filter_ai_mover")
    if not blocked(actors) then return Vector3(point.x,point.y,sole) end
end

-- Probe visible ground before querying its nav layer so a buried or suspended polygon cannot validate itself.
local function measured_floor(s,r,p,breed,feet_z)
    local exposed = exterior_column(s,p)
    if not exposed then
        local nearby = M.supported_floor(s.world,r.nav,p,breed,1.55,.65,false,feet_z)
        if nearby then return nearby end
    end
    local height = exposed and math.max(p.z+2,26) or p.z+.35
    local length = exposed and height+24 or 9
    local hit,floor,_,normal = ground_ray(World.get_data(s.world,"physics_world"),Vector3(p.x,p.y,height),length)
    if hit and normal.z >= .60 then return M.supported_floor(s.world,r.nav,floor,breed,.40,.40,false,feet_z) end
end

-- Write state transitions and lifetime counters keyed by a unique fighter number for this visit.
local function trace(s,record,event)
    if not owner or not owner.info then return end
    owner:info("HD_FIGHTER epoch=%s id=%d event=%s breed=%s stage=%s state=%s x=%.2f y=%.2f z=%.2f floor=%s swings=%d damage=%d corrections=%d special=%d",
        tostring(s.epoch),record.id,event,record.breed,tostring(s.fort_stage or "outer_wall"),record.state,
        record.x,record.y,record.z,record.floor and string.format("%.2f",record.floor) or "unknown",
        record.swings,record.damage,record.corrections,record.special)
end

-- Count only native attack actions against a current living defender and native damage dispatches to that side.
local function contact(unit,target,kind)
    local r = visit and visit.army and visit.army.approach
    local record = r and r.records and r.records[unit]
    if not record or not r.heroes[target] or not HEALTH_ALIVE[target] then return end
    record[kind] = record[kind]+1
    r[kind] = r[kind]+1
    record.contact_at = Managers.time:time("game")
    if record[kind] == 1 then trace(visit,record,kind == "swings" and "swing" or kind) end
end

-- A fighter contributes to local pressure only after a measured floor check and a recent defender contact or approach.
function M.ready(s,unit)
    local r = s.army and s.army.approach
    local rec = r and r.records and r.records[unit]
    return rec and rec.supported and rec.reachable_near and not rec.stalled and rec.state ~= "held"
end

-- Report persistent physical or navigation failures independently of any spawn or target reservation.
function M.obstructed(s,unit)
    local r = s.army and s.army.approach
    local rec = r and r.records and r.records[unit]
    return rec and (rec.stalled or rec.invalid_since ~= nil)
end

-- Use short native paths while an assault order owns the destination, then restore the breed's prior setting.
local function route_navigation(r,unit,nav,ordered)
    if not nav or not nav.set_far_pathing_allowed then return end
    local saved = r.far_pathing[unit]
    if ordered and saved == nil then
        r.far_pathing[unit] = nav._far_pathing_allowed == true
        nav:set_far_pathing_allowed(false)
    elseif not ordered and saved ~= nil then
        nav:set_far_pathing_allowed(saved)
        r.far_pathing[unit] = nil
    end
end

-- Leave height under animation or physics control during native climbs, attacks, spawns, falls and knockback.
local function scripted_motion(bb,nav)
    return bb.spawn or bb.is_climbing or bb.stagger or bb.is_in_vortex or bb.pouncing or bb.victim_grabbed
        or nav and nav.is_using_smart_object and nav:is_using_smart_object()
end

-- Keep horizontal ground locomotion on the physical floor as the native navigation system supplies flat velocities.
local function follow_surface(system,context,t)
    local s = visit
    local a = s and s.army
    local r = a and a.approach
    if not r or not r.records or system.world ~= s.world or not system.is_server or context.dt <= 0
            or t < (r.next_footstep or 0) then return end
    r.next_footstep = t+.025
    r.foot_group = ((r.foot_group or 0)+1)%2
    local physics = World.get_data(s.world,"physics_world")
    local vectors,rotations,matrices = Script.temp_count()
    for unit,rec in pairs(r.records) do
        if rec.id%2 == r.foot_group and HEALTH_ALIVE[unit] and Unit.alive(unit) and not (a.held and a.held[unit]) then
            local bb = BLACKBOARDS[unit]
            local nav = bb and bb.navigation_extension
            local locomotion = bb and bb.locomotion_extension
            if nav and locomotion and nav._enabled ~= false and not scripted_motion(bb,nav) and not bb.is_falling
                    and (not locomotion.is_falling or not locomotion:is_falling()) and not bb.attacking_target
                    and (bb.move_state == "moving" or r.marching[unit]) then
                local p = Unit.world_position(unit,0)
                if not rec.foot_x or (rec.foot_x-p.x)^2+(rec.foot_y-p.y)^2 > .012 then
                    rec.foot_x,rec.foot_y = p.x,p.y
                    local hit,floor,_,normal = PhysicsWorld.immediate_raycast(physics,Vector3(p.x,p.y,p.z+1.05),
                        Vector3.down(),2.25,"closest","collision_filter","filter_ai_mover","types","statics")
                    if hit and normal.z >= .60 then
                        local valid,z = GwNavQueries.triangle_from_position(r.nav,floor,.35,.35)
                        if valid and math.abs(z-floor.z) <= .30 then
                            local ground = Vector3(p.x,p.y,math.max(z,floor.z))
                            if math.abs(p.z-ground.z) > .07 then
                                locomotion:teleport_to(ground,Unit.local_rotation(unit,0))
                                nav:set_navbot_position(ground)
                                rec.footsteps = (rec.footsteps or 0)+1
                            end
                            if not rec.snap_started and (not locomotion.movement_type or r.marching[unit])
                                    and locomotion.movement_type ~= "constrained_by_mover" then
                                locomotion:set_movement_type("snap_to_navmesh")
                                rec.snap_started = true
                            end
                        end
                    end
                end
            end
            Script.set_temp_count(vectors,rotations,matrices)
        end
    end
end

-- Free A* requests before the native world is destroyed; retain no references to retired fighters.
function M.reset(s, retiring_nav_world)
    local a = s and s.army
    if a and a.approach then
        for _,rec in pairs(a.approach.records or {}) do trace(s,rec,"visit_end") end
        for unit in pairs(a.approach.far_pathing or {}) do
            local bb = HEALTH_ALIVE[unit] and BLACKBOARDS[unit]
            if bb then route_navigation(a.approach,unit,bb.navigation_extension,false) end
        end
        if retiring_nav_world == a.approach.nav or Managers.state.conflict and Managers.state.conflict.nav_world == a.approach.nav then
            for _,probe in pairs(a.approach.probes) do free_path(probe) end
            for _,leg in pairs(a.approach.field_legs or {}) do free_path(leg) end
            for _,rec in pairs(a.approach.records or {}) do if rec.island then free_path(rec.island) end end
        end
        a.approach = nil
    end
    if visit == s then visit = nil end
end

-- Guide the siege attackers between native traversal points while the retail action owns each climb.
function M.install(mod)
    owner = mod
    ladders = mod:dofile("scripts/mods/the_last_stronghold/siege_ladders")
    if mod.hook_safe then
        mod:hook_safe("LocomotionSystem","update_extensions",follow_surface)
        local function started(_,unit,bb)
            if not bb.attack_finished then contact(unit,bb.attacking_target,"swings") end
        end
        mod:hook_safe("BTAttackAction","enter",started)
        mod:hook_safe("BTMeleeOverlapAttackAction","enter",started)
        mod:hook_safe("AiUtils","damage_target",function(target,unit) contact(unit,target,"damage") end)
        mod:hook_safe("BTRatlingGunnerShootAction","_start_shooting",function(_,bb,unit,data)
            contact(unit,data.target_unit,"special")
        end)
        mod:hook_safe("BTThrowPoisonGlobeAction","launch_projectile",function(_,bb,action,origin,direction,angle,speed,unit)
            contact(unit,bb.throw_target or bb.target_unit,"special")
        end)
        mod:hook_safe("BTCorruptorGrabAction","grab_player",function(_,t,unit,bb)
            contact(unit,bb.corruptor_target or bb.grabbed_unit,"special")
        end)
        mod:hook_safe("BTPackMasterAttackAction","enter",function(_,unit,bb)
            contact(unit,bb.drag_target_unit,"special")
        end)
        mod:hook_safe("BTVomitAction","anim_cb_vomit",function(_,unit,bb)
            contact(unit,bb.target_unit,"special")
        end)
    end
    mod:hook("AISlotSystem","update_ai_unit_slot",function(original,self,unit,targets,extensions,...)
        local r = visit and visit.army and visit.army.approach
        local ext = extensions[unit]
        if r and r.marching and r.marching[unit] and HEALTH_ALIVE[unit] and ext and not (ext.slot or ext.waiting_on_slot) then
            return
        end
        return original(self,unit,targets,extensions,...)
    end)
    mod:hook("AINavigationExtension","release_bot",function(original,self,...)
        local army = visit and visit.army
        local routes = army and army.approach
        if routes and routes.nav == self._nav_world then
            release_fighter_paths(routes,self._unit)
        end
        return original(self,...)
    end)
    mod:hook("AINavigationExtension","move_to",function(original,self,position)
        local r = visit and visit.army and visit.army.approach
        local unit = self._unit
        local station = r and r.units[unit]
        local bb = station and BLACKBOARDS[unit]
        if bb and (bb.is_climbing or self.is_using_smart_object and self:is_using_smart_object()) then
            return original(self,position)
        end
        if station and HEALTH_ALIVE[unit] and not (r.engaged and r.engaged[unit]) then
            local order = r.goals and r.goals[unit]
            if not order and r.gate and r.hold and r.marching[unit] then order = station end
            if not order then return original(self,position) end
            position = order:unbox()
            if bb and bb.far_path then
                bb.target_outside_navmesh = nil
                return self:reset_destination(position)
            end
            if type(self.destination) == "function" and Vector3.distance_squared(position,self:destination()) < .01 then return end
        end
        return original(self,position)
    end)
    mod.helms_siege_release_approach = function(nav_world)
        local a = visit and visit.army
        if a and a.approach and a.approach.nav == nav_world then M.reset(visit,nav_world) end
    end
end

-- Cache projected waypoints on this visit's terrain; dynamic obstacles clear the cache on phase changes.
local function floor_goal(r,key,x,y,z,extent)
    if not r.floor_goals[key] then
        local valid,height = GwNavQueries.triangle_from_position(r.nav,Vector3(x,y,z),extent or 1.15,extent or 1.15)
        if valid then
            local point = Vector3(x,y,height)
            local ground = M.supported_floor(visit.world,r.nav,point,{},.40,.40,exterior_column(visit,point))
            if ground then r.floor_goals[key] = Vector3Box(ground) end
        end
    end
    return r.floor_goals[key]
end

-- How far along a found path a leg's point is looked for, in the order tried.
local leg_lengths = {16,13,10,7}

-- Choose a local point along the native detour without sending a navbot beyond its propagation box.
local function path_point(star,p,distance)
    local previous,remaining = p,distance
    for i=1,GwNavAStar.node_count(star) do
        local node = GwNavAStar.node_at_index(star,i)
        local length = math.sqrt(Vector3.distance_squared(previous,node))
        if length >= remaining then
            local t = remaining/length
            return Vector3(previous.x+(node.x-previous.x)*t,previous.y+(node.y-previous.y)*t,previous.z+(node.z-previous.z)*t)
        end
        remaining,previous = remaining-length,node
    end
    return previous
end

-- The point 16 m along the found path, where a body has room to stand. Where it has not (the playtest of
-- 2026-11-21: the corner at the end of the gate passage, about (-61, -18.5, 7.3), and the middle of the ramp beyond
-- it, about (-52, -25, 9), where the walkable mesh and the stone differ by more than the standing check allows), a
-- nearer point of the path is tried, and failing those the path point itself is used: it lies on the mesh the
-- fighter walks anyway. Before, such a leg gave no point at all and the fighter stood at that corner until its
-- next search, three seconds or more later, and often landed on the same spot again.
local function path_leg(star,p,r,breed)
    for _,distance in ipairs(leg_lengths) do
        local q = path_point(star,p,distance)
        local floor = M.supported_floor(visit.world,r.nav,q,breed,.8,.8,exterior_column(visit,q))
        if floor then return floor end
    end
    local q = path_point(star,p,leg_lengths[1])
    local valid,z = GwNavQueries.triangle_from_position(r.nav,q,1.5,1.5)
    return valid and Vector3(q.x,q.y,z) or q
end

-- How near the end of a leg (metres) the next one is asked for, and how many searches may start per tick.
local leg_ahead, searches_per_tick = 7, 12

-- A found path is kept and walked to its end. The playtest of 2026-11-21 (the user: "pathing to the long hall room is
-- still broken", "nothing is coming up staires", "Eminemioes are getting stuck all voer the place"): of the fighters
-- sent at the Great Hall and the room above it three in four died without ever reaching a defender, about fifty
-- seconds after they started. Three faults, all here.
--  * A defender less than 23 m away on the map was walked at directly, with no path, even one on the floor above or
--    behind a wall (the upper room lies right over the hall's door: 3 m away on the map, 65 m by the stair). A
--    fighter's own navigation cannot find a way that long, so it stood for four seconds before a search was started.
--  * Each search gave one point 16 m on and was thrown away; the next 16 m needed the next search and the next wait.
--  * Whenever the defender moved two metres the point was thrown away too.
-- Now a defender who is not on the fighter's floor, or not straight ahead over walkable ground, is searched for at
-- once; the path found is copied out of the engine and walked 16 m at a time with no further search; and it stays
-- good while the defender is within path_keep metres of where it ends.
local path_keep, path_off, path_done = 8, 5, 3

local function keep_route(leg)
    local route = {}
    for i=1,GwNavAStar.node_count(leg.star) do
        local node = GwNavAStar.node_at_index(leg.star,i)
        route[i] = {node.x,node.y,node.z}
    end
    if #route >= 2 then leg.route,leg.route_at,leg.route_end = route,1,leg.star_finish end
end

local function stretch(a,b) return math.sqrt((b[1]-a[1])^2+(b[2]-a[2])^2+(b[3]-a[3])^2) end

-- The point of the kept path `distance` metres on from the place `t` of the way along its stretch number `i`.
local function route_ahead(route,i,t,distance)
    while true do
        local a,b = route[i],route[i+1]
        local length = stretch(a,b)
        local rest = length*(1-t)
        if distance <= rest or i == #route-1 then
            local k = length > 0 and math.min(1,t+distance/length) or 1
            return Vector3(a[1]+(b[1]-a[1])*k,a[2]+(b[2]-a[2])*k,a[3]+(b[3]-a[3])*k)
        end
        distance,i,t = distance-rest,i+1,0
    end
end

-- The next point of the kept path for a fighter at p, and how much of the path is left: 16 m on from the nearest
-- point of the path (never further back than the stretch before the one it was last on), where a body has room to
-- stand, or nearer (see path_leg). Nothing when the fighter is more than path_off metres from the path.
local function route_point(leg,p,r,breed)
    local route = leg.route
    local best,index,along
    for i=math.max(1,leg.route_at-1),#route-1 do
        local a,b = route[i],route[i+1]
        local dx,dy,dz = b[1]-a[1],b[2]-a[2],b[3]-a[3]
        local l2 = dx*dx+dy*dy+dz*dz
        local t = l2 > 0 and math.max(0,math.min(1,((p.x-a[1])*dx+(p.y-a[2])*dy+(p.z-a[3])*dz)/l2)) or 0
        local d = (p.x-a[1]-dx*t)^2+(p.y-a[2]-dy*t)^2+(p.z-a[3]-dz*t)^2
        if not best or d < best-.01 then best,index,along = d,i,t end
    end
    if not best or best > path_off^2 then return end
    leg.route_at = index
    local left = stretch(route[index],route[index+1])*(1-along)
    for i=index+1,#route-1 do left = left+stretch(route[i],route[i+1]) end
    for _,distance in ipairs(leg_lengths) do
        local q = route_ahead(route,index,along,distance)
        local floor = M.supported_floor(visit.world,r.nav,q,breed,.8,.8,exterior_column(visit,q))
        if floor then return floor,left end
    end
    local q = route_ahead(route,index,along,leg_lengths[1])
    local valid,z = GwNavQueries.triangle_from_position(r.nav,q,1.5,1.5)
    return valid and Vector3(q.x,q.y,z) or q,left
end

-- March in short local legs along the full native pathfinder's path wherever the way is not straight ahead.
local function field_leg(r,unit,p,goal,now)
    local finish = goal:unbox()
    local leg = r.field_legs[unit]
    if leg and Vector3.distance_squared(leg.finish:unbox(),finish) >= 4 then
        -- The defender moved. A path that ends within path_keep of them still leads to them.
        local route_end = leg.route_end or leg.star and leg.star_finish
        if route_end and Vector3.distance_squared(route_end:unbox(),finish) <= path_keep^2 then
            leg.finish = goal
        else
            free_path(leg)
            leg = nil
        end
    end
    if not leg then
        leg = {finish=goal,progress_at=now,best=math.huge}
        r.field_legs[unit] = leg
    end
    leg.used_at = now
    local breed = BLACKBOARDS[unit].breed
    if leg.star and GwNavAStar.processing_finished(leg.star) then
        if GwNavAStar.path_found(leg.star) then
            keep_route(leg)
            leg.point = nil
        elseif not r.gate and not r.breached then
            ladders.retry(r,unit)
        end
        free_path(leg)
        leg.best,leg.progress_at = math.huge,now
    end
    if leg.route and (not leg.point or Vector3.distance_squared(leg.point:unbox(),p) < leg_ahead^2) then
        local point,left = route_point(leg,p,r,breed)
        if not point or left < path_done then
            leg.route,leg.route_end,leg.point = nil,nil,nil
            leg.best,leg.progress_at = math.huge,now
        elseif not leg.point or Vector3.distance_squared(point,leg.point:unbox()) > 1 then
            leg.point = Vector3Box(point)
            leg.best = math.huge
        end
    end
    local remaining = math.sqrt(Vector3.distance_squared(p,leg.point and leg.point:unbox() or finish))
    if remaining+.65 < leg.best then
        leg.best,leg.progress_at = remaining,now
    end
    local dx,dy = finish.x-p.x,finish.y-p.y
    local distance = math.sqrt(dx*dx+dy*dy)
    -- On the open field before the wall a defender within 23 m is walked at, as before. Anywhere else the way has
    -- to be straight and on one floor.
    local open_field = not r.gate and finish.z <= -3.8 and p.z <= -3.8
    local direct = distance <= 23
    if direct and not open_field and not leg.route then
        direct = math.abs(finish.z-p.z) < 2.5 and (distance <= 5 or GwNavQueries.raycango(r.nav,p,finish) == true)
    end
    local waited = now-leg.progress_at
    local stalled = distance > 2 and waited > (leg.route and 8 or 4)
    if not leg.star and r.detour_budget > 0 and now >= (leg.retry_at or 0)
            and (stalled or not direct and not leg.route) then
        leg.star = GwNavAStar.create(r.nav)
        leg.star_finish = goal
        local navigation = BLACKBOARDS[unit].navigation_extension
        local logic = navigation and navigation.traverse_logic and navigation:traverse_logic()
        if logic then GwNavAStar.start(leg.star,r.nav,p,finish,logic)
        else GwNavAStar.start(leg.star,r.nav,p,finish) end
        leg.retry_at = now+3+(r.watched[unit]%7)*.17
        r.detour_budget = r.detour_budget-1
    end
    if leg.point then
        if leg.route or Vector3.distance_squared(leg.point:unbox(),p)>4 then return leg.point end
        leg.point,leg.best,leg.progress_at = nil,math.huge,now
    end
    if direct or not open_field then return goal end
    for _,length in ipairs({17,13,9}) do
        local t = length/distance
        local point = Vector3(p.x+dx*t,p.y+dy*t,p.z+(finish.z-p.z)*t)
        local floor = M.supported_floor(visit.world,r.nav,point,breed,2.4,2.4,exterior_column(visit,point))
        if floor then
            leg.point = Vector3Box(floor)
            return leg.point
        end
    end
    return goal
end

-- The point of the charge's road nearest to p among its segments from index `first` on: how far along the road it
-- lies and how far from p it is (level distance). Segments more than three metres above or below p do not count.
local function charge_nearest(p,first)
    local best,arc
    for i=first,#charge do
        local a,b = charge[i-1],charge[i]
        local dx,dy = b[1]-a[1],b[2]-a[2]
        local l2 = dx*dx+dy*dy
        local t = math.max(0,math.min(1,((p.x-a[1])*dx+(p.y-a[2])*dy)/l2))
        local d = (p.x-a[1]-dx*t)^2+(p.y-a[2]-dy*t)^2
        if math.abs(p.z-(a[3]+(b[3]-a[3])*t)) < 3 and (not best or d < best) then
            best,arc = d,charge_arc[i-1]+math.sqrt(l2)*t
        end
    end
    return arc,best and math.sqrt(best)
end

-- The point `arc` metres along the charge's road, `side` metres to the right of it as the charge runs.
local function charge_point(arc,side)
    for i=2,#charge do
        if arc <= charge_arc[i] or i == #charge then
            local a,b = charge[i-1],charge[i]
            local dx,dy = b[1]-a[1],b[2]-a[2]
            local length = math.sqrt(dx*dx+dy*dy)
            local t = math.max(0,math.min(1,(arc-charge_arc[i-1])/length))
            return Vector3(a[1]+dx*t+side*dy/length,a[2]+dy*t-side*dx/length,a[3]+(b[3]-a[3])*t)
        end
    end
end

-- The point of the road a fighter on the field makes for, to join it (arc and off: its nearest point of the road
-- from the foot of the climb on, and how far off that is).
local function road_join(p,arc,off)
    if off <= 6 then return charge_point(arc,0) end
    local south = p.y < rock.north and p.x > rock.west
    if south and p.x < rock.east then return Vector3(rock.round[1],rock.round[2],rock.round[3]) end
    return charge_point(charge_nearest(p,south and charge_east or charge_join) or charge_arc[#charge],0)
end

-- Once the gate is down the assault charges. Every attacker outside the doorway runs the ramp's road, two abreast,
-- always heading for a point some fourteen metres ahead of it, and is through the doorway before it goes for a
-- defender. The road needs no path search, so nobody waits a turn for one: in the playtest of 2026-11-21 the ranks
-- stood on the ramp and the field for 20 to 30 seconds after the gate fell, each waiting for its own search (eight
-- were started per tick for more than two hundred fighters). Returns nothing for a fighter the road is not for.
local function charge_goal(s,r,unit,p,order,now)
    if p.y < -11.5 and p.x > -68 and p.x < -58 and p.z > 5 then
        r.charges[unit] = nil
        return
    end
    if not before_doorway(p) then return end
    local run = r.charges[unit]
    if run and run.failed_until then
        if now < run.failed_until then return end
        run = nil
    end
    local on_field = p.z < -3.8
    local stuck
    if run and run.point then
        local d = math.sqrt(Vector3.distance_squared(run.point:unbox(),p))
        if d+.65 < run.best then run.best,run.progress_at = d,now end
        stuck = now-run.progress_at > 5
        if d > charge_renew and not stuck then return run.point end
        if stuck and run.crossing then
            -- Something on the field is in the way of the straight line to the road: this fighter finds its own
            -- way for a while (its own search, as before).
            r.charges[unit] = {failed_until=now+10}
            return
        end
    end
    local arc,off = charge_nearest(p,on_field and charge_foot or 2)
    if not arc or not on_field and off > 6 then return end
    local breed = BLACKBOARDS[unit].breed
    local point
    local crossing = on_field and off > road_side
    if crossing then
        local near = road_join(p,arc,off)
        local dx,dy = near.x-p.x,near.y-p.y
        off = math.max(.1,math.sqrt(dx*dx+dy*dy))
        for _,length in ipairs({16,12,8}) do
            local t = math.min(1,length/off)
            local q = Vector3(p.x+dx*t,p.y+dy*t,p.z+(near.z-p.z)*t)
            point = M.supported_floor(s.world,r.nav,q,breed,2.4,2.4,exterior_column(s,q))
            if point then break end
        end
    else
        -- A fighter held up on the road itself (the press at the doorway) keeps the road: it has no other way in.
        -- A fighter beside the road, not on it, gets a shorter step, so the point stays within its reach.
        local ahead = math.floor(math.max(0,arc-math.max(4,charge_leg-off))/1.5)*1.5
        local side = stuck and 0 or (order%2 == 0 and -.75 or .75)
        local points = r.charge_points[breed] or {}
        r.charge_points[breed] = points
        local key = ahead*4+side
        if points[key] == nil then
            local floor = M.supported_floor(s.world,r.nav,charge_point(ahead,side),breed,1.75,1.75,false)
                or side ~= 0 and M.supported_floor(s.world,r.nav,charge_point(ahead,0),breed,1.75,1.75,false)
            points[key] = floor and Vector3Box(floor) or false
        end
        point = points[key] and points[key]:unbox()
    end
    if not point then
        r.charges[unit] = {failed_until=now+10}
        return
    end
    run = {point=Vector3Box(point),best=math.huge,progress_at=now,crossing=crossing}
    r.charges[unit] = run
    return run.point
end

-- How far along the charge's road a place lies, if it lies on or beside the road outside the doorway.
local function road_arc(position)
    if position.y <= -10.3 then return end
    local arc,off = charge_nearest(position,2)
    if arc and off <= 6 then return arc end
end

-- The road, for a fighter whose destination lies up the road from it: the next point to make for. Nothing when the
-- destination is not on the road, when the fighter is within a leg of it, or when the road is not for this fighter.
local function road_run(s,r,unit,p,order,now,finish)
    local finish_arc = road_arc(finish)
    local field = p.z < -3.8
    local own,off
    if finish_arc and before_doorway(p) then own,off = charge_nearest(p,field and charge_foot or 2) end
    if own and field and off > 6 then own = charge_arc[#charge] end -- still to join, by the foot
    if own and (field or off <= 6) and own-finish_arc > charge_leg then
        return charge_goal(s,r,unit,p,order,now)
    end
    r.charges[unit] = nil
end

-- A defender out on the gate's ramp before the gate assault (the user, 2026-11-21: "say if the seig starts someone
-- goes to the ramp at the beginning enimies should go to the palyer on the ramp too"): how far along the road they
-- stand, if they stand on its raised part; nothing otherwise. The army used to pass such a defender by (one on the
-- field was always fought). Every ramp_share-th fighter outside the wall now goes up the road for them.
local ramp_share = 3
local outside_share, outside_near = 2, 20
local function road_defender(position)
    if position.z > -3.8 then return road_arc(position) end
end

-- Follow the centre of the curved wall, including its intact span over the culvert.
local function deck_y(x)
    if x > 33.62 then return -22.72346+.151*(x-33.62) end
    if x < -25 then return -21.99+(x+25)*.060 end
    return -23.77 + math.min(16,math.max(-x,0))*.13 + math.max(x-18,0)*.067
end

-- Follow the original west stair from the flat battlement to the small stone landing.
local function deck_height(x)
    return math.min(3.66,math.max(0,(-26-x)*.45))
end

local function on_battlement(p)
    local height = deck_height(p.x)
    return p.x > -37.5 and p.x < 46.70 and math.abs(p.y-deck_y(p.x)) < 3.35 and p.z > height-.85 and p.z < height+2.9
end

-- Measure progress up the fitted flight, including the rising treads beyond the timed arch.
-- The Horn Tower's spiral stair and its top (the user, 2026-11-24: "for the enimies to the horn door whats alive should
-- just follow to the top - once horn is blown they still try attacking"). Through the horn's stage and while the horn
-- sounds a defender up there counts as one on a stair (as on the cliff stair after the Balrog): a fighter inside the
-- walls whose nearest defender is up the tower is walked up the stair to them instead of being left below waiting for a
-- place at them (in three host logs of the climb no more than two ever came within 10 m of a hero). The tower stands
-- round (-30.8, -56.9); its stair rises from the upper floor (27.84) to the walk round the horn (71.93).
local horn_tower = {x = -30.8, y = -56.9, radius = 6.5, low = 29}
local horn_stages = {horn = true, returning = true}
-- Endless's keep arena has the tower open all run, so there a defender up it is followed up the stair all run too.
local function in_horn_tower(s, p)
    return (horn_stages[s.fort_stage] == true or s.helms_endless == "keep") and p.z >= horn_tower.low
        and (p.x - horn_tower.x)^2 + (p.y - horn_tower.y)^2 < horn_tower.radius^2
end

local function cliff_stair_distance(p)
    local x,y = p.x+9.54,p.y+56.60
    local along = -(x+y)*.70710678
    if along >= -1 and along <= 32.30 and math.abs((x-y)*.70710678) < 2.1
            and math.abs(p.z-(-.52+.685*along)) < 1.5 then return along end
end

-- Keep a wall defender's approach on walkable stone, including when the defender stands on a parapet.
local function deck_goal(r,p,hero,order)
    local dx = hero.x-p.x
    if math.abs(dx) <= 3 then return end
    local direction = dx > 0 and 1 or -1
    local x = math.floor(p.x/5+.5)*5+direction*10
    x = direction > 0 and math.min(x,hero.x) or math.max(x,hero.x)
    x = math.max(-36,math.min(46,math.floor(x+.5)))
    local file = (order-1)%3
    local key = 1500+(x+36)*3
    local goal = floor_goal(r,key+file,x,deck_y(x)+(file-1)*(x < -25 and .18 or .65),deck_height(x),.65)
        or floor_goal(r,key+1,x,deck_y(x),deck_height(x),.65)
    if goal and Vector3.distance_squared(goal:unbox(),p)>1 then return goal end
end

-- Identify the fighting deck and the ground behind its inner face independently of defender position.
local function behind_wall(p)
    local front = -21.54 + math.max(-p.x,0)*.14 + math.max(p.x-18,0)*.067
    local on_deck = p.x > -29 and p.x < 45 and p.y < front+.2 and p.y > front-4.65 and p.z > -.90
    local in_courtyard = p.x > -48 and p.x < 44 and p.y < front-4.65 or p.x <= -48 and p.y < -34
    return on_deck or in_courtyard or on_battlement(p)
end

-- Queue approaching ranks in front of the hole and route them through its clear centre.
local function breach_goal(r,unit,order,p)
    local phase = r.crossing[unit]
    local lane = (order-1)%3
    local x = 12.30+.70*lane
    if not phase and p.y < -16 and math.abs(p.x-13)<2.0 then phase = 2 end
    if not phase and r.admit > 0 and (p.x-13)^2+(p.y+15)^2 < 32^2 then
        phase,r.admit = 1,r.admit-1
    end
    if phase == 1 and math.abs(p.x-x)<2.1 and p.y <= -17.8 then phase = 2 end
    if phase == 2 and p.y <= -28.5 and math.abs(p.x-13) < 3.4 then phase = 3 end
    r.crossing[unit] = phase
    if phase == 1 then return floor_goal(r,600+lane,x,-18.8,-6.65) end
    if phase == 2 then return floor_goal(r,610+lane,x,-30.0,-6.85) end
    if phase == 3 then return end
    local slot = (order-1)%216
    return floor_goal(r,700+slot,-1.34+1.64*(slot%18),-10+1.62*math.floor(slot/18),-5.9,1.75)
end

local outside_stages = {stairs=true, hallway=true, gate_approach=true, gate_defense=true, gate_breached=true, hall_retreat=true}

-- Identify the surviving strip of battlement beneath a defender, including the parapet and outer oil ledge.
local function breach_flank(p)
    if on_battlement(p) then
        if p.x <= 8.42 then return 1 end
        if p.x >= 17.62 then return 2 end
    end
end

-- Use a defender the fighter's own side is allowed to attack, including a remote player.
local function flank_target(bb, defenders)
    local valid = bb.side and bb.side.VALID_ENEMY_TARGETS_PLAYERS_AND_BOTS
    for _,hero in ipairs(defenders) do
        if not valid or valid[hero] then return hero end
    end
end

-- Keep one approach to each broken face clear and replenish a small melee group on each occupied wall.
local function assign_breach_climbers(s,r,positions,now,previous_engaged)
    local edges = s.wall_at and (not s.fort_stage or outside_stages[s.fort_stage])
        and owner and owner.helms_breach_climbs and owner.helms_breach_climbs()
    if not edges then
        r.breach_attackers = nil
        return
    end
    local lanes = {{defenders={}, count=0}, {defenders={}, count=0}}
    for hero,p in pairs(positions) do
        local side = breach_flank(p)
        if side then
            local defenders = lanes[side].defenders
            defenders[#defenders+1] = hero
        end
    end
    local assignments = r.breach_attackers or {}
    r.breach_attackers = assignments
    for unit,run in pairs(assignments) do
        local bb = BLACKBOARDS[unit]
        local lane = lanes[run.side]
        local hero = r.units[unit] and HEALTH_ALIVE[unit] and Unit.alive(unit) and bb and flank_target(bb,lane.defenders)
        if hero then
            local p = Unit.world_position(unit,0)
            local nav = bb.navigation_extension
            local climbing = bb.is_climbing or nav and nav.is_using_smart_object and nav:is_using_smart_object()
            if climbing then
                run.deadline = now+8
            elseif breach_flank(p) == run.side then
                run.landed = true
                r.crossing[unit] = 3
            elseif run.landed or now >= run.deadline then
                r.records[unit].breach_retry_at = now+12
                hero = nil
            end
        end
        if hero then
            run.hero = hero
            lane.count = lane.count+1
            if not run.landed then lane.occupied = true end
        else
            assignments[unit] = nil
        end
    end
    for side,lane in ipairs(lanes) do
        if not lane.occupied and lane.count < 4 and lane.defenders[1] then
            local foot = edges[side].pos1
            local best,distance,target
            local vectors,rotations,matrices
            if Script then vectors,rotations,matrices = Script.temp_count() end
            for unit in pairs(r.units) do
                local bb,rec = BLACKBOARDS[unit],r.records[unit]
                if rec and HEALTH_ALIVE[unit] and Unit.alive(unit) and bb and bb.navigation_extension
                        and not (bb.breed.boss or bb.breed.special or bb.helms_gate_station or bb.attacking_target
                        or assignments[unit] or previous_engaged[unit] or scripted_motion(bb,bb.navigation_extension))
                        and now >= (rec.breach_retry_at or 0) then
                    local p = Unit.world_position(unit,0)
                    local d = (p.x-foot[1])^2+(p.y-foot[2])^2+(p.z-foot[3])^2
                    if math.abs(p.z-foot[3]) < 2 and d <= 14^2 and
                            (not best or d < distance or d == distance and rec.id < r.records[best].id) then
                        local hero = flank_target(bb,lane.defenders)
                        if hero then best,distance,target = unit,d,hero end
                    end
                end
                if vectors then Script.set_temp_count(vectors,rotations,matrices) end
            end
            if best then
                assignments[best] = {side=side, hero=target, edge=edges[side], deadline=now+12}
            end
        end
    end
end

-- Put the navigation bot at this edge's actual start before asking the native ledge action for its landing.
local function breach_climb_goal(run,p)
    local foot = run.edge.pos1
    local distance = (p.x-foot[1])^2+(p.y-foot[2])^2+(p.z-foot[3])^2
    if distance <= 1.1^2 then run.at_foot = true
    elseif distance > 2.5^2 and p.z < foot[3]+1 then run.at_foot = false end
    return Vector3Box(Vector3(unpack(run.at_foot and run.edge.pos2 or foot)))
end

-- Distribute inspections across six updates and retire references when an infantry unit dies.
function M.watch(s,unit)
    local r = s.army and s.army.approach
    if r and r.watched and not r.watched[unit] then
        r.watch_serial = r.watch_serial+1
        r.watched[unit] = r.watch_serial
        local bb = BLACKBOARDS[unit]
        local p = Unit.world_position(unit,0)
        local rec = {id=r.watch_serial,breed=bb and bb.breed and bb.breed.name or "unknown",
            x=p.x,y=p.y,z=p.z,state="registered",swings=0,damage=0,corrections=0,special=0}
        r.records[unit] = rec
        trace(s,rec,"track")
    end
end

-- Spread stranded attackers between the foot and crest of the Deeping Wall before the gate phase.
local function station_position(gate, index)
    if gate then
        if index >= ramp_stations then
            local apron = index-ramp_stations
            return Vector3(-14+(apron%24)*1.6,29-math.floor(apron/24)*1.6,-6)
        end
        local offset = index%2 == 0 and -.75 or .75
        local distance = 1.5 + gate_clear + math.floor(index/2)*1.5
        for i=2,#ramp do
            local p,q = ramp[i-1],ramp[i]
            local dx,dy = q[1]-p[1],q[2]-p[2]
            local length = math.sqrt(dx*dx+dy*dy)
            if distance <= length then
                local t = distance/length
                return Vector3(p[1]+dx*t+offset*dy/length,p[2]+dy*t-offset*dx/length,p[3]+(q[3]-p[3])*t)
            end
            distance = distance-length
        end
    end
    if index >= rally_slots then
        local apron = index-rally_slots
        return Vector3(-22+apron%28*1.6,4+math.floor(apron/28)*1.6,-6)
    end
    local row = index % #wall_offsets + 1
    local file = math.floor(index / #wall_offsets)
    local x = file < 16 and -20 + file*1.65 or 20 + (file-16)*1.65
    local front = -21.54 + math.max(-x,0)*.14 + math.max(x-18,0)*.067
    return Vector3(x,front + wall_offsets[row],wall_offsets[row] > 0 and -5.8 or 0)
end

-- Assign a distinct reachable location on the current front without crowding the native patrol's gate strike positions.
function M.add(s,unit,ordinal)
    local r = s.army.approach
    if not r or r.units[unit] then return end
    M.watch(s,unit)
    r.station_owners = r.station_owners or {}
    r.stations = r.stations or {}
    local capacity = r.gate and ramp_stations+288 or rally_slots+112
    local breed = BLACKBOARDS[unit].breed
    -- At the gate the ranks fill the ramp from the doors downward before any wait on the field below.
    local first = r.gate and 0 or ordinal-1
    for i=0,capacity-1 do
        local index = (first+i) % capacity
        local owner = r.station_owners[index]
        if not owner or not HEALTH_ALIVE[owner] then
            local geometry = r.stations[breed] or {}
            r.stations[breed] = geometry
            if geometry[index] == nil then
                local point = station_position(r.gate,index)
                local floor = M.supported_floor(s.world,r.nav,point,breed,1.75,1.75,false)
                geometry[index] = floor and Vector3Box(floor) or false
            end
            if geometry[index] then
                r.units[unit] = geometry[index]
                r.station_owners[index] = unit
                r.marching[unit] = not r.gate or not s.gate_at
                return
            end
        end
    end
end

-- Reject a recovery step through an intervening wall while allowing a foot already clipped into its edge to withdraw.
local function unobstructed_recovery(world,p,point)
    local dx,dy = p.x-point.x,p.y-point.y
    local length = math.sqrt(dx*dx+dy*dy)
    if length < .40 then return true end
    local direction = Vector3(dx/length,dy/length,0)
    local hit = PhysicsWorld.immediate_raycast(World.get_data(world,"physics_world"),
        Vector3(point.x,point.y,point.z+.8),direction,length-.35,"closest","collision_filter","filter_ai_mover","types","statics")
    return not hit
end

local recovery_offsets = {{1,0},{0,1},{-1,0},{0,-1},{.707,.707},{-.707,.707},{-.707,-.707},{.707,-.707}}
local recovery_radii = {.7,1.4,2.4,4,7,10}
local island_radii = {1,2,3,4.5,6}

-- Keep a recovery within the same open encounter space and sweep the breed's body before stepping off a ledge.
local function clear_step(s,r,p,q,breed)
    local physics = World.get_data(s.world,"physics_world")
    local radius = math.max(.25,breed.bot_hitbox_radius_approximation or (breed.boss and 1 or .35))
    local height = math.max(2*radius,breed.height or 1.6)
    local top = math.max(p.z,q.z)
    if top-p.z > .75 or top-q.z > 3.4 then return false end
    if not s.wall_at and math.min(p.z,q.z) < -1 and math.max(p.x,q.x)>-27 and math.min(p.x,q.x)<45 then
        local front = -23.77+math.max(0,-(p.x+q.x)*.5)*.13
        if (p.y-front)*(q.y-front)<=0 then return false end
    end
    if not s.gate_at and math.min(p.x,q.x)<-60 and math.max(p.x,q.x)>-67 and (p.y+9.322)*(q.y+9.322)<=0 then
        return false
    end
    for i=0,4 do
        local f=i*.25
        local spot=Vector3(p.x+(q.x-p.x)*f,p.y+(q.y-p.y)*f,top)
        if NavTagVolumeUtils and NavTagVolumeUtils.inside_nav_tag_layer(r.nav,spot,.4,.4,"end_zone") then return false end
    end
    local function obstructed(a,b)
        if Vector3.distance_squared(a,b)<.001 then return false end
        local hits=PhysicsWorld.linear_sphere_sweep(physics,a,b,radius,1,"types","statics",
            "collision_filter","filter_ai_mover","report_initial_overlap")
        return hits and hits[1]
    end
    for _,offset in ipairs({radius+.24,height*.5+.10,height-radius}) do
        local a,b=Vector3(p.x,p.y,top+offset),Vector3(q.x,q.y,top+offset)
        if obstructed(Vector3(p.x,p.y,p.z+offset),a) or obstructed(a,b)
                or obstructed(b,Vector3(q.x,q.y,q.z+offset)) then return false end
    end
    return true
end

-- Prove the current floor is disconnected before moving a stalled fighter to a nearby floor with a completed route.
local function reconnect(s,r,unit,rec,now,order)
    local bb = BLACKBOARDS[unit]
    local nav = bb.navigation_extension
    local probe = rec.island
    if not rec.stalled or rec.state ~= "approaching" or not rec.supported or not nav
            or scripted_motion(bb,nav) or rec.island_retry and now < rec.island_retry then
        if probe then free_path(probe); rec.island=nil end
        return
    end
    local p = Unit.world_position(unit,0)
    local target = order and order:unbox() or r.heroes[bb.target_unit] and Unit.world_position(bb.target_unit,0)
    if not target then
        if probe then free_path(probe); rec.island=nil end
        return
    end
    if probe and (Vector3.distance_squared(p,probe.origin:unbox())>1 or probe.stage~=s.fort_stage
            or Vector3.distance_squared(target,probe.target:unbox())>20^2) then
        free_path(probe)
        rec.island,probe=nil,nil
    end
    if not probe then
        local ok,z=GwNavQueries.triangle_from_position(r.nav,target,.8,2)
        if not ok then return end
        probe={origin=Vector3Box(p),target=Vector3Box(Vector3(target.x,target.y,z)),stage=s.fort_stage,index=0}
        rec.island=probe
    end
    if probe.star then
        if not GwNavAStar.processing_finished(probe.star) then return end
        local found=GwNavAStar.path_found(probe.star)
        free_path(probe)
        if found then
            local ground=probe.candidate and probe.candidate:unbox()
            if ground and clear_step(s,r,p,ground,bb.breed) then
                bb.locomotion_extension:teleport_to(ground,Unit.local_rotation(unit,0))
                nav:set_navbot_position(ground)
                nav:reset_destination(ground)
                if r.field_legs[unit] then free_path(r.field_legs[unit]); r.field_legs[unit]=nil end
                rec.x,rec.y,rec.z,rec.floor=ground.x,ground.y,ground.z,ground.z
                rec.corrections,r.corrections=rec.corrections+1,r.corrections+1
                trace(s,rec,"reconnected")
            end
            bb.no_path_found,bb.target_outside_navmesh=nil,nil
            nav:move_to(probe.target:unbox())
            rec.island,rec.island_retry=nil,now+8
            return
        end
    end
    if r.detour_budget<1 then return end
    local candidate
    if probe.index==0 then candidate=p; probe.index=1
    else
        while probe.index<=16*#island_radii and not candidate do
            if r.island_floor_budget < 1 then return end
            r.island_floor_budget=r.island_floor_budget-1
            local k=probe.index-1
            probe.index=probe.index+1
            local radius=island_radii[math.floor(k/16)+1]
            local angle=(k%16)*math.pi/8
            local near=Vector3(p.x+radius*math.cos(angle),p.y+radius*math.sin(angle),p.z)
            local q=M.supported_floor(s.world,r.nav,near,bb.breed,.75,3.4,exterior_column(s,near))
            if q and not GwNavQueries.raycango(r.nav,p,q) and clear_step(s,r,p,q,bb.breed) then candidate=q end
        end
        if not candidate then rec.island,rec.island_retry=nil,now+10; return end
        probe.candidate=Vector3Box(candidate)
    end
    local logic=nav.traverse_logic and nav:traverse_logic()
    probe.star=GwNavAStar.create(r.nav)
    if logic then GwNavAStar.start(probe.star,r.nav,candidate,probe.target:unbox(),logic)
    else GwNavAStar.start(probe.star,r.nav,candidate,probe.target:unbox()) end
    r.detour_budget=r.detour_budget-1
end

-- Restore a stationary, embedded mover to its last clear floor or a nearby supported position on the same storey.
local function recover(s,r,unit,now,correcting)
    local bb = BLACKBOARDS[unit]
    local nav = bb and bb.navigation_extension
    local rec = r.records[unit]
    if not nav or not bb.locomotion_extension or nav._enabled == false or scripted_motion(bb,nav) then
        rec.supported = nil
        return
    end
    local p = Unit.world_position(unit,0)
    rec.x,rec.y,rec.z = p.x,p.y,p.z
    local exposed = exterior_column(s,p)
    local ground = measured_floor(s,r,p,bb.breed,p.z)
    rec.floor = ground and ground.z
    if ground and math.abs(ground.z-p.z) <= .38 then
        if rec.invalid_since then trace(s,rec,"ground_restored") end
        r.last_safe[unit],rec.invalid_since,rec.supported = Vector3Box(ground),nil,true
        return
    end
    rec.supported = false
    if not rec.invalid_since then
        rec.invalid_since,rec.next_try = now,now+1.5
        trace(s,rec,"ground_lost")
        return
    end
    if now < rec.next_try or (bb.is_falling and now-rec.invalid_since < 4) then return end
    if not correcting then
        if not rec.queued then
            r.recovery_queue[#r.recovery_queue+1] = unit
            rec.queued = true
        end
        return
    end
    rec.next_try = now+2
    if not ground and r.last_safe[unit] then
        local last = r.last_safe[unit]:unbox()
        if (exposed and exterior_column(s,last) and Vector3.distance_squared(last,p) < 100)
                or Vector3.distance_squared(last,p) < 25 and math.abs(last.z-p.z) < 1.6 then
            ground = measured_floor(s,r,last,bb.breed)
            if ground and not unobstructed_recovery(s.world,p,ground) then ground = nil end
        end
    end
    for _,radius in ipairs(recovery_radii) do
        if ground or radius > 2.4 and not exposed then break end
        for _,offset in ipairs(recovery_offsets) do
            local near = Vector3(p.x+radius*offset[1],p.y+radius*offset[2],p.z)
            local candidate
            if not exposed or exterior_column(s,near) then candidate = measured_floor(s,r,near,bb.breed) end
            if candidate and unobstructed_recovery(s.world,p,candidate) then ground=candidate; break end
        end
    end
    if ground then
        bb.locomotion_extension:teleport_to(ground,Unit.local_rotation(unit,0))
        nav:set_navbot_position(ground)
        nav:reset_destination(ground)
        bb.target_outside_navmesh = nil
        if r.field_legs[unit] then free_path(r.field_legs[unit]); r.field_legs[unit] = nil end
        if s.wall_at and ground.z < -2.5 and ground.x > 8.4 and ground.x < 17.7 and ground.y > -28.5 then
            ladders.forget(r,unit)
            r.crossing[unit],r.goals[unit] = nil,nil
        end
        r.last_safe[unit] = Vector3Box(ground)
        rec.x,rec.y,rec.z,rec.floor = ground.x,ground.y,ground.z,ground.z
        rec.corrections,r.corrections = rec.corrections+1,r.corrections+1
        rec.next_try = now+2
        trace(s,rec,"corrected")
    end
end

-- Borrow a living foot soldier's own traversal rules, which respect the shut gate and the enemy-proof hallway.
local function probe_lender(r)
    local function rules(unit)
        local bb = unit and HEALTH_ALIVE[unit] and Unit.alive(unit) and BLACKBOARDS[unit]
        local nav = bb and bb.navigation_extension
        if nav and nav.traverse_logic and not (bb.breed.boss or bb.breed.special) then return nav:traverse_logic() end
    end
    local logic = rules(r.lender)
    if logic then return r.lender,logic end
    r.lender = nil
    for unit in pairs(r.units) do
        logic = rules(unit)
        if logic then
            r.lender = unit
            return unit,logic
        end
    end
end

-- Probe the current target floor from the enemy field, sharing one asynchronous search per hero.
-- While the timber gate stands, the search follows a real fighter's rules; a plain search would cross the
-- hallway that only the party may use and send the whole assault toward defenders it can never reach.
local function reachable(s,r,unit,position,now,on_road)
    local probe = r.probes[unit]
    if not probe then
        probe = {next_query=0}
        r.probes[unit] = probe
    end
    if probe.star and GwNavAStar.processing_finished(probe.star) then
        -- A path up the ramp counts for a defender who is standing on the ramp's road itself.
        probe.reachable = GwNavAStar.path_found(probe.star) and (r.gate or probe.on_road or not crosses_gate_ramp(probe.star))
        free_path(probe)
        probe.lender = nil
    end
    if now >= probe.next_query and not probe.star then
        probe.on_road = on_road
        local nav, p = r.nav, position
        local valid,z = GwNavQueries.triangle_from_position(nav,p,1.0,2.5)
        local shut = r.gate and not s.gate_at
        local lender,logic
        if shut then lender,logic = probe_lender(r) end
        if valid and (logic or not shut) then
            local origin,finish = Vector3(5.92912,32.4,-6.50369),Vector3(p.x,p.y,z)
            probe.star = GwNavAStar.create(nav)
            if logic then
                probe.lender = lender
                GwNavAStar.start(probe.star,nav,origin,finish,logic)
            else
                GwNavAStar.start(probe.star,nav,origin,finish)
            end
        else probe.reachable = false end
        probe.next_query = now + 2.5
    end
    return probe.reachable
end

-- Follow each living fighter across samples; waiting for a native melee slot is distinguishable from a jammed approach.
local function observe(s,r,unit,rec,positions,now,slot_system)
    local bb = BLACKBOARDS[unit]
    local p = Unit.world_position(unit,0)
    local moved = not rec.mark_x or (p.x-rec.mark_x)^2+(p.y-rec.mark_y)^2+(p.z-rec.mark_z)^2 >= 1
    rec.x,rec.y,rec.z = p.x,p.y,p.z
    local closest,defender
    for hero,position in pairs(positions) do
        if math.abs(position.z-p.z) < 2 then
            local d = Vector3.distance_squared(position,p)
            if not closest or d < closest then closest,defender = d,hero end
        end
    end
    rec.near = closest and closest <= 10^2
    rec.reachable_near = rec.near and bb and bb.target_unit == defender and
        ((rec.contact_at and now-rec.contact_at < 4) or bb.has_line_of_sight == true or
        (GwNavQueries.raycango and GwNavQueries.raycango(r.nav,p,positions[defender])))
    local slot = slot_system and slot_system.unit_extension_data and slot_system.unit_extension_data[unit]
    local route = r.ladder_routes and r.ladder_routes[unit]
    local climbing = bb and (bb.is_climbing or bb.navigation_extension and bb.navigation_extension.is_using_smart_object
            and bb.navigation_extension:is_using_smart_object())
    local previous = rec.state
    if s.army.held and s.army.held[unit] then rec.state = "held"
    elseif rec.invalid_since then rec.state = "unsupported"
    elseif rec.contact_at and now-rec.contact_at < 3 then rec.state = "attacking"
    elseif climbing then rec.state = "climbing"
    elseif rec.near and slot and slot.waiting_on_slot then rec.state = "waiting_slot"
    elseif route and route.phase == "waiting" and not s.wall_at then rec.state = "waiting_ladder"
    elseif bb and (bb.stagger or bb.is_in_vortex or bb.victim_grabbed or bb.pouncing) then rec.state = "action"
    elseif bb and bb.helms_gate_station then rec.state = "gate_patrol"
    elseif r.hold and r.gate and not s.gate_at and not rec.near and not next(r.allowed) then rec.state = "gate_queue"
    elseif rec.near then rec.state = "at_defender"
    else rec.state = "approaching" end
    local progress = moved or previous ~= rec.state or rec.state == "waiting_ladder" and route.place ~= rec.queue_place
    rec.queue_place = route and route.place
    if progress then
        rec.progress_at = now
        rec.mark_x,rec.mark_y,rec.mark_z = p.x,p.y,p.z
    end
    local eligible = rec.state == "approaching" or rec.state == "at_defender" or rec.state == "waiting_ladder"
    local stalled = eligible and now-(rec.progress_at or now) >= (rec.state == "waiting_ladder" and 20 or 10)
    if stalled and not rec.stalled then
        rec.stalled = true
        trace(s,rec,"stall")
        if route and route.phase ~= "climbing" then ladders.retry(r,unit) end
        local leg = r.field_legs[unit]
        if leg then leg.point,leg.progress_at = nil,now-6 end
        if rec.near and slot and slot_system.do_slot_search then
            slot_system:do_slot_search(unit,true)
            slot_system:register_prioritized_ai_unit_update(unit)
        end
    elseif not stalled and rec.stalled then
        rec.stalled = false
        trace(s,rec,"resumed")
    end
end

-- Emit one bounded census of grounded movers, unresolved exceptions and real player-facing attacks every ten seconds.
local function census(s,r,now)
    if not owner or not owner.info or now < (r.report_at or 0) then return end
    r.report_at = now+10
    local live,checked,unsupported,stalled,near,waiting,held = 0,0,0,0,0,0,0
    for _,rec in pairs(r.records) do
        live = live+1
        if rec.supported ~= nil then checked = checked+1 end
        if rec.invalid_since then unsupported = unsupported+1 end
        if rec.stalled then stalled = stalled+1 end
        if rec.near and rec.supported then near = near+1 end
        if rec.state == "waiting_slot" then waiting = waiting+1 end
        if rec.state == "held" then held = held+1 end
    end
    owner:info("HD_SIEGE epoch=%s stage=%s tracked=%d live=%d checked=%d unsupported=%d stalled=%d near=%d waiting_slot=%d held=%d swings=%d damage=%d corrections=%d special=%d",
        tostring(s.epoch),tostring(s.fort_stage or "outer_wall"),r.watch_serial,live,checked,unsupported,stalled,
        near,waiting,held,r.swings,r.damage,r.corrections,r.special)
end

-- Route the army over the intact wall, through the blasted culvert, and into the later gate assault.
function M.update(s,nav,heroes,now)
    visit = s
    local a = s.army
    local r = a.approach
    if not r then
        r = {nav=nav,probes={},units=setmetatable({},{__mode="k"}),next_update=0,gate=false}
        a.approach = r
    end
    if not r.watched then
        r.watched,r.records,r.watch_serial,r.watch_step = {},{},0,0
        r.swings,r.damage,r.corrections,r.special,r.heroes,r.recovery_queue = 0,0,0,0,{},{}
        for unit in pairs(r.units) do M.watch(s,unit) end
    end
    if not r.floor_goals then
        r.floor_goals,r.goals,r.crossing = {},{},{}
    end
    if not r.field_legs then r.field_legs,r.far_pathing = {},{} end
    if not r.charges then r.charges,r.charge_points = {},{} end
    r.marching = r.marching or {}
    r.last_safe = r.last_safe or {}
    -- From the passage fire behind the party (after the Balrog) until the gate's defence the field army waits
    -- (siege_army.lua, field_waits): it takes its places on the gate's ramp as the gate assault does and goes for
    -- nobody, so it stands there until the defence starts.
    local gate = s.helms_gate_assault_enabled == true or s.helms_field_waits == true
    if r.gate ~= gate then
        r.gate = gate
        r.charges = {}
        local owners = r.station_owners or {}
        r.station_owners,r.stations = {},{}
        for unit,probe in pairs(r.probes) do free_path(probe); r.probes[unit] = nil end
        for index,unit in pairs(owners) do
            r.units[unit] = nil
            if HEALTH_ALIVE[unit] and Unit.alive(unit) then M.add(s,unit,index+1) end
        end
        r.next_update = now
    end
    local gate_open = s.gate_at ~= nil
    if r.gate_open ~= gate_open then
        -- Ask again the moment the gate falls, so the waiting ranks turn on the defenders without a pause.
        r.gate_open = gate_open
        r.charges = {}
        for unit,probe in pairs(r.probes) do free_path(probe); r.probes[unit] = nil end
        r.next_update = now
    end
    if s.wall_at and not r.breached then
        for _,leg in pairs(r.field_legs) do free_path(leg) end
        r.ladder_routes,r.ladder_queues = nil,nil
        r.breached,r.floor_goals,r.field_legs,r.next_update = true,{},{},now
    end
    if now < r.next_update then return end
    r.next_update = now+.65
    local positions, open, allowed, stair = {}, {}, {}, {}
    r.heroes = {}
    for _,unit in ipairs(heroes) do
        if HEALTH_ALIVE[unit] and Unit.alive(unit) then
            local position = Unit.world_position(unit,0)
            local corridor = NavTagVolumeUtils and NavTagVolumeUtils.inside_nav_tag_layer(nav,position,.4,.4,"end_zone")
            local climb = cliff_stair_distance(position)
            local behind_shut_arch = climb and climb >= 27.59 and not s.fort_stage
            -- An invisible defender (a career skill) is left alone, as the game's own enemies leave them. The user,
            -- 2026-11-21: "they are targeting invisble players that ult for invisbility". The army's orders named
            -- the nearest defender whatever their state.
            local status = ScriptUnit and ScriptUnit.has_extension and ScriptUnit.has_extension(unit,"status_system")
            local unseen = status and status.is_invisible and status:is_invisible()
            if not corridor and not behind_shut_arch and not unseen then
                positions[unit],r.heroes[unit] = position,true
                stair[unit] = climb ~= nil or in_horn_tower(s, position)
                local on_road = not gate and road_defender(position) ~= nil
                if not s.helms_field_waits and (gate or on_road or not on_gate_ramp(position))
                        and reachable(s,r,unit,position,now,on_road) then
                    open[#open+1] = unit
                    allowed[unit] = true
                end
            end
        end
    end
    for unit,probe in pairs(r.probes) do
        if not positions[unit] then free_path(probe); r.probes[unit] = nil end
    end
    r.allowed = allowed
    r.hold = #open == 0
    local previous_engaged,previous_goals = r.engaged or {},r.goals
    r.engaged,r.goals,r.admit,r.detour_budget = {},{},6,searches_per_tick
    r.island_floor_budget=64
    r.watch_step = (r.watch_step+1)%4
    local director = Managers.state.conflict
    if director and director.spawned_enemies then
        for _,unit in ipairs(director:spawned_enemies()) do
            if HEALTH_ALIVE[unit] and Unit.alive(unit) then M.watch(s,unit) end
        end
    end
    local slot_system = Managers.state.entity and Managers.state.entity:system("ai_slot_system")
    local vectors,quaternions,matrices
    if Script then vectors,quaternions,matrices = Script.temp_count() end
    for unit,order in pairs(r.watched) do
        if not HEALTH_ALIVE[unit] or not Unit.alive(unit) then
            trace(s,r.records[unit],"retired")
            release_fighter_paths(r,unit)
            r.watched[unit],r.records[unit],r.crossing[unit] = nil,nil,nil
            r.far_pathing[unit],r.marching[unit] = nil,nil
            r.last_safe[unit],r.charges[unit] = nil,nil
            ladders.forget(r,unit)
        elseif order%4 == r.watch_step or s.wall_at and not r.records[unit].saw_breach then
            r.records[unit].saw_breach = s.wall_at ~= nil
            observe(s,r,unit,r.records[unit],positions,now,slot_system)
            recover(s,r,unit,now)
            reconnect(s,r,unit,r.records[unit],now,previous_goals[unit])
            if vectors then Script.set_temp_count(vectors,quaternions,matrices) end
        end
    end
    for i=1,math.min(6,#r.recovery_queue) do
        local unit = table.remove(r.recovery_queue,1)
        local rec = r.records[unit]
        if rec and HEALTH_ALIVE[unit] and Unit.alive(unit) then
            rec.queued = nil
            recover(s,r,unit,now,true)
            if vectors then Script.set_temp_count(vectors,quaternions,matrices) end
        end
    end
    assign_breach_climbers(s,r,positions,now,previous_engaged)
    local ramp_defenders
    if not gate then
        for hero,position in pairs(positions) do
            local arc = allowed[hero] and road_defender(position)
            if arc then
                ramp_defenders = ramp_defenders or {}
                ramp_defenders[hero] = arc
            end
        end
    end
    for unit,station in pairs(r.units) do
        local bb = BLACKBOARDS[unit]
        if not HEALTH_ALIVE[unit] or not bb or not Unit.alive(unit) then r.units[unit] = nil
        else
            local target,best
            local p = Unit.world_position(unit,0)
            local order = r.watched[unit]
            local navigation = bb.navigation_extension
            local climbing = bb.is_climbing or navigation and navigation.is_using_smart_object and navigation:is_using_smart_object()
            local goal,charging
            local breach_run = r.breach_attackers and r.breach_attackers[unit]
            local field_enemy = p.y > -17 and p.z < -3
            local ranged = bb.breed.special and bb.breed.name ~= "skaven_pack_master"
            local field_defender
            if field_enemy and not gate and not breach_run then
                for hero,position in pairs(positions) do
                    if position.y > -17 and position.z < -3 and allowed[hero] then
                        local d = Vector3.distance_squared(p,position)
                        if not best or d < best then field_defender,target,best = true,hero,d end
                    end
                end
            end
            if field_defender then goal = Vector3Box(positions[target]) end
            local previously_inside = r.crossing[unit] == 3
            local was_marching = r.marching[unit]
            -- A share of the fighters still outside goes up the road for a defender on the ramp.
            local ramp_run
            if ramp_defenders and not climbing and not field_defender and not ranged and not breach_run
                    and not previously_inside and order%ramp_share == 0 and before_doorway(p) then
                local own,off = charge_nearest(p,p.z < -3.8 and charge_foot or 2)
                if own and (p.z < -3.8 or off <= 6) then
                    for hero,arc in pairs(ramp_defenders) do
                        local d = math.abs(own-arc)
                        if not ramp_run or d < ramp_run then ramp_run,target = d,hero end
                    end
                    charging = road_run(s,r,unit,p,order,now,positions[target])
                    goal = charging or Vector3Box(positions[target])
                    best = Vector3.distance_squared(p,positions[target])
                end
            end
            if not climbing and not field_defender and not ranged and not ramp_run then
                if breach_run then
                    target = breach_run.hero
                    best = Vector3.distance_squared(p,positions[target])
                    if breach_run.landed then goal = deck_goal(r,p,positions[target],order)
                    else goal = breach_climb_goal(breach_run,p) end
                elseif gate then
                    for _,hero in ipairs(open) do
                        local d = Vector3.distance_squared(p,positions[hero])
                        if not best or d < best then target,best = hero,d end
                    end
                    if s.gate_at then
                        -- A defender still outside the doorway, on the ramp or the field, once the gate is down
                        -- (the user, 2026-11-21: "if osmeone is outside the castle like on the ramp and on the
                        -- ground during and after the breaking of the front gates make sure they get attacked").
                        -- The charge used to run past them up the road. Every outside_share-th fighter outside,
                        -- and any within outside_near metres of them, goes for the nearest such defender.
                        local straggler,straggler_d
                        if before_doorway(p) then
                            for _,hero in ipairs(open) do
                                local q = positions[hero]
                                if q.z < 9 and before_doorway(q) then
                                    local d = Vector3.distance_squared(p,q)
                                    if not straggler_d or d < straggler_d then straggler,straggler_d = hero,d end
                                end
                            end
                        end
                        if straggler and (order%outside_share == 0 or straggler_d < outside_near^2) then
                            target,best = straggler,straggler_d
                            charging = road_run(s,r,unit,p,order,now,positions[target])
                        else
                            charging = charge_goal(s,r,unit,p,order,now)
                        end
                    else
                        -- Before the gate falls the ranks walk the road to their places on the ramp.
                        local finish = target and positions[target] or station:unbox()
                        charging = road_run(s,r,unit,p,order,now,finish)
                    end
                    if charging then goal = charging
                    elseif target then goal = Vector3Box(positions[target])
                    elseif not s.gate_at then goal = station end
                elseif not previously_inside then
                    if not r.crossing[unit] and behind_wall(p) then
                        r.crossing[unit] = 3
                        ladders.forget(r,unit)
                    elseif s.wall_at then
                        goal = breach_goal(r,unit,order,p)
                    else
                        local destination = ladders.goal(s,r,unit,order,p,now,M.supported_floor)
                        if destination then goal = Vector3Box(destination) end
                    end
                end
            end
            if ranged then goal = nil end
            local inside = not gate and r.crossing[unit] == 3
            if not climbing and (goal or inside or breach_run) then
                local nearest,nearest_d,deck_hero,deck_d
                local route_target,route_distance = target,best
                target,best = nil,nil
                for hero,position in pairs(positions) do
                    local d = Vector3.distance_squared(p,position)
                    local valid = not bb.side or not bb.side.VALID_ENEMY_TARGETS_PLAYERS_AND_BOTS
                        or bb.side.VALID_ENEMY_TARGETS_PLAYERS_AND_BOTS[hero]
                    if valid then
                        if not nearest_d or d < nearest_d then nearest,nearest_d = hero,d end
                        if inside and on_battlement(position) and (not deck_d or d < deck_d) then
                            deck_hero,deck_d = hero,d
                        end
                        local range = previous_engaged[unit] == hero and 10 or 6
                        if d <= range^2 and math.abs(p.z-position.z) <= 1.8 and (not best or d<best)
                                and (not stair[hero] or bb.attacking_target == hero or GwNavQueries.raycango(nav,p,position)) then
                            target,best = hero,d
                        end
                    end
                end
                if target then
                    r.engaged[unit] = target
                    goal = nil
                elseif breach_run then
                    target,best = route_target,route_distance
                elseif inside and nearest and stair[nearest] and not ranged then
                    target,best = nearest,nearest_d
                    goal = Vector3Box(positions[target])
                elseif inside and deck_hero and on_battlement(p) then
                    target,best = deck_hero,deck_d
                    local defender = positions[target]
                    if not s.wall_at or p.x < 8.4 and defender.x < 8.4 or p.x > 17.7 and defender.x > 17.7 then
                        goal = deck_goal(r,p,defender,order)
                    end
                elseif not positions[bb.target_unit] or inside and not previously_inside then
                    target,best = nearest,nearest_d
                elseif route_target then
                    target,best = route_target,route_distance
                end
                if goal and not charging and not breach_run and (not inside or stair[target]) then
                    goal = field_leg(r,unit,p,goal,now)
                end
                r.goals[unit] = goal
                local ordered = goal and not r.engaged[unit]
                r.marching[unit] = ordered
                route_navigation(r,unit,navigation,ordered)
                if ordered and navigation then
                    bb.target_outside_navmesh = nil
                    local destination = goal:unbox()
                    if Vector3.distance_squared(p,destination) > .49 then navigation:move_to(destination) end
                end
            elseif not climbing then
                r.marching[unit] = nil
                route_navigation(r,unit,navigation,false)
                if not target and not allowed[bb.target_unit] then
                    for _,hero in ipairs(open) do
                        local d = Vector3.distance_squared(p,positions[hero])
                        if not best or d < best then target,best = hero,d end
                    end
                end
            end
            if target and not positions[target] then target = nil end
            if target and bb.target_unit ~= target then
                bb.previous_target_unit,bb.is_passive = bb.target_unit,false
                bb.target_unit,bb.delayed_target_unit = target,target
                bb.target_dist = math.sqrt(best)
                bb.target_unit_found_time,bb.target_changed = now,true
                AiUtils.aggro_unit_of_enemy(unit,target)
            end
            if (r.engaged[unit] or field_defender or r.marching[unit] and positions[bb.target_unit])
                    and not bb.confirmed_player_sighting and not bb.activation_lock
                    and AiUtils.activate_unit then AiUtils.activate_unit(bb) end
            if not climbing and not r.marching[unit] and navigation and
                    (was_marching or r.engaged[unit] ~= previous_engaged[unit] or inside and not previously_inside) then
                local slots = Managers.state.entity and Managers.state.entity:system("ai_slot_system")
                if slots and slots.unit_extension_data[unit] then
                    slots:do_slot_search(unit,true)
                    slots:register_prioritized_ai_unit_update(unit)
                elseif positions[target or bb.target_unit] then
                    navigation:move_to(positions[target or bb.target_unit])
                end
            end
        end
        local leg = r.field_legs[unit]
        if leg and leg.used_at ~= now then free_path(leg); r.field_legs[unit] = nil end
        if vectors then Script.set_temp_count(vectors,quaternions,matrices) end
    end
    census(s,r,now)
end

return M
