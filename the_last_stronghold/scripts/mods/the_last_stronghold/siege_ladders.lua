local M = {}
local ladders = {
    {toe={.3264943,-20.2451897,-5.489635}, crest={.2263134,-22.1987247,0}},
    {toe={-10.0884495,-19.2038746,-5.697370}, crest={-10.2833138,-21.1720085,0}},
    {toe={-4.3901772,-19.8013344,-5.281150}, crest={-4.5817447,-21.7365227,0}},
    {toe={-16.9320164,-18.1762829,-4.902759}, crest={-17.232996,-20.0762196,0}},
    {toe={-7.5411825,-19.4795227,-5.438471}, crest={-7.7337494,-21.4244423,0}},
    {toe={-1.7214689,-20.0586548,-5.384273}, crest={-1.9137492,-22.0006809,0}},
    {toe={33.0108147,-19.5292263,-5.498452}, crest={33.2037506,-21.4778271,0}, approach_x=-1.2},
    {toe={35.7748718,-18.9126549,-5.4868979}, crest={36.0842934,-20.8465252,.012}},
    {toe={37.9249191,-18.5689983,-5.5063453}, crest={38.2342873,-20.5025253,.012}},
    {toe={40.0744247,-18.2218571,-5.5489502}, crest={40.3842926,-20.1585236,.012}},
}
local troll_ledge = {toe={34.2393112,-18.6099243,-5.6996026}, crest={34.7290840,-21.6709900,.012}}

-- Keep a separate ground queue for each infantry ladder and leave turning space for a waiting troll.
local function waiting_point(s,r,lane,ladder,place,breed,floor_check)
    local cache = lane.spots[breed]
    if not cache then cache = {}; lane.spots[breed] = cache end
    if cache[place] then return cache[place]:unbox() end
    local toe = ladder.toe
    local x = toe[1] + (ladder.approach_x or 0) + (place%2 == 1 and -.50 or .50)
    local y = toe[2] + 1.9 + math.floor((place-1)/2)*1.2
    if lane.troll then
        x = toe[1]
        y = toe[2] + 3.2*place
    end
    for _,offset in ipairs({0,.70,-.70,1.35,-1.35}) do
        local point = Vector3(x+offset,y,toe[3])
        local floor = floor_check(s.world,r.nav,point,breed,2.25,2.25,true)
        if floor then
            cache[place] = Vector3Box(floor)
            return floor
        end
    end
end

