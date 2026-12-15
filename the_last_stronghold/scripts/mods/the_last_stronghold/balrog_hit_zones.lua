local M = {}
local binding, installed
local targets = {
    hd_hit_j_head = "c_head",
    hd_hit_balrog_wing_l_root = "c_leftshoulder",
    hd_hit_balrog_wing_l_elbow = "c_leftarm",
    hd_hit_balrog_wing_l_tip = "c_leftforearm",
    hd_hit_balrog_wing_r_root = "c_rightshoulder",
    hd_hit_balrog_wing_r_elbow = "c_rightarm",
    hd_hit_balrog_wing_r_tip = "c_rightforearm",
    hd_hit_balrog_tail_01 = "c_hips",
    hd_hit_balrog_tail_02 = "c_hips",
    hd_hit_balrog_tail_03 = "c_hips",
    hd_hit_balrog_tail_04 = "c_hips",
    hd_hit_j_rightforearm = "c_rightforearm",
}
local filters = {
    filter_melee_sweep = true, filter_melee_sweep_no_player = true, filter_melee_push = true,
    filter_player_ray_projectile = true, filter_player_ray_projectile_no_player = true,
    filter_player_ray_projectile_dynamic_only = true, filter_player_ray_projectile_ai_only = true,
    filter_player_ray_projectile_hitbox_only = true, filter_ray_true_flight_ai_only = true,
    filter_ray_true_flight_hitbox_only = true,
    -- A bot fires only when its ray to the Minotaur meets nothing else first (BTBotShootAction._is_shot_obstructed).
    -- The visible body's shapes are a different unit, so a wing, the tail, a horn or the sword arm in the way read
    -- as another enemy blocking the shot: about one ray in five, one in four from the front
    -- (work/map-balrog-fairness/bot-sightlines.json). With these filters the shapes count as the Minotaur himself.
    filter_bot_ranged_line_of_sight = true, filter_bot_ranged_line_of_sight_no_allies = true,
    filter_bot_ranged_line_of_sight_no_enemies = true, filter_bot_ranged_line_of_sight_no_allies_no_enemies = true,
}

-- Retire query shapes on death or replacement while their original world still owns them.
function M.reset()
    local b = binding
    binding = nil
    local worlds = Managers.world
    if not b or not worlds or not worlds:has_world("level_world") or worlds:world("level_world") ~= b.world then return end
    if Unit.alive(b.visual) then
        for _, index in ipairs(b.proxies) do
            local actor = Unit.actor(b.visual, index)
            if actor then Actor.set_scene_query_enabled(actor, false) end
        end
    end
end

-- Resolve authored shape names to the stock actors used by this peer's networked Minotaur.
function M.bind(visual, owner)
    if binding and binding.visual == visual and binding.owner == owner then return end
    M.reset()
    local world = Unit.world(visual)
    local b = {visual=visual, owner=owner, world=world, physics=World.get_data(world, "physics_world") or World.physics_world(world),
        proxies={}, by_node={}, by_index={}}
    binding = b
    for name, target in pairs(targets) do
        local index = Unit.find_actor(visual, name)
        local destination = Unit.find_actor(owner, target)
        local proxy = index and Unit.actor(visual, index)
        if proxy then
            b.proxies[#b.proxies+1] = index
            if destination and Unit.actor(owner, destination) then
                b.by_index[index] = destination
                b.by_node[Actor.node(proxy)] = destination
                Actor.set_scene_query_enabled(proxy, true)
            else
                Actor.set_scene_query_enabled(proxy, false)
            end
        end
    end
end

-- Convert an exact registered contact actor; the impact's physical point, normal and distance stay intact.
local function owner_actor(b, actor)
    if actor and Actor.unit(actor) == b.visual then
        local index = b.by_node[Actor.node(actor)]
        if index then return Unit.actor(b.owner, index) end
    end
end

-- Restrict query normalization to active weapon filters in this encounter's own physics world.
local function weapon_query(world, ...)
    local b = binding
    if not b or b.physics ~= world or not HEALTH_ALIVE[b.owner] then return end
    for i = 1, select("#", ...) do
        local option = select(i, ...)
        if type(option) == "string" and filters[option] then return b end
    end
end

-- Replace the actor field before weapon code chooses its first target, priority zone or cleave recipient.
local function normalize(b, field, ...)
    local rows, count = ...
    if rows then
        for i = 1, type(count) == "number" and count or #rows do
            if field then
                local row = rows[i]
                local replacement = owner_actor(b, row[field])
                if replacement then row[field] = replacement end
            else
                local replacement = owner_actor(b, rows[i])
                if replacement then rows[i] = replacement end
            end
        end
    end
    return ...
end

-- A closest ray returns multiple scalar values; preserve the engine's original miss and result arity.
local function closest(b, ...)
    local hit, point, distance, normal, actor = ...
    local replacement = owner_actor(b, actor)
    if replacement then return hit, point, distance, normal, replacement, select(6, ...) end
    return ...
end

-- Install the weapon contact adapters on each peer; the stock game still selects damage, cleave and RPCs.
function M.install(mod)
    if installed == mod then return end
    installed = mod
    mod:hook("ActionUtils", "redirect_shield_hit", function(original, unit, actor)
        local b = binding
        if b and unit == b.visual and HEALTH_ALIVE[b.owner] then
            local replacement = owner_actor(b, actor)
            if replacement then return b.owner, replacement end
        end
        return original(unit, actor)
    end)
    mod:hook("PlayerProjectileUnitExtension", "handle_impacts", function(original, self, impacts, n, ...)
        local b = binding
        if b and HEALTH_ALIVE[b.owner] then
            local layout = ProjectileImpactDataIndex
            for offset = 0, n - layout.STRIDE, layout.STRIDE do
                if impacts[offset+layout.UNIT] == b.visual then
                    local destination = b.by_index[impacts[offset+layout.ACTOR_INDEX]]
                    if destination and Unit.actor(b.owner, destination) then
                        impacts[offset+layout.UNIT] = b.owner
                        impacts[offset+layout.ACTOR_INDEX] = destination
                    end
                end
            end
        end
        return original(self, impacts, n, ...)
    end)
    mod:hook(PhysicsWorld, "immediate_raycast", function(original, world, position, direction, ...)
        local b = weapon_query(world, ...)
        if not b then return original(world, position, direction, ...) end
        local first, second = ...
        if first == "all" or second == "all" then
            return normalize(b, 4, original(world, position, direction, ...))
        elseif first == "closest" or second == "closest" then
            return closest(b, original(world, position, direction, ...))
        end
        return original(world, position, direction, ...)
    end)
    for name, field in pairs({immediate_raycast_actors=4, linear_sphere_sweep="actor", immediate_overlap=false}) do
        mod:hook(PhysicsWorld, name, function(original, world, ...)
            local b = weapon_query(world, ...)
            if not b then return original(world, ...) end
            return normalize(b, field, original(world, ...))
        end)
    end
    mod:hook(PhysicsWorld, "overlap", function(original, world, callback, ...)
        local b = weapon_query(world, ...)
        if not b then return original(world, callback, ...) end
        return original(world, function(rows, ...)
            if binding == b and HEALTH_ALIVE[b.owner] then normalize(b, false, rows) end
            return callback(rows, ...)
        end, ...)
    end)
end

return M
