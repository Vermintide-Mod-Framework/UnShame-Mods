local Effects = {}
local resource = "levels/the_last_stronghold/units/balrog_boss"
local size = 1.5
-- The Balrog's own effects, built from the game's flame, ember and smoke layers with short lives and real upward
-- speed, so fire stays on him at rest and streams into a fading trail when he moves.
local resources = {
    large = "fx/lotr/balrog_fire_large",
    small = "fx/lotr/balrog_fire_small",
    smoke = "fx/lotr/balrog_smoke",
}
local light_units = {
    big = "units/lights/flickering_light_fire_big_calm",
    small = "units/lights/flickering_light_fire_small_intense",
}
local sockets = {
    {"small", {{"j_head", 0.56093, 0.04297, -0.00223, 1.0000000}}}, -- mane_front
    {"large", {{"j_head", 0.53238, 0.28624, -0.00120, 1.0000000}}}, -- mane_mid
    {"small", {{"j_spine1", 0.66547, 0.46433, -0.08257, 1.0000000}}}, -- mane_back
    {"large", {{"j_spine", 0.71058, 0.28401, -0.00305, 0.1145740}, {"j_spine1", 0.29041, 0.42338, -0.00305, 0.7806445}, {"balrog_wing_r_root", 0.11803, -0.28435, 0.10061, 0.0521510}, {"balrog_wing_l_root", -0.11602, -0.27922, 0.09800, 0.0526305}}}, -- upper_back
    {"small", {{"j_hips", -0.06978, 0.36741, -0.03998, 0.7186651}, {"j_spine", -0.29601, 0.42606, -0.03998, 0.2136826}, {"j_spine1", -0.69624, 0.17858, -0.03998, 0.0276952}, {"j_leftupleg", -0.24569, -0.30089, 0.23065, 0.0399571}}}, -- spinal_vents
    {"smoke", {{"j_head", 0.54684, 0.26168, -0.00120, 1.0000000}}}, -- mane_smoke
    {"smoke", {{"j_spine1", 0.57166, 0.47839, -0.00303, 1.0000000}}}, -- spine_smoke
    {"small", {{"balrog_tail_01", -0.03584, 0.55549, 0.14740, 0.9100000}, {"balrog_tail_02", -0.01441, -0.37801, 0.17227, 0.0900000}}}, -- tail_base
    {"small", {{"balrog_tail_02", -0.02983, 1.33603, 0.17533, 0.0433333}, {"balrog_tail_03", 0.03217, 0.41340, 0.07960, 0.9566666}}}, -- tail_mid
    {"small", {{"balrog_tail_04", 0.00391, 0.52332, -0.01157, 1.0000000}}}, -- tail_tip
    {"small", {{"j_head", -0.27676, 0.37600, 0.70656, 0.1040809}, {"j_rightshoulder", -0.61595, -0.08996, -0.02694, 0.3247338}, {"j_rightarm", -0.14959, -0.15454, -0.11940, 0.5027604}, {"j_rightforearm", 0.26687, 0.47265, -0.14371, 0.0684249}}}, -- r_shoulder
    {"large", {{"j_spine1", 0.45283, 0.55548, 0.59729, 0.1461870}, {"j_rightshoulder", -0.54811, -0.53759, -0.11614, 0.0428610}, {"balrog_wing_r_root", 0.01168, 0.33337, -0.00591, 0.7514758}, {"balrog_wing_r_elbow", -0.25074, -0.30365, 0.26312, 0.0594761}}}, -- r_wing_root
    {"small", {{"j_spine1", 0.91107, 0.82553, 1.03593, 0.0023405}, {"balrog_wing_r_root", 0.02949, 0.98143, 0.22868, 0.2760397}, {"balrog_wing_r_elbow", 0.05515, 0.27839, 0.05581, 0.5455273}, {"balrog_wing_r_tip", 0.07560, 0.09276, -0.28391, 0.1760925}}}, -- r_wing_elbow
    {"smoke", {{"j_spine1", 0.93483, 0.84131, 1.08060, 0.0020739}, {"balrog_wing_r_root", 0.02484, 1.03414, 0.23150, 0.2397409}, {"balrog_wing_r_elbow", 0.07984, 0.31441, 0.02578, 0.5340206}, {"balrog_wing_r_tip", 0.09392, 0.10571, -0.23589, 0.2241646}}}, -- r_wing_smoke
    {"small", {{"balrog_wing_r_elbow", 0.22004, 0.49776, -0.62045, 0.0021152}, {"balrog_wing_r_tip", 0.12721, 0.60882, 0.22957, 0.9978848}}}, -- r_wing_outer
    {"small", {{"balrog_wing_r_tip", 0.21217, 1.30919, 0.25469, 1.0000000}}}, -- r_wing_edge
    {"smoke", {{"j_head", -0.27676, 0.37600, 0.70656, 0.1040809}, {"j_rightshoulder", -0.61595, -0.08996, -0.02694, 0.3247338}, {"j_rightarm", -0.14959, -0.15454, -0.11940, 0.5027604}, {"j_rightforearm", 0.26687, 0.47265, -0.14371, 0.0684249}}}, -- r_shoulder_smoke
    {"small", {{"j_head", -0.26893, 0.39311, -0.68618, 0.1177498}, {"j_leftshoulder", 0.59692, 0.10486, 0.03162, 0.3394569}, {"j_leftarm", 0.12749, 0.16282, 0.11240, 0.4837346}, {"j_leftforearm", -0.28236, -0.49106, 0.13849, 0.0590587}}}, -- l_shoulder
    {"large", {{"j_spine1", 0.45990, 0.56381, -0.61091, 0.1341158}, {"j_leftshoulder", 0.56212, 0.53974, 0.12255, 0.0415211}, {"balrog_wing_l_root", -0.01356, 0.35072, -0.00509, 0.7560152}, {"balrog_wing_l_elbow", 0.23991, -0.29246, 0.25521, 0.0683478}}}, -- l_wing_root
    {"small", {{"j_spine1", 0.90690, 0.83435, -1.04985, 0.0023887}, {"balrog_wing_l_root", -0.03386, 0.99487, 0.21924, 0.2582933}, {"balrog_wing_l_elbow", -0.06867, 0.27891, 0.04553, 0.5515501}, {"balrog_wing_l_tip", -0.08738, 0.10316, -0.27743, 0.1877679}}}, -- l_wing_elbow
    {"smoke", {{"j_spine1", 0.96286, 0.84271, -1.06611, 0.0018490}, {"balrog_wing_l_root", -0.02554, 1.03329, 0.26307, 0.2365275}, {"balrog_wing_l_elbow", -0.07102, 0.33774, 0.04516, 0.5538365}, {"balrog_wing_l_tip", -0.08713, 0.07696, -0.22470, 0.2077871}}}, -- l_wing_smoke
    {"small", {{"balrog_wing_l_root", 0.28471, 1.58089, -0.03386, 0.0015292}, {"balrog_wing_l_elbow", -0.21388, 0.50834, -0.61421, 0.0026610}, {"balrog_wing_l_tip", -0.12161, 0.59778, 0.23555, 0.9958097}}}, -- l_wing_outer
    {"small", {{"balrog_wing_l_tip", -0.20897, 1.30787, 0.26281, 1.0000000}}}, -- l_wing_edge
    {"smoke", {{"j_head", -0.26893, 0.39311, -0.68618, 0.1177498}, {"j_leftshoulder", 0.59692, 0.10486, 0.03162, 0.3394569}, {"j_leftarm", 0.12749, 0.16282, 0.11240, 0.4837346}, {"j_leftforearm", -0.28236, -0.49106, 0.13849, 0.0590587}}}, -- l_shoulder_smoke
    {"small", {{"balrog_wing_r_root", -0.36463, 1.17062, 0.77914, 0.1489345}, {"balrog_wing_r_elbow", -0.30461, 0.88206, 0.03937, 0.5445548}, {"balrog_wing_r_tip", -0.30798, -0.20902, 0.22197, 0.3065107}}}, -- r_wing_hook
    {"small", {{"balrog_wing_l_root", 0.34448, 1.13566, 0.79447, 0.1658119}, {"balrog_wing_l_elbow", 0.31245, 0.86836, 0.07955, 0.5763668}, {"balrog_wing_l_tip", 0.30908, -0.23915, 0.19108, 0.2578212}}}, -- l_wing_hook
}
local lights = {
    {"big", 1.10, 13.0, 1.25, {{"j_spine", 0.71058, 0.28401, -0.00305, 0.1145740}, {"j_spine1", 0.29041, 0.42338, -0.00305, 0.7806445}, {"balrog_wing_r_root", 0.11803, -0.28435, 0.10061, 0.0521510}, {"balrog_wing_l_root", -0.11602, -0.27922, 0.09800, 0.0526305}}}, -- back
    {"small", 0.20, 7.5, 0.90, {{"j_head", 0.56093, 0.04297, -0.00223, 1.0000000}}}, -- face
}
local active = {}

