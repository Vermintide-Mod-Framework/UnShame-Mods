local Appearance = {}
local native = "units/beings/enemies/beastmen_minotaur/chr_beastmen_minotaur"
local resource = "levels/the_last_stronghold/units/balrog_boss"
local motion, hit_zones, visit, marked, retry_at, owner

-- Conceal native weapons with the gameplay body, including loose pieces during its death animation.
local function show_inventory(unit, show)
    local inventory = ScriptUnit.has_extension(unit, "ai_inventory_system")
    if not inventory then return end
    local dropped = inventory.dropped_items or {}
    for i, item in ipairs(inventory.inventory_item_units or {}) do
        if Unit.alive(item) and (not show or (not dropped[i] and inventory.hidden_item_index ~= i)) then
            Unit.set_unit_visibility(item, show)
        end
    end
    for _, item in pairs(dropped) do
        if type(item) == "table" then
            for _, piece in pairs(item) do
                if Unit.alive(piece) then Unit.set_unit_visibility(piece, show) end
            end
        elseif Unit.alive(item) then
            Unit.set_unit_visibility(item, show)
        end
    end
end

-- Release the visual and its stock particles while their owning level world still exists.
function Appearance.reset()
    local v = visit
    visit, marked, retry_at = nil, nil, nil
    if not v then return end
    hit_zones.reset()
    local worlds = Managers.world
    if not worlds or not worlds:has_world("level_world") or worlds:world("level_world") ~= v.world then
        return
    end
    if v.fx then v.effects.detach(v.fx) end
    if Unit.alive(v.body) then World.destroy_unit(v.world, v.body) end
    if v.hidden and Unit.alive(v.unit) then
        Unit.set_unit_visibility(v.unit, true)
        show_inventory(v.unit, true)
    end
end

-- Cache the two exact skeletons and reserve one new visual per local or replicated encounter actor.
local function attach(world, unit)
    if not Application.can_get("unit", resource) then return false end
    local v = {world=world, unit=unit, source={}, target={}, appendages={},
        effects=dofile("scripts/mods/the_last_stronghold/balrog_effects")}
    visit = v
    v.body = World.spawn_unit(world, resource, Unit.world_pose(unit, 0))
    if not v.body then return false end
    for i, name in ipairs(motion.native) do
        if not Unit.has_node(unit, name) or not Unit.has_node(v.body, name) then return false end
        v.source[i], v.target[i] = Unit.node(unit, name), Unit.node(v.body, name)
    end
    for i, name in ipairs(motion.appendages) do
        if not Unit.has_node(v.body, name) then return false end
        v.appendages[i] = Unit.node(v.body, name)
    end
    hit_zones.bind(v.body, unit)
    return true
end

-- Convert one packed engine-order quaternion from the approved 30 Hz wing and tail performance.
local function orientation(frame, joint)
    local first = (joint-1)*16+1
    local function component(offset)
        local start = first+offset
        local n = tonumber(frame:sub(start, start+3), 16)
        return (n < 32768 and n or n-65536) / 32767
    end
    return Quaternion.normalize(Quaternion.from_elements(component(0),component(4),component(8),component(12)))
end

-- Select the matching full-body layer's authored appendages, including held poses and native rate changes.
local function performance(v, now, roar)
    if not HEALTH_ALIVE[v.unit] then
        v.death = v.death or now
        return "collapse", now-v.death
    end
    if roar and roar >= 0 and roar < 3 then return "roar", roar*motion.clips.roar.seconds/3 end
    if Unit.has_animation_state_machine(v.unit) then
        local state = Unit.animation_get_state(v.unit)
        local t, length = Unit.animation_layer_info(v.unit, 0)
        if t and length and length > 0 then
            local clip = motion.states[state]
            if clip and (clip == "charge_loop" or math.abs(motion.clips[clip].seconds-length)<.09) then
                return clip, math.max(0,t/length)*motion.clips[clip].seconds
            end
            for _, name in ipairs({"idle","walk","combat_advance","attack_left","attack_right","attack_combo",
                                    "headbutt","charge_start","charge_impact","charge_loop"}) do
                if math.abs(motion.clips[name].seconds-length)<.015 then
                    return name, math.max(0,t/length)*motion.clips[name].seconds
                end
            end
        end
    end
    return "idle", now % motion.clips.idle.seconds
