local M = {}
local placements, siege, visit, owner

-- When each group of supplies is put out. Nothing is taken away again (the user, 2026-11-21: "equieptmnets and ammop
-- boxes should change for each event players that dont take equipement and then event changes shouldnt
-- dissaepear"): the ammunition crates by the wall, over the gate and in the keep used to be deleted 186, 99 and 710
-- seconds after their event, and the crate in the upper room 1095 seconds after the wall fell. The Great Hall's
-- own supplies and the upper room's crate used to wait for 659 seconds after the wall fell, whatever the party was
-- doing; they are now put out the moment the party is sent back to the Great Hall (or at that time, if sooner).
local windows = {
    initial             = {"entry", 0},
    ammo_wall           = {"entry", 0},
    ammo_gate           = {"entry", 0},
    ammo_delayed_remove = {"entry", 0},
    lever               = {"lever", 5},
    hall                = {"hall", 0},
    hall_ammo           = {"hall", 0},
    charge              = {"charge", 0},
    gandalf             = {"gandalf", 129},
    -- The barrels on the gate's parapet steps: there from the start, renewed when taken (`respawn` on the row) and
    -- removed for good the moment the timber gate falls.
    gate_barrels        = {"entry", 0, "gate", 0},
    -- Healing draughts on the porch outside the Great Hall doors, put out when the gate gives way because it was held
    -- for its full time (siege_breaches.lua, GATE_DEADLINE), not when the enemy breaks it. A row with `party` = n is
    -- put out only for a party of at least n heroes (bots counted), so each hero has one.
    gate_reward         = {"gate_held", 0},
    -- Rows only Endless puts out (siege_endless.lua SUPPLY); in Classic and Siege Challenge they never open.
    endless             = {"endless_only", 0},
}
local keep_stages = {hall_retreat=true, hall_defense=true, upper_retreat=true, upper_defense=true, horn=true,
    returning=true, hall_horn=true, boss_ready=true, boss_fighting=true, boss_defeated=true}

-- Healing is scarcer on the two hardest settings (the user's ask of 2026-11-21: "on higher difficulties - less
-- healing and more time"). A row of the layout marked scarce = "legend" is left out from Legend up, one marked
-- scarce = "cataclysm" on Cataclysm only. A row marked only = "legend" is there from Legend up alone, only =
-- "cataclysm" on Cataclysm alone (the courtyard platform's pouches, 2026-11-22). To change what a setting gets, edit
-- the marks in siege_supply_layout.lua.
local scarcity = {hardest = 1, cataclysm = 2, cataclysm_2 = 2, cataclysm_3 = 2}
local cut_from = {legend = 1, cataclysm = 2}
local challenge_stock = {
    explosive_barrel = {
        [583863] = true, west_ramp_barrel_1 = true, gate_barrels_west = true,
        gate_barrels_east = true, [1289055] = true, [1073948] = true,
    },
    frag_grenade_t1 = {[308546] = true, [597246] = true, [1813718] = true, upper_bench_bomb_1 = true},
    fire_grenade_t1 = {[372887] = true, [755958] = true, [1270629] = true, [1189859] = true},
}

-- Apply the host's siege supply selection and the native difficulty's pickup restrictions.
local function withheld(row)
    local stock = siege.helms_challenge and challenge_stock[row.pickup]
    if stock and not stock[row.id] then return true end
    if not row.scarce and not row.only then return false end
    local difficulty = Managers.state.difficulty
    local name = difficulty and difficulty.get_difficulty and difficulty:get_difficulty()
    local level = scarcity[name] or 0
    if row.only and level < cut_from[row.only] then return true end
    return row.scarce ~= nil and level >= cut_from[row.scarce]
end

-- Bind the Workshop Hammer IDs to the authoritative siege visit and retain their consumption across a reload.
function M.install(mod)
    owner = mod
    placements = mod:dofile("scripts/mods/the_last_stronghold/siege_supply_layout")
    siege = mod:persistent_table("helms_siege_visit")
    visit = mod:persistent_table("helms_workshop_supply_visit")
end

-- Timestamp original touch events on the frame on which the siege accepts them.
local function update_events(now)
    local army = siege.army
    local events = visit.events
    events.blast = siege.wall_at
    events.gate = siege.gate_at
    events.gate_held = siege.helms_gate_held
    if not events.hall and (keep_stages[siege.fort_stage] or events.blast and now >= events.blast+659) then
        events.hall = now
    end
    if army then
        events.lever = army.started
        if siege.helms_gate_event_triggered then events.fallback = events.fallback or now end
        if army.killed.StartChargeEvent then events.charge = events.charge or now end
        if army.killed.gandalf_event then events.gandalf = events.gandalf or now end
    end
end

-- How many heroes the party has, bots included.
local function party_size()
    local n = 0
    local players = Managers.player and Managers.player:human_and_bot_players()
    for _ in pairs(players or {}) do n = n + 1 end
    return n
end

-- Populate open supply caches in small batches using the game's normal replicated mission pickup objects.
function M.update()
    local network = Managers.state.network
    local spawner = Managers.state.unit_spawner
    if not network or not network.is_server or not spawner or not spawner.game_session
            or not siege.world or spawner.world ~= siege.world or not network:in_game_session() then return end
    local now = Managers.time:time("game")
    if visit.world ~= siege.world then
        visit.world, visit.events, visit.items, visit.next_scan = siege.world, {entry=now}, {}, now
    end
    visit.renew = visit.renew or {}
    update_events(now)
    if now < visit.next_scan then return end
    local system = Managers.state.entity:system("pickup_system")
    if not system or not system._taken then return end
    visit.next_scan = now + .25
    local spawned = 0
    -- Endless: only the arena's own sets, each from the round that unlocks it; at every third round whatever of them was
    -- used is put back (siege_endless.lua). The difficulty's own cuts still apply.
    if siege.helms_endless then
        local tiers, restock = 0, 0
        if owner.helms_endless_supply_state then tiers, restock = owner.helms_endless_supply_state() end
        if visit.endless_restock ~= restock then
            visit.endless_restock = restock
            for id, item in pairs(visit.items) do
                if item and not Unit.alive(item) then visit.items[id] = nil end
            end
        end
        for _, row in ipairs(placements) do
            local tier = owner.helms_endless_supply_tier and owner.helms_endless_supply_tier(row.id)
            if tier and tier <= tiers and visit.items[row.id] == nil then
                if withheld(row) or row.party and party_size() < row.party then
                    visit.items[row.id] = false
                else
                    local p = row.position
                    local unit = system:spawn_pickup(row.pickup, Vector3(p[1], p[2], p[3]),
                        Quaternion(Vector3.up(), math.rad(row.yaw)), false, "guaranteed")
                    if unit then
                        visit.items[row.id] = unit
                        spawned = spawned + 1
                        if spawned == 8 then
                            visit.next_scan = now
                            return
                        end
                    end
                end
            end
        end
        return
    end
    for _, row in ipairs(placements) do
        local window = windows[row.group]
        local opens = visit.events[window[1]]
        local closes = window[3] and visit.events[window[3]]
        local item = visit.items[row.id]
        -- A renewable supply that is gone (picked up, or a barrel blown up) comes back after its delay.
        if row.respawn and not siege.helms_challenge and item and not Unit.alive(item) then
            visit.renew[row.id] = visit.renew[row.id] or now + row.respawn
            if now >= visit.renew[row.id] then
                visit.renew[row.id], visit.items[row.id], item = nil, nil, nil
            end
        end
        if closes and now >= closes + window[4] then
            if item and Unit.alive(item) then system:_delete_pickup(item) end
            visit.items[row.id] = false
        elseif item == nil and withheld(row) then
            visit.items[row.id] = false
        elseif item == nil and opens and now >= opens + window[2] and row.party and party_size() < row.party then
            visit.items[row.id] = false
        elseif item == nil and opens and now >= opens + window[2] then
            local p = row.position
            local unit = system:spawn_pickup(row.pickup, Vector3(p[1], p[2], p[3]),
                Quaternion(Vector3.up(), math.rad(row.yaw)), false, "guaranteed")
            if unit then
                visit.items[row.id] = unit
                spawned = spawned + 1
                if spawned == 8 then
                    visit.next_scan = now
                    return
                end
            end
        end
    end
end

-- Retire any surviving world pickups on a live exit and discard the visit's original Hammer IDs.
function M.reset()
    if not visit or not visit.world then return end
    local network = Managers.state.network
    local spawner = Managers.state.unit_spawner
    if network and network.is_server and spawner and spawner.world == visit.world
            and spawner.game_session and network:in_game_session() then
        local system = Managers.state.entity:system("pickup_system")
        if system then
            for _, unit in pairs(visit.items) do
                if unit and Unit.alive(unit) then system:_delete_pickup(unit) end
            end
        end
    end
    table.clear(visit)
end

return M
