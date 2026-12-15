local M = {}
local mod, approach, retire
local breed_name = "skaven_explosive_loot_rat"
local period, pack_size, capacity = 30, 5, 10
local final_lead = 16
-- The gate's defence keeps a quota of Bomb Rats topped up (siege_army.lua, GATE_STREAMS; M.add_wave): one sets out
-- every `gap` seconds and up to gate_capacity are on their way at once, until the gate falls. (Before 2026-11-22 one
-- set out every three seconds, eight at most; until 2026-11-23 they came by the wave, twelve at most, then sixteen.)
-- After a friend's playtest (the user, 2026-11-23: "also 50% more barrel rats, move 50% faster"): up to 24 at once. They
-- ran 1.5 times as fast for a day; at the breed's own speed again since 2026-11-24 (the user: "also slow the bomb rats
-- down to normal again please on cata", then "make them run normal speed defualt speed on llower diffucities so legend
-- and below please"). They still come half as often again (siege_army.lua GATE_STREAMS).
local gate_period, gate_capacity = 3,24
-- A carrier that dies within this distance of the doors blows up against them, for a smaller share of the gate.
local gate_point, gate_blast_reach = {-63.6,-9.32,7.315}, 4
local gate_entries = {{-16,31.2,-5.63602},{-6,32,-5.8498},{5.92912,33.8,-6.4957}}

local function trace(s, event, order, now)
    if mod.info then
        mod:info("HD_BOMB_RAT epoch=%s event=%s pack=%d slot=%d final=%s t=%.2f",
            tostring(s.epoch),event,order.pack,order.slot,tostring(order.final),now)
    end
end

local function living(unit)
    return HEALTH_ALIVE[unit] and Unit.alive(unit)
end

-- Cancel any native spawn requests still queued before retiring the carriers on this map.
function M.clear(s)
    if s then s.helms_bomb_quota = nil end
    local state = s and s.bomb_rats
    if not state then return end
    s.bomb_rats = nil
    local director = Managers.state.conflict
    if director == state.director and director.spawn_queue then
        for i=director.first_spawn_index+director.spawn_queue_size-1,director.first_spawn_index,-1 do
            local entry = director.spawn_queue[i]
            if entry and state.pending[entry[10]] then director:remove_queued_unit(entry[10]) end
        end
    end
    if director == state.director then
        for unit, order in pairs(state.live) do
            if director:get_spawned_unit(order.id) == unit then
                retire(s.world, director, unit, BLACKBOARDS[unit], "deactivate_area")
            end
        end
    end
end

-- Queue a carrier on an assigned field entry and retain its host-owned movement order until death or teardown.
local function queue_carrier(s, state, now, pack, slot, final)
    local director, breed = state.director, Breeds[breed_name]
    local i = slot-1
    local entry = state.gate and Vector3(unpack(gate_entries[slot])) or Vector3(8.8+2.1*i,24+1.6*(i%2),-6.5)
    local destination = state.gate and Vector3(-63.6,-7.99,7.315) or Vector3(10+1.5*i,-19.65,-6.5)
    local from = approach.supported_floor(s.world,director.nav_world,entry,breed,2,2,true)
    local goal = approach.supported_floor(s.world,director.nav_world,destination,breed,2,2,false)
    local heroes = Managers.state.side:get_side_from_name("heroes")
    if not from or not goal or not mod.helms_spawn_target(heroes and heroes.PLAYER_AND_BOT_UNITS or {},from,8) then return false end
    local order = {pack=pack,slot=slot,final=final,goal=Vector3Box(goal),progress=now}
    if state.gate then order.station = order.goal end
    local data = {ignore_breed_limits=true,ignore_event_counter=true,far_off_despawn_immunity=true,
        side_id=director.default_enemy_side_id,behavior="dummy_clan_rat",helms_bomb_rat=true,helms_spawn_clearance=8}
    data.spawned_func = function(unit)
        order.delivered = true
        if order.id then state.pending[order.id] = nil end
        if s.bomb_rats ~= state or Managers.state.conflict ~= director then
            if Managers.state.conflict == director then data.helms_cancelled_carrier_world = s.world end
            return
        end
        if not living(unit) then return end
        state.live[unit] = order
        local bb = BLACKBOARDS[unit]
        bb.goal_destination,bb.new_move_to_goal = state.gate and mod.helms_advance_on_gate(unit,order) or order.goal,true
        order.bb,order.progress = bb,Managers.time:time("game")
        bb.ignore_passive_on_patrol = true
        approach.watch(s,unit)
        trace(s,"spawn",order,Managers.time:time("game"))
    end
    local id = director:spawn_queued_unit(breed,Vector3Box(from),QuaternionBox(Quaternion.look(goal-from)),
        "event",nil,nil,data)
    if not id then return false end
    order.id = id
    if not order.delivered then state.pending[id] = order end
    trace(s,"queued",order,now)
    return true
