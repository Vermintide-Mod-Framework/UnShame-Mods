local M = {}
local assign_route, supported_floor, spawn_target
local gunner = "skaven_ratling_gunner"
local globadier = "skaven_poison_wind_globadier"
local packmaster = "skaven_pack_master"
local leech = "chaos_corruptor_sorcerer"
local field = {breeds={gunner,globadier}, lanes={13,3,1,4,2}}
local wall = {breeds={packmaster,globadier,gunner}, lanes={9,11,10,12,3,1,4,2,13}}
local keep = {breeds={leech,gunner,packmaster,globadier}, lanes={5,9,7,11,6,10,12,1,3,2,4,13,14,15}}
local intervals = {75,65,54,46,38}
local limits = {1,1,2,3,3}
-- Cataclysm while the gate is fought over (see `cata` in siege_army.lua): specials in half the time, up to
-- `limit` at once, and `pairs` of each breed instead of one.
local hard = {haste=.5, limit=5, pairs=2}
local gate_stages = {gate_defense=true, gate_breached=true}
local function pressed(s)
    if not gate_stages[s.fort_stage] then return false end
    local difficulty = Managers.state.difficulty
    local name = difficulty and difficulty.get_difficulty and difficulty:get_difficulty()
    return type(name) == "string" and name:find("cataclysm",1,true) ~= nil
end

-- Give exterior specials the same approach as the army while their native brains control their attacks.
function M.install(route, floor_check, clearance_check)
    assign_route, supported_floor, spawn_target = route, floor_check, clearance_check
end

-- Keep unique breeds and reserve one shared disabler slot across live units and delayed native spawns.
local function occupied(director,name,allowed)
    return (director:count_units_by_breed(name) or 0) + (director.num_queued_spawn_by_breed[name] or 0) >= (allowed or 1)
end

local function select_breed(director,phase,sequence,allowed)
    for offset=0,#phase.breeds-1 do
        local index = (sequence+offset)%#phase.breeds+1
        local name = phase.breeds[index]
        local partner = name == packmaster and leech or name == leech and packmaster
        if not occupied(director,name,allowed) and (not partner or not occupied(director,partner)) then
            return name,index
        end
    end
end

