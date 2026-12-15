local Door = {}
local UNITS = "levels/the_last_stronghold/units/helms_deep_"
local HINGE_Y = -2445.5 * .0254
local COLLIDER = "levels/the_last_stronghold/units/siege_ready_door"
local STOCK_BANK = "wwise/level_sound_share"
local BREAK_EVENT = "lotr_sauron_door_impact"
local THUNDER_BANK = "wwise/event_thunder"
local THUNDER_EVENT = "Play_event_thunder_hit"
local SPLINTERS = "fx/hit_wood_hollow_slash"
local DUST = "fx/hit_dirt_blunt"
local LEAVES = {
    {name = "HallDoor1", hinge_x = -2456.5 * .0254, angle = math.pi / 2,
        delay=0, slam=.27, debris="Play_props_break_door_pieces_fall"},
    {name = "HallDoor2", hinge_x = -2551.02 * .0254, angle = -math.pi / 2,
        delay=.052, slam=.38, debris="Play_props_break_door_bars_fall"},
}
local world, mode, draw, collision, blocker, strike
local owned_banks = {}

-- Find the two authored leaf nodes on a single level unit before changing either door.
local function find_leaves(level_world, resource, prefix)
    for _, unit in ipairs(World.units_by_resource(level_world, UNITS .. resource)) do
        local first, second = prefix .. LEAVES[1].name, prefix .. LEAVES[2].name
        if Unit.alive(unit) and Unit.has_node(unit, first) and Unit.has_node(unit, second) then
            return {unit = unit, Unit.node(unit, first), Unit.node(unit, second)}
        end
    end
end

-- Rotate the two original leaves around their authored hinge pins.
local function set_pose(nodes, first, second)
    for i, leaf in ipairs(LEAVES) do
        local turns = i == 2 and second or first
        local pose = Matrix4x4.identity()
        if turns ~= 0 then
            local hinge = Vector3(leaf.hinge_x, HINGE_Y, 0)
            local rotation = Quaternion.axis_angle(Vector3.up(), leaf.angle * turns)
            pose = Matrix4x4.from_quaternion_position(rotation, hinge - Quaternion.rotate(rotation, hinge))
        end
        Unit.teleport_local_pose(nodes.unit, nodes[i], pose)
    end
    World.update_unit(world, nodes.unit)
end

-- A static actor placed in world space seals the doorway even when baked scene nodes retain their original physics pose.
local function close_threshold()
    if blocker and Unit.alive(blocker) then return true end
    if not Application.can_get("unit",COLLIDER) then return false end
    blocker = World.spawn_unit(world,COLLIDER,Vector3(-64.84,HINGE_Y,18.79),Quaternion.identity())
    if not blocker then return false end
    Unit.set_unit_visibility(blocker,false)
    return true
end

local function open_threshold()
    if blocker and Unit.alive(blocker) then World.destroy_unit(world,blocker) end
    blocker = nil
end

-- Restore the parked leaves on reload while their owning level is still active.
function Door.reset()
    if world and Managers.world and Managers.world:has_world("level_world") and Managers.world:world("level_world") == world then
        if mode and mode ~= "open" and draw and collision and Unit.alive(draw.unit) and Unit.alive(collision.unit) then
            set_pose(draw, 0)
            set_pose(collision, 0)
        end
        open_threshold()
    end
    for name in pairs(owned_banks) do Wwise.unload_bank(name) end
    owned_banks = {}
    world, mode, draw, collision, blocker, strike = nil, nil, nil, nil, nil, nil
end

-- Position the emitter at the wood and feed the hall's reverb before the first sound sample.
local function at_point(name, position)
    local audio = Managers.world:wwise_world(world)
    local source = WwiseWorld.make_auto_source(audio, position)
    local environment = Managers.state.entity:system("sound_environment_system")
    if environment and source and source ~= 0 then
        pcall(environment.set_source_environment,environment,source,position)
    end
    return WwiseWorld.trigger_event(audio,name,false,source and source ~= 0 and source or position)
end