end

local function at_wall(unit, order)
    local pos, goal = Unit.world_position(unit,0),order.goal:unbox()
    return (pos.x-goal.x)^2+(pos.y-goal.y)^2 <= 1.2^2 and math.abs(pos.z-goal.z) < .85
end

-- Animate and stop the native explosive loot rat without replacing the movement tree's current action data.
local function arm(unit, order, now)
    local bb = BLACKBOARDS[unit]
    local node = {_tree_node={action_data=BreedActions[breed_name].explosion_attack}}
    order.fuse = {navigation_extension=bb.navigation_extension}
    BTZombieExplodeAction.enter(node,unit,order.fuse,now)
end

-- Execute the shipped suicide action on the real carrier so retail death reactions replicate its effects and damage.
local function detonate(s, state, unit, order, now)
    state.live[unit] = nil
    trace(s,"detonate",order,now)
    local gate_contact = state.gate and at_wall(unit,order)
    BTZombieExplodeAction.explode(BTZombieExplodeAction,unit,BLACKBOARDS[unit],now)
    if gate_contact then mod.helms_bomb_gate(s) end
end

-- Keep the last surviving pack at the physical wall until the authored breach callback runs.
local function update_carriers(s, state, now)
    for unit,order in pairs(state.live) do
        if living(unit) and BLACKBOARDS[unit] == order.bb and state.gate then
            local p = Unit.world_position(unit,0)
            order.near_gate = (p.x-gate_point[1])^2+(p.y-gate_point[2])^2+(p.z-gate_point[3])^2 <= gate_blast_reach^2
        end
        if not living(unit) or BLACKBOARDS[unit] ~= order.bb then
            trace(s,order.near_gate and "killed_at_gate" or "killed",order,now)
            state.live[unit] = nil
            -- Its death blast goes off where it fell. Beside the doors that harms the gate too.
            if order.near_gate then mod.helms_bomb_gate(s,true) end
        elseif at_wall(unit,order) then
            if not order.arrived then
                trace(s,"arrived",order,now)
                order.arrived = true
            end
            local action = BreedActions[breed_name].explosion_attack
            if not order.fuse and (not order.final or now >= s.wall_due-action.explosion_at_time) then
                arm(unit,order,now)
            end
            if order.fuse and not order.final and now >= order.fuse.explosion_timer then
                detonate(s,state,unit,order,now)
            end
        elseif order.fuse then
            BTZombieExplodeAction.leave(BTZombieExplodeAction,unit,order.fuse,now)
            order.fuse,order.arrived = nil,nil
        else
            local bb = BLACKBOARDS[unit]
            bb.navigation_extension:set_max_speed(bb.breed.run_speed)
            if state.gate then
                local goal = mod.helms_advance_on_gate(unit,order)
                local distance = Vector3.distance(Unit.world_position(unit,0),goal:unbox())
                if order.last_step ~= order.step or not order.best or distance < order.best-.4 then
                    order.last_step,order.best,order.progress = order.step,distance,now
                end
                if now-order.progress > 24 then
                    if retire(s.world,state.director,unit,bb,"stuck") then state.live[unit] = nil end
                elseif not (bb.spawn or bb.stagger or bb.is_falling or bb.is_climbing) then
                    bb.goal_destination,bb.new_move_to_goal = goal,true
                    bb.navigation_extension:move_to(goal:unbox())
                end
            elseif not bb.goal_destination then bb.goal_destination,bb.new_move_to_goal = order.goal,true end
        end
    end
