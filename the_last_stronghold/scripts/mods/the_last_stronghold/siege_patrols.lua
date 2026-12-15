local Patrols = {}
local mod, active, hooked_template, retire, formation_behavior
local ROUTE = "event_helms_deep_ramp_assault"
local breeds = {shield = "skaven_storm_vermin_with_shield", chaos = "chaos_warrior"}
local route_points = {
    {-16,31.2,-5.63602},{-22,37,-6.6092},{-27,40.8,-6.3595},{-36.5,42.2,-5.9551},
    {-41.49250,40.04197,-5.90184},{-42.90430,39.49433,-5.75462},{-45.96257,37.84326,-4.90492},
    {-51.17986,34.41311,-3.33846},{-54.31299,31.92350,-2.29407},{-55.76594,30.37291,-1.70412},
    {-61.02677,21.07823,.72632},{-62.34785,17.73613,1.56599},{-63.6,-7.8,7.315},{-63.6,-15.7,7.315},
}
local station_x = {-65.23,-62.02,-64.17,-63.08}
-- Where ordinary infantry stand to strike the doors: {x, y}. There were two places, so only two fighters ever attacked
-- the gate while the ranks behind them waited; then four in a row, the outer pair 1.95 m either side of the centre line
-- inside the doorway, the middle left for the Bomb Rats' own spot. The user, 2026-11-23: "have more than 4 attack the
-- door make it like 8": a second row of four, 0.98 m behind the first (their strikes reach the doors, see DOOR_REACH in
-- siege_breaches.lua).
local front = {{-64.69,-8.18},{-62.54,-8.18},{-65.55,-8.18},{-61.65,-8.18},
    {-64.69,-7.2},{-62.54,-7.2},{-65.55,-7.2},{-61.65,-7.2}}

-- Lead an independent attacker along the surveyed causeway before giving it its final gate position.
local function advance_on_gate(unit,order)
    local p = Unit.world_position(unit,0)
    local last = #route_points-2
    if not order.step then
        local distance = Vector3.distance_squared(p,order.station:unbox())
        order.step = last+1
        for index=1,last do
            local d = Vector3.distance_squared(p,Vector3(unpack(route_points[index])))
            if d < distance then order.step,distance = index,d end
        end
    end
    while order.step <= last do
        local destination = Vector3(unpack(route_points[order.step]))
        if Vector3.distance_squared(p,destination) > 2.5^2 then
            return Vector3Box(destination)
        end
        order.step = order.step+1
    end
    return order.station
end

-- Consume the actual attack_pounce damage marker from either native breed's smash_door animation.
local strike_node = {}
function strike_node:anim_cb_damage(unit,bb)
    if bb.helms_gate_attack then mod.helms_siege_patrol_impact(unit) end
end
strike_node.anim_cb_attack_overlap_done = strike_node.anim_cb_damage
function strike_node:anim_cb_attack_finished(_,bb)
    if bb.helms_gate_attack then bb.helms_gate_attack.finished = true end
end

-- Restore the move action before another native behavior takes control, including on stagger and death.
local function end_strike(bb)
    local swing = bb.helms_gate_attack
    if swing then
        if bb.active_node == swing.node then bb.active_node = swing.previous_node end
        if bb.action == swing.action then bb.action = swing.previous_action end
        bb.helms_gate_attack = nil
    end
end

-- Resolve the native door strike, including breeds whose action profile is registered under another name.
local function door_strike(breed)
    local actions = BreedActions[breed.name]
    local action = actions and actions.smash_door
    if not action and breed.behavior then
        local tree = Managers.state.entity:system("ai_system"):behavior_tree(breed.behavior)
        action = tree and tree:action_data().smash_door
    end
    local animation = action and action.attack_anim
    if type(animation) == "string" or type(animation) == "table" and #animation > 0 then
        return action
    end
end

