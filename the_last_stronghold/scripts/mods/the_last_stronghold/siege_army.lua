local M = {}
local mod, layout, patrols, approach, specials, bomb_rats, visit
local module_path = "scripts/mods/the_last_stronghold/"
local population_limits = {56, 64, 71, 78, 84}
-- The breach, from the timber gate's fall until the retreat to the Great Hall: how many enemies are kept alive or
-- on their way at once, by difficulty (Recruit to Cataclysm), and how much sooner each field lane sends its next
-- group (.6 = in six tenths of the time). The user, 2026-11-21: "increase spawning beacuse enimies die to sosn and
-- theres too much of a gap when the doors are broken down". Before, the breach kept to population_limits like the
-- stages after it, about half of these, and every reinforcement has a 90 m run from the field.
local breach_pressure = {100, 115, 130, 145, 160}
local breach_haste = .6
local field_strength = 216
local opening_strength = 173
local opening_surge = 72
local opening_field_batches = {2, 2, 3, 2, 3}
local priority_reserve = 8
local field_pressure = 200
local infantry_queue_limit = 8
local formation_columns, formation_rows = 30, 8
local reinforcement_rows = 4
local regulars = {"skaven_clan_rat", "chaos_fanatic", "skaven_slave", "chaos_marauder",
    "skaven_slave", "skaven_clan_rat", "chaos_fanatic", "chaos_marauder", "skaven_slave"}