-- Use the event's resident bank, acquiring its native fallback only if the first post fails.
local function play(event, position, stock)
    local owner = get_mod("the_last_stronghold")
    if not stock and not owner.helms_horn_bank_ready() then return end
    local ok,id = pcall(at_point,event,position)
    if stock and (not ok or not id or id == 0) and not owned_banks[stock]
            and Application.can_get("wwise_bank",stock) then
        local loaded,result = pcall(Wwise.load_bank,stock)
        if loaded and result ~= false then
            owned_banks[stock] = true
            ok,id = pcall(at_point,event,position)
        end
    end
    if ok and id and id ~= 0 then
        owner:info("Great Hall door sound %s playing ID %s at %.2f %.2f %.2f",event,tostring(id),position.x,position.y,position.z)
    else
        owner:warning("Great Hall door could not post %s: %s",event,tostring(id))
    end
end

-- Emit a finite retail splinter or dust effect at the threshold or at a leaf's stop.
local function debris(effect, x, y, z, size)
    if Application.can_get("particles",effect) then
        World.create_particles(world,effect,Vector3(x,y,z),Quaternion.identity(),Vector3(size,size,size))
    end
end

-- Measure each leaf's initial kick, impact at the jamb and damped rebound in game time.
local function turns_at(leaf, age)
    if age <= leaf.delay then return 1 end
    if age < leaf.slam then
        local t = (age-leaf.delay)/(leaf.slam-leaf.delay)
        return 1 + 1.06*(1-(1-t)^2)
    end
    local t = math.min(1,(age-leaf.slam)/.43)
    return 2 + .06*(1-t)^2*math.cos(2.5*math.pi*t)
end

-- Play each live contact once while the two visible leaves strike different jambs.
local function swing_inward(now)
    local age = math.max(0,now-strike.at)
    set_pose(draw,turns_at(LEAVES[1],age),turns_at(LEAVES[2],age))
    if strike.main then
        strike.main = nil
        local position = Vector3(-63.60,HINGE_Y-.08,20.45)
        play(BREAK_EVENT,position)
        play(THUNDER_EVENT,position,THUNDER_BANK)
        debris(SPLINTERS,-63.60,HINGE_Y-.12,20.49,2.35)
        debris(SPLINTERS,-63.59,HINGE_Y-.14,21.32,1.5)
        debris(DUST,-63.60,HINGE_Y-.17,19.05,1.55)
    end
    for i,leaf in ipairs(LEAVES) do
        if strike[i] and age >= leaf.slam then
            strike[i] = nil
            local x,y = leaf.hinge_x,HINGE_Y-1.08
            play(leaf.debris,Vector3(x,y,19.77),STOCK_BANK)
            debris(SPLINTERS,x,y,20.09,1.35)
            debris(DUST,x,y,19.08,1.05)
        end
    end
    if age >= LEAVES[2].slam+.43 then strike = nil end
end

-- Keep the original doorway, its player blocker and the host navigation in the same siege stage.
function Door.set_closed(level_world, shut, breached, impact, impact_age)
    if world ~= level_world then
        Door.reset()
        world = level_world
    end
    if not world then return false end
    local destination = breached and "broken" or (shut and "closed" or "open")
    if mode == destination then
        if strike then swing_inward(Managers.time:time("game")) end
        return not shut or close_threshold()
    end
    if breached and impact and not strike then
        local age = math.max(0,impact_age or 0)
        strike = {at=Managers.time:time("game")-age,main=age<.20,
            age<LEAVES[1].slam,age<LEAVES[2].slam}
    elseif not breached then
        strike = nil
    end
    if not draw or not Unit.alive(draw.unit) then draw = find_leaves(world, "architecture", "hd_") end
    if not collision or not Unit.alive(collision.unit) then collision = find_leaves(world, "collision", "col_") end
    if not draw or not collision then
        if strike then strike.waiting = true end
        return false
    end
    if shut and not close_threshold() then return false end
    if not shut then open_threshold() end
    local turns = breached and 2 or (shut and 1 or 0)
    set_pose(collision, turns)
    if breached and strike then
        local now = Managers.time:time("game")
        if strike.waiting then
            local elapsed = now-strike.at
            strike.main = strike.main and elapsed<.20
            for i,leaf in ipairs(LEAVES) do strike[i] = strike[i] and elapsed<leaf.slam end
            strike.waiting = nil
        end
        swing_inward(now)
    else
        set_pose(draw, turns)
    end
    mode = destination
    return true
end

return Door