-- Run the normal patrol move node up to its station, then commit the breed's door-smashing melee animation.
local function move_or_smash(original,self,unit,bb,t,dt)
    local station = bb.helms_gate_station
    if not station or not active or not active.helms_gate_assault_enabled or active.gate_at or not HEALTH_ALIVE[unit]
            or Vector3.distance(Unit.world_position(unit,0),station:unbox()) > .83 then
        end_strike(bb)
        return original(self,unit,bb,t,dt)
    end
    local swing = bb.helms_gate_attack
    if not swing then
        local action = door_strike(bb.breed)
        if not action then return original(self,unit,bb,t,dt) end
        swing = {previous_node=bb.active_node,previous_action=bb.action,action=action}
        bb.helms_gate_attack = swing
        bb.attacks_done = bb.attacks_done or 0
        bb.navigation_extension:stop()
        bb.locomotion_extension:set_wanted_velocity(Vector3.zero())
        AiUtils.enter_combat(unit,bb)
    end
    swing.node = strike_node
    bb.active_node,bb.action = swing.node,swing.action
    bb.locomotion_extension:set_wanted_rotation(Quaternion.look(Vector3(0,-1,0)))
    if not swing.started or swing.finished or t-swing.started >= 4 then
        swing.started,swing.spent,swing.finished = t,false,false
        bb.attack_aborted = false
        local animation = swing.action.attack_anim
        if type(animation) == "table" then animation = animation[math.random(#animation)] end
        Managers.state.network:anim_event(unit,animation)
    end
    return "running","evaluate"
end

-- Switch a recruited fighter between its breed-specific marching tree and its native combat tree.
local function change_orders(unit,bb,tree,t)
    local ai = ScriptUnit.extension(unit,"ai_system")
    local brain = ai:brain()
    brain:bt():root():set_running_child(unit,bb,t,nil,"aborted")
    brain:unfreeze(bb,tree)
end

-- Return surviving gate fighters to normal combat when the gate falls or a blocked lane needs another attacker.
local function release_fighter(s,unit,order,t)
    local bb = BLACKBOARDS[unit]
    if not HEALTH_ALIVE[unit] or bb ~= order.bb then return end
    local r = s.army.approach
    end_strike(bb)
    bb.helms_gate_station,bb.goal_destination,bb.new_move_to_goal = nil,nil,nil
    bb.ignore_passive_on_patrol = order.prior_passive
    r.units[unit] = order.previous
    if r.records[unit] then r.records[unit].gate_retry_at = t+12 end
    change_orders(unit,bb,bb.breed.horde_behavior or bb.breed.behavior,t)
    local side = Managers.state.side:get_side_from_name("heroes")
    local nearest,best
    for _,hero in ipairs(side and side.PLAYER_AND_BOT_UNITS or {}) do
        if HEALTH_ALIVE[hero] then
            local d = Vector3.distance_squared(Unit.world_position(hero,0),Unit.world_position(unit,0))
            if not best or d < best then nearest,best = hero,d end
        end
    end
    if nearest then AiUtils.aggro_unit_of_enemy(unit,nearest) end
end

-- Send nearby ordinary infantry to the two front strike positions, replenishing losses from the existing wave.
local function update_fighters(s,t)
    local r = s.army and s.army.approach
    if not r or not r.gate or not r.units or not formation_behavior then return end
    local orders = s.gate_fighters or {}
    local active_gate = s.helms_gate_assault_enabled and not s.gate_at and s.fort_stage == "gate_defense"
    if not active_gate and not next(orders) then return end
    s.gate_fighters = orders
    for slot,place in ipairs(front) do
        local order = orders[slot]
        if order then
            local unit,bb = order.unit,order.bb
            if not HEALTH_ALIVE[unit] or BLACKBOARDS[unit] ~= bb then
                orders[slot] = nil
            elseif not active_gate or t-order.progress > 18 then
                release_fighter(s,unit,order,t)
                orders[slot] = nil
            else
                local goal = advance_on_gate(unit,order)
                local p = Unit.world_position(unit,0)
                local distance = Vector3.distance_squared(p,goal:unbox())
                if order.last_step ~= order.step or not order.best or distance < math.max(0,math.sqrt(order.best)-.35)^2 then
                    order.best,order.progress,order.last_step = distance,t,order.step
                end
                if distance <= .83^2 and goal == order.station then order.progress = t end
                bb.helms_gate_station = order.station
                bb.goal_destination,bb.new_move_to_goal = goal,true
                if not bb.helms_gate_attack and not (bb.stagger or bb.is_falling or bb.is_climbing) then
                    -- The marching tree's move action walks at patrol pace; a fighter sent to the doors runs, as
                    -- the Bomb Rats do. At walking pace the 87 m causeway took most of a minute.
                    bb.navigation_extension:set_max_speed(bb.breed.run_speed)
                    bb.navigation_extension:move_to(goal:unbox())
                end
            end
        end
        if active_gate and not orders[slot] and t >= (s.gate_recruit_at or 0) then
            local best,distance
            local station = Vector3(place[1],place[2],7.315)
            for unit in pairs(r.units) do
                local bb = HEALTH_ALIVE[unit] and BLACKBOARDS[unit]
                local rec = r.records[unit]
                if bb and rec and t >= (rec.gate_retry_at or 0) and not (bb.breed.boss or bb.breed.elite
                        or bb.breed.special or bb.stagger or bb.is_climbing or bb.attacking_target or bb.spawn)
                        and door_strike(bb.breed) then
                    local p = Unit.world_position(unit,0)
                    if p.y >= -8.45 and (p.y > 20 or p.x < -57 and p.z >= .5) then
                        local d = Vector3.distance_squared(p,station)
                        if not best or d < distance then best,distance = unit,d end
                    end
                end
            end
            if best then
                local bb = BLACKBOARDS[best]
                orders[slot] = {unit=best,bb=bb,station=Vector3Box(station),previous=r.units[best],
                    progress=t,prior_passive=bb.ignore_passive_on_patrol}
                r.units[best],r.goals[best],r.marching[best],r.engaged[best] = nil,nil,nil,nil
                bb.ignore_passive_on_patrol = true
                change_orders(best,bb,formation_behavior(bb.breed),t)
                bb.helms_gate_station = orders[slot].station
                bb.goal_destination,bb.new_move_to_goal = advance_on_gate(best,orders[slot]),true
            end
        end
    end
    if t >= (s.gate_recruit_at or 0) then s.gate_recruit_at = t+1 end
end

-- Drop gate orders and seed the retail patrol's combat transition with a living hero on its actual enemy side.
local function release(group)
    local hero, best
    for unit, valid in pairs(group.side.VALID_ENEMY_TARGETS_PLAYERS_AND_BOTS) do
        local p = valid and HEALTH_ALIVE[unit] and Unit.world_position(unit,0)
        if p then
            local distance = Vector3.distance_squared(p,Vector3(-63.6,-9.32,7.315))
            if not best or distance < best then hero,best = unit,distance end
        end
    end
    if not hero then return false end
    for unit in pairs(group.members) do
        if HEALTH_ALIVE[unit] then
            local bb = BLACKBOARDS[unit]
            end_strike(bb)
            bb.helms_gate_station = nil
            if bb.activation_lock == ROUTE then bb.activation_lock = nil end
            bb.target_unit = hero
        end
    end
    group.use_controlled_advance = false
    group.helms_released = true
    return true
end

-- Assign reachable positions facing the actual door leaves without letting spline anchors drag fighters past them.
local function hold_gate(group)
    for unit, extension in pairs(group.members) do
        if HEALTH_ALIVE[unit] then
            local bb = BLACKBOARDS[unit]
            if not bb.helms_gate_station then
                local index = (extension.group_row-1)*2+extension.group_column
                bb.helms_gate_station = Vector3Box(station_x[index],-7.94,7.315)
            end
            bb.goal_destination = bb.helms_gate_station
            bb.target_unit,bb.previous_attacker = nil,nil
            if not bb.helms_gate_attack then bb.navigation_extension:move_to(bb.helms_gate_station:unbox()) end
        end
    end
end

-- Keep native formation movement on the surveyed route until the lead rank can take its gate or assault order.
local function update_group(original,world,nav,group,t,dt)
    if not active or active.world ~= world or group.spline_name ~= ROUTE or group.helms_released then
        return original(world,nav,group,t,dt)
    end
    if not active.helms_gate_assault_enabled then
        for unit in pairs(group.members) do
            local bb = HEALTH_ALIVE[unit] and BLACKBOARDS[unit]
            if bb and not bb.helms_gate_hold then
                end_strike(bb)
                bb.helms_gate_station = nil
                bb.helms_gate_hold = Vector3Box(Unit.world_position(unit,0))
                bb.goal_destination = bb.helms_gate_hold
                bb.navigation_extension:stop()
            end
        end
        group.helms_at_gate = nil
        return
    end
    local open = active.gate_at ~= nil
    local near, inside = false,false
    for i=1,group.num_indexed_members do
        local unit = group.indexed_members[i]
        local bb = BLACKBOARDS[unit]
        if bb then
            bb.helms_gate_hold = nil
            bb.target_unit,bb.previous_attacker = nil,nil
            bb.activation_lock = bb.activation_lock or ROUTE
            if bb.confirmed_player_sighting then AiUtils.deactivate_unit(bb) end
        end
        local p = HEALTH_ALIVE[unit] and Unit.world_position(unit,0)
        if p and math.abs(p.x+63.6)<3.8 and math.abs(p.z-7.315)<2.0 then
            if p.y < -3.4 then near = true end
            if p.y < -10.4 then inside = true end
        end
    end
    -- Once the gate is down every patrol on the route is let go to fight (the user, 2026-11-24: "check the pathing on
    -- the bridge i notched the patrol or things getting stuck and standing there"). Only one that had reached the doors
    -- while they stood, or had someone inside, used to be: a later one marched on in formation, held back from
    -- fighting, and stood on the ramp below the doorway whenever the crowd ahead stopped it.
    if open and release(group) then
        return original(world,nav,group,t,dt)
    end
    if not open and (near or group.helms_at_gate) then
        group.helms_at_gate = true
        hold_gate(group)
    else
        original(world,nav,group,t,dt)
    end
end

-- Record the running host visit and hook the retail template once its containing game resource has loaded.
function Patrols.update(visit,dt)
    active = visit
    update_fighters(visit,Managers.time:time("game"))
    local template = AIGroupTemplates and AIGroupTemplates.spline_patrol
    if template and template ~= hooked_template then
        mod:hook(template,"update",update_group)
        hooked_template = template
    end
    local pending = visit.helms_patrol_queue
    if pending then
        local conflict = Managers.state.conflict
        if conflict and conflict._world == visit.world then
            for id in pairs(pending) do
                if conflict:get_spawned_unit(id) then pending[id] = nil end
            end
        end
    end
end

-- Register the measured field/ramp/fortress path as a native event spline scoped to the current level.
local function ensure_route(groups)
    if groups:spline(ROUTE) then return true end
    local points = {}
    for i,p in ipairs(route_points) do
        local ok, z = GwNavQueries.triangle_from_position(groups.nav_world,Vector3(p[1],p[2],p[3]),1,1)
        if not ok then return false end
        points[i] = {p[1],p[2],z}
    end
    groups:add_ready_splines({{id=ROUTE,astar_points=points}},"event")
    return groups:spline(ROUTE) ~= nil
end

-- Hand the requested two-column formation to the real ConflictDirector and retain only its accepted queue tickets.
function Patrols.start(visit,kind,count)
    if visit ~= active or not visit.helms_gate_assault_enabled or not hooked_template
            or not breeds[kind] or count < 1 or count > #station_x then return 0 end
    local conflict = Managers.state.conflict
    if not conflict or conflict._world ~= visit.world then return 0 end
    local groups = Managers.state.entity:system("ai_group_system")
    if not groups or not groups.nav_world or not ensure_route(groups) then return 0 end
    local breed = breeds[kind]
    local loader = conflict.enemy_package_loader
    if not loader:is_breed_processed(breed) then
        if not loader:request_breed(breed,true,"patrol") or not loader:is_breed_processed(breed) then return 0 end
    end
    local settings = kind=="shield" and PatrolFormationSettings.storm_vermin_shields_infront.settings
        or PatrolFormationSettings.chaos_warrior_default.settings
    local formation = {settings=settings}
    for i=1,count do
        local row = math.ceil(i/2)
        formation[row] = formation[row] or {}
        table.insert(formation[row],breed)
    end
    local before = conflict.spawn_queue_id
    conflict:spawn_spline_group("spline_patrol",groups:spline_start_position(ROUTE),{
        group_type="spline_patrol",spline_name=ROUTE,formation=formation,despawn_at_end=false,
    })
    local side = Managers.state.side:get_side_from_name("heroes")
    local heroes = side and side.PLAYER_AND_BOT_UNITS or {}
    local safe = true
    for i=conflict.first_spawn_index,conflict.first_spawn_index+conflict.spawn_queue_size-1 do
        local entry = conflict.spawn_queue[i]
        if entry[10] > before and not mod.helms_spawn_target(heroes,entry[2]:unbox(),8) then safe = false end
    end
    if not safe then
        for id=conflict.spawn_queue_id,before+1,-1 do conflict:remove_queued_unit(id) end
        return 0
    end
    visit.helms_patrol_queue = visit.helms_patrol_queue or {}
    for id=before+1,conflict.spawn_queue_id do visit.helms_patrol_queue[id] = true end
    return conflict.spawn_queue_id-before
end

-- How many patrol members of a kind are alive on the gate route, with this visit's tickets still queued.
function Patrols.alive(visit, kind)
    local count = 0
    for _ in pairs(visit and visit.helms_patrol_queue or {}) do count = count+1 end
    local entity = Managers.state.entity
    local groups = entity and entity:system("ai_group_system")
    if not groups or not groups.groups then return count end
    for _,group in pairs(groups.groups) do
        if group.spline_name == ROUTE then
            for unit in pairs(group.members) do
                local bb = HEALTH_ALIVE[unit] and BLACKBOARDS[unit]
                if bb and bb.breed and bb.breed.name == breeds[kind] then count = count+1 end
            end
        end
    end
    return count
end

-- Cancel this visit's tickets and collect its patrol members before native despawn callbacks change the groups.
function Patrols.reset(visit)
    if not visit or not visit.world or active ~= visit then return end
    local conflict = Managers.state and Managers.state.conflict
    if conflict and conflict._world == visit.world then
        for _,order in pairs(visit.gate_fighters or {}) do
            if visit.army and visit.army.approach then
                release_fighter(visit,order.unit,order,Managers.time:time("game"))
            end
        end
        visit.gate_fighters = nil
        local tickets = visit.helms_patrol_queue or {}
        for index=conflict.first_spawn_index+conflict.spawn_queue_size-1,conflict.first_spawn_index,-1 do
            local id = conflict.spawn_queue[index][10]
            if tickets[id] then conflict:remove_queued_unit(id) end
        end
        local groups = Managers.state.entity:system("ai_group_system")
        if groups then
            local retiring = {}
            for _,group in pairs(groups.groups) do
                if group.spline_name == ROUTE then
                    for unit in pairs(group.members) do
                        retiring[unit] = true
                    end
                end
            end
            for unit in pairs(retiring) do
                local bb = BLACKBOARDS[unit]
                if bb then
                    end_strike(bb)
                    bb.helms_gate_station = nil
                    retire(visit.world,conflict,unit,bb,"deactivate_area")
                end
            end
        end
    end
    visit.helms_patrol_queue = nil
    active = nil
end

-- Preserve native movement outside the assigned assault and cancel interrupted swings before another behavior runs.
function Patrols.install(owner, retire_unit, marching_tree)
    mod, retire, formation_behavior = owner, retire_unit, marching_tree
    mod.helms_advance_on_gate = advance_on_gate
    mod:hook("BTMoveToGoalAction","run",move_or_smash)
    mod:hook_safe("BTMoveToGoalAction","leave",function(_,unit,bb) end_strike(bb) end)
end

return Patrols