-- Resolve the socket from the current animated and scaled bone transform.
local function position(state, weights)
    local point = Vector3(0, 0, 0)
    for _, b in ipairs(weights) do
        local pose = Unit.world_pose(state.visual, state.nodes[b[1]])
        point = point + Matrix4x4.transform(pose, Vector3(b[2], b[3], b[4])) * b[5]
    end
    return point
end

-- Start one emitter upright in world space at its socket; its particles stay where they are born.
local function ignite(state, index)
    local spec = sockets[index]
    local name = resources[spec[1]]
    if not state.available[name] then return end
    local effect = World.create_particles(state.world, name, position(state, spec[2]), Quaternion.identity())
    assert(effect, "Could not create Balrog emitter "..tostring(index))
    state.ids[index] = effect
end

-- Carry real firelight with him: one wide light over the back and a smaller one at the face.
local function kindle(state, index)
    local spec = lights[index]
    local name = light_units[spec[1]]
    if not state.available[name] then return end
    local point = position(state, spec[5]) + Vector3(0, 0, spec[2])
    local unit = World.spawn_unit(state.world, name, point, Quaternion.identity())
    assert(unit, "Could not create Balrog light "..tostring(index))
    state.lights[index] = unit
    if Unit.num_lights(unit) > 0 then
        local light = Unit.light(unit, 0)
        if Unit.has_data(unit, "flicker_config") then
            Light.set_flicker_type(light, Unit.get_data(unit, "flicker_config"))
        end
        Light.set_casts_shadows(light, false)
        Light.set_falloff_end(light, spec[3])
        Light.set_intensity(light, Light.intensity(light) * spec[4])
    end