end

-- Copy each local animation transform while keeping the scaled visual's root planted at the native actor's feet.
local function pose(v, now, roar)
    Unit.set_local_position(v.body, 0, Unit.world_position(v.unit, 0))
    Unit.set_local_rotation(v.body, 0, Unit.world_rotation(v.unit, 0))
    for i=1,#v.source do
        local a,b,c = Script.temp_count()
        Unit.set_local_pose(v.body, v.target[i], Unit.local_pose(v.unit, v.source[i]))
        Script.set_temp_count(a,b,c)
    end
    local name, time = performance(v, now, roar)
    local clip = motion.clips[name]
    local position = math.min(time, clip.seconds)*30
    local first = math.min(math.floor(position)+1,#clip.frames)
    local frame, next_frame = clip.frames[first], clip.frames[math.min(first+1,#clip.frames)]
    local dt = v.time and math.max(0,now-v.time) or 0
    if v.last and v.last ~= name and dt <= .25 then v.blend_end = now+.12 end
    local blend = v.blend_end and math.min(1,dt/math.max(.000001,v.blend_end-now+dt)) or 1
    if blend >= 1 or dt > .25 then blend, v.blend_end = 1, nil end
    for i, node in ipairs(v.appendages) do
        local a,b,c = Script.temp_count()
        local rotation = Quaternion.lerp(orientation(frame,i),orientation(next_frame,i),position-math.floor(position))
        if blend < 1 then rotation = Quaternion.lerp(Unit.local_rotation(v.body,node),rotation,blend) end
        Unit.set_local_rotation(v.body,node,Quaternion.normalize(rotation))
        Script.set_temp_count(a,b,c)
    end
    v.time, v.last = now, name
    World.update_unit(v.world,v.body)
    return dt
end

-- Present only the network-identified boss and leave its native body visible until the replacement is ready.
function Appearance.update(world, unit, now, roar)
    if visit and (visit.world ~= world or visit.unit ~= unit or not Unit.alive(visit.body)) then Appearance.reset() end
    if not world or not Unit.alive(unit) or not Unit.is_a(unit,native) then
        if visit or marked then Appearance.reset() end
        return false
    end
    if marked ~= unit then retry_at = nil end
    marked = unit
    if retry_at and now < retry_at then return false end
    if not visit and not attach(world,unit) then
        Appearance.reset()
        marked, retry_at = unit, now+1
        return false
    end
    local v = visit
    if not HEALTH_ALIVE[unit] and not v.collision_retired then
        hit_zones.reset()
        v.collision_retired = true
    end
    local dt = pose(v,now,roar)
    if not v.fx then
        local state = v.effects.attach(world,v.body)
        if not state then
            Appearance.reset()
            marked, retry_at = unit, now+1
            return false
        end
        v.fx = state
        Unit.set_unit_visibility(unit,false)
        v.hidden = true
    elseif not v.effects.update(v.fx,dt) then
        Appearance.reset()
        marked, retry_at = unit, now+1
        return false
    end
    show_inventory(unit,false)
    return true
end

-- Load the authored tracks and label only the identified Balrog's health bar.
function Appearance.install(mod)
    if owner == mod then return end
    owner = mod
    motion = mod:dofile("scripts/mods/the_last_stronghold/balrog_motion")
    hit_zones = mod:dofile("scripts/mods/the_last_stronghold/balrog_hit_zones")
    hit_zones.install(mod)
    function mod.helms_balrog_title(ui,boss)
        if boss.unit == marked and marked then
            local widget = ui._widgets_by_name[boss.widget_name]
            if widget then widget.content.title_text = "BALROG" end
        end
    end
end

return Appearance