-- Register with native special pacing and let the breed's own perception and attack tree take over.
local function on_spawn(s,a,director)
    return function(unit,breed,data)
        a.pending[data.helms_id] = nil
        if not breed.special or not Unit.alive(unit) then return end
        director._alive_specials[#director._alive_specials+1] = unit
        if s.army ~= a or not a.active or Managers.state.conflict ~= director then return end
        a.counts[breed.name] = (a.counts[breed.name] or 0)+1
        a.spawned = a.spawned+1
        local side = Managers.state.side:get_side_from_name("heroes")
        if side and HEALTH_ALIVE[unit] then
            assign_route(s,unit,data.helms_lane,a.spawned)
            local target = spawn_target(side.PLAYER_AND_BOT_UNITS,Unit.world_position(unit,0),0)
            if target then AiUtils.aggro_unit_of_enemy(unit,target) end
        end
    end
end

-- Project an enabled map entry onto walkable floor and keep the closest defender at least sixteen metres away.
local function entry(world,director,heroes,point,breed)
    local origin = Vector3(point[1],point[2],point[3])
    local pos = supported_floor(world,director.nav_world,origin,breed,1.75,1.75,point[2] > 18)
    if not pos then return end
    local _,target = spawn_target(heroes,pos,16)
    if target then
        return pos,Quaternion.look(Vector3(target.x-pos.x,target.y-pos.y,0.001))
    end
end

-- Rotate through the active Workshop emitters for the current breach state.
local function enqueue(s,a,director,heroes,layout,phase,state,breed)
    for offset=0,#phase.lanes-1 do
        local index = (state.lane+offset)%#phase.lanes+1
        local lane = phase.lanes[index]
        if a.enabled[lane] then
            local pos,rot = entry(s.world,director,heroes,layout.lanes[lane],breed)
            if pos then
                local data = {ignore_breed_limits=true,ignore_event_counter=true,helms_lane=lane,
                    far_off_despawn_immunity=true,helms_spawn_clearance=16,
                    side_id=director.default_enemy_side_id,spawned_func=on_spawn(s,a,director)}
                local id = director:spawn_queued_unit(breed,Vector3Box(pos),QuaternionBox(rot),"event",nil,nil,data)
                if not id then return false end
                data.helms_id = id
                a.pending[id] = true
                state.lane = index
                return true
            end
        end
    end
end

-- Field the scripted opening ambush together, each special at its designated field emitter, outside the paced
-- rotation and its per-difficulty limit. Nothing is queued until every breed is loaded and every place is clear.
function M.ambush(s,a,director,heroes,layout,rank,now,orders)
    if not a.active then return false end
    local loader = director.enemy_package_loader
    for _,order in ipairs(orders) do
        local name = order[1]
        if not loader:is_breed_processed(name) and not loader:request_breed(name,true,"event") then return false end
        if not loader:is_breed_loaded_on_all_peers(name) then return false end
    end
    local taken,places = {},{}
    for index,order in ipairs(orders) do
        for choice=2,#order do
            local lane = order[choice]
            if not taken[lane] then
                local pos,rot = entry(s.world,director,heroes,layout.lanes[lane],Breeds[order[1]])
                if pos then
                    taken[lane],places[index] = true,{lane,Vector3Box(pos),QuaternionBox(rot)}
                    break
                end
            end
        end
        if not places[index] then return false end
    end
    for index,order in ipairs(orders) do
        local place = places[index]
        local data = {ignore_breed_limits=true,ignore_event_counter=true,helms_lane=place[1],
            far_off_despawn_immunity=true,helms_spawn_clearance=16,helms_opening_ambush=true,
            side_id=director.default_enemy_side_id,spawned_func=on_spawn(s,a,director)}
        local id = director:spawn_queued_unit(Breeds[order[1]],place[2],place[3],"event",nil,nil,data)
        if id then
            data.helms_id = id
            a.pending[id] = true
        end
    end
    local state = a.specials
    if not state then
        state = {cursor=0, lane=0}
        a.specials = state
    end
    state.due = now + intervals[rank] / layout.reinforcement_rate
    return true
end

-- The host's simulation clock schedules a single special at a time, after the first Troll's opening beat.
function M.update(s,a,director,heroes,layout,rank,now,room)
    if not a.charge_at or not a.active or room < 1 then return 0 end
    local state = a.specials
    if not state then
        state = {due=math.max(a.started+90,a.charge_at+30), cursor=0, lane=0}
        a.specials = state
    end
    if now < state.due then return 0 end
    state.due = now+3
    local active = director:alive_specials_count()
    for i=director.first_spawn_index,director.first_spawn_index+director.spawn_queue_size-1 do
        if director.spawn_queue[i][1].special then active = active+1 end
    end
    local press = pressed(s)
    local phase = s.gate_at and keep or s.wall_at and wall or field
    -- More Players 2's level (siege_army.lua BTMP): more at once, as many of a kind as that takes, and sooner.
    local limit, allowed, pace = press and hard.limit or limits[rank], press and hard.pairs or 1, press and hard.haste or 1
    local boost = s.helms_btmp
    if boost then
        limit = math.max(limit, boost.specials)
        allowed = math.max(allowed, math.ceil(limit / #phase.breeds))
        pace = math.min(pace, 1 / boost.haste)
    end
    if active >= limit then return 0 end
    if state.phase ~= phase then state.phase,state.cursor,state.lane = phase,0,0 end
    local name,index = select_breed(director,phase,state.cursor,allowed)
    if not name then return 0 end
    local loader = director.enemy_package_loader
    if not loader:is_breed_processed(name) and not loader:request_breed(name,true,"event") then return 0 end
    if not loader:is_breed_loaded_on_all_peers(name) then return 0 end
    if not enqueue(s,a,director,heroes,layout,phase,state,Breeds[name]) then return 0 end
    state.cursor,state.due = index,now + intervals[rank] * pace / layout.reinforcement_rate
    return 1
end

return M