-- Bind a fighter to a ladder until its entry clears, the fighter dies, or the attempt fails.
local function enqueue(r,unit,route,index)
    local lane = r.ladder_queues[index]
    if not lane then
        lane = {index=index,waiting={},spots={},troll=index=="troll"}
        r.ladder_queues[index] = lane
    end
    route.index,route.phase = index,"waiting"
    lane.waiting[#lane.waiting+1] = unit
    route.place = #lane.waiting
    return lane
end

-- Retry the nearest untried ladder, accounting for the number already waiting there.
local function alternate(r,route,p)
    if route.index == "troll" then return route.index end
    route.tried = route.tried or {}
    route.tried[route.index] = true
    local best,index
    for i,ladder in ipairs(ladders) do
        if not route.tried[i] then
            local toe = ladder.toe
            local distance = math.sqrt((p.x-toe[1])^2 + (p.y-toe[2])^2)
            local lane = r.ladder_queues[i]
            local cost = distance + (lane and #lane.waiting*.8 or 0)
            if not best or cost < best then best,index = cost,i end
        end
    end
    return index
end

-- Rebuild the live waiting order after a death, withdrawal, or admission, even between lane updates.
local function refresh_queue(r,lane,remove)
    local old_count,count=#lane.waiting,0
    for i=1,old_count do
        local unit=lane.waiting[i]
        local route=r.ladder_routes[unit]
        if route and route.index==lane.index and route.phase=="waiting" then
            if unit~=remove and HEALTH_ALIVE[unit] and Unit.alive(unit) and not r.crossing[unit] then
                count=count+1
                lane.waiting[count],route.place=unit,count
            else
                route.place=nil
                if unit~=remove then route.phase="failed" end
            end
        end
    end
    for i=count+1,old_count do lane.waiting[i]=nil end
end

-- Reserve the entrance for one nearby fighter while its native climb action starts.
local function admit(r,lane,route,unit,now)
    refresh_queue(r,lane,unit)
    lane.unit,lane.best,lane.committed_at,lane.deadline = unit,math.huge,now,now+8
    route.phase,route.place = "approach",nil
end

-- Check whether the retail movement action still owns the fighter on a ladder.
local function is_climbing(unit)
    local bb = BLACKBOARDS[unit]
    local nav = bb and bb.navigation_extension
    return bb and (bb.is_climbing or nav and nav.is_using_smart_object and nav:is_using_smart_object())
end

-- Relinquish an unreachable entrance so the next routing update can choose an untried ladder.
function M.retry(r,unit)
    local route = r.ladder_routes and r.ladder_routes[unit]
    if not route or route.phase == "climbing" then return end
    local lane = r.ladder_queues[route.index]
    if lane.unit == unit then lane.unit = nil end
    if route.phase=="waiting" then refresh_queue(r,lane,unit) end
    route.phase,route.place = "failed",nil
end

-- Release every ladder reference to a retired fighter before its route record disappears.
function M.forget(r,unit)
    local route=r.ladder_routes and r.ladder_routes[unit]
    if not route then return end
    local lane=r.ladder_queues[route.index]
    if lane.unit==unit then lane.unit=nil end
    if route.phase=="waiting" then refresh_queue(r,lane,unit) end
    r.ladder_routes[unit]=nil
end

-- Advance a queue once per routing update and admit a nearby fighter even if earlier ranks are still crossing the field.
local function advance(r,lane,toe,now)
    if lane.updated == now then return end
    lane.updated = now
    local owner = lane.unit
    if owner then
        local route = r.ladder_routes[owner]
        if not route or not HEALTH_ALIVE[owner] or not Unit.alive(owner) or r.crossing[owner] then
            lane.unit = nil
        else
            local p = Unit.world_position(owner,0)
            if is_climbing(owner) then
                route.phase = "climbing"
                if not lane.troll and p.z >= toe.z+1.8 and now >= lane.committed_at+.65 then lane.unit = nil end
            elseif (route.phase == "climbing" and p.z < -1) or now >= lane.deadline then
                route.phase,lane.unit = "failed",nil
            end
        end
    end
    local ready
    refresh_queue(r,lane)
    for _,unit in ipairs(lane.waiting) do
        if not lane.unit and not ready and Vector3.distance_squared(Unit.world_position(unit,0),toe) < 64 then
            ready = unit
        end
    end
    if ready then admit(r,lane,r.ladder_routes[ready],ready,now) end
end

-- Spread the infantry over the ladder links and reserve the bare stone ledge for the larger troll.
function M.goal(s,r,unit,ordinal,p,now,floor_check)
    if s.wall_at or s.helms_gate_assault_enabled then return end
    r.ladder_routes = r.ladder_routes or {}
    r.ladder_queues = r.ladder_queues or {}
    local route = r.ladder_routes[unit]
    local lane
    if route then
        lane = r.ladder_queues[route.index]
    else
        route = {}
        r.ladder_routes[unit] = route
        local index = BLACKBOARDS[unit].breed.name == "chaos_troll" and "troll" or (ordinal-1)%#ladders+1
        lane = enqueue(r,unit,route,index)
    end
    local ladder = lane.troll and troll_ledge or ladders[route.index]
    local toe = Vector3(unpack(ladder.toe))
    advance(r,lane,toe,now)
    if route.phase == "failed" or (route.phase == "climbing" and p.z < -1 and not is_climbing(unit)) then
        if lane.unit == unit then lane.unit = nil end
        local index = alternate(r,route,p)
        if not index then
            route.tried = {}
            index = alternate(r,route,p)
        end
        lane = enqueue(r,unit,route,index)
        ladder = lane.troll and troll_ledge or ladders[index]
        toe = Vector3(unpack(ladder.toe))
        advance(r,lane,toe,now)
    end
    local distance = Vector3.distance_squared(p,toe)
    if route.phase == "waiting" then
        if not lane.unit and distance < 64 then
            admit(r,lane,route,unit,now)
        else
            local point = waiting_point(s,r,lane,ladder,route.place,BLACKBOARDS[unit].breed,floor_check)
            if point then return point end
            M.retry(r,unit)
            return p
        end
    end
    if route.phase == "approach" then
        if distance+.25 < lane.best then lane.best,lane.deadline = distance,now+8 end
        if distance > 1.44 then return toe end
        route.phase,lane.committed_at,lane.deadline = "entry",now,now+8
    end
    return Vector3(unpack(ladder.crest))
end

return M
