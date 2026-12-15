-- Endless mode (the user's friend, 2026-11-29: "people just want an endless mode ... think town meeting or
-- schluesselschloss ... its a survival mode you last rounds against random enemies and every 3 or 4 rounds you're
-- given supplies and it just gets harder and harder with more points the director gets to spend"). The host picks an
-- arena in Mod Options (Siege mode): the outer wall, the front gate, or the Great Hall with the upper floor (the user:
-- "the great hall and upper floor should be combined into one arena"). The party pulls the lever as in Classic and then
-- fights rounds there until every player is down; the game's own rule ends the mission.
--
--   rounds     each round the director gets more points to spend (round_points) on ordinary fighters, elites and
--              specials; the round ends when everything it sent is dead, then a short break
--   bosses     every fifth round is a boss round. Its monster points buy from the pool below; the Balrog and Sauron are
--              in it like any other monster, at the price of two (the user: "saruon and the balrog should be treated as
--              like a rat ogre/troll/stormfiend/spawn/minotaur"; the friend: "make them cost a bit more director points
--              like as much as two monsters")
--   supplies   the arena starts with almost nothing; after rounds 3, 6, 9 and 12 another set of its supplies is put
--              out, and from then on every third round puts back whatever was used (the friend: "you start with
--              basically nothing and every 3 rounds unlock more supplies until about wave 12 where the last of it
--              spawns")
--   boundary   a ring of fire at each way out of the arena; enemies walk through it, players cannot (the user: "just
--              block it off with a ring of fire where eneimies can pass through but players cant"). A hero who still
--              ends up outside (a jump off the wall, a career skill's leap) is put back where they last stood inside.
--   board      a leaderboard of runs (the user: "names of the group diffuctly and round and enimies killed adn total
--              deaths"), kept by each player's game and shared with everyone they play with.
local M = {}
local mod, current, api
local module_path = "scripts/mods/the_last_stronghold/"

local PREP, FIGHT, BREAK, OVER = 0, 1, 2, 3

-- ===================================================================================================================
-- Dials. Difficulty tier: 1 Recruit, 2 Veteran, 3 Champion, 4 Legend, 5 any Cataclysm.
-- ===================================================================================================================
local PREP_SECONDS, BREAK_SECONDS, SUPPLY_BREAK_SECONDS = 20, 15, 25
-- Points the director spends in round r: base + growth * (r - 1) + bend * (r - 1)^2, times party_scale for a party
-- bigger than four (more-player mods).
local POINTS = {base = {30, 40, 50, 62, 80}, growth = {7, 9, 11, 13, 16}, bend = .35}
local function party_scale(heroes) return 1 + .08 * math.max(0, heroes - 4) end
-- More Players 2's level (siege_army.lua BTMP, s.helms_btmp, `boost` below): a round's points times its crowd; the specials'
-- share times its haste over its crowd, so that their number grows by its haste alone, as in Classic (never more than
-- BTMP_SPECIALS of the points the round would have without it); the elites' share times its elite (never more than
-- BTMP_ELITES), so they grow with the round as in Classic; at once: everything times crowd (never more than BTMP_MOST, as
-- siege_army.lua), elites times crowd and elite, specials at least its number, disablers a third of that; a boss round
-- has one monster more by its chance.
local BTMP_MOST, BTMP_SPECIALS, BTMP_ELITES = 250, .4, .6
-- What each enemy costs.
local COST = {
    skaven_clan_rat = 1, skaven_slave = 1, chaos_fanatic = 1, chaos_marauder = 1,
    skaven_storm_vermin = 5, skaven_storm_vermin_with_shield = 5, chaos_raider = 4, chaos_warrior = 10,
    skaven_plague_monk = 4, chaos_berzerker = 4,
    special = 6, bomb = 3, shield = 5, climber = 1,
}
local TRASH = {"skaven_clan_rat", "chaos_fanatic", "skaven_slave", "chaos_marauder"}
-- Elites by weight; a Chaos Warrior from round `from` on.
local ELITES = {
    {"skaven_storm_vermin", 3}, {"skaven_storm_vermin_with_shield", 2}, {"skaven_plague_monk", 2},
    {"chaos_berzerker", 2}, {"chaos_raider", 2}, {"chaos_warrior", 1, from = 3},
}
-- The share of a round's points spent on elites: per_round * (r - 1) by tier, never more than cap.
local ELITE_SHARE = {per_round = {.03, .04, .05, .06, .07}, cap = {.25, .3, .35, .4, .45}}
-- Specials: none in round 1, then share = first + per_round * r of the points (at most cap), COST.special each. While
-- the outer wall or the gate stands only the ranged ones come (the others could not reach a defender on the walls).
local SPECIAL_SHARE = {first = .04, per_round = .01, cap = .16}
local SPECIALS_RANGED = {"skaven_ratling_gunner", "skaven_poison_wind_globadier"}
local SPECIALS_ALL = {"skaven_ratling_gunner", "skaven_poison_wind_globadier", "skaven_pack_master",
    "skaven_gutter_runner", "skaven_warpfire_thrower", "chaos_corruptor_sorcerer", "chaos_vortex_sorcerer"}
local DISABLERS = {skaven_pack_master = true, skaven_gutter_runner = true, chaos_corruptor_sorcerer = true}
-- At once: specials (plus one every fifth round), disablers among them, elites, and everything (pending included).
local SPECIALS_ALIVE, DISABLERS_ALIVE = {2, 2, 3, 4, 5}, {1, 2, 2, 2, 3}
local ELITES_ALIVE = {8, 10, 14, 18, 24}
local ALIVE_CAP = {40, 50, 60, 75, 90}
local SEND_PER_TICK = 3
-- The front gate while it stands: shares of the points for Bomb Rats and for the shield Stormvermin that strike the
-- doors; the ordinary fighters are climbers for the nest ladders, the elites shields.
local GATE_SHARE = {bomb = .3, shield = .15}
local BOMB_GAP = {3.3, 2.8, 2.3, 1.8, 1.1}
-- Boss rounds: every BOSS_EVERY-th. Monster points for the k-th boss round: k + BOSS_EXTRA[tier], at most BOSS_MOST.
local BOSS_EVERY, BOSS_EXTRA, BOSS_MOST = 5, {0, 0, 1, 1, 1}, 4
local BOSS_FIRST, BOSS_GAP = 6, 15     -- seconds into the round the first monster comes, and between monsters
local BOSSES = {
    {breed = "skaven_rat_ogre", cost = 1, name = "Rat Ogre"},
    {breed = "chaos_troll", cost = 1, name = "Chaos Troll"},
    {breed = "skaven_stormfiend", cost = 1, name = "Stormfiend"},
    {breed = "chaos_spawn", cost = 1, name = "Chaos Spawn"},
    {breed = "beastmen_minotaur", cost = 1, name = "Minotaur"},
    {breed = "beastmen_minotaur", cost = 2, name = "Balrog", balrog = true},
    {breed = "chaos_exalted_champion_warcamp", cost = 2, name = "Sauron", sauron = true},
}
-- Supplies: a set is put out after every SUPPLY_EVERY-th round, SUPPLY_TIERS sets in all.
local SUPPLY_EVERY, SUPPLY_TIERS = 3, 4
-- A round's last few enemies: once nothing is left to send, at most `few` remain and the party has made no kill for
-- `quiet` seconds, those more than `far` metres from every hero are taken off; after `quiet` more, all but monsters.
local STRAGGLERS = {few = 4, quiet = 40, far = 20}
-- The outer wall falls as this round begins.
local WALL_ROUND = 4

-- ===================================================================================================================
-- The arenas.
-- ===================================================================================================================
local function within(p, b) return p.x >= b[1] and p.y >= b[2] and p.z >= b[3] and p.x <= b[4] and p.y <= b[5] and p.z <= b[6] end
-- The gate, its towers and court, the road up to the Great Hall's porch and the porch, and the way to the cliff passage up
-- to its seals. The ramp and the field are outside; so is the passage, sealed and burning.
local HALLWAY = {-46.5, -44.6, 18, -39.5, -35.5, 26}
-- While the timber gate stands, the ground in front of it (between its leaves at y -9.32 and the fire at y -7) is
-- outside: a hero who drops there off the walk over the doors cannot walk back in, and was left there (a friend's game,
-- 2026-11-30: "found a spot that softlocks and cant go back in once outside"). Once it has fallen, the arena runs to
-- the fire.
local GATE_LEAVES, GATE_FIRE = -9.6, -7.2
local function gate_side(p, open)
    if within(p, HALLWAY) then return true end
    if p.x < -92 or p.x > -43.8 or p.y < -66 or p.z < 3 then return false end
    if p.y > -6.0 then return false end
    return p.y <= (open and GATE_FIRE or GATE_LEAVES) or p.z >= 13
end
-- The armory, the Great Hall with its porch and terrace and the upper floor; the passage east from the upper floor to the Horn Tower
-- (walking mesh: x -49 to -35, y -58 to -55.5, 27.8 to 31.5 m up) and the tower's stair to the top.
-- From the armory behind the hall, where the party starts (walking mesh to y -111.5; the user, 2026-11-30: "going where
-- you first spawn pushes you back even though you are at the stage"; it used to end at y -106).
-- Indoors only (the user's friend, 2026-11-30: "the great hall should just be the great hall and upper floors, no
-- bleeding into each other"): the hall up to its doorway's fire (blocks from y -62.1 to -61.1), and the upper floor,
-- which reaches out over the porch to y -45 (27.84 m up).
local HALL = {-86, -113, 16, -44, -61.1, 26.5}
local UPPER = {-86, -71, 25.5, -44, -44.5, 34}
local HORN_PASSAGE = {-50, -59, 26.5, -34, -54.5, 33}
-- Above the walk round the horn (71.93) is no floor an enemy can reach: on the horn itself or the parapets a hero
-- stood out of every blow. Up there longer than PERCH_WAIT seconds (a jump is shorter) counts as outside.
local HORN_WALK, PERCH_WAIT = 71.93, 2
local function castle(p)
    if within(p, HALL) or within(p, UPPER) or within(p, HORN_PASSAGE) then return true end
    if p.z < 26.5 or p.z > 80 or (p.x + 30.8)^2 + (p.y + 56.9)^2 >= 7.5^2 then return false end
    if p.z > HORN_WALK + .75 then return false, PERCH_WAIT end
    return true
end
local ARENAS = {
    wall = {
        label = "Outer wall", section = "courtyard",
        -- Behind the Deeping Wall and on its walk; the field side is outside. The towers that stand out from the wall
        -- (above -1.5 m) count; after the breach so does its mouth, up to the fire.
        inside = function(p, s)
            if p.x < -33.5 or p.x > 62 or p.z < -9 or p.y < -112 then return false end
            -- The breach's fire stands across its mouth (blocks from y -21.75 to -20.75): nothing in front of it counts.
            if p.y <= -21.5 then return true end
            return p.z >= -1.5 and p.y <= -14
        end,
        home = {{1, -81, 2.81}, {3, -81, 2.78}, {1, -83, 2.81}, {3, -83, 2.64}},
    },
    gate = {
        label = "Front gate", stage = "gate_defense", broken = "gate_breached", section = "porch",
        inside = function(p, s) return gate_side(p, s and s.gate_at ~= nil) end,
        home = {{-62.2, -19.2, 7.32}, {-64.6, -19.2, 7.32}, {-62.2, -21.4, 7.32}, {-64.6, -21.4, 7.32},
            {-63.4, -17.0, 7.32}, {-60.8, -20.3, 7.32}},
    },
    keep = {
        -- Indoors: the armory, the Great Hall up to the fire in its doorway, the upper floor, the passage to the Horn Tower
        -- and the tower (siege_sequence.lua opens the Horn Room's door for this arena). The gate and its court are the
        -- gate arena's.
        label = "Great Hall and upper floor", stage = "upper_defense", section = "hall", doors = "horn",
        inside = castle,
        home = {{-64.6, -79.0, 18.8}, {-62.6, -79.0, 18.8}, {-64.6, -77.0, 18.8}, {-62.6, -77.0, 18.8}},
    },
}
M.arenas = ARENAS

-- The fire at each way out: {x, y, floor z} for each one-metre block of the curtain (the game's invisible block that
-- stops players only), three blocks high; flames stand on every other one. `breach` = only once the wall has fallen.
local FIRE = {
    wall = {
        {breach = true, blocks = {{8.5, -21.25, -5.74}, {9.5, -21.25, -6.05}, {10.5, -21.25, -6.40}, {11.5, -21.25, -6.54},
            {12.5, -21.25, -6.80}, {13.5, -21.25, -6.89}, {14.5, -21.25, -6.79}, {15.5, -21.25, -6.67},
            {16.5, -21.25, -6.00}, {17.5, -21.25, -5.39}, {18.5, -21.25, -5.35}}},
    },
    gate = {
        {blocks = {{-66.0, -7.0, 7.31}, {-65.0, -7.0, 7.31}, {-64.0, -7.0, 7.31}, {-63.0, -7.0, 7.31},
            {-62.0, -7.0, 7.31}, {-61.2, -7.0, 7.31}}},
    },
    -- In the Great Hall's doorway (walking mesh: x -64.5 to -63 between the door's frame, floor 18.85), a block either
    -- side reaching into the frame so nobody slips round it.
    keep = {
        {blocks = {{-65.0, -61.6, 18.85}, {-64.0, -61.6, 18.85}, {-63.0, -61.6, 18.85}, {-62.0, -61.6, 18.85}}},
    },
}
local FIRE_BLOCK = "units/whitebox/whitebox_cube_1x1_invis_mover_blocker"
local FIRE_LEVELS = 3
local FIRE_FLAME, FIRE_GROUND, FIRE_SMOKE = "fx/environment_fire_1m", "fx/environment_fire_1m", "fx/environment_smoke_rising_02"
local FIRE_SOUND = "Play_props_lamp_oil_fire"

-- Each arena's supplies, by the set that puts them out (0: there from the start). Rows of siege_supply_layout.lua; the
-- difficulty's own cuts (scarce, only) still apply.
local SUPPLY = {
    wall = {
        [0] = {"wall_walk_bag_west", "wall_walk_bag_middle", "wall_walk_bag_east"},
        {"well_bag_east", "well_bag_north", "well_bag_west", "602378", "endless_wall_kit_1", "597246", "372887"},
        {"355230", "cata_pouch_355230_1", "cata_pouch_355230_2", "cata_pouch_355230_3", "1421286", "endless_wall_kit_2",
            "755958", "755986", "597250", "559295"},
        {"2720113", "1421288", "endless_wall_kit_3", "1244499", "597296", "597298", "597194", "597196", "1395865",
            "courtyard_platform_ammo", "courtyard_platform_bag_1", "courtyard_platform_bag_2", "courtyard_platform_bag_3",
            "courtyard_platform_bag_4"},
        {"1244508", "2192899", "597198", "597200", "372889", "372891", "758669", "597260", "597302", "1461127", "1062811",
            "584488", "759113", "759117"},
    },
    gate = {
        [0] = {"gate_bag_west", "gate_bag_east"},
        {"1712901", "1175451", "1270629", "624923"},
        {"344320", "cata_pouch_344320_1", "cata_pouch_344320_2", "cata_pouch_344320_3", "1649480", "723468", "1178482",
            "gate_barrels_west", "gate_barrels_east"},
        {"2300620", "1189949", "673029", "689177", "689181", "1412881", "1268806"},
        {"689237", "689261", "355249", "cata_pouch_355249_1", "cata_pouch_355249_2", "cata_pouch_355249_3", "584368",
            "584380", "715608", "1008028", "676962"},
    },
    keep = {
        [0] = {},
        {"556249", "1242741", "308546", "308627"},
        {"1254414", "1611028", "1242743", "314939", "308629", "1006395", "1006431", "1035110"},
        {"788342", "1611032", "1640116", "300021", "2566470", "cata_pouch_2566470_1", "cata_pouch_2566470_2",
            "cata_pouch_2566470_3", "upper_bench_bomb_1", "upper_bench_bomb_2", "1251146", "1251148", "1189859", "2045305",
            "1406996", "hay_room_barrel_1", "hay_room_barrel_2", "1289079"},
        {"armory_speed_potion", "armory_draught_1", "armory_draught_2", "armory_medical_supplies_1",
            "armory_medical_supplies_2", "1616754", "1616758", "1616766", "1620855", "1620861",
            "308631", "308633", "1407310", "1407314", "1863135", "2041706", "2759673", "2759677", "1407422", "2258089",
            "2297257", "2709142", "1073948", "1289055", "2829569", "1006419", "1006423"},
    },
}
local supply_tier = {}
for arena, sets in pairs(SUPPLY) do
    supply_tier[arena] = {}
    for tier = 0, SUPPLY_TIERS do
        for _, id in ipairs(sets[tier] or {}) do supply_tier[arena][id] = tier end
    end
end
M.supply = SUPPLY

local DIFFICULTY_NAMES = {normal = "Recruit", hard = "Veteran", harder = "Champion", hardest = "Legend",
    cataclysm = "Cataclysm", cataclysm_2 = "Cataclysm 2", cataclysm_3 = "Cataclysm 3"}
local DIFFICULTY_ORDER = {"cataclysm_3", "cataclysm_2", "cataclysm", "hardest", "harder", "hard", "normal"}
local BOARD_KEEP, BOARD_SHARE = 10, 5

-- ===================================================================================================================
-- Small helpers.
-- ===================================================================================================================
local function game_time() return Managers.time:time("game") end

local function difficulty_name()
    local difficulty = Managers.state.difficulty
    return difficulty and difficulty.get_difficulty and difficulty:get_difficulty() or "normal"
end

local function tier()
    local name = difficulty_name()
    if type(name) == "string" and name:find("cataclysm", 1, true) then return 5 end
    local difficulty = Managers.state.difficulty
    local rank = difficulty and difficulty.get_difficulty_rank and difficulty:get_difficulty_rank() or 4
    return math.max(1, math.min(4, rank - 1))
end
M.tier = tier

local function hero_count()
    local n = 0
    for _ in pairs(Managers.player:human_and_bot_players()) do n = n + 1 end
    return math.max(1, n)
end

function M.round_points(r, t, heroes, boost)
    local k = r - 1
    return math.floor((POINTS.base[t] + POINTS.growth[t] * k + POINTS.bend * k * k) * party_scale(heroes or 4)
        * (boost and boost.crowd or 1) + .5)
end

function M.monster_points(r, t)
    if r % BOSS_EVERY ~= 0 then return 0 end
    return math.min(BOSS_MOST, r / BOSS_EVERY + BOSS_EXTRA[t])
end

local function share(per, r, cap) return math.min(cap, per * math.max(0, r - 1)) end

local function pick_weighted(list, r, random)
    local total = 0
    for _, row in ipairs(list) do if not row.from or r >= row.from then total = total + row[2] end end
    local roll = random() * total
    for _, row in ipairs(list) do
        if not row.from or r >= row.from then
            roll = roll - row[2]
            if roll <= 0 then return row[1] end
        end
    end
    return list[1][1]
end

-- Spread the kinds of a round through it: each entry goes at its own even spacing, so the elites and specials are
-- not all at the start or the end.
local function interleave(groups)
    local placed = {}
    for _, group in ipairs(groups) do
        local n = #group
        for i, entry in ipairs(group) do placed[#placed + 1] = {key = (i - .5) / n, entry = entry} end
    end
    table.sort(placed, function(a, b) return a.key < b.key end)
    local out = {}
    for i, item in ipairs(placed) do out[i] = item.entry end
    return out
end

-- The round's shopping list. `phase` is "walls" while the outer wall stands (wall arena), "gate" while the timber gate
-- stands (gate arena), "open" otherwise. Plain tables, so the replays can check it.
function M.build_plan(r, t, phase, heroes, random, boost)
    random = random or math.random
    local points = M.round_points(r, t, heroes, boost)
    local left = points
    local elites, specials, trash, gate = {}, {}, {}, {}
    local haste, elite, crowd = boost and boost.haste or 1, boost and boost.elite or 1, boost and boost.crowd or 1
    if r > 1 then
        local special_share = math.min(SPECIAL_SHARE.cap * haste, BTMP_SPECIALS,
            (SPECIAL_SHARE.first + SPECIAL_SHARE.per_round * r) * haste) / crowd
        local n = math.floor(points * special_share / COST.special)
        local pool = phase == "open" and SPECIALS_ALL or SPECIALS_RANGED
        for i = 1, n do
            specials[i] = {kind = "special", breed = pool[math.floor(random() * #pool) + 1]}
            left = left - COST.special
        end
    end
    if phase == "gate" then
        local bombs = math.max(2, math.floor(points * GATE_SHARE.bomb / COST.bomb))
        local shields = math.max(1, math.floor(points * GATE_SHARE.shield / COST.shield))
        for _ = 1, bombs do gate[#gate + 1] = {kind = "bomb"} end
        for _ = 1, shields do gate[#gate + 1] = {kind = "shield"} end
        left = left - bombs * COST.bomb - shields * COST.shield
        for i = 1, math.max(0, left) do trash[i] = {kind = "climber"} end
    else
        local budget = points * share(ELITE_SHARE.per_round[t] * elite, r, math.min(BTMP_ELITES, ELITE_SHARE.cap[t] * elite))
        while budget >= 4 do
            local name = pick_weighted(ELITES, r, random)
            elites[#elites + 1] = {kind = "elite", breed = name}
            budget, left = budget - COST[name], left - COST[name]
        end
        for i = 1, math.max(0, left) do trash[i] = {kind = "trash", breed = TRASH[(i - 1) % #TRASH + 1]} end
    end
    return interleave({trash, elites, specials, gate}), points
end

-- Buy the boss round's monsters: affordable picks at random, no two of the same in a row, one Balrog and one Sauron at
-- most (each has a single costume).
function M.pick_bosses(points, last, random)
    random = random or math.random
    local picked, used = {}, {}
    local guard = 0
    while points > 0 and guard < 20 do
        guard = guard + 1
        local options = {}
        for _, boss in ipairs(BOSSES) do
            if boss.cost <= points and not used[boss.name] and boss.name ~= last then options[#options + 1] = boss end
        end
        if #options == 0 then
            for _, boss in ipairs(BOSSES) do
                if boss.cost <= points and not ((boss.balrog or boss.sauron) and used[boss.name]) then options[#options + 1] = boss end
            end
        end
        if #options == 0 then break end
        local boss = options[math.floor(random() * #options) + 1]
        picked[#picked + 1] = boss
        if boss.balrog or boss.sauron then used[boss.name] = true end
        points, last = points - boss.cost, boss.name
    end
    return picked
end

-- ===================================================================================================================
-- HUD text and the message line, on every peer.
-- ===================================================================================================================
local function echo_all(text)
    mod:echo("%s", text)
    mod:network_send("helms_endless_note", "others", current() and current().epoch or "", text)
end

-- One line for the HUD: from the host's own round on the host, from its last report on a guest.
function M.hud_text(s)
    local v = s and (s.endless or s.endless_view)
    if not v then return end
    local arena = ARENAS[v.arena]
    local head = "Endless: " .. (arena and arena.label or "?")
    local now = game_time()
    local tail
    if v.phase == PREP then
        tail = string.format("Round 1 begins in %d s", math.max(0, math.ceil((v.next_at or now) - now)))
    elseif v.phase == BREAK then
        tail = string.format("Round %d cleared   |   Round %d in %d s", v.round, v.round + 1,
            math.max(0, math.ceil((v.next_at or now) - now)))
    elseif v.phase == FIGHT then
        tail = string.format("Round %d   |   %d enemies left", v.round, v.remaining or 0)
        if v.boss_text and v.boss_text ~= "" then tail = tail .. "   |   " .. v.boss_text end
    else
        tail = string.format("The party fell on round %d", v.round)
    end
    return string.format("%s   |   %s   |   Kills %d   |   Deaths %d", head, tail, v.kills or 0, v.deaths or 0)
end

-- ===================================================================================================================
-- The leaderboard, on every peer: kept in this player's own mod settings, shared with the party.
-- ===================================================================================================================
local function read_board()
    local board = mod:get("endless_board")
    if type(board) ~= "table" or type(board.entries) ~= "table" then board = {entries = {}} end
    return board
end

local function valid_entry(e)
    return type(e) == "table" and type(e.id) == "string" and #e.id <= 80 and ARENAS[e.arena] ~= nil
        and DIFFICULTY_NAMES[e.difficulty] ~= nil and type(e.round) == "number" and e.round >= 0 and e.round < 10000
        and type(e.kills) == "number" and e.kills >= 0 and type(e.deaths) == "number" and e.deaths >= 0
        and type(e.names) == "string" and #e.names <= 400 and type(e.date) == "string" and #e.date <= 20
end

local function better(a, b)
    if a.round ~= b.round then return a.round > b.round end
    if a.kills ~= b.kills then return a.kills > b.kills end
    if a.deaths ~= b.deaths then return a.deaths < b.deaths end
    return a.id < b.id
end

-- The entries of one arena and difficulty, best first.
function M.board_list(board, arena, difficulty)
    local list = {}
    for _, e in ipairs(board.entries) do
        if e.arena == arena and e.difficulty == difficulty then list[#list + 1] = e end
    end
    table.sort(list, better)
    return list
end

-- Add entries not seen before and keep the best BOARD_KEEP of each arena and difficulty. Returns how many were new.
function M.board_merge(board, entries)
    local known, added = {}, 0
    for _, e in ipairs(board.entries) do known[e.id] = true end
    for _, e in ipairs(entries) do
        if valid_entry(e) and not known[e.id] then
            known[e.id] = true
            board.entries[#board.entries + 1] = {id = e.id, arena = e.arena, difficulty = e.difficulty,
                round = math.floor(e.round), kills = math.floor(e.kills), deaths = math.floor(e.deaths),
                names = e.names, date = e.date}
            added = added + 1
        end
    end
    if added > 0 then
        local keep = {}
        for arena in pairs(ARENAS) do
            for difficulty in pairs(DIFFICULTY_NAMES) do
                local list = M.board_list(board, arena, difficulty)
                for i = 1, math.min(BOARD_KEEP, #list) do keep[#keep + 1] = list[i] end
            end
        end
        board.entries = keep
    end
    return added
end

local function save_entries(entries)
    local board = read_board()
    local copy = {entries = {}}
    for i, e in ipairs(board.entries) do copy.entries[i] = e end
    if M.board_merge(copy, entries) > 0 then mod:set("endless_board", copy) end
end

local function send_entry(recipient, epoch, e)
    mod:network_send("helms_endless_board", recipient, epoch, e.id, e.arena, e.difficulty, e.round, e.kills, e.deaths,
        e.names, e.date)
end

local function board_line(i, e)
    return string.format("%d) Round %d, %d kills, %d deaths - %s (%s)", i, e.round, e.kills, e.deaths, e.names, e.date)
end

-- The chat command: the best runs of an arena on each difficulty that has any.
function M.board_command(choice)
    choice = type(choice) == "string" and choice:lower() or nil
    local s = current and current()
    local arena = (choice and ARENAS[choice] and choice) or (s and s.helms_endless)
    if not arena then
        local rules = mod:get("siege_rules")
        arena = type(rules) == "string" and rules:match("^endless_(%a+)$")
    end
    if not ARENAS[arena] then
        if choice and choice ~= "" then
            mod:echo("Use /helms_board, /helms_board wall, /helms_board gate or /helms_board keep.")
            return
        end
        arena = "wall"
    end
    local board = read_board()
    mod:echo("Endless leaderboard: %s", ARENAS[arena].label)
    local any = false
    for _, difficulty in ipairs(DIFFICULTY_ORDER) do
        local list = M.board_list(board, arena, difficulty)
        if #list > 0 then
            any = true
            mod:echo("%s:", DIFFICULTY_NAMES[difficulty])
            for i = 1, math.min(3, #list) do mod:echo("  %s", board_line(i, list[i])) end
        end
    end
    if not any then mod:echo("No runs yet. Pick an Endless arena in Mod Options (Siege mode) and host the map.") end
end

-- ===================================================================================================================
-- The host's run.
-- ===================================================================================================================
local function phase_now(s)
    local e = s.endless
    if e.arena == "wall" then return s.wall_at and "open" or "walls" end
    if e.arena == "gate" then return s.gate_at and "open" or "gate" end
    return "open"
end

local function boss_text(e)
    local names = {}
    for _, boss in ipairs(e.bosses or {}) do
        if not boss.dead then names[#names + 1] = boss.name end
    end
    return table.concat(names, ", ")
end

-- The living units this run tracks for the current round, dropping the dead and the reused.
local function count_alive(e)
    local n, elites, specials, disablers = 0, 0, 0, 0
    for unit, data in pairs(e.units) do
        local bb = HEALTH_ALIVE[unit] and Unit.alive(unit) and BLACKBOARDS[unit]
        if bb and not bb.about_to_be_destroyed and bb.optional_spawn_data == data then
            n = n + 1
            local entry = data.helms_endless_entry
            if entry and entry.kind == "elite" then elites = elites + 1 end
            if entry and entry.kind == "special" then
                specials = specials + 1
                if DISABLERS[entry.breed] then disablers = disablers + 1 end
            end
        else
            e.units[unit] = nil
        end
    end
    return n, elites, specials, disablers
end

local function pending(director)
    local n = 0
    for i = director.first_spawn_index, director.first_spawn_index + director.spawn_queue_size - 1 do
        local data = director.spawn_queue[i][7]
        if data and data.helms_endless then n = n + 1 end
    end
    return n
end

local function boss_alive(s, boss)
    if boss.balrog then
        local unit = s.balrog_unit
        return not s.balrog_defeated and unit ~= nil and HEALTH_ALIVE[unit] and Unit.alive(unit)
    elseif boss.sauron then
        local unit = s.sauron_unit
        return not s.sauron_killed and unit ~= nil and HEALTH_ALIVE[unit] and Unit.alive(unit)
    end
    local unit = boss.unit
    local bb = unit and HEALTH_ALIVE[unit] and Unit.alive(unit) and BLACKBOARDS[unit]
    return bb ~= nil and bb ~= false and bb.optional_spawn_data == boss.data
end

-- Everything of the round still to beat: what is left to send, on its way, alive, and the gate's own streams.
local function remaining(s, e, director)
    local alive = count_alive(e)
    local n = #e.plan + alive + (director and pending(director) or 0) + api.gate_left(s)
    for _, boss in ipairs(e.bosses) do
        if not boss.dead then n = n + 1 end
    end
    return n, alive
end

local function announce_round(s, e)
    local text = string.format("Round %d!", e.round)
    if #e.bosses > 0 then text = text .. " Monsters: " .. boss_text(e) .. "." end
    echo_all(text)
end

local function start_round(s, e, now)
    e.round = e.round + 1
    e.phase = FIGHT
    local t = tier()
    if e.arena == "wall" and e.round >= WALL_ROUND and not s.wall_at then
        s.wall_due = now
        echo_all("The Deeping Wall is breached! Hold the courtyard.")
    end
    e.plan = M.build_plan(e.round, t, phase_now(s), hero_count(), nil, s.helms_btmp)
    e.plan_phase = phase_now(s)
    e.bosses = {}
    local monsters = M.monster_points(e.round, t)
    if monsters > 0 and s.helms_btmp and math.random() < s.helms_btmp.monster then monsters = monsters + 1 end
    if monsters > 0 then
        for i, boss in ipairs(M.pick_bosses(monsters, e.last_boss)) do
            e.bosses[i] = {breed = boss.breed, name = boss.name, balrog = boss.balrog, sauron = boss.sauron,
                due = now + BOSS_FIRST + (i - 1) * BOSS_GAP}
            e.last_boss = boss.name
        end
        -- A boss round breaks a gate that still stands: the monsters cannot climb to the nests.
        if e.arena == "gate" and not s.gate_at then
            s.gate_health = 0
            echo_all("The gate is smashed open!")
        end
    end
    e.round_started, e.last_kill_at, e.straggle_stage = now, now, nil
    announce_round(s, e)
    if mod.info then mod:info("HD_ENDLESS epoch=%s round=%d tier=%d plan=%d bosses=%s phase=%s", tostring(s.epoch), e.round,
        t, #e.plan, boss_text(e), e.plan_phase) end
end

local function end_round(s, e, now)
    e.phase = BREAK
    local gap = BREAK_SECONDS
    if e.round % SUPPLY_EVERY == 0 then
        gap = SUPPLY_BREAK_SECONDS
        e.restock = e.restock + 1
        local before = e.tiers
        e.tiers = math.min(SUPPLY_TIERS, e.tiers + 1)
        if e.tiers > before then
            echo_all(string.format("Round %d cleared. New supplies have been put out%s.", e.round,
                e.tiers == SUPPLY_TIERS and " (the last of them)" or ""))
        else
            echo_all(string.format("Round %d cleared. Used supplies have been put back.", e.round))
        end
    else
        echo_all(string.format("Round %d cleared.", e.round))
    end
    e.next_at = now + gap
    -- Ask for the next round's monsters now, so their packages are on every peer by then.
    if (e.round + 1) % BOSS_EVERY == 0 then api.preload(BOSSES) end
end

-- After the plan is spent, the last few: taken off when far and quiet, then all but monsters.
local function tend_stragglers(s, e, now, alive)
    if #e.plan > 0 or alive > STRAGGLERS.few or now - e.last_kill_at < STRAGGLERS.quiet then return end
    local wave = e.straggle_stage or 0
    if wave >= 1 and now - (e.straggle_at or now) < STRAGGLERS.quiet then return end
    local removed = api.retire_tracked(s, e.units, wave == 0 and STRAGGLERS.far or 0)
    e.straggle_stage, e.straggle_at = wave + 1, now
    if mod.info then mod:info("HD_ENDLESS epoch=%s round=%d stragglers_removed=%d wave=%d", tostring(s.epoch), e.round,
        removed, wave) end
end

local function send(s, e, now)
    local director = Managers.state.conflict
    local t = tier()
    local alive, elites, specials, disablers = count_alive(e)
    local queued = pending(director)
    local boost = s.helms_btmp
    local cap = boost and math.min(BTMP_MOST, math.floor(ALIVE_CAP[t] * boost.crowd + .5)) or ALIVE_CAP[t]
    local per_tick = boost and math.ceil(SEND_PER_TICK * boost.crowd) or SEND_PER_TICK
    local special_most = SPECIALS_ALIVE[t] + math.floor(e.round / 5)
    local disabler_most, elite_most = DISABLERS_ALIVE[t], ELITES_ALIVE[t]
    if boost then
        special_most = math.max(special_most, boost.specials)
        disabler_most = math.max(disabler_most, math.floor(special_most / 3))
        elite_most = math.floor(elite_most * boost.crowd * boost.elite + .5)
    end
    local sent = 0
    local phase = phase_now(s)
    -- The gate fell mid-round: what was meant for it fights on the ground.
    if phase ~= e.plan_phase then
        for i, entry in ipairs(e.plan) do
            if entry.kind == "bomb" or entry.kind == "shield" or entry.kind == "climber" then
                e.plan[i] = entry.kind == "shield" and {kind = "elite", breed = "skaven_storm_vermin_with_shield"}
                    or {kind = "trash", breed = TRASH[i % #TRASH + 1]}
            end
        end
        e.plan_phase = phase
    end
    local skipped = 0
    while #e.plan > skipped and sent < per_tick and alive + queued + sent < cap and director.spawn_queue_size < 8 do
        local index = skipped + 1
        local entry = e.plan[index]
        local ok
        if entry.kind == "special" then
            if specials < special_most and not (DISABLERS[entry.breed] and disablers >= disabler_most) then
                ok = api.special(s, entry, phase)
                if ok then specials = specials + 1; if DISABLERS[entry.breed] then disablers = disablers + 1 end end
            end
        elseif entry.kind == "elite" then
            if elites < elite_most then
                ok = api.fighter(s, entry, phase)
                if ok then elites = elites + 1 end
            end
        elseif entry.kind == "bomb" then
            ok = api.bomb(s, BOMB_GAP[t])
        elseif entry.kind == "shield" then
            ok = api.shield(s)
        elseif entry.kind == "climber" then
            ok = api.climber(s, entry)
        else
            ok = api.fighter(s, entry, phase)
        end
        if ok then
            table.remove(e.plan, index)
            sent = sent + 1
        else
            -- One kind held back (its own limit, or no clear entry this moment) does not hold up the rest.
            skipped = skipped + 1
            if skipped >= 4 then break end
        end
    end
    -- The monsters, when due: M.director_frame spawns them.
    for _, boss in ipairs(e.bosses) do
        if not boss.dead and not boss.sent and now >= boss.due then
            boss.ready = true
        elseif boss.sent and not boss.dead and not boss_alive(s, boss) then
            boss.dead = true
        end
    end
end

-- The host, inside the conflict director's own update (siege_army.lua's update_spawn_queue hook): a due monster is made
-- here, one a frame, as the game makes its own. Made from the mod's update instead, the Minotaur's spawn code read the
-- heroes' positions from last frame and stopped halfway, and the half-made Balrog crashed the game a frame later (the
-- first live run, 2026-11-30: steak_ai_breed_snippets.lua:59, then "Unit storage does not have a game object id").
function M.director_frame(director, t)
    local s = current()
    local e = s and s.endless
    if not e or e.phase ~= FIGHT then return end
    for _, boss in ipairs(e.bosses) do
        if boss.ready and not boss.sent and not boss.dead and t >= (boss.retry_at or 0) then
            local unit, data = api.monster(s, boss)
            if unit then
                boss.sent, boss.unit, boss.data = true, unit, data
                if mod.info then mod:info("HD_ENDLESS epoch=%s round=%d monster=%s", tostring(s.epoch), e.round, boss.name) end
            else
                boss.retry_at = t + 1
            end
            return
        end
    end
end

-- Record the run once: on the host's board, and sent to every player.
local function record_run(s, e, why)
    if e.recorded or e.round < 1 then return end
    e.recorded = true
    local names, bots = {}, 0
    for _, player in pairs(Managers.player:human_and_bot_players()) do
        if player.bot_player then bots = bots + 1
        else
            local ok, name = pcall(function() return player:name() end)
            names[#names + 1] = ok and tostring(name) or "?"
        end
    end
    table.sort(names)
    local list = table.concat(names, ", ")
    if bots > 0 then list = list .. string.format(" +%d bot%s", bots, bots == 1 and "" or "s") end
    local ok, date = pcall(function() return os.date("%Y-%m-%d") end)
    local network = Managers.state.network
    local host = network and network.network_transmit and network.network_transmit.peer_id or "host"
    local entry = {id = tostring(host) .. ":" .. tostring(s.epoch), arena = e.arena, difficulty = difficulty_name(),
        round = e.round, kills = e.kills, deaths = e.deaths, names = list:sub(1, 400), date = ok and tostring(date) or "?"}
    if not DIFFICULTY_NAMES[entry.difficulty] then entry.difficulty = "normal" end
    save_entries({entry})
    if why ~= "left" then
        echo_all(string.format("The party held %s for %d round%s: %d kills, %d deaths.", ARENAS[e.arena].label, e.round,
            e.round == 1 and "" or "s", e.kills, e.deaths))
        send_entry("others", s.epoch, entry)
        local list_now = M.board_list(read_board(), e.arena, entry.difficulty)
        for i, row in ipairs(list_now) do
            if row.id == entry.id then
                echo_all(string.format("That is number %d on this party's %s board. /helms_board shows it.", i,
                    DIFFICULTY_NAMES[entry.difficulty]))
                break
            end
        end
    end
    if mod.info then mod:info("HD_ENDLESS epoch=%s recorded round=%d kills=%d deaths=%d why=%s", tostring(s.epoch), e.round,
        e.kills, e.deaths, why) end
end
M.record_run = record_run

-- Tell the guests how the round stands: on every change, and once a second regardless.
local function report(s, e, now, force)
    local director = Managers.state.conflict
    if e.phase == FIGHT and director then e.remaining = remaining(s, e, director) end
    local text = boss_text(e)
    e.boss_text = text
    local key = string.format("%d:%d:%d:%d:%d:%s:%d", e.phase, e.round, e.remaining or 0, e.kills, e.deaths, text,
        math.ceil((e.next_at or now) - now))
    if not force and key == e.reported and now < (e.report_at or 0) then return end
    e.reported, e.report_at = key, now + 1
    mod:network_send("helms_endless_state", "others", s.epoch, e.arena, e.round, e.phase, e.remaining or 0,
        math.max(0, (e.next_at or now) - now), e.kills, e.deaths, text, e.tiers, e.restock)
end

-- Begin a run when the lever is pulled.
function M.start(s, network)
    if s.endless or not ARENAS[s.helms_endless] then return end
    local now = game_time()
    s.endless = {arena = s.helms_endless, round = 0, phase = PREP, next_at = now + PREP_SECONDS, plan = {}, units = {},
        bosses = {}, kills = 0, deaths = 0, tiers = 0, restock = 0, started_at = now, last_kill_at = now}
    -- The guests hear of the run before the arena's stage, so they do not announce Classic's orders.
    report(s, s.endless, now, true)
    api.begin(s, network, ARENAS[s.helms_endless])
    echo_all(string.format("Endless: %s. Round 1 begins in %d seconds. Supplies are put out after every third round.",
        ARENAS[s.helms_endless].label, PREP_SECONDS))
end

-- The host, every army tick (siege_army.lua hands over while the run lasts).
function M.tick(s, now)
    local e = s.endless
    if not e or e.phase == OVER then return end
    if Managers.state.game_mode:is_game_mode_ended() then
        e.phase = OVER
        record_run(s, e, "fell")
        report(s, e, now, true)
        return
    end
    if e.arena == "gate" and s.gate_at and s.fort_stage == "gate_defense" then
        api.stage("gate_breached")
        echo_all("The gate has fallen! Hold the gate court.")
    end
    if e.phase == PREP or e.phase == BREAK then
        if now >= e.next_at then start_round(s, e, now) end
    elseif e.phase == FIGHT then
        send(s, e, now)
        local director = Managers.state.conflict
        local left, alive = remaining(s, e, director)
        e.remaining = left
        tend_stragglers(s, e, now, alive)
        if left == 0 then end_round(s, e, now) end
    end
    report(s, e, now)
end

-- ===================================================================================================================
-- Hooks the other scripts call.
-- ===================================================================================================================
-- A unit sent for this run has appeared (siege_army.lua).
function M.spawned(unit, data)
    local s = current()
    local e = s and s.endless
    if e and data.helms_endless == s.epoch and HEALTH_ALIVE[unit] then e.units[unit] = data end
end

-- A ticket the director dropped before it spawned (no clear place at that moment): send it again.
function M.withdrawn(data)
    local s = current()
    local e = s and s.endless
    local entry = data and data.helms_endless == (s and s.epoch) and data.helms_endless_entry
    if e and entry and e.phase == FIGHT then table.insert(e.plan, 1, entry) end
end

-- Every enemy death the party is credited with (sauron_encounter.lua's kill hook).
function M.killed(director, victim, bb, killer, blow)
    local s = current()
    local e = s and s.endless
    local network = Managers.state.network
    if not e or e.phase == OVER or e.phase == PREP or not network or not network.is_server
            or director ~= Managers.state.conflict then return end
    local side = Managers.state.side
    if not bb or not bb.side or not side:is_enemy_by_side(side:get_side_from_name("heroes"), bb.side) then return end
    if not mod.helms_challenge_hero(killer, blow) then return end
    e.kills = e.kills + 1
    e.last_kill_at = game_time()
end

-- A hero died (siege_deploy.lua, the host's respawn clock).
function M.died()
    local s = current()
    local e = s and s.endless
    if e and e.phase ~= OVER and e.phase ~= PREP then e.deaths = e.deaths + 1 end
end

-- Which supply set puts out a row in this run's arena, or nil (workshop_supplies.lua).
function M.supply_tier(s, id)
    local arena = s and s.helms_endless
    return arena and supply_tier[arena] and supply_tier[arena][tostring(id)]
end

-- ===================================================================================================================
-- The ring of fire, drawn and blocking on every peer.
-- ===================================================================================================================
local ring = {world = nil}
-- The ring's blocks, which the army's ground check leaves out (siege_approach.lua gate_leaf).
local fire_blocks = setmetatable({}, {__mode = "k"})
local function clear_ring()
    local world = ring.world
    if world and Managers.world and Managers.world:has_world("level_world") and Managers.world:world("level_world") == world then
        for _, id in pairs(ring.ids or {}) do
            if World.are_particles_playing(world, id) then World.destroy_particles(world, id) end
        end
        for _, unit in ipairs(ring.blocks or {}) do
            fire_blocks[unit] = nil
            if Unit.alive(unit) then World.destroy_unit(world, unit) end
        end
        local audio = Managers.world:wwise_world(world)
        for _, sound in ipairs(ring.sounds or {}) do
            pcall(function()
                if sound.playing and WwiseWorld.is_playing(audio, sound.playing) then WwiseWorld.stop_event(audio, sound.playing) end
                WwiseWorld.destroy_manual_source(audio, sound.source)
            end)
        end
    end
    ring = {world = nil}
end

local function light_curtain(world, index, curtain)
    local blocks = curtain.blocks
    if Application.can_get("unit", FIRE_BLOCK) then
        for _, b in ipairs(blocks) do
            for level = 0, FIRE_LEVELS - 1 do
                local unit = World.spawn_unit(world, FIRE_BLOCK, Vector3(b[1], b[2], b[3] + .5 + level), Quaternion.identity())
                ring.blocks[#ring.blocks + 1] = unit
                fire_blocks[unit] = true
            end
        end
    end
    local middle = blocks[math.ceil(#blocks / 2)]
    local ok = pcall(function()
        local audio = Managers.world:wwise_world(world)
        local source = WwiseWorld.make_manual_source(audio, Vector3(middle[1], middle[2], middle[3] + 1))
        ring.sounds[#ring.sounds + 1] = {source = source, playing = WwiseWorld.trigger_event(audio, FIRE_SOUND, false, source)}
    end)
    if not ok and mod.info then mod:info("HD_ENDLESS fire sound unavailable") end
    ring.lit[index] = true
end

-- Keep every flame of the lit curtains burning (an effect that ends is started again).
local function tend_flames(world)
    local flame = Application.can_get("particles", FIRE_FLAME) and FIRE_FLAME or nil
    local ground = Application.can_get("particles", FIRE_GROUND) and FIRE_GROUND or nil
    local smoke = Application.can_get("particles", FIRE_SMOKE) and FIRE_SMOKE or nil
    for index in pairs(ring.lit) do
        local curtain = ring.curtains[index]
        for i, b in ipairs(curtain.blocks) do
            local effect = i % 2 == 1 and flame or ground
            local key = index .. ":" .. i
            if effect and (not ring.ids[key] or not World.are_particles_playing(world, ring.ids[key])) then
                ring.ids[key] = World.create_particles(world, effect, Vector3(b[1], b[2], b[3]), Quaternion.identity())
            end
        end
        local middle = curtain.blocks[math.ceil(#curtain.blocks / 2)]
        local key = index .. ":smoke"
        if smoke and (not ring.ids[key] or not World.are_particles_playing(world, ring.ids[key])) then
            ring.ids[key] = World.create_particles(world, smoke, Vector3(middle[1], middle[2], middle[3] + 2.5),
                Quaternion.identity())
        end
    end
end

-- Every peer, every frame of an Endless visit once the lever has been pulled.
function M.present(s, dt)
    local world = s and s.world
    if not world or not s.helms_endless or (s.phase or 0) < 1 then
        if ring.world then clear_ring() end
        return
    end
    if ring.world ~= world then
        clear_ring()
        ring = {world = world, ids = {}, blocks = {}, sounds = {}, lit = {}, curtains = FIRE[s.helms_endless] or {}, check = 0}
    end
    ring.check = ring.check - (dt or 0)
    if ring.check > 0 then return end
    ring.check = .25
    for index, curtain in ipairs(ring.curtains) do
        if not ring.lit[index] and (not curtain.breach or s.wall_at) then light_curtain(world, index, curtain) end
    end
    tend_flames(world)
end

-- ===================================================================================================================
-- Network and installation.
-- ===================================================================================================================
local function from_host(sender)
    local network = Managers.state.network
    return network and not network.is_server and network.network_transmit and sender == network.network_transmit.server_peer_id
end

-- A guest sends its best runs of the arena being played to the host once per visit, and the host answers with its own.
local function share_board(recipient, epoch, arena)
    local list = M.board_list(read_board(), arena, difficulty_name())
    for i = 1, math.min(BOARD_SHARE, #list) do send_entry(recipient, epoch, list[i]) end
end

local function install_network()
    mod:network_register("helms_endless_state", function(sender, epoch, arena, round, phase, left, seconds, kills, deaths,
            text, tiers, restock)
        local s = current()
        if not s or not from_host(sender) or s.epoch ~= epoch or not ARENAS[arena] or type(round) ~= "number"
                or type(phase) ~= "number" or type(seconds) ~= "number" then return end
        s.helms_endless = arena
        s.endless_view = {arena = arena, round = round, phase = phase, remaining = left, next_at = game_time() + seconds,
            kills = kills, deaths = deaths, boss_text = type(text) == "string" and text:sub(1, 120) or "", tiers = tiers,
            restock = restock}
        if not s.endless_board_shared then
            s.endless_board_shared = true
            share_board(sender, epoch, arena)
            mod:network_send("helms_endless_board_ask", sender, epoch, arena)
        end
    end)
    mod:network_register("helms_endless_note", function(sender, epoch, text)
        local s = current()
        if s and from_host(sender) and s.epoch == epoch and type(text) == "string" and #text <= 300 then mod:echo("%s", text) end
    end)
    mod:network_register("helms_endless_board", function(sender, epoch, id, arena, difficulty, round, kills, deaths, names, date)
        local s = current()
        local network = Managers.state.network
        if not s or not network or s.epoch ~= epoch then return end
        local entry = {id = id, arena = arena, difficulty = difficulty, round = round, kills = kills, deaths = deaths,
            names = names, date = date}
        if not valid_entry(entry) then return end
        save_entries({entry})
        -- The host answers a guest's first entry of a visit with its own best runs of that arena.
        if network.is_server then
            s.endless_board_answered = s.endless_board_answered or {}
            if not s.endless_board_answered[sender] then
                s.endless_board_answered[sender] = true
                share_board(sender, epoch, arena)
            end
        end
    end)
    -- A guest asks once per visit for the host's best runs of the arena being played.
    mod:network_register("helms_endless_board_ask", function(sender, epoch, arena)
        local s = current()
        local network = Managers.state.network
        if not s or not network or not network.is_server or s.epoch ~= epoch or not ARENAS[arena] then return end
        s.endless_board_answered = s.endless_board_answered or {}
        if s.endless_board_answered[sender] then return end
        s.endless_board_answered[sender] = true
        share_board(sender, epoch, arena)
    end)
    mod:network_register("helms_endless_sites", function(sender, epoch, stage, wall_age, gate_age)
        local s = current()
        if s and from_host(sender) and s.epoch == epoch then api.receive_sites(s, stage, wall_age, gate_age) end
    end)
end

function M.install(owner, visit, hooks)
    mod, current, api = owner, visit, hooks
    mod.helms_fire_block = fire_blocks
    mod.helms_endless_spawned = M.spawned
    mod.helms_endless_withdrawn = M.withdrawn
    mod.helms_endless_killed = M.killed
    mod.helms_endless_died = M.died
    mod.helms_endless_tick = M.tick
    mod.helms_endless_director = M.director_frame
    mod.helms_endless_supply_tier = function(id) return M.supply_tier(current(), id) end
    mod.helms_endless_supply_state = function()
        local s = current()
        local v = s and (s.endless or s.endless_view)
        return v and v.tiers or 0, v and v.restock or 0
    end
    mod.helms_endless_inside = function(s, p)
        local arena = s and ARENAS[s.helms_endless]
        if not arena then return true end
        return arena.inside(p, s)
    end
    mod.helms_endless_home = function(s)
        local arena = s and ARENAS[s.helms_endless]
        return arena and arena.home
    end
    install_network()
    if mod.command then
        mod:command("helms_board", "Show the Helm's Deep Endless leaderboard: wall, gate or keep", M.board_command)
    end
end

function M.reset()
    clear_ring()
end

return M