end

-- Destroy owned emitters and lights and restore the render unit's original size before its world is released.
function Effects.detach(state)
    if not state or active[state.visual] ~= state then return end
    active[state.visual] = nil
    for _, id in pairs(state.ids) do
        if World.are_particles_playing(state.world, id) then World.destroy_particles(state.world, id) end
    end
    for _, unit in pairs(state.lights) do
        if Unit.alive(unit) then World.destroy_unit(state.world, unit) end
    end
    state.ids, state.lights = {}, {}
    if Unit.alive(state.visual) then
        local old = state.old_scale
        Unit.set_local_scale(state.visual, 0, Vector3(old[1], old[2], old[3]))
        World.update_unit(state.world, state.visual)
    end
end

-- Scale one independent Balrog render hierarchy and attach its surface effects on the current peer.
function Effects.attach(world, visual)
    if not Unit.alive(visual) or not Unit.is_a(visual, resource) then
        return nil, "Expected the custom Balrog render unit"
    end
    if active[visual] then return active[visual] end
    local scale = Unit.local_scale(visual, 0)
    local state = {world=world, visual=visual, ids={}, lights={}, nodes={}, available={}, check_in=0,
        old_scale={scale.x, scale.y, scale.z}}
    -- A missing effect or light leaves that part dark; the Balrog himself still appears.
    for _, name in pairs(resources) do state.available[name] = Application.can_get("particles", name) end
    for _, name in pairs(light_units) do state.available[name] = Application.can_get("unit", name) end
    for _, table_ in ipairs({sockets, lights}) do
        for _, spec in ipairs(table_) do
            for _, b in ipairs(spec[#spec]) do
                if not state.nodes[b[1]] then
                    if not Unit.has_node(visual, b[1]) then return nil, "Missing Balrog bone "..b[1] end
                    state.nodes[b[1]] = Unit.node(visual, b[1])
                end
            end
        end
    end
    active[visual] = state
    local ok, reason = pcall(function()
        Unit.set_local_scale(visual, 0, Vector3(size, size, size))
        World.update_unit(world, visual)
        for i=1,#sockets do ignite(state, i) end
        for i=1,#lights do kindle(state, i) end
    end)
    if not ok then
        Effects.detach(state)
        return nil, reason
    end
    return state
end

-- Keep every emitter and light on the animated surface and restart any emitter that has finished.
function Effects.update(state, dt)
    if not state or active[state.visual] ~= state then return false end
    if not Unit.alive(state.visual) then
        Effects.detach(state)
        return false
    end
    state.check_in = state.check_in - dt
    if state.check_in <= 0 then
        for i=1,#sockets do
            local id = state.ids[i]
            if state.available[resources[sockets[i][1]]] and not (id and World.are_particles_playing(state.world, id)) then
                local ok, reason = pcall(ignite, state, i)
                if not ok then
                    Effects.detach(state)
                    return false, reason
                end
            end
        end
        state.check_in = .5
    end
    for i, id in pairs(state.ids) do
        if World.are_particles_playing(state.world, id) then
            World.move_particles(state.world, id, position(state, sockets[i][2]), Quaternion.identity())
        end
    end
    for i, unit in pairs(state.lights) do
        if Unit.alive(unit) then
            local spec = lights[i]
            Unit.set_local_position(unit, 0, position(state, spec[5]) + Vector3(0, 0, spec[2]))
            World.update_unit(state.world, unit)
        end
    end
    return true
end

-- Release all Balrog visuals owned by a departing world while its particle API is still available.
function Effects.release_world(world)
    for _,state in pairs(active) do
        if state.world == world then Effects.detach(state) end
    end
end

return Effects