end

-- Synchronize only physically present final carriers with the original wall explosion.
function M.breach(s, now)
    local state = s and s.bomb_rats
    if not state or now < s.wall_due then return end
    for unit,order in pairs(state.live) do
        if order.final and living(unit) and at_wall(unit,order) then
            detonate(s,state,unit,order,now)
        end
    end
    M.clear(s)
end

-- Schedule on game time backwards from the fixed wall deadline so the last pack gets a full approach.
function M.update(s, now, send)
    if not s or not s.army or not Managers.state.network.is_server then return end
    local gate = s.wall_at and s.fort_stage == "gate_defense" and s.helms_gate_assault_enabled and not s.gate_at
    if s.wall_at and not gate then
        if s.bomb_rats then M.clear(s) end
        return
    end
    local rank = Managers.state.difficulty:get_difficulty_rank()
    if not gate and (rank < 6 or rank > 8) then return end
    local director = Managers.state.conflict
    if not director or not director.nav_world then return end
    local loader = director.enemy_package_loader
    if not loader:is_breed_processed(breed_name) then loader:request_breed(breed_name,true,"event") end
    if not gate and (not s.wall_due or not s.army.charge_at or now >= s.wall_due) then return end
    local state = s.bomb_rats
    if state and gate and not state.gate then M.clear(s); state = nil end
    if not state then
        state = {director=director,pending={},live={},gate=gate}
        s.bomb_rats = state
    end
    update_carriers(s,state,now)
    if not loader:is_breed_loaded_on_all_peers(breed_name) then return end
    local count = 0
    for _ in pairs(state.pending) do count = count+1 end
    for _ in pairs(state.live) do count = count+1 end
    if gate then
        if send == false then return end
        if s.gate_at or now < (state.next_gate_carrier or 0) or count >= gate_capacity then return end
        if (s.helms_bomb_quota or 0) <= 0 then return end
        local pack = (state.pack or 0)+1
        for offset=0,#gate_entries-1 do
            local slot = (pack+offset-1)%#gate_entries+1
            if queue_carrier(s,state,now,pack,slot,false) then
                state.pack,state.next_gate_carrier = pack,now+(s.helms_bomb_gap or gate_period)
                s.helms_bomb_quota = s.helms_bomb_quota-1
                return
            end
        end
        state.next_gate_carrier = now+1
        return
    end
    local final_at = s.wall_due-final_lead
    local intervals = math.floor((final_at-s.army.charge_at)/period)
    local first_at = final_at-intervals*period
    if intervals < 0 or now < first_at then return end
    local pack = math.floor((now-first_at)/period)+1
    if state.pack ~= pack then state.pack,state.issued = pack,{} end
    for slot=1,pack_size do
        if count >= capacity then break end
        if not state.issued[slot] and queue_carrier(s,state,now,pack,slot,pack==intervals+1) then
            state.issued[slot] = true
            count = count+1
        end
    end
end

-- The gate's Bomb Rats: n more to send, one every gap seconds.
function M.add_wave(s, n, gap)
    s.helms_bomb_quota = (s.helms_bomb_quota or 0)+n
    s.helms_bomb_gap = gap
end

-- Bomb Rats of the gate waves still to come or on their way.
function M.wave_left(s)
    local state = s and s.bomb_rats
    local count = s and s.helms_bomb_quota or 0
    if state then
        for _ in pairs(state.pending) do count = count+1 end
        for _ in pairs(state.live) do count = count+1 end
    end
    return count
end

-- Retire a cancelled delivery after the director finishes registering its engine data and spawn events.
function M.configure(owner, movement, retire_unit)
    mod, approach, retire = owner, movement, retire_unit
    mod:hook_safe("ConflictDirector", "_post_spawn_unit", function(director, unit, go_id, breed, pos, category, animation, data)
        local world = data and data.helms_cancelled_carrier_world
        if world then
            data.helms_cancelled_carrier_world = nil
            retire(world, director, unit, BLACKBOARDS[unit], "deactivate_area")
        end
    end)
end

return M