local field_lanes = {13, 1, 2, 3, 4}
-- Every enemy of the siege comes on to the map on the field north of the Deeping Wall, where the army forms, and
-- travels to the fight from there: never inside the castle, on the gate causeway or at the foot of the wall.
-- The map's other emitters (the courtyard ledge, the wall foot, the keep stair, the Great Hall door, the Horn Tower
-- and both inner monster points) keep their numbers and timers, but whatever they would spawn starts at one of
-- these field lanes instead. Sauron's entrance at the Great Hall doors is the one scripted exception; it is his
-- own event and is not spawned from here.
local siege_lanes = {1, 2, 13, 3, 4}
local siege_cursor = 0
-- Once the party has fallen back to the keep, its reinforcements start inside the walls, where no defender can see
-- them (the user, 2026-11-21: "maybe when we have to fall back move spawn points for enimies just inside the wall
-- but outisde of players view", and "more enimies need to push through ... and constantly try to push into the
-- great ahll"). From the field lanes the Great Hall is 190 m by the game's own path and the room above it 223 m:
-- in that playtest a reinforcement took about fifty seconds to arrive and three in four died on the way without a
-- swing. Each list is tried in order, nearest the fight first; a place is used only when it is at least 12 m from
-- every defender and none has a line of sight to it (`unseen`), checked again as the enemy is about to appear.
-- Path lengths to the hall and the upper room: the foot of the keep stair 46 / 79 m, the turn of the gate road
-- 85 / 118 m, inside the gate 97 / 130 m, the porch 33 to 36 / 65 to 69 m (survey/entry-paths.json). When every
-- place is in view the field lanes are used as before. This is the one exception to the rule above.
local inner_stair = {{-57.8358,-40.8432,14.4272,inner=true},{-69.088,-39.8272,14.6812,inner=true}}
local inner_road = {{-52,-24.5,8.63,inner=true},{-62.2,-19.2,7.32,inner=true}}
local inner_porch = {{-76,-55,18.8,inner=true},{-50,-55,18.8,inner=true},{-60,-50,18.8,inner=true}}
-- The ground below the upper room's three laddered windows (the user, 2026-11-22: "these windows should have enemies
-- climbing over them ... basically there should be a 2nd entry point for enemies but it should be fightable"). During
-- the upstairs hold every second reinforcement starts here when no defender can see the place, and climbs a ladder
-- in (siege_navigation.lua, map_props.lua); the others keep coming by the stair, so the room has two entries. With
-- its ladder thrown down a fighter here takes the stair too.
-- `window`: which ladder (siege_navigation.lua LADDERS) a fighter starting here goes up (send_up_ladder below).
local under_windows = {{-68.9,-46.4,18.75,inner=true,window=1},{-63.6,-46.4,18.75,inner=true,window=2},
    {-58.4,-46.4,18.75,inner=true,window=3}, every=2}
-- The floor of the Great Hall, below the upper room (the user, 2026-11-23: "fix so enimies run up the staires right now
-- theres nothing"). An enemy's one way up is the hall's west stair. From the porch that is 67 m by the game's own path
-- and in that playtest a fighter took 17 s to come up, alone, and was cut down at the top; from the middle of the hall
-- it is 36 to 48 m (work/map-cata-pressure/verification/stair_paths.py). During the upstairs hold the reinforcements
-- that do not go to a window start here first, wherever no defender can see the place, and run up the stair.
local inner_hall = {{-64,-88,18.8,inner=true},{-64,-80,18.8,inner=true},{-66,-70,18.8,inner=true}}
-- Not while the party falls back to the Great Hall (the user, 2026-11-24: "when the doors are knocked dwon enimies start
-- spawning behind in the castle that should not happen only when defining in the hall enimies can spawn in the castle
-- since they are in the hall room"). From the castle doors' opening until a defender reaches the hall
-- (siege_fortress.lua's hall_retreat) its reinforcements start on the field again and come in through the broken gate,
-- as through the breach; they used to start at the foot of the keep stair or on the road inside the gate, out of sight
-- but behind a party on its way up (that fall back took 45 s in the game the user meant).
local keep_inner = {
    hall_defense = {inner_stair,inner_road},
    upper_retreat = {under_windows,inner_hall,inner_porch,inner_stair,inner_road},
    upper_defense = {under_windows,inner_hall,inner_porch,inner_stair,inner_road},
    horn = {under_windows,inner_hall,inner_porch,inner_stair,inner_road},
}
-- A fighter that starts under a window goes up that window's ladder (the user, 2026-11-23: "theres no enimies making
-- it up - on cata have more nemies use the latters"). In that playtest 115 fighters started under a standing ladder and
-- 15 climbed it; the rest went round by the hall's stair, although the game's own path search takes the ladder from
-- there every time (verification/ladder_paths.py). A Clanrat or Slave rat that sees a defender follows them with its own
-- slot-chasing instead; Clanrats climbed none of 23 times, Slave rats 2 of 35. So such a fighter is first sent to the
-- top of its ladder with the game's own move-to-goal (which climbs the ladder) and its eyes shut, and joins the fight
-- once it is on the ladder or in the room. If the ladder is thrown down first, or after window_climb_wait seconds, it
-- fights from where it stands and takes the stair.
local window_climb_wait = 15
-- The Great Hall's three tall windows in its east wall (the user, 2026-11-22: "Defending the great hall is too easy:
-- give them a 2nd way in another option is adding a spawn through these windows"). During the hall's defence every
-- third reinforcement jumps in through one of them (since 2026-11-23 a group, scaled by difficulty: hall_window_groups),
-- taking the windows in turn: it appears in the window's tall niche
-- against the glass, 4.1 m above the niche floor, and drops into the hall (the game's own spawn landing, which needs
-- walkable floor straight below: the niche floor has it out to x -55.3 under the south window and -55.0 under the
-- other two, the tables in front of it do not). The user, after the first pictures: "make sure enimies can clime in
-- throught he windows fomr the screenshot here during the great hall section hold". A window is skipped while a
-- defender stands within 4 m of where it would land. {x, y, z}
local hall_windows = {{-55.6,-95.5,22.9},{-55.1,-87.0,22.9},{-55.1,-78.75,22.9}}
local hall_window_clear, hall_window_floor = 4, 18.8
-- The windows' groups (the user, 2026-11-23: "on catalyscim enimies jump throught he window 1 at a time its pretty slow
-- make it faster few enimies jump through a window at a time and scale it for difficulties"). It used to be one enemy
-- at every third reinforcement on every difficulty. Now, by difficulty rank (2 Recruit .. 5 Legend, 6 any Cataclysm),
-- every `every`-th reinforcement of the hall's defence comes in at a window with `group - 1` more fighters beside it in
-- the same window, hall_window_spread metres apart along it (each niche is 5.4 m wide, with walkable floor below it for
-- a metre either side of its spawn place: work/map-magnus-horn/verification/hall_windows.lua). The hall still pauses
-- its sending while priority_reserve enemies are at the defenders, so the groups come faster, not without end.
local hall_window_groups = {[2] = {every = 3, group = 1}, [3] = {every = 3, group = 2}, [4] = {every = 3, group = 2},
    [5] = {every = 2, group = 3}, [6] = {every = 2, group = 4}}
local hall_window_spread = .6
local hall_window_stages = {hall_defense=true}
-- The Great Hall's front door on Cataclysm (the user, 2026-11-24: "on cata holding the hall room barely any eneimies
-- come trhough the front door", then "dont make it too much but enough so someone has to be on that door hold it back
-- while people fight windows dropins and the rat orge"). There four in five of the hall's reinforcements came in at the
-- windows (four every second one, above), the one left for the door started at the foot of the keep stair or on the
-- road inside the gate, 46 to 85 m from the hall, and all of it paused while priority_reserve enemies stood at the
-- defenders, which the window groups saw to. So through the hall's defence on Cataclysm the door has a stream of its
-- own, whatever the windows and the hall's other sending do: `group` fighters every `every` seconds while fewer than
-- `keep` of those sent for the door have yet to come through it (on their way or at it) and fewer than `most` of them are
-- alive in all (the user, after playing it: "i noticed int he hall room still not much was coming throught he door"; it
-- used to count those already inside too, and in that game eight of them stood at the back of the hall waiting for a
-- place at the defenders while nothing more came through the door for the last 25 s), each starting where no defender
-- can see it: on the porch outside the doors, 12 to 15 m from them, else at the foot of the keep stair, else on the
-- road inside the gate. They are the army's usual mix (now and then a Stormvermin or a Chaos Warrior), and the hold's
-- 10 s breather holds them back too. (Waves of eight with 15 s breaks were tried the same day and taken back out, the
-- user: "no revert taht change - i dont like that", choosing this steady stream.)
-- At the door 12 at once since 2026-11-24 (the user: "increase that 8 on cata on the hallroom door i want 12 so theres
-- always a clog of enemies at the door"; it was 8, with 20 alive in all, now 30 so that those already inside do not stop
-- the door's refill).
local hall_door = {keep = 12, most = 30, group = 2, every = 3}
-- Inside the Great Hall: through its front door (the doorway at y -60.5), on the hall's floor.
local function in_great_hall(p)
    return p.z > 17 and p.z < 23 and p.y < -60.5 and p.y > -101 and p.x > -78 and p.x < -50
end
local function door_places(list)
    local copy = {}
    for i, p in ipairs(list) do copy[i] = {p[1], p[2], p[3], inner = true, door = true} end
    return copy
end
local hall_door_places = {door_places(inner_porch), door_places(inner_stair), door_places(inner_road)}
-- The reinforcements for the keep use the two lanes nearest the causeway, as the outer pass always did.
local keep_entries = {1, 2}
local keep_lane = {[1]=true, [2]=true}

-- The field the army forms on: north of the wall and low, east of the causeway.
local function on_siege_field(x, y, z)
    return y >= 18 and z < -3 and x > -45
end

-- Return the point itself if it lies on the siege field, otherwise the next field lane in turn (with the
-- emitter's own spawn intervals).
local function siege_point(point)
    if on_siege_field(point[1], point[2], point[3]) then return point end
    siege_cursor = siege_cursor % #siege_lanes + 1
    local lane = layout.lanes[siege_lanes[siege_cursor]]
    return {lane[1], lane[2], lane[3], point[4] or lane[4], point[5] or lane[5]}
end

-- The specials script reads its entries from the layout; it is handed one whose every lane is a siege-side point.
local siege_layout
-- The courtyard ledge emitters lie behind the party once it has taken the gate.
local courtyard_lane = {[5]=true, [6]=true, [7]=true}
local main_room = {-63.60, -82.50, 18.80}
local upper_room = {-63.60, -59.94, 27.84}
-- The Great Room. From the moment the castle doors open (the retreat to the Great Hall) and through the hall's
-- defence, every sixth reinforcement is a Plague Monk or a Savage in turn. Each takes the place of an ordinary
-- fighter, so the number of enemies and their pace are unchanged, and no more than six of the two together are
-- alive or on their way at once. They start at the field lanes like every other reinforcement.
local hall_berserkers = {"skaven_plague_monk", "chaos_berzerker"}
local hall_berserker_stages = {hall_retreat=true, hall_defense=true}
local hall_berserker_every, hall_berserker_limit = 6, 6
local keep_room = {
    hall_retreat = main_room, hall_defense = main_room, upper_retreat = upper_room, upper_defense = upper_room, horn = upper_room,
}
-- The scripted opening. Only Clanrats and Fanatics attack until the party's kills among the ranks that formed
-- at the lever call each escalation, once: a Troll, an ambush fifteen seconds after it appears, then elites.
local opening_weak = {"skaven_clan_rat", "chaos_fanatic"}
local troll_kills, ambush_delay = 50, 15
-- A slow party still meets every escalation: seconds after the charge at which each is called regardless of kills.
local troll_deadline, elite_deadline = 75, 120
local ambush_orders = {
    {"skaven_ratling_gunner", 3, 4, 13, 2, 1},
    {"skaven_ratling_gunner", 1, 2, 13, 4, 3},
    {"skaven_gutter_runner", 13, 2, 3, 1, 4},
}
local elite_period, elite_waves = 20, 4
local elite_lanes = {1, 3, 2, 4}
-- {Chaos Warriors, shield Stormvermin} per elite wave by difficulty rank; on Champion and below one shield Stormvermin
-- fewer since 2026-11-24 (were {1, 1}, {1, 2}, {2, 2} on Recruit, Veteran, Champion; the user: "on champion an delow -
-- dont spawn too many storm vermin").
local elite_groups = {{1, 0}, {1, 0}, {1, 1}, {2, 1}, {2, 2}}
local scripted_breeds = {"chaos_troll", "skaven_ratling_gunner", "skaven_gutter_runner", "chaos_warrior",
    "skaven_storm_vermin_with_shield"}

local function game_time()
    return Managers.time:time("game")
end

-- Cataclysm is harder while the gate is fought over (the user, 2026-11-21: "make cata harder! during the breaking of
-- the fron gates - more monks more specials for stormvermin and after the first rat orge dies spawn another one tons
-- and tons of enimies"). On any Cataclysm setting, from the gate's defence until the retreat to the Great Hall:
-- `pressure` enemies are kept alive or on their way once the gate is down (160 before); every `vermin_every`-th
-- fighter is a Stormvermin (every ninth before) and every `monk_every`-th a Plague Monk or a Savage in turn, up to
-- `monk_limit` of the two at once; specials come twice as often and two of a kind (siege_specials.lua). And in the
-- keep a second Rat Ogre follows `second_ogre` seconds after the first one dies.
local cata = {pressure=200, vermin_every=5, monk_every=7, monk_limit=12, second_ogre=8,
    upper_limit=120, upper_per_tick=4, upper_tick=.8, upper_crowd=20}
-- Upstairs on Cataclysm (the user, 2026-11-23: "on cata have more nemies use the latters and fix so enimies run up the
-- staires"): from the retreat upstairs until the horn, up to `upper_per_tick` reinforcements every `upper_tick` s (two
-- every 1.18 s before; in that playtest one a second came and 15 to 25 were alive), room for `upper_limit` at the
-- defenders (84 before), and the sending slows only once `upper_crowd` enemies are at the defenders (8 before). The Rat
-- Ogre 25 s into the hold is siege_wave_layout.lua's upper_defense monster.
local upper_stages = {upper_retreat=true, upper_defense=true, horn=true}
local gate_stages = {gate_defense=true, gate_breached=true}
-- More Players 2's "BTMP difficulty" (the user's friend, 2026-11-30: "the diffuclty modifier in more players doesnt work
-- in helms deep"). That setting makes the game's own hordes, specials, roaming packs and patrols harder; this map turns all
-- of those off and sends its own army, so nothing of it reached the siege. Now the host's level is read when the lever is
-- pulled (M.start, s.helms_btmp) and this army is scaled by it, in Classic, Siege Challenge and Endless (siege_endless.lua
-- and siege_specials.lua read s.helms_btmp too). Level 1, on by default for every More Players host, changes nothing; the
-- user chose these numbers on 2026-11-30. By level:
--   crowd     the enemies kept alive at once and each wave's size are multiplied by it (the lanes, the keep and the
--             gate's climbers send that much sooner to fill it), never more than BTMP_MOST alive on the map
--   specials  how many specials may be alive at once (the map's own number when that is higher)
--   haste     how much more often a special comes
--   elite     how much more often an elite (Stormvermin, Chaos Warrior, Plague Monk, Savage) takes a fighter's place
--   monster   the chance that a stage's monster comes with a second of its kind (Endless: a boss round one monster more)
local BTMP = {
    [2] = {crowd = 1.25, specials = 4, haste = 2, elite = 1, monster = 0},
    [3] = {crowd = 1.5, specials = 5, haste = 2, elite = 1.5, monster = .1},
    [4] = {crowd = 2, specials = 6, haste = 3, elite = 1.5, monster = .1},
    [5] = {crowd = 2.5, specials = 8, haste = 3, elite = 1.5, monster = .3},
    [6] = {crowd = 3, specials = 10, haste = 4, elite = 2, monster = .4},
}
local BTMP_MOST = 250
-- The host's level, as More Players 2 itself reads it (its settings enable_btmp_difficulty and select_difficulty),
-- or nil: More Players 2 absent or switched off, BTMP off, or Level 1.
local function read_btmp()
    local find = rawget(_G, "get_mod")
    local other = type(find) == "function" and find("MorePlayers2")
    if not other then return nil end
    if type(other.is_enabled) == "function" and not other:is_enabled() then return nil end
    if other:get("enable_btmp_difficulty") == false then return nil end
    local level = tonumber(string.match(tostring(other:get("select_difficulty")), "^level_(%d+)$"))
    local row = level and BTMP[level]
    if not row then return nil end
    local boost = {level = level}
    for key, value in pairs(row) do boost[key] = value end
    return boost
end
-- An at-once number or a wave's size, scaled by the level (never more than `most`, BTMP_MOST by default).
local function more(s, n, most)
    local boost = s and s.helms_btmp
    if not boost then return n end
    return math.min(most or BTMP_MOST, math.floor(n * boost.crowd + .5))
end
-- "Every n-th fighter is an elite", that much more often.
local function often(s, n)
    local boost = s and s.helms_btmp
    if not boost or boost.elite == 1 then return n end
    return math.max(2, math.floor(n / boost.elite + .5))
end
-- How much sooner the senders go.
local function sooner(s)
    local boost = s and s.helms_btmp
    return boost and boost.crowd or 1
end
M.btmp = {levels = BTMP, most = BTMP_MOST, read = read_btmp, more = more, often = often, sooner = sooner}
local function cataclysm()
    local difficulty = Managers.state.difficulty
    local name = difficulty and difficulty.get_difficulty and difficulty:get_difficulty()
    return type(name) == "string" and name:find("cataclysm",1,true) ~= nil
end

local function host()
    return Managers.state.network and Managers.state.network.is_server
end

-- The opening wave ends when the wall falls or the party accepts the gate fallback.
local function opening_field(s)
    return not s.wall_at and not s.helms_gate_event_triggered
end

-- Stretch the time between combat reinforcements while keeping mission events on the siege clock.
local function reinforcement_delay(seconds)
    return seconds / layout.reinforcement_rate
end

local function interval(lane)
    return reinforcement_delay(lane[4] + math.random() * (lane[5] - lane[4]))
end

-- Schedule each map output once, preserving Hammer's original order when delays coincide.
local function fire_outputs(a, sender, time)
    for _, output in ipairs(layout.outputs[sender]) do
        if sender ~= "main_timer" or output[1] <= 274 then
            a.serial = a.serial + 1
            a.agenda[#a.agenda+1] = {time+output[1], output[2], output[3], a.serial}
        end
    end
    table.sort(a.agenda,function(x,y) return x[1] > y[1] or x[1] == y[1] and x[4] > y[4] end)
end

-- Apply timed Hammer enables, disables and permanent kills to their corresponding emitters.
local function process_outputs(s, a, now)
    while #a.agenda > 0 do
        local event = a.agenda[#a.agenda]
        if event[1] > now then break end
        a.agenda[#a.agenda] = nil
        local time, key, action = event[1], event[2], event[3]
        if not a.killed[key] then
            if key == "BlockMainGateFromInfected" and action == "UnblockNav" then
                s.helms_gate_assault_enabled = true
                s.helms_gate_assault_at = time
                a.next_patrol = a.next_patrol or now
            elseif action == "Enable" then
                if not a.enabled[key] and not (s.helms_gate_event_triggered and courtyard_lane[key]) then
                    a.enabled[key] = true
                    if key == "gate_event" then s.helms_gate_event_enabled = true end
                    if type(key) == "number" then a.due[key] = time + interval(layout.lanes[key])
                    elseif key == "tankspawner4" or key == "tankspawner5" then
                        a.due[key] = time + 1.01 + math.random()
                    end
                end
            else
                a.enabled[key], a.due[key] = nil, nil
                if action == "Kill" then a.killed[key] = true end
            end
        end
    end
end

local function nearest_hero(heroes, position, room)
    local closest, distance, closest_position
    for _, unit in ipairs(heroes) do
        if HEALTH_ALIVE[unit] and Unit.alive(unit) then
            local p = Unit.world_position(unit, 0)
            local d = Vector3.distance_squared(position, p)
            local defending = not room or math.abs(p.z-room[3]) < 4
                and (p.x-room[1])^2 + (p.y-room[2])^2 < 26^2
            if defending and (not distance or d < distance) then closest, distance, closest_position = unit, d, p end
        end
    end
    return closest, distance, closest_position
end

-- Select a living target only when the assigned spawn has clearance from every hero and bot.
local function spawn_target(heroes, position, clearance)
    local target, distance, target_position = nearest_hero(heroes, position)
    if distance and distance >= clearance * clearance then return target, target_position end
end

-- An arrival inside the keep is concealed when solid masonry or a shut door stands between it and every defender.
local function unseen(s, heroes, position)
    local physics = World.get_data(s.world, "physics_world")
    for _, hero in ipairs(heroes) do
        if HEALTH_ALIVE[hero] and Unit.alive(hero) then
            local feet = Unit.world_position(hero, 0)
            local eye = Vector3(feet.x, feet.y, feet.z + 1.6)
            for _, height in ipairs({.4, 1.5}) do
                local aim = Vector3(position.x, position.y, position.z + height)
                local sight = aim - eye
                local distance = Vector3.length(sight)
                if distance < 12 then return false end
                if distance < 80 and not PhysicsWorld.immediate_raycast(physics, eye, Vector3.normalize(sight),
                        distance - .3, "any", "collision_filter", "filter_player_ray_projectile_static_only") then
                    return false
                end
            end
        end
    end
    return true
end

-- Release a stale native reservation when its exterior emitter closes or defenders occupy a reinforcement entry.
local function withdraw_ticket(a, director, ticket)
    local id, data = ticket[10], ticket[7]
    director:remove_queued_unit(id)
    a.pending[id], a.field_units[id] = nil, nil
    -- An Endless round's ticket goes back on its list to be sent again (siege_endless.lua).
    if data and data.helms_endless and mod.helms_endless_withdrawn then mod.helms_endless_withdrawn(data) end
    if data.helms_formation_slot and a.opening and a.opening.phase == data.helms_opening_phase then
        a.opening.slots[data.helms_formation_slot] = nil
        a.opening.count = a.opening.count - 1
    end
    if ticket[1].special and a.specials then a.specials.due = game_time() + 1 end
    if a.boss_pending == id then a.boss_pending = nil end
    if a.boss_partner and a.boss_partner.boss_pending == id then a.boss_partner.boss_pending = nil end
end

-- Recheck delayed tickets immediately before native spawning, including recycled units released from the freezer.
local function safe_spawn_queue(original, director, ...)
    local s = visit
    local a = s and s.army
    if not a or a.director ~= director or not a.active or director.spawn_queue_size == 0 then
        return original(director, ...)
    end
    local side = Managers.state.side:get_side_from_name("heroes")
    local heroes = side and side.PLAYER_AND_BOT_UNITS or {}
    local first = director.first_spawn_index
    local queue = director.spawn_queue
    for i = first + director.spawn_queue_size - 1, first, -1 do
        local ticket = queue[i]
        local data = ticket[7]
        local lane = data and data.helms_lane
        if lane then
            local obsolete = keep_room[s.fort_stage] and not keep_lane[lane]
                or s.wall_at and data.helms_opening_phase
                or s.helms_gate_event_triggered and (lane == "tankspawner4" or courtyard_lane[lane]
                    or type(lane) == "number" and lane >= 9 and lane <= 13)
            local blocked = not ticket[1].boss and data.helms_spawn_clearance
                and not spawn_target(heroes, ticket[2]:unbox(), data.helms_spawn_clearance)
                or data.helms_concealed and not unseen(s, heroes, ticket[2]:unbox())
            if obsolete or blocked then withdraw_ticket(a,director,ticket) end
        end
    end
    for i = first, first + director.spawn_queue_size - 1 do
        local ticket = queue[i]
        local breed, data = ticket[1], ticket[7]
        if director.enemy_package_loader:is_breed_loaded_on_all_peers(breed.name) then
            local clearance = data and (data.helms_spawn_clearance or data.helms_bomb_rat and 8)
            if not clearance and s.helms_patrol_queue and s.helms_patrol_queue[ticket[10]] then clearance = 8 end
            if not clearance or spawn_target(heroes, ticket[2]:unbox(), clearance) then
                if i ~= first then queue[first], queue[i] = ticket, queue[first] end
                return original(director, ...)
            end
        end
    end
end

-- Route each exterior spawn through the active assault and watch interior units on their own floor. A unit that
-- starts on the siege field takes the assault route whatever emitter called for it.
local function assign_route(s, unit, lane, ordinal)
    local p = Unit.world_position(unit, 0)
    if on_siege_field(p.x, p.y, p.z) or lane == "survival" or lane == "tankspawner4"
            or type(lane) == "number" and (lane <= 4 or lane >= 9 and lane <= 13) then
        approach.add(s,unit,ordinal)
    else
        approach.watch(s,unit)
    end
end

-- Keep the waiting ranks stationary while giving each breed its own native hit reactions.
local function formation_behavior(breed)
    local key = "helms_field_" .. breed.name
    local ai_system = Managers.state.entity:system("ai_system")
    if not ai_system:behavior_tree(key) then
        local actions = BreedActions[breed.name]
        local reaction = actions and actions.stagger
        if not reaction then
            local native = ai_system:behavior_tree(breed.behavior)
            reaction = native and native:action_data().stagger
        end
        local root = table.shallow_copy(BreedBehaviors.dummy_clan_rat)
        for i = 2, #root do
            if root[i].name == "stagger" then
                if reaction then
                    local stagger = table.shallow_copy(root[i])
                    stagger.action_data = reaction
                    root[i] = stagger
                else
                    table.remove(root,i)
                end
                break
            end
        end
        ai_system._behavior_trees[key] = BehaviorTree:new(root, key)
    end
    return key
end

-- Associate the route observation with this spawn, restarting its retirement delay if the native handle was reused.
local function watch_spawn(s, unit, spawn)
    local tracking = s.army.approach
    local records = tracking and tracking.records
    local previous = records and records[unit]
    approach.watch(s,unit)
    local record = records and records[unit]
    if record then
        if record == previous and record.helms_order ~= spawn then
            record.retiring = nil
            record.helms_retire_after = game_time() + 18
        end
        record.helms_order = spawn
    end
end

-- Send a fighter that starts under a window up that window's ladder (window_climb_wait above), if the ladder stands.
local function send_up_ladder(s, unit, spawn)
    local index = spawn.helms_window
    local spec = mod.helms_window_ladders and mod.helms_window_ladders[index]
    local bb = BLACKBOARDS[unit]
    local ai = ScriptUnit.has_extension(unit, "ai_system")
    if not spec or not bb or not ai or not bb.navigation_extension or not mod.helms_window_ladder_ready
            or not mod.helms_window_ladder_ready(index) then
        return false
    end
    local top = spec.high
    bb.target_unit, bb.delayed_target_unit = nil, nil
    bb.goal_destination, bb.new_move_to_goal = Vector3Box(Vector3(top[1], top[2], top[3])), true
    s.army.window_climbers = s.army.window_climbers or {}
    s.army.window_climbers[unit] = {index=index, since=game_time(), bb=bb, trust=bb.only_trust_your_own_eyes}
    bb.only_trust_your_own_eyes = true
    ai:set_perception("perception_no_seeing", "pick_no_targets")
    if mod.info then mod:info("HD_WINDOW_CLIMB event=sent window=%d breed=%s", index, tostring(bb.breed and bb.breed.name)) end
    return true
end

-- Restore the fighter's native horde brain and register field units for the current wall or gate assault.
local function join_attack(s, unit, spawn, heroes)
    if not HEALTH_ALIVE[unit] or not Unit.alive(unit) then return end
    if spawn.helms_formation then
        local bb = BLACKBOARDS[unit]
        local ai = ScriptUnit.extension(unit, "ai_system")
        local breed = bb.breed
        local brain = ai:brain()
        brain:bt():root():set_running_child(unit, bb, game_time(), nil, "aborted")
        spawn.behavior, spawn.helms_formation = nil, nil
        local horde = breed.horde_behavior ~= nil
        brain:unfreeze(bb, breed.horde_behavior or breed.behavior)
        ai:init_perception(breed, horde)
        if bb.activation_lock == "helms_field" then
            bb.activation_lock = nil
            bb.only_trust_your_own_eyes = spawn.helms_prior_trust
        end
    end
    assign_route(s,unit,spawn.helms_lane,spawn.helms_ordinal)
    if spawn.helms_window and send_up_ladder(s,unit,spawn) then return end
    local p = Unit.world_position(unit,0)
    local target = nearest_hero(heroes,p,keep_room[s.fort_stage]) or nearest_hero(heroes,p)
    if target then AiUtils.aggro_unit_of_enemy(unit,target) end
end

-- Open a window climber's eyes and set it on the nearest defender.
local function release_climber(s, a, unit, order, heroes, why)
    a.window_climbers[unit] = nil
    local bb = BLACKBOARDS[unit]
    if not HEALTH_ALIVE[unit] or not Unit.alive(unit) or bb ~= order.bb then return end
    if not bb.is_climbing then bb.goal_destination, bb.new_move_to_goal = nil, nil end
    bb.only_trust_your_own_eyes = order.trust
    local ai = ScriptUnit.has_extension(unit, "ai_system")
    if ai then ai:init_perception(bb.breed, bb.breed.horde_behavior ~= nil) end
    local p = Unit.world_position(unit,0)
    local target = nearest_hero(heroes,p,keep_room[s.fort_stage]) or nearest_hero(heroes,p)
    if target then AiUtils.aggro_unit_of_enemy(unit,target) end
    if mod.info then mod:info("HD_WINDOW_CLIMB event=%s window=%d z=%.2f after=%.1f", why, order.index, p.z,
        game_time()-order.since) end
end

-- The host, every army tick: release each window climber once it is up, or its ladder fell, or it waited too long.
local function tend_window_climbers(s, a, heroes, now)
    for unit, order in pairs(a.window_climbers or {}) do
        local bb = BLACKBOARDS[unit]
        if not HEALTH_ALIVE[unit] or not Unit.alive(unit) or bb ~= order.bb then
            a.window_climbers[unit] = nil
        elseif bb.is_climbing then
            order.climbed = true
        else
            local p = Unit.world_position(unit,0)
            local standing = mod.helms_window_ladder_ready and mod.helms_window_ladder_ready(order.index)
            if p.z > 26.5 or order.climbed then
                release_climber(s,a,unit,order,heroes,"up")
            elseif not standing then
                release_climber(s,a,unit,order,heroes,"ladder_down")
            elseif now-order.since > window_climb_wait then
                release_climber(s,a,unit,order,heroes,"waited")
            elseif not bb.goal_destination then
                local top = mod.helms_window_ladders[order.index].high
                bb.goal_destination, bb.new_move_to_goal = Vector3Box(Vector3(top[1], top[2], top[3])), true
            end
        end
    end
end

-- While an Endless round queues a fighter, the visit's epoch and the round's list entry (siege_endless.lua): submit and
-- spawn_climber mark the spawn with them, so the round can count it and send it again if the director drops it.
local endless_tag, endless_entry

-- Resolve the authored source point on the live navmesh before allocating a replicated enemy.
local function spawn_position(s, director, heroes, name, point, boss, concealed)
    local moved = point.inner and point or siege_point(point)
    if moved ~= point then point, concealed = moved, false end
    local loader = director.enemy_package_loader
    if not loader:is_breed_processed(name) and not loader:request_breed(name,true,"event") then return false end
    if not loader:is_breed_loaded_on_all_peers(name) then return false end
    local origin = Vector3(point[1],point[2],point[3])
    local pos = approach.supported_floor(s.world,director.nav_world,origin,Breeds[name],1.75,1.75,point[2] > 18)
    if not pos then return false end
    local target, target_position = spawn_target(heroes,pos,boss and 10 or 6)
    if not target then return false end
    if concealed and not unseen(s,heroes,pos) then return false end
    return pos, target_position
end

-- Queue a grounded spawn and attach its own reservation to the retail director callback.
local function submit(s, a, director, name, pos, target_position, boss, lane, opening_phase, slot, concealed, animation,
        window, door)
    local direction = a.charge_at and target_position - pos or Vector3(0,-1,0)
    local rotation = Quaternion.look(Vector3(direction.x,direction.y,0.001))
    local data = {ignore_breed_limits=true,ignore_event_counter=true,force_boss_health_ui=not not boss,
        far_off_despawn_immunity=true,
        side_id=director.default_enemy_side_id,helms_lane=lane,helms_spawn_clearance=boss and 10 or 6,
        helms_opening_phase=opening_phase,helms_formation_slot=slot,helms_concealed=concealed or nil,helms_window=window,
        helms_door=door}
    if endless_tag then data.helms_endless, data.helms_endless_entry = endless_tag, endless_entry end
    local breed = Breeds[name]
    local horde = not boss and breed.horde_behavior ~= nil
    local exterior = not s.helms_gate_event_triggered
    if not a.charge_at then
        data.behavior = formation_behavior(breed)
        data.helms_formation = true
    end
    data.spawned_func = function(unit, breed, spawn)
        if horde then director:add_horde(1) end
        a.pending[spawn.helms_id] = nil
        if not a.active or s.army ~= a or Managers.state.conflict ~= director then return end
        a.spawned = a.spawned + 1
        a.counts[breed.name] = (a.counts[breed.name] or 0)+1
        if exterior then a.field_units[spawn.helms_id] = unit end
        if door and a.door_units then a.door_units[unit] = true end
        if opening_phase == 1 then
            a.field_spawned = (a.field_spawned or 0) + 1
            if a.field_spawned == opening_strength and mod.info then
                mod:info("Field formation spawned all %d fighters", a.field_spawned)
            end
        elseif opening_phase == 2 and not a.surge_started and Unit.alive(unit) then
            a.surge_started = true
            if mod.info then
                mod:info("First outer-wall reinforcement arrived %.1f seconds after the charge", game_time()-a.charge_at)
            end
        end
        if boss then boss.boss_pending,boss.boss_unit = nil,unit end
        if not Unit.alive(unit) then return end
        if data.helms_endless and mod.helms_endless_spawned then mod.helms_endless_spawned(unit, data) end
        local script = a.script
        if script and opening_phase == 1 then
            script.wave[unit] = BLACKBOARDS[unit]
            script.formed = script.formed + 1
        elseif script and lane == "survival" and not script.troll_at then
            script.troll_at = game_time()
            if mod.info then mod:info("HD_OPENING epoch=%s event=troll_arrived kills=%d t=%.1f",
                tostring(s.epoch), script.kills, script.troll_at - a.charge_at) end
        end
        spawn.helms_ordinal = a.spawned
        watch_spawn(s,unit,spawn)
        if not a.charge_at then
            local ai = ScriptUnit.extension(unit, "ai_system")
            local bb = BLACKBOARDS[unit]
            spawn.helms_prior_trust = bb.only_trust_your_own_eyes
            bb.only_trust_your_own_eyes,bb.activation_lock = true,"helms_field"
            ai:set_perception("perception_no_seeing", "pick_no_targets")
            a.held[unit] = spawn
        else
            local side = Managers.state.side:get_side_from_name("heroes")
            join_attack(s,unit,spawn,side and side.PLAYER_AND_BOT_UNITS or {})
        end
    end
    local id = director:spawn_queued_unit(breed,Vector3Box(pos),QuaternionBox(rotation),
        "event",animation,horde and "horde_hidden" or nil,data)
    if not id then return false end
    data.helms_id = id
    a.pending[id] = true
    if door and a.door_ids then a.door_ids[id] = true end
    if exterior then a.field_units[id] = true end
    if boss then boss.boss_pending = id end
    return true
end

local function enqueue(s, a, director, heroes, name, point, boss, lane, opening_phase, slot, concealed)
    local pos,target = spawn_position(s,director,heroes,name,point,boss,concealed)
    return pos and submit(s,a,director,name,pos,target,boss,lane,opening_phase,slot,concealed,nil,point.window,point.door)
end

-- Retire only requests still present in the native queue before the owning director is disposed.
local function cancel(a)
    local director = Managers.state.conflict
    a.active = false
    a.check_defense_spawns = nil
    if director == a.director and director and director.spawn_queue then
        for i = director.first_spawn_index + director.spawn_queue_size-1,director.first_spawn_index,-1 do
            local entry = director.spawn_queue[i]
            if entry and a.pending[entry[10]] then director:remove_queued_unit(entry[10]) end
        end
    end
    a.pending, a.boss_pending, a.boss_partner, a.first_troll_point = {}, nil, nil, nil
end

-- Stormvermin among the ordinary fighters: every (14 - rank)-th on Legend and Cataclysm (every ninth); on Champion and
-- below fewer (the user, 2026-11-24: "on champion an delow - dont spawn too many storm vermin"): 1 in 20 on Champion,
-- 25 on Veteran, 30 on Recruit (they were 1 in 10, 11, 12). By difficulty rank (2 Recruit, 3 Veteran, 4 Champion).
local storm_every = {[1] = 30, [2] = 30, [3] = 25, [4] = 20}

-- Use native difficulty for population and armor prevalence while retaining the four common breeds.
local function infantry(a, rank, now)
    local ordinal = a.infantry + 1
    local script = a.script
    if script and not script.closed and visit and visit.army == a and opening_field(visit) then
        return opening_weak[(ordinal-1)%#opening_weak+1]
    end
    local director = a.director
    local monk_every, vermin_every = often(visit, cata.monk_every), often(visit, cata.vermin_every)
    if visit and visit.army == a and gate_stages[visit.fort_stage] and director and cataclysm() then
        if ordinal % monk_every == 0 then
            local name = hall_berserkers[math.floor(ordinal/monk_every) % #hall_berserkers + 1]
            local loader = director.enemy_package_loader
            if not loader:is_breed_processed(name) then loader:request_breed(name,true,"event") end
            local present = 0
            for _, breed in ipairs(hall_berserkers) do
                present = present + (director:count_units_by_breed(breed) or 0) + (director.num_queued_spawn_by_breed[breed] or 0)
            end
            if present < more(visit, cata.monk_limit) and loader:is_breed_loaded_on_all_peers(name) then return name end
        end
        if ordinal % vermin_every == 0 then return "skaven_storm_vermin" end
    end
    if now >= a.started + 60 and ordinal % often(visit, 38 - 3*rank) == 0 then return "chaos_warrior" end
    if ordinal % often(visit, storm_every[rank] or 14-rank) == 0 then return "skaven_storm_vermin" end
    return regulars[(ordinal-1)%#regulars+1]
end

-- Release a living fighter through its owning director while the blackboard and both spawn lists are still valid.
local function retire(world, director, unit, blackboard, reason)
    local spawner = Managers.state.unit_spawner
    if not director or director ~= Managers.state.conflict then return false end
    if not spawner or spawner.world ~= world or not spawner.game_session then return false end
    if not HEALTH_ALIVE[unit] or not blackboard or blackboard.about_to_be_destroyed then return false end
    local side = Managers.state.side.side_by_unit[unit]
    local roster = side and director._conflict_data_by_side[side.side_id]
    if not roster or not roster.spawned_lookup[unit] or not director._all_spawned_units_lookup[unit] then return false end
    local script = visit and visit.army and visit.army.script
    if script and script.wave[unit] == blackboard then script.wave[unit] = nil end
    director:destroy_unit(unit, blackboard, reason)
    return true
end

-- Withdraw fighters still behind the Deeping Wall when the party takes the gate. The gate assault replaces them
-- on the field, so none has to run back out through the culvert in view of the defenders.
local function retire_old_front(s, director, heroes)
    local stale = {}
    for _, unit in ipairs(director.spawned_enemies and director:spawned_enemies() or stale) do
        local bb = HEALTH_ALIVE[unit] and Unit.alive(unit) and BLACKBOARDS[unit]
        local spawn = bb and bb.optional_spawn_data
        if spawn and spawn.helms_lane and bb.breed and not bb.breed.boss then
            local p = Unit.world_position(unit, 0)
            local _, distance = nearest_hero(heroes, p)
            if p.y < -15 and p.x > -50 and distance and distance > 35^2 then stale[#stale+1] = unit end
        end
    end
    for _, unit in ipairs(stale) do retire(s.world, director, unit, BLACKBOARDS[unit], "far_away") end
    if mod.info then mod:info("HD_GATE epoch=%s cleared_old_front=%d", tostring(s.epoch), #stale) end
end

-- Fire the original gate checkpoint's outputs after the fortress controller accepts the stair and hallway checkpoints.
local function start_gate_siege(s, a, director, heroes, now)
    if not s.helms_gate_event_triggered and s.fort_stage == "gate_defense" then
        a.enabled.gate_event, a.killed.gate_event = nil, true
        s.helms_gate_event_triggered = true
        -- The wall clock would close the four field emitters 190 seconds after the breach. A party that reaches
        -- the gate sooner must not lose the assault this checkpoint is about to start.
        for i = #a.agenda, 1, -1 do
            local key, action = a.agenda[i][2], a.agenda[i][3]
            if action == "Disable" and type(key) == "number" and key <= 4 then table.remove(a.agenda, i) end
        end
        for lane in pairs(courtyard_lane) do a.enabled[lane], a.due[lane] = nil, nil end
        fire_outputs(a, "gate_event", now)
        retire_old_front(s, director, heroes)
    end
end

-- Free one reinforcement place when distant siege infantry have failed to advance after route recovery.
local function replace_stranded(s,a,heroes,now)
    if now < (a.next_retire or 0) then return end
    a.next_retire = now+1
    for unit,record in pairs(a.approach.records) do
        local stalled = record.state == "approaching" and record.stalled and now-record.progress_at >= 18
        local embedded = record.invalid_since and now-record.invalid_since >= 18
        if (stalled or embedded) and not record.retiring and now >= (record.helms_retire_after or 0)
                and HEALTH_ALIVE[unit] and Unit.alive(unit) then
            local bb = BLACKBOARDS[unit]
            local spawn = bb and bb.optional_spawn_data
            local breed = bb and bb.breed
            local same_order = not record.helms_order or record.helms_order == spawn
            if same_order and spawn and spawn.helms_id and breed and not breed.boss and not breed.special and not breed.elite then
                local _,distance = nearest_hero(heroes,Unit.world_position(unit,0))
                if distance and distance > 45^2 and retire(s.world,a.director,unit,bb,"stuck") then
                    record.retiring = true
                    a.field_units[spawn.helms_id] = nil
                    if mod.info then mod:info("HD_REINFORCE epoch=%s replaced_stranded_id=%d",tostring(s.epoch),record.id) end
                    return
                end
            end
        end
    end
end

-- Measure pressure at living defenders independently of the native director's whole-level population.
local function nearby_force(s,a,heroes,now)
    if now < (a.force_due or 0) then return a.nearby,a.engaged end
    local nearby,engaged=0,0
    local defenders={}
    for _,hero in ipairs(heroes) do
        if HEALTH_ALIVE[hero] and Unit.alive(hero) then defenders[#defenders+1]=Unit.world_position(hero,0) end
    end
    local v,q,m
    if Script then v,q,m=Script.temp_count() end
    for unit in pairs(a.approach.watched) do
        if HEALTH_ALIVE[unit] and Unit.alive(unit) then
            if approach.ready(s,unit) then engaged=engaged+1 end
            if not approach.obstructed(s,unit) then
                local p=Unit.world_position(unit,0)
                for _,hero in ipairs(defenders) do
                    if math.abs(p.z-hero.z)<2.5 and Vector3.distance_squared(hero,p)<18^2 then
                        nearby=nearby+1
                        break
                    end
                end
            end
        end
        if v then Script.set_temp_count(v,q,m) end
    end
    a.nearby,a.engaged,a.force_due=nearby,engaged,now+1
    return nearby,engaged
end

-- Name the Plague Monk or Savage due as the next Great Room reinforcement, if one is due and may be sent.
local function hall_berserker(s, a, director)
    if not hall_berserker_stages[s.fort_stage] or ((a.keep_sent or 0)+1) % often(s, hall_berserker_every) ~= 0 then return end
    local present = 0
    for _, name in ipairs(hall_berserkers) do
        present = present + (director:count_units_by_breed(name) or 0) + (director.num_queued_spawn_by_breed[name] or 0)
    end
    if present >= more(s, hall_berserker_limit) then return end
    local name = hall_berserkers[(a.hall_berserkers or 0) % #hall_berserkers + 1]
    -- If its package is still loading, ask for it and send an ordinary fighter in the meantime.
    local loader = director.enemy_package_loader
    if not loader:is_breed_processed(name) then loader:request_breed(name,true,"event") end
    if not loader:is_breed_loaded_on_all_peers(name) then return end
    return name
end

-- Feed the keep's defenders from the field: reinforcements start on the two lanes nearest the causeway and run in
-- through the broken gate.
-- Queue one keep reinforcement at the first inner place that is out of every defender's sight.
local function enter_inside(s, a, director, heroes, name, lane)
    local lists = keep_inner[s.fort_stage]
    if not lists then return false end
    a.inner_cursor = (a.inner_cursor or 0)+1
    for _, places in ipairs(lists) do
        for offset = 0, (places.every and a.inner_cursor % places.every ~= 0) and -1 or #places-1 do
            local point = places[(a.inner_cursor+offset-1) % #places + 1]
            if enqueue(s,a,director,heroes,name,point,false,lane,nil,nil,true) then
                a.inner_sent = (a.inner_sent or 0)+1
                return true
            end
        end
    end
    return false
end

-- The window group for the difficulty being played.
local function window_group()
    if cataclysm() then return hall_window_groups[6] end
    return hall_window_groups[math.max(2, math.min(5, Managers.state.difficulty:get_difficulty_rank()))]
end

-- Whether a breed's package is on every peer (asking for it when it is not yet).
local function breed_ready(director, name)
    local loader = director.enemy_package_loader
    if not loader:is_breed_processed(name) and not loader:request_breed(name,true,"event") then return false end
    return loader:is_breed_loaded_on_all_peers(name)
end

-- Queue a group of reinforcements at a Great Hall window, if this is its turn and a window has room below it. The
-- first is the reinforcement `name`, the others whatever the army sends next (counted here as it counts its own); no
-- more than `most`, the room the army has left. Returns how many were queued.
local function window_drop(s, a, director, heroes, name, lane, rank, now, most)
    if not hall_window_stages[s.fort_stage] then return 0 end
    local plan = window_group()
    a.window_turn = (a.window_turn or 0) + 1
    if a.window_turn % plan.every ~= 0 or not breed_ready(director, name) then return 0 end
    local size = math.max(1, math.min(plan.group, most or plan.group))
    for offset = 1, #hall_windows do
        local index = ((a.window_cursor or 0) + offset - 1) % #hall_windows + 1
        local w = hall_windows[index]
        local landing = Vector3(w[1], w[2], hall_window_floor)
        local target, target_position = spawn_target(heroes, landing, hall_window_clear)
        if target then
            local sent = 0
            for k = 1, size do
                local who = name
                if k > 1 then
                    a.infantry = a.infantry + 1
                    who = infantry(a, rank, now)
                end
                if breed_ready(director, who) then
                    local breed = Breeds[who]
                    -- Skaven land with the game's own jump-down landing; other breeds simply drop.
                    local animation = breed.smart_object_template == "default_clan_rat" and "jump_down" or nil
                    local along = (k - (size + 1) / 2) * hall_window_spread
                    if submit(s, a, director, who, Vector3(w[1], w[2] + along, w[3]), target_position, false, lane, nil, nil,
                            nil, animation) then
                        sent = sent + 1
                    end
                end
            end
            if sent > 0 then
                a.window_cursor = index
                a.window_sent = (a.window_sent or 0) + sent
                if mod.info then mod:info("HD_WINDOW epoch=%s breed=%s window=%d group=%d number=%d", tostring(s.epoch), name,
                    index, sent, a.window_sent) end
                return sent
            end
        end
    end
    return 0
end

-- Send the door's next fighters on Cataclysm, if they are due (hall_door above). Returns how many were queued.
local function hall_door_stream(s, a, director, heroes, now, rank, population)
    if s.fort_stage ~= "hall_defense" or not cataclysm() or now < (a.door_due or 0) then return 0 end
    a.door_due = now + hall_door.every
    a.door_ids, a.door_units = a.door_ids or {}, a.door_units or {}
    local outside, alive = 0, 0
    for id in pairs(a.door_ids) do
        if a.pending[id] then outside, alive = outside + 1, alive + 1 else a.door_ids[id] = nil end
    end
    for unit in pairs(a.door_units) do
        if HEALTH_ALIVE[unit] and Unit.alive(unit) then
            alive = alive + 1
            if not in_great_hall(Unit.world_position(unit, 0)) then outside = outside + 1 end
        else
            a.door_units[unit] = nil
        end
    end
    local sent = 0
    local group, keep, most = math.ceil(hall_door.group * sooner(s)), more(s, hall_door.keep), more(s, hall_door.most)
    local army_most = more(s, field_strength + priority_reserve)
    while sent < group and outside + sent < keep and alive + sent < most
            and population + sent < army_most and director.spawn_queue_size < infantry_queue_limit do
        local name = infantry(a, rank, now)
        a.door_cursor = (a.door_cursor or 0) + 1
        local placed
        for _, places in ipairs(hall_door_places) do
            for offset = 0, #places - 1 do
                local point = places[(a.door_cursor + offset - 1) % #places + 1]
                if enqueue(s, a, director, heroes, name, point, false, keep_entries[a.door_cursor % #keep_entries + 1],
                        nil, nil, true) then
                    placed = point
                    break
                end
            end
            if placed then break end
        end
        if not placed then break end
        a.infantry, a.door_sent, sent = a.infantry + 1, (a.door_sent or 0) + 1, sent + 1
        if mod.info then mod:info("HD_DOOR epoch=%s breed=%s x=%.1f y=%.1f outside=%d alive=%d number=%d",
            tostring(s.epoch), name, placed[1], placed[2], outside + sent, alive + sent, a.door_sent) end
    end
    return sent
end

local function defend_keep(s, a, director, heroes, now, rank, population, present)
    if not a.keep_due then
        a.keep_due = now
        a.keep_cursor = 0
        for lane=1,#layout.lanes do a.enabled[lane] = nil end
        a.enabled[1], a.enabled[2] = true, true
    end
    local surge = upper_stages[s.fort_stage] and cataclysm()
    if now < a.keep_due or director.spawn_queue_size >= infantry_queue_limit then return end
    a.keep_due = now + reinforcement_delay(surge and cata.upper_tick or 1)
    -- With the army full, the ranks already on their way in are the reinforcements. (This used to retire fighters
    -- more than 80 m from the party to make room inside the castle; every fighter now starts that far away.)
    local army_most = more(s, field_strength+priority_reserve)
    if population >= army_most then return end
    local room = more(s, surge and cata.upper_limit or population_limits[rank]) - director.spawn_queue_size - present
    local available = math.min(room, army_most-population)
    if available < 1 then return end
    local added = specials.update(s,a,director,heroes,siege_layout,rank,now,available)
    if room-added <= priority_reserve or available <= added or director.spawn_queue_size >= infantry_queue_limit then return end
    local cursor = a.keep_cursor or 0
    local crowd = surge and cata.upper_crowd or priority_reserve
    for offset=1,math.ceil((surge and cata.upper_per_tick or #keep_entries)*sooner(s)) do
        local i = (cursor+offset-1)%#keep_entries+1
        local lane = keep_entries[i]
        local point = layout.lanes[lane]
        local berserker = hall_berserker(s,a,director)
        local name = berserker or infantry(a,rank,now)
        local dropped = window_drop(s,a,director,heroes,name,lane,rank,now,available-added)
        if dropped > 0 or enter_inside(s,a,director,heroes,name,lane)
                or enqueue(s,a,director,heroes,name,point,false,lane) then
            a.infantry, a.keep_cursor, a.keep_sent = a.infantry+1, i, (a.keep_sent or 0)+1
            if berserker then
                a.hall_berserkers = (a.hall_berserkers or 0)+1
                if mod.info then mod:info("HD_HALL epoch=%s sent=%s number=%d stage=%s",tostring(s.epoch),berserker,
                    a.hall_berserkers,tostring(s.fort_stage)) end
            end
            added = added+math.max(dropped,1)
            if present>=crowd or added>=available or director.spawn_queue_size>=infantry_queue_limit then
                if present >= crowd then a.keep_due = now + interval(point) end
                return
            end
        end
    end
end

-- The Balrog's surviving runners (handed back by balrog_encounter.lua once he is dead) join the army's ranks.
local function enlist_leftovers(s, a)
    local list = s.helms_leftovers
    if not list or not a.approach then return end
    s.helms_leftovers = nil
    local n = 0
    for unit, bb in pairs(list) do
        if HEALTH_ALIVE[unit] and Unit.alive(unit) and BLACKBOARDS[unit] == bb then
            a.spawned = a.spawned + 1
            approach.add(s, unit, a.spawned)
            n = n + 1
        end
    end
    if mod.info then mod:info("HD_LEFTOVERS epoch=%s enlisted=%d stage=%s", tostring(s.epoch), n, tostring(s.fort_stage)) end
end

-- Once the passage burns, the fighters behind the Deeping Wall (its courtyard, the cliff stair, the passage: where
-- retire_old_front looks at the gate's checkpoint) cannot follow the party. Each one there is taken off the field once
-- it is fire_clear_distance metres or more from every defender and none of them can see it (unseen); a few are looked
-- at each half second, so they go a handful at a time. The army outside the wall walks to the gate meanwhile.
local fire_clear_distance, fire_clear_looks = 20, 6
local function clear_behind_fire(s, a, director, heroes, now)
    if not s.helms_passage_lit or s.helms_gate_event_triggered or now < (a.fire_clear_due or 0) then return end
    a.fire_clear_due = now + .5
    local list = director.spawned_enemies and director:spawned_enemies()
    local count = list and #list or 0
    if count == 0 then return end
    local cursor, looked, going = a.fire_clear_cursor or 0, 0, {}
    for _ = 1, count do
        cursor = cursor % count + 1
        local unit = list[cursor]
        local bb = HEALTH_ALIVE[unit] and Unit.alive(unit) and BLACKBOARDS[unit]
        local spawn = bb and bb.optional_spawn_data
        if spawn and spawn.helms_lane and bb.breed and not bb.breed.boss then
            local p = Unit.world_position(unit, 0)
            if p.y < -15 and p.x > -50 then
                looked = looked + 1
                local _, distance = nearest_hero(heroes, p)
                if distance and distance > fire_clear_distance^2 and unseen(s, heroes, p) then going[#going+1] = unit end
                if looked >= fire_clear_looks then break end
            end
        end
    end
    a.fire_clear_cursor = cursor
    local cleared = 0
    for _, unit in ipairs(going) do
        if retire(s.world, director, unit, BLACKBOARDS[unit], "far_away") then cleared = cleared + 1 end
    end
    if cleared > 0 then
        a.fire_cleared = (a.fire_cleared or 0) + cleared
        if mod.info then mod:info("HD_FIRE_CLEAR epoch=%s cleared=%d total=%d stage=%s", tostring(s.epoch), cleared,
            a.fire_cleared, tostring(s.fort_stage)) end
    end
end

-- Reserve space above surviving outdoor waves so the Troll and the first gate patrol can enter a crowded fight.
local function priority_limit(a, normal_limit)
    local count = 0
    for id, unit in pairs(a.field_units) do
        if unit == true or HEALTH_ALIVE[unit] then count = count + 1
        else a.field_units[id] = nil end
    end
    return math.max(normal_limit, math.min(count, field_strength) + priority_reserve)
end

-- Replenish the outdoor fight until a defender actually accepts the original fallback trigger.
-- After the Balrog. The user, 2026-11-23: "if any enemies are still spawned after killing the balrog they wait then when
-- the defend the forn tgate section is activate the rest that are still spawned try to attack the gate door or use the
-- latters"; then, after playing that: "after killing the balrog enimies should still spawn and come after us to push us
-- up the staires like it did before - then once we cross over where the fire blocks the path then maybe desspawn them
-- or have them go to the front gate". So from the Balrog's death the army fights on as it always did: it refills the
-- field and chases the party in through the breach and up the cliff stair (his surviving runners join it,
-- balrog_encounter.lua hands them back, enlist_leftovers). Once the passage above the stair burns behind the party
-- (note_passage: night_storm.lua's own rule for lighting it), the army waits until the gate's assault starts: no
-- fighter goes for a defender (siege_approach.lua gives it a place on the gate's ramp, as the assault's ranks have),
-- the field is refilled only to field_wait (by rank; Cataclysm field_wait_cata), and the chasers left behind the fire
-- are taken off the field once no defender is near enough to see them go (clear_behind_fire). When the assault starts,
-- the waiting ranks attack: eight at a time strike the doors (siege_patrols.lua), the rest go up the nest ladders.
local field_wait, field_wait_cata = {30, 40, 50, 60, 70}, 100
-- The passage above the cliff stair is lit once the party is on its way to the gate with no hero left in it, or at the
-- latest when the gate's defence starts (night_storm.lua passage_should_burn: these are its stages and its box).
local passage_ahead = {stairs = true, hallway = true}
-- Where a hero has not come through the passage yet (the user, 2026-11-23: "make it so all plaayers ahve to pass
-- through to blockw ith fire please"): the courtyard side, the landing at the cliff stair's top with the corridor to the
-- arch, and the passage itself; night_storm.lua's PASSAGE_BEHIND, the same boxes.
local passage_box = {{-33, -110, -20, 60, -10, 30}, {-38.6, -80.5, 17, -31.0, -64.4, 24}, {-43.4, -67.3, 20.6, -36.2, -43.6, 25.6}}
local function note_passage(s, heroes)
    if s.helms_passage_lit or not s.fort_stage or passage_ahead[s.fort_stage] then return end
    if s.fort_stage == "gate_approach" then
        for _, hero in ipairs(heroes) do
            if HEALTH_ALIVE[hero] and Unit.alive(hero) then
                local p = Unit.world_position(hero, 0)
                for _, b in ipairs(passage_box) do
                    if p.x >= b[1] and p.y >= b[2] and p.z >= b[3] and p.x <= b[4] and p.y <= b[5] and p.z <= b[6] then return end
                end
            end
        end
    end
    s.helms_passage_lit = true
    if mod.info then mod:info("HD_PASSAGE epoch=%s lit stage=%s balrog_dead=%s", tostring(s.epoch), tostring(s.fort_stage),
        tostring(s.balrog_defeated == true)) end
end
local function field_waits(s)
    return s.balrog_defeated == true and s.wall_at ~= nil and s.helms_passage_lit == true and not s.helms_gate_assault_enabled
end

local function population_limit(s, rank)
    if opening_field(s) then return 160 + priority_reserve end
    if field_waits(s) then return (cataclysm() and field_wait_cata or field_wait[rank]) + priority_reserve end
    if s.fort_stage == "gate_breached" then
        return (cataclysm() and cata.pressure or breach_pressure[rank]) + priority_reserve
    end
    return s.helms_gate_event_triggered and population_limits[rank] or field_pressure + priority_reserve
end

-- The ranks that form at the lever are Clanrats and Fanatics alone; elites join only when the party earns them.
local function field_breed(index)
    return opening_weak[(index-1)%#opening_weak+1]
end

-- Assemble the ranks and the later reinforcements on exposed mud in front of the spawn rocks.
local function formation_point(slot, formed)
    local anchor = layout.lanes[13]
    local rows = formed and formation_rows or reinforcement_rows
    local row = (slot-1) % rows
    local file = math.floor((slot-1) / rows)
    local half = formation_columns / 2
    local column = (file*11 + half) % formation_columns - half
    local x = anchor[1] + column*1.9
    local y = formed and 20 + row*1.55 or 29.9 + row*1.6
    local lane, nearest = 13, math.huge
    for _,candidate in ipairs(field_lanes) do
        local p = layout.lanes[candidate]
        local distance = (x-p[1])^2 + (y-p[2])^2
        if distance < nearest then lane, nearest = candidate, distance end
    end
    return {x, y, anchor[3]}, lane
end

-- Siege Challenge waves, by difficulty rank (2 Recruit .. 5 Legend, 6 any Cataclysm). Each wave shares one budget
-- across its entrances, is sent within challenge_window seconds and the next follows challenge_periods seconds after it
-- began. The Deeping Wall's first wave is Classic's whole formed charge (opening_strength). Waves used to be 18 to 38
-- every 40 to 48 s (the user's friend, 2026-11-28: "make more enemies spawn in the starting rounds"); the user chose
-- Classic-sized waves with the elites still capped, so a party that falls behind is not buried under elites.
local challenge_sizes = {[2]=60, [3]=75, [4]=90, [5]=110, [6]=130}
local challenge_elites = {[2]=3, [3]=4, [4]=5, [5]=7, [6]=9}
local challenge_periods = {outer_wall=45, wall_breached=45, gate_defense=45, gate_breached=45,
    hall_defense=45, upper_defense=45}
-- How long a wave keeps sending, and the most enemies alive at once (survivors of earlier waves included) that still
-- let a wave send more: twice a wave, never more than Classic's Cataclysm gate (cata.pressure).
local challenge_window, challenge_alive_limit = 20, 200
local function challenge_rank()
    return math.max(2, math.min(6, Managers.state.difficulty:get_difficulty_rank()))
end

-- Queue the Workshop surge from charge +30 as casualties free places, until the wall falls.
local function opening_tick(s, a, director, heroes, now, population)
    local wave = a.opening
    if not wave or s.wall_at or s.helms_gate_event_triggered then return 0 end
    if wave.phase == 1 and a.charge_at and now >= a.charge_at + 30 then
        wave.phase, wave.count, wave.due, wave.slots, wave.cursor = 2, 0, now, {}, 1
    end
    local formed = wave.phase == 1
    -- Siege Challenge forms Classic's whole charge; its later outer-wall enemies come in waves (challenge_wave).
    if s.helms_challenge and not formed then return 0 end
    local budget = formed and opening_strength + priority_reserve or opening_strength
    local target = formed and opening_strength or opening_surge
    local batch = math.min(formed and infantry_queue_limit or 3, infantry_queue_limit-director.spawn_queue_size,
        budget-population, target-wave.count)
    if batch <= 0 or now < wave.due then return 0 end
    wave.due = now + (formed and 0.2 or reinforcement_delay(0.75))
    local queued = 0
    for _ = 1, 12 do
        local slot = wave.cursor
        wave.cursor = slot % (formation_columns*(formed and formation_rows or reinforcement_rows)) + 1
        if not wave.slots[slot] then
            local point, lane = formation_point(slot, formed)
            local name = formed and field_breed(wave.count+1) or opening_weak[wave.count % #opening_weak + 1]
            if enqueue(s, a, director, heroes, name, point, false, lane, wave.phase, slot) then
                wave.slots[slot] = true
                wave.count = wave.count + 1
                queued = queued + 1
                a.infantry = a.infantry + 1
                if queued == batch then break end
            end
        end
    end
    return queued
end

-- Try each field emitter's center and two authored flank positions independently within the shared population budget.
local function spawn_lane(s,a,director,heroes,lane,now,rank,capacity)
    local center = layout.lanes[lane]
    local field = lane <= 4 or lane == 13
    local opening = field and opening_field(s)
    local pulse = a.opening_field_pulse or 1
    if opening then
        capacity = math.min(capacity, opening_field_batches[pulse])
    end
    local added = 0
    for i=1,field and 3 or 1 do
        if added >= capacity or director.spawn_queue_size >= infantry_queue_limit then break end
        local point = center
        if i > 1 then point = {center[1] + (i == 2 and -1 or 1), center[2]+.7, center[3]} end
        if enqueue(s,a,director,heroes,infantry(a,rank,now),point,false,lane) then
            added = added+1
            a.infantry = a.infantry+1
        end
    end
    if opening and added > 0 then a.opening_field_pulse = pulse % #opening_field_batches + 1 end
    return added
end

-- Send one mixed group of Chaos Warriors and Shielded Stormvermin from a single field emitter.
local function elite_wave(s, a, director, heroes, rank, now)
    local script = a.script
    local lane = elite_lanes[script.elite_sent % #elite_lanes + 1]
    local center = layout.lanes[lane]
    local group = elite_groups[rank]
    local sent = 0
    for i = 1, group[1] + group[2] do
        local name = i <= group[1] and "chaos_warrior" or "skaven_storm_vermin_with_shield"
        local point = {center[1] + (i - (group[1]+group[2]+1)/2)*1.3, center[2] + (i%2)*.9, center[3]}
        if enqueue(s,a,director,heroes,name,point,false,lane) then sent = sent + 1 end
    end
    if sent == 0 then return end
    script.elite_sent = script.elite_sent + 1
    script.elite_due = now + elite_period
    if mod.info then mod:info("HD_OPENING epoch=%s event=elite_wave wave=%d lane=%d sent=%d kills=%d t=%.1f",
        tostring(s.epoch), script.elite_sent, lane, sent, script.kills, now - a.charge_at) end
end

-- Count the party's kills among the first ranks and release each scripted escalation exactly once.
local function opening_script(s, a, director, heroes, rank, now)
    local script = a.script
    if not script or script.closed then return end
    if s.helms_gate_event_triggered then
        script.closed = true
        return
    end
    if now >= (script.preload_at or 0) then
        script.preload_at = now + 2
        local loader = director.enemy_package_loader
        for _, name in ipairs(scripted_breeds) do
            if not loader:is_breed_processed(name) then loader:request_breed(name,true,"event") end
        end
    end
    for unit, bb in pairs(script.wave) do
        if not HEALTH_ALIVE[unit] or BLACKBOARDS[unit] ~= bb then
            script.wave[unit] = nil
            script.kills = script.kills + 1
        end
    end
    -- Until the formation has finished assembling, measure against its full strength.
    local total = a.opening and a.opening.phase == 1 and opening_strength or script.formed
    local age = now - a.charge_at
    if not script.troll_called and (total > 0 and script.kills >= math.min(troll_kills,total) or age >= troll_deadline) then
        script.troll_called = true
        a.due.survival = now
        if mod.info then mod:info("HD_OPENING epoch=%s event=troll_called kills=%d of=%d t=%.1f",
            tostring(s.epoch), script.kills, total, now - a.charge_at) end
    end
    if script.troll_at and not script.ambush_done and now >= script.troll_at + ambush_delay
            and specials.ambush(s,a,director,heroes,siege_layout,rank,now,ambush_orders) then
        script.ambush_done = true
        if mod.info then mod:info("HD_OPENING epoch=%s event=ambush kills=%d after_troll=%.2f t=%.1f",
            tostring(s.epoch), script.kills, now - script.troll_at, now - a.charge_at) end
    end
    if not script.elite_at and (script.kills*2 > total or age >= elite_deadline) then
        script.elite_at, script.elite_due, script.elite_sent = now, now, 0
        if mod.info then mod:info("HD_OPENING epoch=%s event=elites_called kills=%d of=%d t=%.1f",
            tostring(s.epoch), script.kills, total, now - a.charge_at) end
    end
    if script.elite_at and script.elite_sent < elite_waves and now >= script.elite_due then
        elite_wave(s,a,director,heroes,rank,now)
    end
    if script.ambush_done and script.elite_sent == elite_waves then script.closed = true end
end

-- Paced specials wait for the scripted ambush while the outer wall stands.
local function specials_held(s, a)
    local script = a.script
    return script and not script.closed and not script.ambush_done and opening_field(s)
end

local function monster_present(member)
    return member and (member.boss_pending or member.boss_unit and HEALTH_ALIVE[member.boss_unit])
end

-- Siege Challenge: a stage monster that leaves without a hero's kill (shoved through a floor, a wall or the hay and
-- killed by the world, or taken off by the game) comes back with the health it had (the user, 2026-11-30: "when the
-- monster respawns its health is reset back to full health, rather than retaining the health it had"). Its health is
-- followed while it lives, as shares of its full health (so a change of party size keeps the proportion), and put on the
-- replacement KEEP_HEALTH_AFTER seconds after it appears, once guests have it. A Troll also keeps the health it lost for
-- good each time it went down, and its wounded state, by its own rules (ChaosTrollHealthExtension:set_downed_finished).
-- A hero's kill clears it (Cataclysm's second hall ogre starts full). Log: HD_MONSTER_HEALTH.
local KEEP_HEALTH_AFTER = 1
local function monster_health(unit)
    local health = ScriptUnit.has_extension(unit, "health_system")
    local top = health and health.health
    if not top or top <= 0 then return end
    local full = health.current_max_health or top
    local left = top - (health.damage or 0)
    if health.state == "down" then
        -- A downed Troll stands up with at most this share of its health and keeps that for good.
        local action = health.action
        left = math.min(left, top * (action and action.respawn_hp_max_percent or 1))
        top = left
    end
    return {top = top / full, left = math.max(left, 1) / full, wounded = (health.state == "wounded" or health.wounded) or nil}
end

-- Put kept health on a replacement. False while it should be tried again (a Troll before its first sync to guests).
local function put_health(unit, kept)
    local health = ScriptUnit.has_extension(unit, "health_system")
    local top = health and health.health
    if not top or top <= 0 then return true end
    local full = health.current_max_health or top
    local taken = health.damage or 0
    local network = Managers.state.network
    local id = network and network:unit_game_object_id(unit)
    if health.current_max_health then
        if health._initial_sync == false or health.state == "down" then return false end
        local new_top = math.min(top, math.max(1, full * kept.top))
        if new_top < top then
            GenericHealthExtension.set_max_health(health, new_top)
            health.go_down_health, health.respawn_hp_min = health:respawn_thresholds(nil, health.health)
        end
        if kept.wounded then health.wounded, health.state = true, "wounded" end
        health.damage = math.max(0, math.min(DamageUtils.networkify_health(full * (kept.top - kept.left) + taken),
            health.health - 1))
        health:sync_health_to_clients(false)
    else
        local damage = math.max(0, math.min(DamageUtils.networkify_health(full * (1 - kept.left) + taken), top - 1))
        health:set_current_damage(damage)
        if id then
            network.network_transmit:send_rpc_clients("rpc_sync_damage_taken", id, false, false,
                NetworkUtils.get_network_safe_damage_hotjoin_sync(damage),
                NetworkLookup.health_statuses[health.state or "alive"] or NetworkLookup.health_statuses.alive)
        end
    end
    return true
end

-- Spawn each timed defender encounter once, through a loaded, unoccupied entry with native floor and body clearance.
local function defense_monster(s, a, director, heroes, stage)
    local encounter = stage == "outer_wall" and {
        breed = "chaos_troll", entries = {layout.lanes[13], layout.lanes[1], layout.lanes[4]},
    } or layout.defense_monsters[stage]
    -- In the keep its own entries inside the walls are tried first, each only if no defender can see it.
    local entries = {}
    if keep_inner[stage] then
        for _, entry in ipairs(encounter.entries) do entries[#entries+1] = {entry[1],entry[2],entry[3],inner=true} end
    end
    for _, entry in ipairs(encounter.entries) do entries[#entries+1] = entry end
    -- More Players 2's level (BTMP above): now and then a second of the same monster comes with it, from the next clear
    -- entry. Only the first is the stage's own (Siege Challenge waits for that one's death).
    local boost = s.helms_btmp
    local pair = boost and boost.monster > 0 and math.random() < boost.monster
    local made = 0
    for _, entry in ipairs(entries) do
        local position, target = spawn_position(s,director,heroes,encounter.breed,entry,true,entry.inner)
        if position then
            local direction = target - position
            local extra = made > 0
            local data = {ignore_breed_limits=true, ignore_event_counter=true, force_boss_health_ui=true,
                far_off_despawn_immunity=true, side_id=director.default_enemy_side_id, helms_lane=stage,
                helms_btmp_extra=extra or nil}
            if s.helms_challenge and not extra then data.helms_challenge_monster = stage end
            local breed = Breeds[encounter.breed]
            local unit = director:spawn_unit_immediate(breed,position,Quaternion.look(Vector3(direction.x,direction.y,0.001)),
                "event",nil,nil,data)
            if not unit then return end
            if extra then
                if mod.info then mod:info("HD_BTMP_MONSTER epoch=%s stage=%s breed=%s level=%d x=%.1f y=%.1f z=%.1f",
                    tostring(s.epoch), stage, breed.name, boost.level, position.x, position.y, position.z) end
            else
                a.defense_monsters[stage] = true
                if mod.info then mod:info("HD_MONSTER epoch=%s stage=%s breed=%s x=%.1f y=%.1f z=%.1f", tostring(s.epoch),
                    stage, breed.name, position.x, position.y, position.z) end
                a.defense_units = a.defense_units or {}
                a.defense_units[stage] = unit
                if s.helms_challenge then
                    local entry = a.challenge_monsters[stage]
                    entry.spawn = data
                    -- The health it had when it left (monster_health above); none for a first spawn.
                    local kept = entry.health
                    if kept and kept.left < 1 then
                        entry.restore, entry.restore_at = kept, game_time() + KEEP_HEALTH_AFTER
                    end
                end
            end
            a.spawned = a.spawned + 1
            a.counts[breed.name] = (a.counts[breed.name] or 0) + 1
            data.helms_ordinal = a.spawned
            watch_spawn(s,unit,data)
            join_attack(s,unit,data,heroes)
            made = made + 1
            if not pair or made >= 2 then return end
        end
    end
end

-- Report the native monsters required for this hold, including both sequential Cataclysm hall ogres.
function M.challenge_monsters(s, stage)
    local encounter = layout.defense_monsters[stage]
    local rank = Managers.state.difficulty:get_difficulty_rank()
    local required = 0
    if stage == "outer_wall" or encounter and (not encounter.only
            or encounter.only == "legend" and rank >= 5 and rank <= 8
            or encounter.only == "cataclysm" and cataclysm()) then
        required = stage == "hall_defense" and cataclysm() and 2 or 1
    end
    local a = s.army
    local entry = a and a.challenge_monsters and a.challenge_monsters[stage]
    return entry and entry.kills or 0, required
end

-- Retain a slot until the party kills its exact native actor. A missing or reused handle gets a replacement.
local function schedule_challenge_monster(s, a, now)
    local stage = s.fort_stage or (not s.wall_at and a.charge_at and "outer_wall")
    if not stage then return end
    local kills, required = M.challenge_monsters(s, stage)
    if kills >= required then return end
    a.challenge_monsters = a.challenge_monsters or {}
    local entry = a.challenge_monsters[stage]
    if not entry then
        entry = {kills = 0}
        a.challenge_monsters[stage] = entry
        local encounter = layout.defense_monsters[stage]
        a.defense_monsters[stage] = encounter and s.fort_since + encounter.delay or a.charge_at + 20
    elseif entry.spawn then
        local unit = a.defense_units[stage]
        local bb = HEALTH_ALIVE[unit] and Unit.alive(unit) and BLACKBOARDS[unit]
        if not bb or bb.about_to_be_destroyed or bb.optional_spawn_data ~= entry.spawn then
            entry.spawn = nil
            a.defense_monsters[stage] = now + 2
        elseif entry.restore then
            if now >= entry.restore_at and put_health(unit, entry.restore) then
                if mod.info then
                    local health = ScriptUnit.has_extension(unit, "health_system")
                    mod:info("HD_MONSTER_HEALTH epoch=%s stage=%s kept=%.3f top=%.3f wounded=%s now=%.1f of=%.1f",
                        tostring(s.epoch), stage, entry.restore.left, entry.restore.top, tostring(entry.restore.wounded),
                        health and health.health - (health.damage or 0) or -1, health and health.health or -1)
                end
                entry.restore, entry.restore_at = nil, nil
            end
        else
            entry.health = monster_health(unit) or entry.health
        end
    end
end

-- Record each native monster death once. Non-party deaths and despawns leave its slot open for a replacement.
local function challenge_monster_killed(unit, bb, killer, blow)
    local s = visit
    local a = s and s.helms_challenge and s.army
    local data = bb and bb.optional_spawn_data
    local stage = data and data.helms_challenge_monster
    local entry = a and a.challenge_monsters and a.challenge_monsters[stage]
    if not entry or entry.spawn ~= data or a.defense_units[stage] ~= unit then return end
    entry.spawn = nil
    if mod.helms_challenge_hero(killer, blow) then entry.kills, entry.health = entry.kills + 1, nil end
    local kills, required = M.challenge_monsters(s, stage)
    a.defense_monsters[stage] = kills >= required or game_time() + (kills > 0 and cata.second_ogre or 2)
end

-- Call small elite groups through the Great Hall entrance while the host's live Sauron is fighting.
local function challenge_escort(s, director, heroes, now)
    local guard = s.sauron_guard
    if not guard then
        s.sauron_guard = {due = now + 12, units = {}, cursor = 0}
        return
    end
    if now < guard.due then return end
    local alive = 0
    for unit, data in pairs(guard.units) do
        local bb = HEALTH_ALIVE[unit] and Unit.alive(unit) and BLACKBOARDS[unit]
        if bb and not bb.about_to_be_destroyed and bb.optional_spawn_data == data then
            alive = alive + 1
        else
            guard.units[unit] = nil
        end
    end
    local size = cataclysm() and 3 or 2
    local space = math.min(size, size * 2 - alive)
    local sent = 0
    for i = 1, space do
        local name = (guard.cursor % 3 == 2) and "chaos_warrior" or "skaven_storm_vermin"
        local entries = {inner_porch, inner_stair, inner_road, {layout.lanes[1], layout.lanes[2]}}
        local unit
        for _, group in ipairs(entries) do
            for j = 1, #group do
                local point = group[(j + guard.cursor - 1) % #group + 1]
                local p, target = spawn_position(s, director, heroes, name, point, false, point.inner)
                if p then
                    local d = target - p
                    local data = {side_id = director.default_enemy_side_id, ignore_event_counter = true,
                        ignore_breed_limits = true, far_off_despawn_immunity = true, helms_sauron_guard = s.epoch}
                    unit = director:spawn_unit_immediate(Breeds[name], p, Quaternion.look(Vector3(d.x,d.y,.001)),
                        "event", nil, nil, data)
                    if unit then
                        guard.units[unit] = data
                        local hero = nearest_hero(heroes, p)
                        if hero then AiUtils.aggro_unit_of_enemy(unit, hero) end
                        break
                    end
                end
            end
            if unit then break end
        end
        if not unit then break end
        guard.cursor, sent = guard.cursor + 1, sent + 1
    end
    guard.due = now + (sent > 0 and 40 or 2)
end

-- Construct due defense monsters in the native director frame, after player position lookups have been refreshed.
local function update_spawn_queue(original, director, t, ...)
    local s = visit
    local a = s and s.army
    if s and s.horn_held and director == Managers.state.conflict then
        local queue = director.spawn_queue
        for i = director.first_spawn_index + director.spawn_queue_size - 1, director.first_spawn_index, -1 do
            local ticket = queue[i]
            local data = ticket[7] or {}
            local side_id = data.side_id or director.default_enemy_side_id
            if s.horn_enemy_sides[side_id] and not ticket[1].is_player and not data.helms_sauron
                    and not data.helms_sauron_preview and not data.helms_balrog then
                director:remove_queued_unit(ticket[10])
            end
        end
        return original(director, t, ...)
    end
    local sauron = s and s.helms_challenge and s.fort_stage == "boss_fighting" and s.sauron_unit
    local boss_bb = sauron and HEALTH_ALIVE[sauron] and BLACKBOARDS[sauron]
    if boss_bb and not boss_bb.about_to_be_destroyed and boss_bb.optional_spawn_data
            and boss_bb.optional_spawn_data.helms_sauron == s.epoch and not s.sauron_killed
            and director == Managers.state.conflict and host() and not Managers.state.game_mode:is_game_mode_ended() then
        local side = Managers.state.side:get_side_from_name("heroes")
        if side and side.PLAYER_AND_BOT_UNITS[1] and not GameModeHelper.side_is_disabled("heroes") then
            challenge_escort(s, director, side.PLAYER_AND_BOT_UNITS, t)
        end
    end
    -- Endless: the round's monsters are made here, in the director's own frame (siege_endless.lua M.director_frame).
    if s and s.helms_endless and a and a.active and a.director == director and Managers.state.conflict == director
            and host() and mod.helms_endless_director and not Managers.state.game_mode:is_game_mode_ended() then
        mod.helms_endless_director(director, t)
    end
    if a and a.check_defense_spawns and a.director == director and Managers.state.conflict == director then
        a.check_defense_spawns = nil
        if a.active and host() and (not a.balrog_withdrawal or s.balrog_army_resumed)
                and not Managers.state.game_mode:is_game_mode_ended() then
            local side = Managers.state.side:get_side_from_name("heroes")
            local heroes = side and side.PLAYER_AND_BOT_UNITS
            if heroes and heroes[1] and not GameModeHelper.side_is_disabled("heroes") then
                for stage, due in pairs(a.defense_monsters) do
                    if type(due) == "number" and t >= due and (not s.helms_challenge or stage == s.fort_stage
                            or stage == "outer_wall" and not s.fort_stage and not s.wall_at) then
                        defense_monster(s,a,director,heroes,stage)
                    end
                end
            end
        end
    end
    return safe_spawn_queue(original, director, t, ...)
end

-- The opening encounter fields a pair on native Cataclysm ranks 6–8. Rank 9 is Versus.
-- Both locations must be clear before the first request. Later Tank slots wait for both monsters.
local function spawn_boss(s,a,director,heroes,now,population,limit)
    if population >= limit or not a.first_troll_point and (monster_present(a) or monster_present(a.boss_partner)) then return 0 end
    for _,slot in ipairs({"survival","tankspawner4","tankspawner5"}) do
        if a.due[slot] and now >= a.due[slot] then
            local rank = Managers.state.difficulty:get_difficulty_rank()
            -- The scripted opening fields a single Troll on every difficulty.
            local pair = false
            local needed = pair and not a.first_troll_point and 2 or 1
            if limit-population < needed then return 0 end
            local points = slot == "survival" and {layout.lanes[13], layout.lanes[1], layout.lanes[4]}
                or layout.tanks[slot == "tankspawner4" and "tank4" or "tank5"]
            local ready = {}
            for index,point in ipairs(points) do
                if index ~= a.first_troll_point then
                    local pos,target = spawn_position(s,director,heroes,"chaos_troll",point,true)
                    if pos then ready[#ready+1] = {pos=pos,target=target,index=index} end
                    if #ready == needed then break end
                end
            end
            if #ready == needed then
                local added = 0
                for _,entry in ipairs(ready) do
                    local member = a.first_troll_point and a.boss_partner or a
                    if not submit(s,a,director,"chaos_troll",entry.pos,entry.target,member,slot) then break end
                    added, a.boss_slot = added+1, slot
                    if pair and not a.first_troll_point then
                        a.first_troll_point, a.boss_partner = entry.index, {}
                    else
                        a.due[slot], a.killed[slot], a.first_troll_point = nil, true, nil
                    end
                end
                return added
            end
            if pair then return 0 end
        end
    end
    return 0
end

local function army_status()
    local a = visit and visit.army
    if not a then return nil end
    local counts = {}
    for key,value in pairs(a.counts) do counts[key] = value end
    return {active=a.active, started=a.started, elapsed=game_time()-a.started, infantry=a.infantry,
        spawned=a.spawned, field_spawned=a.field_spawned or 0, field_strength=opening_strength,
        counts=counts, boss_slot=a.boss_slot, patrols=a.patrol_count,
        next_patrol=a.next_patrol, wall_origin=a.wall_origin, rallying=a.approach and a.approach.hold}
end

-- Stop outstanding field spawns and return navigation ownership before ordering the withdrawal.
function M.withdraw(s)
    local a, director = s.army, Managers.state.conflict
    if not a or a.balrog_withdrawal then return end
    a.balrog_withdrawal = true
    a.check_defense_spawns = nil
    -- No Troll after the Balrog (the user, 2026-11-23: "when the balrog dies and players are walking through the
    -- tunnel that catches fire a ranodm troll spawns - can you stiop it from spawning please?"). The level's timed Tank
    -- slots (tankspawner4, 274 s after the wall's timer: 7:48 after the charge, as the party walked the burning
    -- passage; tankspawner5 much later) are closed for good when the Balrog comes, as the gate's event closes them.
    for _, slot in ipairs({"tankspawner4", "tankspawner5"}) do
        a.enabled[slot], a.due[slot], a.killed[slot] = nil, nil, true
    end
    for i=director.first_spawn_index+director.spawn_queue_size-1,director.first_spawn_index,-1 do
        local ticket = director.spawn_queue[i]
        if a.pending[ticket[10]] then withdraw_ticket(a,director,ticket) end
    end
    if s.helms_challenge then return end
    bomb_rats.clear(s)
    patrols.reset(s)
    approach.reset(s)
end

M.march_tree = formation_behavior
M.retire = retire

-- Restore a still-owned native actor before its unit handle is released or recycled.
local function release_horn_actor(s, unit)
    local held = s.horn_held and s.horn_held[unit]
    if not held then return end
    s.horn_held[unit] = nil
    if not Unit.alive(unit) then return end
    if held.bones then
        Unit.set_animation_bone_mode(unit, held.bones)
        Unit.set_animation_root_mode(unit, held.root)
    end
    if held.brain and held.brain:bt() == held.still_tree then
        held.brain._bt = held.tree
        held.bb.activation_lock = held.lock
        -- A hold that was interrupted part-way has no locomotion record to restore.
        if held.loco then
            if held.movement then held.loco:set_movement_type(held.movement) end
            held.loco:set_affected_by_gravity(held.gravity)
        end
    end
end

-- Preserve the currently drawn pose and suspend only the selected hostile's locomotion and attack tree.
local function hold_horn_actor(s, system, unit, extension, bb)
    local held = {}
    s.horn_held[unit] = held
    if Unit.has_animation_state_machine(unit) then
        held.bones, held.root = Unit.animation_bone_mode(unit), Unit.animation_root_mode(unit)
        Unit.set_animation_bone_mode(unit, "ignore")
        Unit.set_animation_root_mode(unit, "ignore")
    end
    if not bb then return end
    local brain, loco, nav = extension:brain(), bb.locomotion_extension, bb.navigation_extension
    local name = "helms_horn_still"
    if not system._behavior_trees[name] then
        system._behavior_trees[name] = BehaviorTree:new({"BTSelector", name=name}, name)
    end
    held.brain, held.tree, held.still_tree = brain, brain:bt(), system._behavior_trees[name]
    held.bb, held.lock = bb, bb.activation_lock
    brain:bt():root():set_running_child(unit, bb, game_time(), nil, "aborted")
    brain:load_brain(name)
    bb.activation_lock = name
    bb.target_unit, bb.delayed_target_unit, bb.attacking_target, bb.previous_attacker = nil, nil, nil, nil
    if nav and nav._nav_bot and POSITION_LOOKUP[unit] then
        -- The game's stop() stores POSITION_LOOKUP[unit]. For a fighter the game has not refreshed this frame (one
        -- that spawned moments ago, or one frozen far from the party) that entry is last frame's vector, which the
        -- engine rejects ("Vector3 expected, got userdata"). That error stopped the horn on November 20. Give the
        -- table this frame's position first.
        POSITION_LOOKUP[unit] = Unit.world_position(unit, 0)
        nav:stop()
    end
    held.loco, held.movement, held.gravity = loco, loco.movement_type, loco._affected_by_gravity ~= false
    held.position, held.rotation = Vector3Box(Unit.world_position(unit, 0)), QuaternionBox(Unit.local_rotation(unit, 0))
    loco:set_animation_driven(false, false)
    loco:set_movement_type(loco._engine_extension_id and "disabled" or "script_driven")
    loco:set_wanted_velocity(Vector3(0,0,0))
    loco:set_wanted_rotation(Unit.local_rotation(unit, 0))
    if loco.set_external_velocity then loco:set_external_velocity(Vector3(0,0,0)) end
end

-- Correct a physical displacement using the actor's original replicated root while the horn is sounding.
local function keep_horn_position(unit, held)
    if not held.loco then return end
    local origin = held.position:unbox()
    if Vector3.distance_squared(Unit.world_position(unit, 0), origin) > .0001
            and Managers.state.network:unit_game_object_id(unit) then
        held.loco:teleport_to(origin, held.rotation:unbox())
    end
end

-- Find hostile AI on both peers, including native arrivals registered since the preceding frame.
function M.freeze_at_horn(s)
    local sides = Managers.state.side
    local heroes = sides and sides:get_side_from_name("heroes")
    local system = Managers.state.entity and Managers.state.entity:system("ai_system")
    if not heroes or not system then return end
    visit = s
    if not s.horn_held then
        s.horn_held, s.horn_enemy_sides = {}, {}
        for _,side in ipairs(heroes:get_enemy_sides()) do s.horn_enemy_sides[side.side_id] = true end
        if s.army then s.army.check_defense_spawns = nil end
    end
    for unit,extension in pairs(system.unit_extension_data) do
        local side = sides.side_by_unit[unit]
        if side and s.horn_enemy_sides[side.side_id] and HEALTH_ALIVE[unit] and Unit.alive(unit)
                and not extension.is_bot and not (extension._breed and extension._breed.is_player) then
            local bb = not extension.is_husk and BLACKBOARDS[unit]
            local data = bb and bb.optional_spawn_data or {}
            if unit == s.sauron_unit or unit == s.balrog_unit or data.helms_sauron or data.helms_sauron_preview or data.helms_balrog then
                release_horn_actor(s, unit)
            elseif s.horn_held[unit] then
                keep_horn_position(unit, s.horn_held[unit])
            elseif extension.is_husk or bb and bb.locomotion_extension and extension.brain then
                hold_horn_actor(s, system, unit, extension, bb)
            end
        end
    end
end

-- Restore pooled or destroyed units before the engine removes their current AI extensions.
local function release_before_removal(original, system, unit, ...)
    if visit and visit.horn_held then release_horn_actor(visit, unit) end
    return original(system, unit, ...)
end

-- Observe immediate native spawns before their first behavior evaluation during the summit horn.
local function hold_before_ai(original, system, ...)
    if visit and visit.horn_held then M.freeze_at_horn(visit) end
    return original(system, ...)
end

-- Restore ordinary AI during teardown; at party recall retire the held hostiles through their owning director.
local function end_horn_hold(s, recall)
    if not s.horn_held then return end
    local director = recall and host() and Managers.state.conflict
    for unit in pairs(s.horn_held) do
        release_horn_actor(s, unit)
        if director and Unit.alive(unit) and unit ~= s.sauron_unit and unit ~= s.balrog_unit then
            retire(s.world, director, unit, BLACKBOARDS[unit], "deactivate_area")
        end
    end
    s.horn_held, s.horn_enemy_sides = nil, nil
end

function M.install(owner)
    mod = owner
    layout = mod:dofile(module_path.."siege_wave_layout")
    siege_layout = setmetatable({lanes = setmetatable({}, {__index = function(_, lane)
        local point = layout.lanes[lane]
        return point and siege_point(point)
    end})}, {__index = layout})
    patrols = mod:dofile(module_path.."siege_patrols")
    approach = mod:dofile(module_path.."siege_approach")
    bomb_rats = mod:dofile(module_path.."siege_bomb_rats")
    specials = mod:dofile(module_path.."siege_specials")
    mod.helms_spawn_target = spawn_target
    mod:hook("ConflictDirector","update_spawn_queue",update_spawn_queue)
    mod:hook("AISystem","update_brains",hold_before_ai)
    mod:hook("AISystem","on_remove_extension",release_before_removal)
    mod:hook("AISystem","on_freeze_extension",release_before_removal)
    patrols.install(mod,retire,formation_behavior)
    approach.install(mod)
    bomb_rats.configure(mod,approach,retire)
    specials.install(assign_route,approach.supported_floor,function(heroes,position,clearance)
        -- A special entering through a keep emitter obeys the same concealment as the infantry.
        if clearance > 0 and position.z > 10 and visit and not unseen(visit,heroes,position) then return end
        return spawn_target(heroes,position,clearance)
    end)
    mod.helms_siege_army_status = army_status
    mod.helms_challenge_monsters = M.challenge_monsters
    mod.helms_challenge_monster_killed = challenge_monster_killed
end

-- Let surviving runners detonate at the wall when the host publishes the original breach.
function M.bomb_wall(s,now)
    bomb_rats.breach(s,now)
end

-- Form the army when the lever is pulled. The first human attack supplies the breach deadline.
function M.start(s)
    if not host() or not s or not s.epoch then return end
    visit = s
    if s.army then return end
    local ok, boost = pcall(read_btmp)
    s.helms_btmp = ok and boost or nil
    if s.helms_btmp then
        local b = s.helms_btmp
        if mod.info then mod:info("HD_BTMP epoch=%s level=%d crowd=%.2f specials=%d haste=%.1f elite=%.1f monster=%.2f",
            tostring(s.epoch), b.level, b.crowd, b.specials, b.haste, b.elite, b.monster) end
        if mod.echo then mod:echo(string.format("More Players difficulty Level %d: the siege army is bigger and harder.", b.level)) end
    end
    local now = game_time()
    local a = {started=now, serial=0, agenda={}, enabled={},
        killed={}, due={}, pending={}, counts={}, active=true, infantry=0, spawned=0,
        script={wave={}, formed=0, kills=0},
        opening=not s.helms_endless and {phase=1, count=0, cursor=1, due=now, slots={}} or nil, held={}, field_units={},
        patrol_count=0, next_tick=now, cursor=0}
    s.army = a
    fire_outputs(a,"start",now)
end

-- Release the original armory supplies and retire the siege's enemies when the horn recalls the party.
function M.finish(s)
    if s then end_horn_hold(s, true) end
    local a = s and s.army
    if not a or not a.active then return end
    a.killed.StartChargeEvent = true
    bomb_rats.clear(s)
    cancel(a)
    patrols.reset(s)
    if a.approach then
        for unit in pairs(a.approach.watched) do
            if ALIVE[unit] then retire(s.world,a.director,unit,BLACKBOARDS[unit],"deactivate_area") end
        end
    end
    approach.reset(s)
end

-- ===================================================================================================================
-- The gate's defence (the user, 2026-11-22: "Stop spawning enimies and only spawn tons of bombs rats with sheilded
-- stormvermin replace for all diffuclties ... hav enimies start putting latters up to sniper nests where caos warriors
-- climb up too and players can knock the latters down but they come back up. Once the Doors are knocked down then start
-- spawning all enimies again"). From the gate's defence until the timber gate falls nothing else is sent: no lane
-- groups, no relief, no specials, no monsters and none of the old alternating shield and chaos patrols.
-- After playing it on Cataclysm (2026-11-23): "Need a ton more bomb rats for the front gate expicelally on cata its not
-- enough and theres too much dead time constantly spawn storm verminin and caos warriors to climb latters and more bomb
-- rats please". It came in waves (Cataclysm: 10 Bomb Rats, 10 shields and 4 Chaos Warriors, the next wave up to 45 s
-- later; 6 to 37 enemies alive in that playtest). Now three unbroken streams run from GATE_FIRST seconds into the
-- assault until the gate falls:
--   bombs     a Bomb Rat sets out from the field every bomb_every seconds (siege_bomb_rats.lua runs each to the doors)
--   shields   shield Stormvermin at the doors are topped up to `shields`, in patrols of up to four (siege_patrols.lua)
--   climbers  Chaos Warriors and Stormvermin in turn are topped up to `climbers`, one every climb_every seconds, and
--             sent at whoever holds the gate's top; with a nest ladder up (map_props.lua) they climb it into the nest,
--             with it thrown down they wait below until it is raised again
-- When the gate falls the streams stop, their survivors fight on and the army's own spawning picks up again. With about
-- twice the Bomb Rats the gate is about that much tougher (siege_breaches.lua, GATE_TOUGHNESS), so the fight at the
-- doors lasts about as long as before, without the gaps.
-- By difficulty rank: 2 Recruit, 3 Veteran, 4 Champion, 5 Legend, 6 any Cataclysm.
-- The climbers since 2026-11-23 (the user: "instead of caos warrors climbing the laters make it normal enimeis skaven
-- and normal zombies please for all difficulies but faster"): Clanrats and Fanatics in turn on every difficulty (they
-- were Chaos Warriors and Stormvermin), about twice as many at once and sent about twice as fast.
-- After a friend's playtest (the user, 2026-11-23: "also 50% more barrel rats, move 50% faster", "10% less enemies at
-- the main gate too"): a Bomb Rat sets out every bomb_every / 1.5 seconds (it was 5.0, 4.2, 3.4, 2.7, 1.6; for a day
-- they also ran 1.5 times as fast, siege_bomb_rats.lua), and the shields and climbers at once are about a tenth fewer, the
-- climbers sent a tenth less often (shields were 5, 6, 7, 8, 12, climbers 4, 5, 6, 8, 14 every 3, 2.5, 2, 1.6, 1.2 s).
-- On Champion and below about half the shield Stormvermin at the doors since 2026-11-24 (were 4, 5, 6 on Recruit,
-- Veteran, Champion; the user: "on champion an delow - dont spawn too many storm vermin").
local GATE_STREAMS = {
    [2] = {bomb_every = 3.33, shields = 2, climbers = 4, climb_every = 3.33},
    [3] = {bomb_every = 2.8, shields = 3, climbers = 5, climb_every = 2.78},
    [4] = {bomb_every = 2.27, shields = 3, climbers = 6, climb_every = 2.22},
    [5] = {bomb_every = 1.8, shields = 7, climbers = 7, climb_every = 1.78},
    [6] = {bomb_every = 1.07, shields = 11, climbers = 13, climb_every = 1.33},
}
local GATE_FIRST, GATE_SHIELD_GAP, GATE_BOMB_TOPUP = 4, 4, 6
local GATE_CLIMBERS = {"skaven_clan_rat", "chaos_fanatic"}
local GATE_CLIMBER_ENTRIES = {{-16,31.2,-5.63602},{-6,32,-5.8498},{5.92912,33.8,-6.4957}}
-- The gate's top, both nests and the walk between them: climbers go for a defender standing here.
local GATE_TOP = {-72.5, -12.6, 13.8, -54.5, -7.4, 18.5}

local function gate_waves_on(s)
    return s.fort_stage == "gate_defense" and not s.gate_at
end

local function on_gate_top(p)
    local b = GATE_TOP
    return p.x > b[1] and p.y > b[2] and p.z > b[3] and p.x < b[4] and p.y < b[5] and p.z < b[6]
end

-- The defender climbers go for: the one on the gate's top nearest the causeway, or nil when nobody is up there.
local function gate_top_target(heroes)
    local best, distance
    for _, hero in ipairs(heroes) do
        if HEALTH_ALIVE[hero] and Unit.alive(hero) then
            local p = Unit.world_position(hero, 0)
            if on_gate_top(p) then
                local d = (p.x + 63.6)^2 + (p.y + 7.8)^2
                if not distance or d < distance then best, distance = hero, d end
            end
        end
    end
    return best
end

-- The next climber's breed, in turn, skipping one whose package is not on every peer yet.
local function climber_breed(w, loader)
    for k = 1, #GATE_CLIMBERS do
        local turn = ((w.kind or 0) + k - 1) % #GATE_CLIMBERS + 1
        local name = GATE_CLIMBERS[turn]
        if not loader:is_breed_processed(name) then
            loader:request_breed(name, true, "event")
        elseif loader:is_breed_loaded_on_all_peers(name) then
            return name, turn
        end
    end
end

-- Queue one climber at a field entry, sent at the gate's top.
local function spawn_climber(s, w, director, heroes)
    local name, turn = climber_breed(w, director.enemy_package_loader)
    if not name then return false end
    local breed = Breeds[name]
    w.entry = (w.entry or 0) % #GATE_CLIMBER_ENTRIES + 1
    local e = GATE_CLIMBER_ENTRIES[w.entry]
    local from = approach.supported_floor(s.world, director.nav_world, Vector3(e[1], e[2], e[3]), breed, 2, 2, true)
    if not from or not spawn_target(heroes, from, 8) then return false end
    local data = {ignore_breed_limits=true, ignore_event_counter=true, far_off_despawn_immunity=true,
        side_id=director.default_enemy_side_id, helms_gate_climber=true, helms_spawn_clearance=8}
    if endless_tag then data.helms_endless, data.helms_endless_entry = endless_tag, endless_entry end
    data.spawned_func = function(unit)
        if not HEALTH_ALIVE[unit] or Managers.state.conflict ~= director then return end
        w.climbers[unit] = true
        if data.helms_endless and mod.helms_endless_spawned then mod.helms_endless_spawned(unit, data) end
        local side = Managers.state.side:get_side_from_name("heroes")
        local heroes = side and side.PLAYER_AND_BOT_UNITS or {}
        local target = gate_top_target(heroes) or (s.helms_challenge or s.helms_endless)
            and nearest_hero(heroes, Unit.world_position(unit,0))
        if target then AiUtils.aggro_unit_of_enemy(unit, target) end
    end
    if director:spawn_queued_unit(breed, Vector3Box(from), QuaternionBox(Quaternion.look(Vector3(0, -1, 0))),
            "event", nil, nil, data) == nil then
        return false
    end
    w.kind = turn
    return true
end

-- How many of the director's queued tickets carry the given mark.
local function queued(director, key)
    local n = 0
    for i = director.first_spawn_index, director.first_spawn_index + director.spawn_queue_size - 1 do
        local data = director.spawn_queue[i][7]
        if data and data[key] then n = n + 1 end
    end
    return n
end

-- The streams for the difficulty being played (the army's own rank is capped at Legend's).
local function gate_stream_size()
    if cataclysm() then return GATE_STREAMS[6] end
    return GATE_STREAMS[math.max(2, math.min(5, Managers.state.difficulty:get_difficulty_rank()))]
end

-- Whether the game is played on Legend or a Cataclysm setting.
local function legend_or_harder()
    if cataclysm() then return true end
    local difficulty = Managers.state.difficulty
    local rank = difficulty and difficulty.get_difficulty_rank and difficulty:get_difficulty_rank()
    return type(rank) == "number" and rank >= 5
end

-- Run the streams while gate_waves_on(s).
local function gate_streams(s, a, director, heroes, now)
    if not s.helms_gate_assault_enabled then return end
    local w = a.gate_waves
    if not w then
        w = {start_at = now + GATE_FIRST, climbers = {}, sent = 0}
        a.gate_waves = w
    end
    if now < w.start_at then return end
    local size = gate_stream_size()
    if not w.started then
        w.started = now
        if mod.info then
            mod:info("HD_GATE_STREAM epoch=%s bomb_every=%.1f shields=%d climbers=%d", tostring(s.epoch), size.bomb_every,
                size.shields, size.climbers)
        end
    end
    -- Bomb Rats: the quota never runs dry, so one sets out every bomb_every seconds.
    if (s.helms_bomb_quota or 0) < 2 then bomb_rats.add_wave(s, GATE_BOMB_TOPUP, size.bomb_every) end
    -- Shield Stormvermin at the doors.
    if now >= (w.shield_at or 0) then
        local short = size.shields - patrols.alive(s, "shield")
        local started = short > 0 and patrols.start(s, "shield", math.min(4, short)) or 0
        w.shield_at = now + (started > 0 and GATE_SHIELD_GAP or 1)
    end
    -- Climbers for the nest ladders.
    local count = queued(director, "helms_gate_climber")
    for unit in pairs(w.climbers) do
        if HEALTH_ALIVE[unit] and Unit.alive(unit) then count = count + 1 else w.climbers[unit] = nil end
    end
    if count < more(s, size.climbers) and now >= (w.climber_at or 0) then
        local sent = spawn_climber(s, w, director, heroes)
        if sent then w.sent = w.sent + 1 end
        w.climber_at = now + (sent and size.climb_every / sooner(s) or 1)
    end
    -- The climbers keep going for whoever holds the gate's top.
    if now >= (w.retarget_at or 0) then
        w.retarget_at = now + 3
        local target = gate_top_target(heroes)
        for unit in pairs(w.climbers) do
            local bb = BLACKBOARDS[unit]
            if bb and target and not bb.is_climbing and not bb.spawn and not (bb.target_unit
                    and HEALTH_ALIVE[bb.target_unit] and on_gate_top(Unit.world_position(bb.target_unit, 0))) then
                AiUtils.aggro_unit_of_enemy(unit, target)
            end
        end
    end
end
M.gate_streams = {sizes = GATE_STREAMS, first = GATE_FIRST, shield_gap = GATE_SHIELD_GAP, bomb_topup = GATE_BOMB_TOPUP,
    climbers = GATE_CLIMBERS, top = GATE_TOP, on = gate_waves_on, target = gate_top_target, size = gate_stream_size}

-- Reserve room for at most two overlapping waves of elites, counting the director's queued tickets as well.
local function challenge_elite_room(director, limit)
    local present = 0
    for _, name in ipairs({"skaven_storm_vermin", "skaven_storm_vermin_with_shield", "chaos_warrior",
            "skaven_plague_monk", "chaos_berzerker"}) do
        present = present + (director:count_units_by_breed(name) or 0) + (director.num_queued_spawn_by_breed[name] or 0)
    end
    return present < limit * 2
end

-- Send one wave member along a map-authored route, sharing the hall budget between its door and windows.
local function challenge_fighter(s, a, director, heroes, wave, tier)
    local stage, turn = wave.stage, wave.sent + 1
    local gate = stage == "gate_defense" and not s.gate_at
    local every = often(s, 7)
    local elite_most = math.floor(challenge_elites[tier] * (s.helms_btmp and s.helms_btmp.elite or 1) + .5)
    local elite = turn % every == 3 % every and wave.elites < elite_most
        and challenge_elite_room(director, elite_most)
    local name
    if elite then
        if gate and patrols.start(s, "shield", 1) == 1 then return true, true end
        local breeds = {"skaven_storm_vermin", "skaven_plague_monk", "chaos_warrior", "chaos_berzerker"}
        name = breeds[((wave.number + wave.elites - 1) % #breeds) + 1]
    elseif gate and turn % 3 == 1 then
        wave.climbers = wave.climbers or {}
        if spawn_climber(s, wave, director, heroes) then return true, false end
    end
    name = name or regulars[(a.infantry % #regulars) + 1]
    local keep = keep_inner[s.fort_stage]
    local lanes = (keep or gate or stage == "gate_breached" or stage == "gate_defense") and keep_entries or field_lanes
    local lane = lanes[(turn - 1) % #lanes + 1]
    if stage == "hall_defense" and window_drop(s, a, director, heroes, name, lane, tier, game_time(), 1) > 0 then
        return true, elite
    end
    if keep and enter_inside(s, a, director, heroes, name, lane) then return true, elite end
    for offset = 0, #lanes - 1 do
        lane = lanes[(turn - 1 + offset) % #lanes + 1]
        if enqueue(s, a, director, heroes, name, layout.lanes[lane], false, lane) then return true, elite end
    end
    return false
end

-- Admit a finite group for up to challenge_window seconds, then leave the rest of the interval clear of reinforcement
-- orders.
local function challenge_wave(s, a, director, heroes, now, population)
    local stage = s.fort_stage or (s.wall_at and "wall_breached" or "outer_wall")
    if stage == "upper_retreat" then stage = "upper_defense" end
    local period = challenge_periods[stage]
    if not period then return end
    local tier = challenge_rank()
    local size = more(s, challenge_sizes[tier], math.huge)
    local w = a.challenge_wave
    if not w or w.stage ~= stage then
        w = {stage=stage, number=0, next_at=now, sent=0, elites=0}
        a.challenge_wave = w
        if stage == "outer_wall" then
            w.opening = math.min(size, a.opening and a.opening.count or 0)
        elseif stage == "hall_defense" then
            w.next_at = now + 10
        end
    end
    if now >= w.next_at then
        w.sent, w.elites = w.opening or 0, 0
        w.opening, w.special_checked = nil, false
        w.climbers = {}
        w.number, w.until_at, w.next_at = w.number + 1, now + challenge_window, now + period
        if stage == "gate_defense" and not s.gate_at then
            local bombs = tier >= 5 and 2 or 1
            s.helms_bomb_quota = 0
            bomb_rats.add_wave(s, bombs, 2)
            w.sent = w.sent + bombs
        end
    end
    if not w.until_at or now >= w.until_at or w.sent >= size then return end
    local room = math.min(size - w.sent, math.min(size * 2, more(s, challenge_alive_limit)) - population,
        infantry_queue_limit - director.spawn_queue_size, math.ceil(6 * sooner(s)))
    if room < 1 then return end
    if not w.special_checked and stage ~= "gate_defense" and not (stage == "outer_wall" and w.number == 1) then
        w.special_checked = true
        if keep_inner[s.fort_stage] then
            for lane = 1, #layout.lanes do a.enabled[lane] = keep_lane[lane] end
        end
        local added = specials.update(s,a,director,heroes,siege_layout,math.min(tier,5),now,1)
        w.sent, room = w.sent + added, room - added
    end
    for i = 1, room do
        local sent, elite = challenge_fighter(s, a, director, heroes, w, tier)
        if not sent then break end
        w.sent, a.infantry = w.sent + 1, a.infantry + 1
        if elite then w.elites = w.elites + 1 end
    end
end

-- ===================================================================================================================
-- Endless (siege_endless.lua decides what each round sends; these put it on the map). Every fighter starts where the
-- arena's enemies come from and walks in:
--   wall  the field lanes; before the breach the army's own route takes them up the wall's ladders, after it through
--         the breach
--   gate  the two lanes by the causeway, up the ramp; while the gate stands the ordinary fighters are climbers for the
--         nest ladders, with the Bomb Rats and the shield Stormvermin at the doors as in Classic
--   keep  indoors: two in ten jump in at the Great Hall's windows, two in ten start under the upper floor's windows and
--         climb its ladders, four and a half in ten start out of every defender's sight on the porch, at the foot of the
--         keep stair or on the road and come in at the hall's door, the rest come up from the field through the gate
-- ===================================================================================================================
local endless_climb, endless_upkeep
local function endless_context(s)
    local a = s and s.army
    local director = Managers.state.conflict
    if not a or not a.active or not director or not director.nav_world or a.director ~= director then return end
    local side = Managers.state.side:get_side_from_name("heroes")
    local heroes = side and side.PLAYER_AND_BOT_UNITS
    if not heroes or not heroes[1] then return end
    return a, director, heroes
end

-- Queue at the first of the lanes (in turn) with a clear, supported place.
local function endless_lanes(s, a, director, heroes, name, lanes)
    a.endless_lane = (a.endless_lane or 0) % #lanes + 1
    for offset = 0, #lanes - 1 do
        local lane = lanes[(a.endless_lane + offset - 1) % #lanes + 1]
        if enqueue(s, a, director, heroes, name, layout.lanes[lane], false, lane) then return true end
    end
    return false
end

-- Queue at the first place of the lists that no defender can see (the keep's own entries).
local function endless_inside(s, a, director, heroes, name, lists)
    a.inner_cursor = (a.inner_cursor or 0) + 1
    for _, places in ipairs(lists) do
        for offset = 0, #places - 1 do
            local point = places[(a.inner_cursor + offset - 1) % #places + 1]
            if enqueue(s, a, director, heroes, name, point, false, keep_entries[1], nil, nil, true) then return true end
        end
    end
    return false
end

-- One fighter in at a Great Hall window, the windows in turn, skipping one with a defender within 4 m of its landing.
local function endless_window(s, a, director, heroes, name)
    for offset = 1, #hall_windows do
        local index = ((a.window_cursor or 0) + offset - 1) % #hall_windows + 1
        local w = hall_windows[index]
        local _, target_position = spawn_target(heroes, Vector3(w[1], w[2], hall_window_floor), hall_window_clear)
        if target_position then
            local animation = Breeds[name].smart_object_template == "default_clan_rat" and "jump_down" or nil
            if submit(s, a, director, name, Vector3(w[1], w[2], w[3]), target_position, false, keep_entries[1], nil, nil,
                    nil, animation) then
                a.window_cursor = index
                return true
            end
        end
    end
    return false
end

local endless_door = {hall_door_places[1], hall_door_places[2], hall_door_places[3]}

local function endless_fighter(s, entry)
    local a, director, heroes = endless_context(s)
    if not a or not breed_ready(director, entry.breed) then return false end
    endless_tag, endless_entry = s.epoch, entry
    local ok = false
    local arena = s.helms_endless
    if arena == "keep" then
        a.endless_turn = (a.endless_turn or 0) % 20 + 1
        local turn = a.endless_turn
        if turn <= 4 then ok = endless_window(s, a, director, heroes, entry.breed)
        elseif turn <= 8 then ok = endless_inside(s, a, director, heroes, entry.breed, {under_windows})
        elseif turn <= 17 then ok = endless_inside(s, a, director, heroes, entry.breed, endless_door) end
        ok = ok or endless_inside(s, a, director, heroes, entry.breed, endless_door)
            or endless_lanes(s, a, director, heroes, entry.breed, keep_entries)
    elseif arena == "gate" then
        ok = endless_lanes(s, a, director, heroes, entry.breed, keep_entries)
    else
        ok = endless_lanes(s, a, director, heroes, entry.breed, field_lanes)
    end
    endless_tag, endless_entry = nil, nil
    if ok then a.infantry = a.infantry + 1 end
    return ok
end

-- A special, at the arena's entries, registered with the game's own count of specials as the paced ones are.
local function endless_special(s, entry)
    local a, director, heroes = endless_context(s)
    local name = entry.breed
    if not a or not breed_ready(director, name) then return false end
    local places = {}
    if s.helms_endless == "keep" then
        for _, list in ipairs(endless_door) do for _, p in ipairs(list) do places[#places + 1] = p end end
    end
    for _, lane in ipairs(s.helms_endless == "wall" and field_lanes or keep_entries) do places[#places + 1] = layout.lanes[lane] end
    a.endless_special_cursor = (a.endless_special_cursor or 0) % #places + 1
    for offset = 0, #places - 1 do
        local point = places[(a.endless_special_cursor + offset - 1) % #places + 1]
        local pos, target = spawn_position(s, director, heroes, name, point, false, point.inner)
        if pos and spawn_target(heroes, pos, 12) then
            local lane = keep_entries[1]
            local data = {ignore_breed_limits=true, ignore_event_counter=true, far_off_despawn_immunity=true,
                side_id=director.default_enemy_side_id, helms_lane=lane, helms_spawn_clearance=12,
                helms_concealed=point.inner or nil, helms_endless=s.epoch, helms_endless_entry=entry}
            data.spawned_func = function(unit, breed)
                a.pending[data.helms_id] = nil
                if breed.special and Unit.alive(unit) then director._alive_specials[#director._alive_specials+1] = unit end
                if not a.active or s.army ~= a or Managers.state.conflict ~= director or not HEALTH_ALIVE[unit] then return end
                a.spawned = a.spawned + 1
                a.counts[breed.name] = (a.counts[breed.name] or 0) + 1
                if mod.helms_endless_spawned then mod.helms_endless_spawned(unit, data) end
                assign_route(s, unit, lane, a.spawned)
                local side = Managers.state.side:get_side_from_name("heroes")
                local hero = side and nearest_hero(side.PLAYER_AND_BOT_UNITS, Unit.world_position(unit, 0))
                if hero then AiUtils.aggro_unit_of_enemy(unit, hero) end
            end
            local direction = target - pos
            local id = director:spawn_queued_unit(Breeds[name], Vector3Box(pos),
                QuaternionBox(Quaternion.look(Vector3(direction.x, direction.y, .001))), "event", nil, nil, data)
            if id then
                data.helms_id = id
                a.pending[id] = true
                return true
            end
            return false
        end
    end
    return false
end

-- A climber for the nest ladders (the gate arena while the gate stands).
local function endless_climber(s, entry)
    local a, director, heroes = endless_context(s)
    if not a then return false end
    endless_climb = a.endless_climb or {climbers = {}}
    a.endless_climb = endless_climb
    endless_tag, endless_entry = s.epoch, entry
    local ok = spawn_climber(s, endless_climb, director, heroes)
    endless_tag, endless_entry = nil, nil
    return ok
end

-- A shield Stormvermin for the doors, while fewer than the gate's own number for the difficulty are there.
local function endless_shield(s)
    local a = endless_context(s)
    if not a or patrols.alive(s, "shield") >= gate_stream_size().shields then return false end
    return patrols.start(s, "shield", 1) == 1
end

local function endless_bomb(s, gap)
    if not endless_context(s) then return false end
    bomb_rats.add_wave(s, 1, gap)
    return true
end

-- What is left of the gate's own streams: Bomb Rats to send or on their way, shield Stormvermin standing.
local function endless_gate_left(s)
    if s.helms_endless ~= "gate" then return 0 end
    return bomb_rats.wave_left(s) + patrols.alive(s, "shield")
end

-- Where a monster of this arena starts: inside the keep where no defender can see (else the lanes), on the field
-- elsewhere. Returns the place, the nearest hero, the director and the heroes.
local endless_monster_entries = {
    keep = {{-76,-55,18.8,inner=true}, {-60,-50,18.8,inner=true}, {-56.5912,-40.5892,14.1732,inner=true},
        {-54.7116,-40.5892,13.7668,inner=true}},
}
local function endless_place(s, name)
    local a, director, heroes = endless_context(s)
    if not a or not breed_ready(director, name) then return end
    -- The keep's monsters start outside the hall's door where no defender sees them; the others on the field.
    local entries = {}
    for _, entry in ipairs(endless_monster_entries[s.helms_endless] or {}) do entries[#entries + 1] = entry end
    for _, lane in ipairs(s.helms_endless == "wall" and {13, 1, 4, 2, 3} or keep_entries) do entries[#entries + 1] = layout.lanes[lane] end
    for _, entry in ipairs(entries) do
        local pos = spawn_position(s, director, heroes, name, entry, true, entry.inner)
        if pos then return pos, nearest_hero(heroes, pos), director, heroes, a end
    end
end

local function endless_monster(s, name)
    local pos, hero, director, heroes, a = endless_place(s, name)
    if not pos then return end
    local data = {ignore_breed_limits=true, ignore_event_counter=true, force_boss_health_ui=true,
        far_off_despawn_immunity=true, side_id=director.default_enemy_side_id, helms_lane="endless", helms_endless=s.epoch}
    local facing = hero and Unit.world_position(hero, 0) - pos or Vector3(0, -1, 0)
    local unit = director:spawn_unit_immediate(Breeds[name], pos, Quaternion.look(Vector3(facing.x, facing.y, .001)),
        "event", nil, nil, data)
    if not unit then return end
    a.spawned = a.spawned + 1
    a.counts[name] = (a.counts[name] or 0) + 1
    data.helms_ordinal = a.spawned
    watch_spawn(s, unit, data)
    join_attack(s, unit, data, heroes)
    if mod.info then mod:info("HD_MONSTER epoch=%s stage=endless breed=%s x=%.1f y=%.1f z=%.1f", tostring(s.epoch), name,
        pos.x, pos.y, pos.z) end
    return unit, data
end

-- Take this round's tracked fighters off the field: those more than `far` metres from every hero (all when 0), never
-- a monster. Returns how many went.
local function endless_retire(s, units, far)
    local a, director, heroes = endless_context(s)
    if not a then return 0 end
    local n = 0
    for unit, data in pairs(units) do
        local bb = HEALTH_ALIVE[unit] and Unit.alive(unit) and BLACKBOARDS[unit]
        if bb and bb.optional_spawn_data == data and not (bb.breed and bb.breed.boss) then
            local _, d = nearest_hero(heroes, Unit.world_position(unit, 0))
            if (far == 0 or (d and d > far * far)) and retire(s.world, director, unit, bb, "far_away") then
                units[unit] = nil
                n = n + 1
            end
        end
    end
    -- The last sweep also takes the gate's own streams, which no round list tracks: the Bomb Rats still to come or on
    -- their way and the shield Stormvermin at the doors (in a friend's game a round stood at "3 enemies left" for good).
    if far == 0 and s.helms_endless == "gate" then
        local left = bomb_rats.wave_left(s) + patrols.alive(s, "shield")
        bomb_rats.clear(s)
        patrols.reset(s)
        n = n + left
    elseif far == 0 and s.helms_bomb_quota then
        s.helms_bomb_quota = 0
    end
    return n
end

-- Ask for the monsters' packages a round ahead.
local function endless_preload(list)
    local director = Managers.state.conflict
    local loader = director and director.enemy_package_loader
    if not loader then return end
    for _, row in ipairs(list) do
        if not loader:is_breed_processed(row.breed) then loader:request_breed(row.breed, true, "event") end
    end
end

-- The army's own upkeep while an Endless run lasts: routes, patrols at the gate, the Bomb Rats, window climbers, and
-- the nest climbers kept on whoever holds the gate's top.
endless_upkeep = function(s, a, director, heroes, now, dt)
    a.held = nil
    s.helms_field_waits = nil
    note_passage(s, heroes)
    if s.helms_endless == "gate" then bomb_rats.update(s, now, true) end
    patrols.update(s, dt)
    approach.update(s, director.nav_world, heroes, now)
    tend_window_climbers(s, a, heroes, now)
    local w = a.endless_climb
    if w and now >= (w.retarget_at or 0) then
        w.retarget_at = now + 3
        local target = gate_top_target(heroes)
        for unit in pairs(w.climbers) do
            local bb = HEALTH_ALIVE[unit] and Unit.alive(unit) and BLACKBOARDS[unit]
            if not bb then
                w.climbers[unit] = nil
            elseif target and not bb.is_climbing and not bb.spawn and not (bb.target_unit
                    and HEALTH_ALIVE[bb.target_unit] and on_gate_top(Unit.world_position(bb.target_unit, 0))) then
                AiUtils.aggro_unit_of_enemy(unit, target)
            end
        end
    end
end

M.endless = {fighter = endless_fighter, special = endless_special, climber = endless_climber, shield = endless_shield,
    bomb = endless_bomb, gate_left = endless_gate_left, place = endless_place, monster = endless_monster,
    retire_tracked = endless_retire, preload = endless_preload}

-- Advance only the host's visit. Native game time freezes with pause and no missed wave is backfilled.
function M.update(s,dt,attacking)
    if not host() or not s or not s.epoch or not s.army then return end
    visit = s
    local a = s.army
    if not a.active then return end
    if a.balrog_withdrawal and not s.balrog_army_resumed then
        if s.helms_challenge and dt > 0 and game_time() >= a.next_tick then
            local director = Managers.state.conflict
            local side = Managers.state.side:get_side_from_name("heroes")
            if director and director.nav_world and side and side.PLAYER_AND_BOT_UNITS[1] then
                a.next_tick = game_time() + .2
                approach.update(s, director.nav_world, side.PLAYER_AND_BOT_UNITS, game_time())
            end
        end
        return
    end
    -- While the horn sounds (returning) the siege's enemies are no longer held still (the user, 2026-11-24: "once horn
    -- is blown they still try attacking and only go away once fade to black fo rnew sections"): they fight on and
    -- follow the party (siege_approach.lua), nothing new is sent (below), and they leave as the screen goes black for
    -- the Great Hall (M.finish at hall_horn).
    if s.fort_stage == "hall_horn" or s.fort_stage == "boss_ready" then
        M.finish(s)
        return
    end
    a.defense_monsters = a.defense_monsters or {}
    local encounter = layout.defense_monsters[s.fort_stage]
    -- A monster kept for Cataclysm (the Rat Ogre upstairs) is not sent on the other settings, nor one kept for Legend
    -- and up (the Chaos Spawn at the breach; the user, 2026-11-24: "below legendary dont spawn a caos when teh doors are
    -- broken down") below Legend.
    if encounter and encounter.only == "cataclysm" and not cataclysm() then encounter = nil end
    if encounter and encounter.only == "legend" and not legend_or_harder() then encounter = nil end
    if s.helms_endless then
        encounter = nil
    elseif s.helms_challenge then
        schedule_challenge_monster(s, a, game_time())
    elseif encounter and not a.defense_monsters[s.fort_stage] then
        a.defense_monsters[s.fort_stage] = s.fort_since + encounter.delay
    end
    local ogre = a.defense_units and a.defense_units.hall_defense
    if not s.helms_challenge and ogre and not a.second_ogre and a.defense_monsters.hall_defense == true and not HEALTH_ALIVE[ogre]
            and keep_room[s.fort_stage] and cataclysm() then
        a.second_ogre = true
        a.defense_monsters.hall_defense = game_time() + cata.second_ogre
    end
    if s.wall_due and not a.wall_origin then
        a.wall_origin = s.wall_due
        fire_outputs(a,"main_timer",a.wall_origin)
    end
    if not a.field_units then
        a.field_units = {}
        for unit, order in pairs(a.held or {}) do a.field_units[order.helms_id] = unit end
    end
    if Managers.state.game_mode:is_game_mode_ended() then
        bomb_rats.clear(s)
        cancel(a)
        patrols.reset(s)
        approach.reset(s)
        return
    end
    if dt <= 0 then return end
    local director = Managers.state.conflict
    if not director or not director.director_is_ai_ready or not director.nav_world then return end
    a.director = director
    local now = game_time()
    local charge = attacking and not a.charge_at
    local stage_changed = a.last_stage ~= s.fort_stage
    if now < a.next_tick and not charge and not stage_changed then return end
    a.last_stage = s.fort_stage
    a.next_tick = now+.20
    for _, due in pairs(a.defense_monsters) do
        if type(due) == "number" and due > now and due < a.next_tick then a.next_tick = due end
    end
    local side = Managers.state.side:get_side_from_name("heroes")
    local heroes = side and side.PLAYER_AND_BOT_UNITS
    if not heroes or not heroes[1] or GameModeHelper.side_is_disabled("heroes") then return end
    local rank = math.max(1,math.min(#population_limits,Managers.state.difficulty:get_difficulty_rank()))
    local population = director:total_num_ai_spawned()+director.spawn_queue_size
    if not attacking then
        approach.update(s,director.nav_world,heroes,now)
        opening_tick(s,a,director,heroes,now,population)
        return
    end
    if charge then a.charge_at = now end
    -- Endless: the rounds are sent by siege_endless.lua (through M.endless below); here only the army's upkeep runs.
    if s.helms_endless then
        endless_upkeep(s, a, director, heroes, now, dt)
        return
    end
    local wave = a.challenge_wave
    if not s.helms_challenge or s.wall_at then
        bomb_rats.update(s,now,not s.helms_challenge or wave and wave.stage == "gate_defense"
            and wave.until_at and now < wave.until_at or false)
    end
    if s.gate_at and a.wall_origin and not a.gate_outputs and now >= a.wall_origin then
        a.gate_outputs = true
        fire_outputs(a,"gate",math.max(s.gate_at,a.wall_origin))
    end
    process_outputs(s,a,now)
    start_gate_siege(s,a,director,heroes,now)
    process_outputs(s,a,now)
    if not s.helms_challenge then opening_script(s,a,director,heroes,rank,now) end
    local ambush_at = a.script and not a.script.ambush_done and a.script.troll_at and a.script.troll_at + ambush_delay
    if ambush_at and ambush_at > now and ambush_at < a.next_tick then a.next_tick = ambush_at end
    note_passage(s,heroes)
    clear_behind_fire(s,a,director,heroes,now)
    local limit = more(s, population_limit(s,rank))
    patrols.update(s,dt)
    s.helms_field_waits = field_waits(s) or nil
    approach.update(s,director.nav_world,heroes,now)
    enlist_leftovers(s,a)
    for _, due in pairs(a.defense_monsters) do
        if type(due) == "number" and now >= due then
            a.check_defense_spawns = true
            break
        end
    end
    local nearby,engaged
    if not s.helms_challenge then nearby,engaged=nearby_force(s,a,heroes,now) end
    tend_window_climbers(s,a,heroes,now)
    if s.fort_stage == "returning" then return end
    if not s.helms_challenge and keep_room[s.fort_stage] then
        if s.fort_stage ~= "hall_defense" or now >= (s.fort_since or now) + 10 then
            population = population + hall_door_stream(s,a,director,heroes,now,rank,population)
            defend_keep(s,a,director,heroes,now,rank,population,nearby)
        end
        return
    end
    if charge and a.held then
        local vectors,quaternions,matrices
        if Script then vectors,quaternions,matrices = Script.temp_count() end
        for unit,spawn in pairs(a.held) do
            join_attack(s,unit,spawn,heroes)
            if vectors then Script.set_temp_count(vectors,quaternions,matrices) end
        end
        a.held = nil
    end
    if s.helms_challenge then
        challenge_wave(s, a, director, heroes, now, population)
        return
    end
    local priority = priority_limit(a, limit)
    -- The gate's defence runs on its streams alone until the timber gate falls (GATE_STREAMS above).
    if gate_waves_on(s) then
        gate_streams(s,a,director,heroes,now)
        return
    end
    population = population + spawn_boss(s,a,director,heroes,now,population,priority)
    if not specials_held(s,a) then
        population = population + specials.update(s,a,director,heroes,siege_layout,rank,now,priority-population)
    end
    if opening_tick(s,a,director,heroes,now,population) > 0 then return end
    local local_shortage = not field_waits(s) and nearby < priority_reserve and engaged < 2
    local capacity = limit-priority_reserve-population
    local opening = opening_field(s)
    if local_shortage then capacity = math.max(capacity,(opening and opening_strength or field_strength)-population) end
    if local_shortage and capacity <= 0 then replace_stranded(s,a,heroes,now) end
    if capacity <= 0 or director.spawn_queue_size >= infantry_queue_limit then return end
    for i = 1,#layout.lanes do
        local lane = (a.cursor+i-1)%#layout.lanes+1
        local due = a.due[lane]
        if due and now >= due then
            if spawn_lane(s,a,director,heroes,lane,now,rank,capacity) > 0 then
                a.due[lane] = now+interval(layout.lanes[lane])*(s.fort_stage == "gate_breached" and breach_haste or 1)/sooner(s)
                if lane == 8 then a.due[lane],a.killed[lane] = nil,true end
                a.cursor = lane
                return
            end
        end
    end
    if local_shortage and now >= (a.relief_due or 0) then
        a.relief_due = now + reinforcement_delay(1.5)
        a.relief_cursor=(a.relief_cursor or 0)%#field_lanes+1
        local lane=field_lanes[a.relief_cursor]
        if a.enabled[lane] then spawn_lane(s,a,director,heroes,lane,now,rank,capacity) end
    end
end

-- Drop references on level exit; network AI belongs to the retiring conflict director.
function M.reset(s)
    if not s then return end
    end_horn_hold(s, false)
    if s.army then
        bomb_rats.clear(s)
        cancel(s.army)
        patrols.reset(s)
        approach.reset(s)
        s.army = nil
    end
    if visit == s then visit = nil end
end

return M
