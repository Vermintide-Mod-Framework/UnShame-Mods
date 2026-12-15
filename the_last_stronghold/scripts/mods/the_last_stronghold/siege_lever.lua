local Lever = {}
local RESOURCE = "levels/the_last_stronghold/units/siege_empire_lever"
local HINGE = 1
local PULL_DURATION = 0.25
local current_world, lever, pulled_at
local finished = false

-- Return the up-position grip on the wall facing the start passage.
function Lever.target()
    return Vector3(-71.35, -86.294, 20.44)
end

-- Release the local lever when its owning world is still the active level.
function Lever.reset()
    if lever and current_world and Managers.world and Managers.world:has_world("level_world")
            and Managers.world:world("level_world") == current_world and Unit.alive(lever) then
        World.destroy_unit(current_world, lever)
    end
    current_world, lever, pulled_at, finished = nil, nil, nil, false
end

-- Rotate the native hinge between the two limit angles measured in its original animation.
local function set_pull(fraction)
    local smooth = fraction * fraction * (3 - 2 * fraction)
    local angle = -math.pi / 4 + smooth * (math.pi / 4 + 0.78462)
    Unit.set_local_rotation(lever, HINGE, Quaternion.axis_angle(Vector3(0, 1, 0), angle))
    finished = fraction >= 1
end

-- Keep exactly one local lever in this level and update any active pull.
function Lever.ensure(world)
    if current_world ~= world then
        Lever.reset()
        current_world = world
    end
    if not world then return nil end
    if not lever or not Unit.alive(lever) then
        if not Application.can_get("unit", RESOURCE) then return nil end
        local rotation = Quaternion.axis_angle(Vector3.up(), -math.pi / 2)
        lever = World.spawn_unit(world, RESOURCE, Vector3(-71.35, -85.934, 20.18), rotation)
        if Unit.actor(lever, "c_interaction") then
            Unit.destroy_actor(lever, "c_interaction")
        end
        if finished then set_pull(1) end
    end
    if pulled_at and not finished then
        local elapsed = Managers.time:time("game") - pulled_at
        set_pull(math.max(0, math.min(1, elapsed / PULL_DURATION)))
    end
    return lever
end

-- Move the handle on the first pull or restore its down position immediately for a joining player.
function Lever.pull(world, instant)
    if not Lever.ensure(world) then return false end
    if instant then
        if not finished then set_pull(1) end
    elseif not pulled_at and not finished then
        pulled_at = Managers.time:time("game")
    end
    return true
end

return Lever
