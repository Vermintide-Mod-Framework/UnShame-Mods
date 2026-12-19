local M = {}
local breed_name = "beastmen_minotaur"
-- The Balrog enters at 4:15 on the siege clock, 75 seconds after the Deeping Wall falls at 3:00 (it was 3:45): the
-- party has to hold the breach against the whole army for that long before he calls it off. He stands for his roar
-- and then advances. Nothing else is timed from this number: the skip command and the guest's clock read it from
-- here (M.arrival_age), and every later event runs from the wall's breach or from its own stage.
local arrival_age, stand_seconds = 255, 5
M.arrival_age = arrival_age
-- The Balrog's health as a multiple of the Minotaur's own for the difficulty being played. The game applies it
-- when he is spawned (the conflict director's max_health_modifier), so every peer and his health bar agree.
local boss_health = 1.2

-- On Champion he has Legend's health (the user, 2026-11-30: "on champion difficulty can you make sauron and the balrog
-- have the same hp they do in legend"): the multiple above, times the Minotaur's own Legend health over its Champion
-- health (the game's boss steps, 3.0 and 2.0 of its base: half as much again). Keys and values are the game's
-- difficulty ranks (4 Champion, 5 Legend); an empty table gives every difficulty its own health again. sauron_encounter.lua has the
-- same rule.
local health_as = {[4] = 5}
local function spawn_health()
    local difficulty = Managers.state.difficulty
    local rank = difficulty and difficulty:get_difficulty_rank()
    local as = rank and health_as[rank]
    local steps = as and Breeds[breed_name] and Breeds[breed_name].max_health
    if steps and steps[rank] and steps[as] and steps[rank] > 0 then
        return boss_health * steps[as] / steps[rank]
    end
    return boss_health
end
local lane_order = {3,13,2,4,1}
local entry_order = {3,13,2,4,1,101,102,103,104,105}
local reserve_rows = {
    [101]={-15,20}, [102]={-8,33.1}, [103]={0,20}, [104]={6,34.7}, [105]={14,20},
}
local outside, inside = {13,-18.8,-6.65}, {13,-30,-6.85}
local mod, army, approach, layout, appearance, audio, visit
local visible_actor
local requested_visit, requested_epoch, requested_network
local module_path = "scripts/mods/the_last_stronghold/"

-- The Balrog cannot be staggered. This is the game's own Chaos Wastes "Unstaggerable" mark: its buff
-- (grudge_mark_unstaggerable, function make_stagger_immune) does nothing but put this record on the monster's
-- blackboard, and the game's stagger code then refuses every stagger at any health. The record is put back if
-- anything replaces it. Set unstaggerable to false to let him be staggered as a Minotaur is.
local unstaggerable = true
local function stand_fast(bb)
    if not unstaggerable then return end
    local mark = bb.helms_unstaggerable
    if not mark then
        mark = {health_threshold = 0}
        bb.helms_unstaggerable = mark
    end
    if bb.stagger_immunity ~= mark then bb.stagger_immunity = mark end
end
M.stand_fast = stand_fast

-- Fairness at the Balrog's size (a player's comment, 2026-11-21: "kinda easy to cheese the balrog ... i can just
-- crouch but bots have a huge problem hitting him as they just stand there"). He is the game's Minotaur at one and a
-- half times its size, and two of the game's rules use fixed sizes that no longer fit him.
--
-- 1. His arm sweeps and his headbutt are tested as a box laid along the forearm or the head, between two joints
--    (BTMeleeOverlapAttackAction.weapon_sweep_overlap). The joints are one and a half times as far from the ground
--    as a Minotaur's; the box is the Minotaur's own, 2 m by 2 m, so beside and close under him it passes over a
--    crouching hero that it would still catch standing. While such a sweep runs, the ground under the box is tested
--    too, from `sweep_floor_gap` above his feet up to the arm. Set reach_to_ground to false for the game's box alone.
-- 2. A bot swings at a monster only while the point it aims at, the spine joint, is less than 2 m above the bot's
--    own feet (BTConditions.bot_in_melee_range) and within its weapon's reach of its eyes
--    (BTBotMeleeAction._is_in_melee_range). His spine is 2.6 to 3.7 m up, so no bot ever swung at him: they stood in
--    front of him and blocked. For him alone bots are given a point under his hips, `bot_aim_height` above their own
--    feet. Set bot_aim_height to false to give bots the game's own point back.
local reach_to_ground, sweep_floor_gap = true, .25
local bot_aim_height = 1.5

local function is_balrog(bb)
    local data = bb and bb.optional_spawn_data
    return data ~= nil and data.helms_balrog ~= nil
end

-- A fault in either addition must never stop the game's own attack or aim: each runs guarded, and the first fault
-- of a kind is written to the log.
local faulted = {}
local function guarded(kind,work,...)
    local ok,result = pcall(work,...)
    if not ok and not faulted[kind] then
        faulted[kind] = true
        if mod and mod.warning then mod:warning("Balrog %s: %s",kind,tostring(result)) end
    end
    return ok,result
end

-- The ground under the game's tilted box, as an upright box from just above his feet to the arm.
local function ground_box(self,unit,bb,action,attack,data,physics_world,t,tip,base,back,travel)
    local feet = Unit.world_position(unit,0).z+sweep_floor_gap
    local arm = tip-base
    local middle = base+arm*.5
    if back then middle = middle+back*.5 end
    local column = middle.z-feet
    if column < .3 then return end
    local level = math.sqrt(arm.x*arm.x+arm.y*arm.y)
    local length = Vector3.length(arm)
    local along,share
    if level < .001 or length < .001 then
        -- One joint, or an arm pointing straight up or down: the box has no level direction of its own.
        along,share = Quaternion.forward(Unit.local_rotation(unit,0)),0
    else
        along,share = Vector3(arm.x/level,arm.y/level,0),level/length
    end
    -- The ground the game's tilted box stands over: its length and its height both lean along the arm.
    local half_width = (attack.width+travel)*.5
    local half_range = attack.range*.5*share+attack.height*.5*math.sqrt(math.max(0,1-share*share))
    local size = Vector3(half_width,math.max(half_width,half_range),column*.5)
    local centre = Vector3(middle.x,middle.y,feet+column*.5)+along*(attack.offset_forward*share)
    self:overlap_checks(unit,bb,physics_world,t,action,attack,centre,Quaternion.look(along,Vector3.up()),size,
        data.hit_units,math.max(attack.range,column,attack.width+travel))
end

-- The game's sweep, then the same footprint down to the ground.
function M.fair_sweep(original,self,unit,bb,action,attack,data,physics_world,t,dt)
    if not reach_to_ground or bb.is_illusion or not is_balrog(bb) then
        return original(self,unit,bb,action,attack,data,physics_world,t,dt)
    end
    -- Last frame's tip is read before the game's call moves it on: the game widens its box by the distance travelled.
    local tip,base,back,travel
    local ready = guarded("sweep",function()
        local weapon = data.weapon_unit
        tip = Unit.world_position(weapon,data.tip_node)
        base = Unit.world_position(weapon,data.base_node)
        back = data.tip_node_pos and data.tip_node_pos:unbox()-tip
        travel = back and Vector3.length(back) or 0
    end)
    original(self,unit,bb,action,attack,data,physics_world,t,dt)
    if ready and data.perform_overlap then
        guarded("sweep",ground_box,self,unit,bb,action,attack,data,physics_world,t,tip,base,back,travel)
    end
end

-- Where a bot aims its swing at him: at his legs, at a height the bot's own rules accept. Of the ground under his
-- hips and the spot he stands on (the bot's engage distance is measured to that), the nearer to the bot is used.
local function legs_point(bot,target,aim)
    local feet = Unit.world_position(bot,0)
    local root = Unit.world_position(target,0)
    local hips = Unit.has_node(target,"j_hips") and Unit.world_position(target,Unit.node(target,"j_hips")) or root
    local under = (hips.x-feet.x)^2+(hips.y-feet.y)^2 < (root.x-feet.x)^2+(root.y-feet.y)^2 and hips or root
    return Vector3(under.x,under.y,math.max(root.z+.4,math.min(aim.z,feet.z+bot_aim_height)))
end

function M.bot_aim(original,bot,target,store)
    local aim = original(bot,target,store)
    if not bot_aim_height or not target or not is_balrog(BLACKBOARDS[target]) then return aim end
    local ok,point = guarded("bot aim",legs_point,bot,target,aim)
    if not ok or not point then return aim end
    if store then store:store(point) end
    return point
end

-- Ensure the director preloads the actual enemy package before its scheduled entrance.
local function breed_ready(director)
    local breed = Breeds[breed_name]
    local loader = director and director.enemy_package_loader
    if not breed or not loader then return false end
    if not loader:is_breed_processed(breed_name) then loader:request_breed(breed_name,true,"event") end
    return loader:is_breed_loaded_on_all_peers(breed_name) and Application.can_get("unit",breed.base_unit)
end

-- Return a persistent ground position from the supplied navigation and the current world's collision.
local function ground(s, point, breed, field)
    local director = Managers.state.conflict
    local p = approach.supported_floor(s.world,director.nav_world,Vector3(unpack(point,1,3)),breed,1.75,1.75,field)
    if p then return Vector3Box(p) end
end

-- Use the opening army's 1.9-metre formation columns, front rank and reinforcement ranks.
local function entry_point(index)
    local reserve = reserve_rows[index]
    if not reserve then return layout.lanes[index] end
    local origin = layout.lanes[13]
    return {origin[1]+1.9*reserve[1],reserve[2],origin[3]}
end

-- Prioritize the usual clear lanes, then choose the most distant grounded point when all ten-metre circles are occupied.
local function entry(s, heroes)
    local best, best_index, best_distance
    for _,index in ipairs(entry_order) do
        local p = ground(s,entry_point(index),Breeds[breed_name],true)
        if p then
            local position = p:unbox()
            if mod.helms_spawn_target(heroes,position,10) then return p,index end
            local closest = math.huge
            for _,hero in ipairs(heroes) do
                if HEALTH_ALIVE[hero] and Unit.alive(hero) then
                    closest=math.min(closest,Vector3.distance_squared(position,Unit.world_position(hero,0)))
                end
            end
            if closest<math.huge and (not best_distance or closest>best_distance) then
                best,best_index,best_distance=p,index,closest
            end
        end
    end
    if best_distance and best_distance>=9.25^2 then return best,best_index end
end

-- Interrupt the current action cleanly so a pounce, grapple or attack can release its resources.
local function change_tree(unit,bb,tree,now)
    local ai = ScriptUnit.extension(unit,"ai_system")
    local brain = ai:brain()
    brain:bt():root():set_running_child(unit,bb,now,nil,"aborted")
    brain:unfreeze(bb,tree)
    return ai
end

-- Remove hero targets and block new sight and damage alerts while the native navigation brain marches.
local function disengage(unit,bb,epoch,now)
    local nav = bb.navigation_extension
    local ready = nav and nav:traverse_logic()
    local ai = ready and change_tree(unit,bb,army.march_tree(bb.breed),now) or ScriptUnit.extension(unit,"ai_system")
    bb.only_trust_your_own_eyes, bb.activation_lock = true, "helms_balrog"
    if not bb.helms_balrog_combat_selector then
        bb.helms_balrog_combat_perception = ai._perception_func_name or bb.breed.perception
        bb.helms_balrog_combat_selector = ai._target_selection_func_name or bb.breed.target_selection_angry
    end
    ai:set_perception("perception_no_seeing","pick_no_targets")
    AiUtils.deactivate_unit(bb)
    bb.target_unit, bb.delayed_target_unit, bb.previous_attacker, bb.attacking_target = nil,nil,nil,nil
    bb.goal_destination, bb.new_move_to_goal = nil,nil
    bb.ignore_passive_on_patrol = true
    if not ready then return false end
    bb.helms_balrog_marching = epoch
    nav:stop()
    return true
end

-- Let the Minotaur resume its native charge and melee behavior when it can approach the selected hero.
local function start_combat(unit,bb,target,now)
    bb.helms_balrog_marching,bb.activation_lock,bb.only_trust_your_own_eyes = nil,nil,nil
    bb.ignore_passive_on_patrol,bb.goal_destination,bb.new_move_to_goal = nil,nil,nil
    local ai = change_tree(unit,bb,bb.breed.behavior,now)
    ai:set_perception(bb.helms_balrog_combat_perception,bb.helms_balrog_combat_selector)
    bb.helms_balrog_combat_perception,bb.helms_balrog_combat_selector = nil,nil
    AiUtils.aggro_unit_of_enemy(unit,target)
end

-- Hand a runner back to the army once the Balrog is dead (the user, 2026-11-23: "if any enemies are still spawned after
-- killing the balrog they wait then when the defend the forn tgate section is activate the rest that are still spawned
-- try to attack the gate door or use the latters"): its own brain and eyes again; siege_army.lua enlists it in the ranks
-- that wait on the gate's ramp until the gate's defence.
local function hand_back(s,unit,bb,now)
    bb.helms_balrog_marching,bb.activation_lock,bb.only_trust_your_own_eyes = nil,nil,nil
    bb.ignore_passive_on_patrol,bb.goal_destination,bb.new_move_to_goal = nil,nil,nil
    local ai = change_tree(unit,bb,bb.breed.horde_behavior or bb.breed.behavior,now)
    ai:set_perception(bb.helms_balrog_combat_perception or bb.breed.perception,
        bb.helms_balrog_combat_selector or bb.breed.target_selection_angry or bb.breed.target_selection)
    bb.helms_balrog_combat_perception,bb.helms_balrog_combat_selector = nil,nil
    s.helms_leftovers = s.helms_leftovers or {}
    s.helms_leftovers[unit] = bb
    s.balrog_handed_back = (s.balrog_handed_back or 0)+1
end

-- The Balrog's mark (the user, 2026-11-23: "the balrog should have cursed aura i beieve it is called so be cant crounch
-- under him ... its a coase waste thing for monster"): the game's own Chaos Wastes "Cursed Aura"
-- (grudge_mark_periodic_curse_aura), put on him by the host with the call the game makes for a grudge-marked monster
-- (TerrorEventUtils.apply_breed_enhancements: add_buff(unit, name, unit, true)), from his first engage. The game does the
-- rest on every peer: a 4 m ring on the ground round him, and every 2 s each hero inside it gets a stack of Cursed (max
-- health -5 %, 5 s, refreshed, up to 20), with its own sounds and icon; the mark goes with him when he dies. Every name
-- it uses is the game's own and networked (work/map-balrog-curse: the templates load with the grudge_marks package at
-- start-up in every mode; the Khazukan Kazakit-HA! event map puts the same mark on its troll).
local CURSE = "grudge_mark_periodic_curse_aura"
local function curse_mark(s,unit)
    if s.balrog_curse_unit==unit or not BuffTemplates[CURSE] or not HEALTH_ALIVE[unit] then return end
    if not (Managers.state.network and Managers.state.network.is_server) then return end
    local buffs = Managers.state.entity:system("buff_system")
    local ok,id = pcall(buffs.add_buff,buffs,unit,CURSE,unit,true)
    s.balrog_curse_unit = unit
    if mod.info then mod:info("HD_BALROG_CURSE applied=%s id=%s",tostring(ok and id ~= nil),tostring(id)) end
end

-- Move the retail navigation agent toward each ordered landmark and reissue an interrupted order.
local function move(unit,bb,goal)
    local nav=bb.navigation_extension
    if not nav or not nav:traverse_logic() then return false end
    local p = Unit.world_position(unit,0)
    local q = goal:unbox()
    if Vector3.distance_squared(p,q) <= 1.55^2 then return true end
    if bb.goal_destination ~= goal or nav:has_reached_destination() then
        bb.goal_destination,bb.new_move_to_goal = goal,true
        nav:move_to(q)
    end
    return false
end

-- Share each grounded landing between fighters of the same breed rather than repeating hundreds of physics queries.
local function landmark(s,bb,name,point,field)
    local breed = bb.breed
    local cache = s.balrog_landmarks[breed.name]
    if not cache then cache={}; s.balrog_landmarks[breed.name]=cache end
    if not cache[name] then cache[name]=ground(s,point,breed,field) end
    return cache[name]
end

-- Pick a stable field lane for each runner and reverse the breach route for units already inside the wall.
local function enlist(s,unit,bb,now)
    if bb.about_to_be_destroyed or not bb.navigation_extension or not bb.locomotion_extension then return end
    if bb.helms_balrog_marching~=s.epoch and not disengage(unit,bb,s.epoch,now) then return end
    local p = Unit.world_position(unit,0)
    local preferred = lane_order[1+s.balrog_runner_count%#lane_order]
    local home = landmark(s,bb,preferred,layout.lanes[preferred],true)
    if not home then
        for _,index in ipairs(lane_order) do
            home = landmark(s,bb,index,layout.lanes[index],true)
            if home then break end
        end
    end
    if not home then return end
    local order = {bb=bb,home=home,step=p.y < -27 and 1 or p.y < -18.8 and 2 or 3,start_x=p.x,start_y=p.y}
    s.balrog_runners[unit]=order
    s.balrog_runner_count=s.balrog_runner_count+1
end

-- Record actual displacement and progress toward each runner's current breach or field waypoint.
local function observe_runner(s,unit,order,goal)
    local p=Unit.world_position(unit,0)
    if order.start_x and (p.x-order.start_x)^2+(p.y-order.start_y)^2>=1 then
        s.balrog_moved=(s.balrog_moved or 0)+1
        order.start_x,order.start_y=nil,nil
    end
    if not order.progressed then
        local distance=math.sqrt(Vector3.distance_squared(p,goal:unbox()))
        if order.progress_leg~=order.step then
            order.progress_leg,order.initial_distance=order.step,distance
        elseif order.initial_distance-distance>=1 then
            order.progressed=true
            s.balrog_progressed=(s.balrog_progressed or 0)+1
        end
    end
end

-- Walk through the open culvert toward the field and leave the director only upon reaching a spawn lane.
local function return_to_field(s,unit,order,director)
    local bb = order.bb
    if not HEALTH_ALIVE[unit] or not Unit.alive(unit) or BLACKBOARDS[unit]~=bb then return true end
    local goal
    if order.step==1 then goal=landmark(s,bb,"inside",inside,false)
    elseif order.step==2 then goal=landmark(s,bb,"outside",outside,false)
    else goal=order.home end
    if goal and not s.balrog_withdrawal_reported then observe_runner(s,unit,order,goal) end
    if goal and move(unit,bb,goal) then
        if order.step==3 and s.balrog_defeated then
            hand_back(s,unit,bb,Managers.time:time("game"))
            return true
        end
        if order.step==3 then
            if not army.retire(s.world,director,unit,bb,"deactivate_area") then return false end
            s.balrog_returned=(s.balrog_returned or 0)+1
            return true
        end
        order.step=order.step+1
    end
    return false
end

-- Count surviving field enemies with an actual hero as an active, delayed, or attacking target.
local function hero_target_count(s,director)
    local defenders={}
    local side=Managers.state.side:get_side_from_name("heroes")
    for _,hero in ipairs(side.PLAYER_AND_BOT_UNITS) do defenders[hero]=true end
    local count=0
    for _,unit in ipairs(director:spawned_enemies()) do
        local bb=unit~=s.balrog_unit and HEALTH_ALIVE[unit] and Unit.alive(unit) and BLACKBOARDS[unit]
        if bb and (defenders[bb.target_unit] or defenders[bb.delayed_target_unit] or defenders[bb.attacking_target]) then
            count=count+1
        end
    end
    return count
end

-- Disengage existing enemies and cover delayed or recycled arrivals without touching the boss itself.
local function withdraw(s,director,now)
    if now < (s.balrog_retreat_tick or 0) then return end
    s.balrog_retreat_tick=now+.25
    local vectors,rotations,matrices
    if Script then vectors,rotations,matrices=Script.temp_count() end
    if not s.balrog_defeated then
        for _,unit in ipairs(director:spawned_enemies()) do
            local bb = unit~=s.balrog_unit and HEALTH_ALIVE[unit] and Unit.alive(unit) and BLACKBOARDS[unit]
            if bb and s.balrog_runners[unit]==nil and bb.breed and not bb.breed.is_player then enlist(s,unit,bb,now) end
            if vectors then Script.set_temp_count(vectors,rotations,matrices) end
        end
    end
    for unit,runner in pairs(s.balrog_runners) do
        if return_to_field(s,unit,runner,director) then s.balrog_runners[unit]=nil end
        if vectors then Script.set_temp_count(vectors,rotations,matrices) end
    end
    if not s.balrog_withdrawal_reported and (now>=s.balrog_spawned_at+stand_seconds or s.balrog_defeated) then
        s.balrog_withdrawal_reported=true
        if mod.info then
            mod:info("Balrog withdrawal %.2fs after spawn: ordered=%d moved_1m=%d toward_waypoint_1m=%d reached_field=%d active_hero_targets=%d",
                now-s.balrog_spawned_at,s.balrog_runner_count,s.balrog_moved or 0,s.balrog_progressed or 0,
                s.balrog_returned or 0,hero_target_count(s,director))
        end
    end
end

-- Check the identity and enabled health component before saving or restoring health after a silent native despawn.
local function remember_damage(s,unit)
    if unit~=s.balrog_unit or not Unit.alive(unit) or not HEALTH_ALIVE[unit] then return end
    local bb = BLACKBOARDS[unit]
    if not bb or not bb.optional_spawn_data or bb.optional_spawn_data.helms_balrog~=s.epoch then return end
    local extension = ScriptUnit.has_extension(unit,"health_system")
    if extension then s.balrog_damage=extension:get_damage_taken() end
end

-- Spawn an authoritative native minotaur with a private, noncombat opening behavior.
local function spawn(s,network,director,heroes,now)
    local floor,lane = entry(s,heroes)
    if not floor then return end
    local breed=Breeds[breed_name]
    local data={helms_balrog=s.epoch,side_id=director.default_enemy_side_id,behavior=army.march_tree(breed),
        size_variation_range={1.5,1.5},max_health_modifier=spawn_health(),
        ignore_event_counter=true,ignore_breed_limits=true,force_boss_health_ui=true,far_off_despawn_immunity=true,
        despawned_func=function(unit) remember_damage(s,unit) end}
    s.balrog_spawning=true
    local ok,unit,id=pcall(director.spawn_unit_immediate,director,breed,floor:unbox(),Quaternion.look(Vector3(0,-1,0)),"event",nil,nil,data)
    s.balrog_spawning=nil
    if not ok then error(unit,0) end
    if not unit then return end
    s.balrog_unit,s.balrog_id,s.balrog_lane=unit,id,lane
    s.balrog_combat=nil
    s.balrog_generation=(s.balrog_generation or 0)+1
    s.balrog_leg=1
    local first=not s.balrog_spawned_at
    if first then
        s.balrog_spawned_at=now
        s.balrog_landmarks,s.balrog_runners,s.balrog_runner_count={},{},0
        army.withdraw(s)
    end
    local bb=BLACKBOARDS[unit]
    if bb then stand_fast(bb); disengage(unit,bb,s.epoch,now) end
    if s.balrog_damage and s.balrog_damage>0 then
        local health=ScriptUnit.extension(unit,"health_system")
        local damage=math.min(s.balrog_damage,health:get_max_health()-1)
        health:set_current_damage(damage)
        if id then network.network_transmit:send_rpc_clients("rpc_sync_damage_taken",id,false,false,
            NetworkUtils.get_network_safe_damage_hotjoin_sync(damage),NetworkLookup.health_statuses.alive) end
    end
    if first then
        s.balrog_roar_pending=not audio.roar(s.world,unit,now)
        if mod.info then mod:info("Balrog entered at siege %.2fs on field lane %d",now-s.timer_started_at,lane) end
    end
    M.sync(s,network,"others",first)
end

-- Publish the actor and spawn age, allowing the cue and replicated native unit to arrive independently.
function M.sync(s,network,recipient,live)
    if not s.balrog_spawned_at or not s.balrog_unit or not Unit.alive(s.balrog_unit) then return end
    local id=s.balrog_id or network:unit_game_object_id(s.balrog_unit)
    s.balrog_id=id
    mod:network_send("helms_balrog_actor",recipient,s.epoch,s.balrog_generation,id or -1,s.balrog_lane,
        live==true,math.max(0,Managers.time:time("game")-s.balrog_spawned_at),s.balrog_combat==true)
    if recipient=="others" then s.balrog_sent_id=id end
end

-- Bind a host-authenticated generation to this visit, permitting silent hotjoin and one live arrival cue.
function M.receive(s,generation,id,lane,live,age,fighting)
    if type(generation)~="number" or generation%1~=0 or generation<1 or generation<(s.balrog_generation or 0)
            or type(id)~="number" or id%1~=0 or id < -1 or type(live)~="boolean"
            or type(age)~="number" or not (age>=0 and age<math.huge) then return end
    local point
    for _,index in ipairs(entry_order) do if lane==index then point=entry_point(index);break end end
    if not point then return end
    if generation~=(s.balrog_generation or 0) then
        s.balrog_unit,s.balrog_id,s.balrog_generation,s.balrog_combat=nil,nil,generation,nil
        -- In Endless each Balrog is a new arrival with his own entrance roar.
        if s.helms_endless then s.balrog_spawned_at,s.balrog_heard,s.balrog_combat_roar_id=nil,nil,nil end
    end
    if id>=0 then
        if s.balrog_id and id~=s.balrog_id then return end
        s.balrog_id=id
    end
    s.balrog_lane=lane
    if fighting==true then s.balrog_combat=true end
    local now=Managers.time:time("game")
    s.balrog_spawned_at=math.min(s.balrog_spawned_at or now,now-age)
    if (generation==1 or s.helms_endless) and not s.balrog_heard then
        s.balrog_heard=true
        if live and now-s.balrog_spawned_at<3 and (not s.fort_stage or s.helms_endless) then
            s.balrog_roar_pending=true
        end
    end
end

-- Resolve the exact replicated actor and update its local skin during movement, combat and death.
function M.present(s,network,now)
    local unit=s.balrog_unit
    if not network.is_server and s.balrog_id then
        local current=Managers.state.unit_storage:unit(s.balrog_id)
        local breed=current and Unit.alive(current) and Unit.get_data(current,"breed")
        if breed and breed.name==breed_name then
            unit=current
            if not s.balrog_unit and HEALTH_ALIVE[unit] then Managers.state.event:trigger("force_add_boss_health_ui",unit) end
            s.balrog_unit=unit
        else unit=nil; s.balrog_unit=nil end
    end
    if unit and Unit.alive(unit) then
        if network.is_server then
            local bb=BLACKBOARDS[unit]
            if bb and bb.optional_spawn_data and bb.optional_spawn_data.helms_balrog~=s.epoch then unit=nil end
        end
    else unit=nil end
    if unit then
        visible_actor=unit
        local age=now-s.balrog_spawned_at
        audio.bind(s,unit)
        if s.balrog_roar_pending then
            s.balrog_roar_pending=age<5 and (not s.fort_stage or s.helms_endless) and not audio.roar(s.world,unit,now)
        end
        appearance.update(s.world,unit,now,age<3 and age or nil)
    elseif visible_actor then appearance.reset(); visible_actor=nil end
end

-- Replace only a missing actor and unlock the stairs solely after the native director reports this boss killed.
local function advance(s,network,now)
    -- Endless calls him as a round's monster instead (M.endless_spawn).
    if s.helms_endless then return end
    if s.balrog_army_resumed or not s.timer_started_at or (s.fort_stage and not s.balrog_spawned_at) then return end
    local director=Managers.state.conflict
    if not director or not director.director_is_ai_ready or not director.nav_world then return end
    local awaiting_breach = s.helms_challenge and not s.balrog_spawned_at
        and not mod.helms_challenge_complete(s, "wall_breached")
    if not s.balrog_spawned_at and (awaiting_breach or not s.helms_challenge and now<s.timer_started_at+arrival_age) then
        if now>=(s.balrog_preload_at or 0) then breed_ready(director); s.balrog_preload_at=now+2 end
        return
    end
    local side=Managers.state.side:get_side_from_name("heroes")
    local heroes=side and side.PLAYER_AND_BOT_UNITS
    if not heroes or not heroes[1] or not s.wall_at then return end
    local unit=s.balrog_unit
    local bb=unit and Unit.alive(unit) and BLACKBOARDS[unit]
    if not s.balrog_defeated and not (bb and not bb.about_to_be_destroyed and bb.optional_spawn_data
            and bb.optional_spawn_data.helms_balrog==s.epoch) then
        if now>=(s.balrog_retry_at or 0) then
            s.balrog_retry_at=now+.5
            if breed_ready(director) then
                spawn(s,network,director,heroes,now)
            end
        end
        unit=s.balrog_unit
        bb=unit and Unit.alive(unit) and BLACKBOARDS[unit]
    end
    if not s.balrog_spawned_at then return end
    if not s.helms_challenge then withdraw(s,director,now) end
    if s.balrog_defeated then
        if not next(s.balrog_runners) then s.balrog_army_resumed=true
        elseif s.fort_stage=="gate_defense" then
            for runner,order in pairs(s.balrog_runners) do
                if HEALTH_ALIVE[runner] and Unit.alive(runner) and BLACKBOARDS[runner]==order.bb then
                    hand_back(s,runner,order.bb,now)
                end
                s.balrog_runners[runner]=nil
            end
        end
        return
    end
    if not bb or bb.about_to_be_destroyed or not bb.optional_spawn_data or bb.optional_spawn_data.helms_balrog~=s.epoch
            or not HEALTH_ALIVE[unit] then return end
    if not s.balrog_sent_id and network:unit_game_object_id(unit) then M.sync(s,network,"others",false) end
    remember_damage(s,unit)
    stand_fast(bb)
    if s.balrog_combat then curse_mark(s,unit) end
    if s.balrog_leg==4 then return end
    if not bb.helms_balrog_marching and not disengage(unit,bb,s.epoch,now) then return end
    if now<s.balrog_spawned_at+stand_seconds or not bb.navigation_extension:traverse_logic() then return end
    local position=Unit.world_position(unit,0)
    local target=mod.helms_spawn_target(heroes,position,0)
    local defender=target and Unit.world_position(target,0)
    local on_field=defender and position.y>=outside[2] and defender.y>=outside[2]
        and math.abs(position.z-defender.z)<=3
    if target and (s.balrog_leg==3 or on_field) then
        s.balrog_combat=true
        M.sync(s,network,"others",false)
        start_combat(unit,bb,target,now)
        s.balrog_leg=4
    elseif s.balrog_leg<3 then
        local inner=s.balrog_leg==2
        local goal=landmark(s,bb,inner and "inside" or "outside",inner and inside or outside,false)
        if goal and move(unit,bb,goal) then s.balrog_leg=s.balrog_leg+1 end
    end
end

-- Endless (host): the Balrog as a round's monster, at a place siege_army.lua found. He is the same Balrog (his size,
-- health, costume, voice, Cursed Aura and footing), with the Minotaur's own fighting from the start: no march, and
-- nothing else is called off. Returns the unit and its spawn data.
function M.endless_spawn(s,network,director,position,hero)
    if not breed_ready(director) then return end
    local breed=Breeds[breed_name]
    local data={helms_balrog=s.epoch,helms_endless=s.epoch,side_id=director.default_enemy_side_id,
        size_variation_range={1.5,1.5},max_health_modifier=spawn_health(),ignore_event_counter=true,ignore_breed_limits=true,
        force_boss_health_ui=true,far_off_despawn_immunity=true}
    local facing=hero and Unit.alive(hero) and Unit.world_position(hero,0)-position or Vector3(0,-1,0)
    s.balrog_spawning=true
    local ok,unit,id=pcall(director.spawn_unit_immediate,director,breed,position,
        Quaternion.look(Vector3(facing.x,facing.y,0.001)),"event",nil,nil,data)
    s.balrog_spawning=nil
    if not ok then
        if mod.warning then mod:warning("Endless Balrog: %s",tostring(unit)) end
        return
    end
    if not unit then return end
    local now=Managers.time:time("game")
    s.balrog_unit,s.balrog_id,s.balrog_lane=unit,id,13
    s.balrog_generation=(s.balrog_generation or 0)+1
    s.balrog_spawned_at,s.balrog_defeated,s.balrog_combat,s.balrog_leg=now,nil,true,4
    s.balrog_curse_unit,s.balrog_combat_roar_id,s.balrog_damage,s.balrog_sent_id=nil,nil,nil,nil
    s.balrog_charge_open,s.balrog_charge_due,s.balrog_charge_at=nil,nil,nil
    local bb=BLACKBOARDS[unit]
    if bb then stand_fast(bb) end
    curse_mark(s,unit)
    s.balrog_roar_pending=not audio.roar(s.world,unit,now)
    if hero and HEALTH_ALIVE[hero] then AiUtils.aggro_unit_of_enemy(unit,hero) end
    M.sync(s,network,"others",true)
    if mod.info then mod:info("HD_ENDLESS epoch=%s balrog x=%.1f y=%.1f z=%.1f",tostring(s.epoch),position.x,position.y,position.z) end
    return unit,data
end

-- Endless (host), each frame: keep him unstaggerable and cursed, and tell the guests his game object once known.
function M.endless_tend(s,network)
    local unit=s.balrog_unit
    local bb=unit and Unit.alive(unit) and BLACKBOARDS[unit]
    if not bb or bb.about_to_be_destroyed or not bb.optional_spawn_data or bb.optional_spawn_data.helms_balrog~=s.epoch
            or not HEALTH_ALIVE[unit] then return end
    stand_fast(bb)
    curse_mark(s,unit)
    if not s.balrog_sent_id and network:unit_game_object_id(unit) then M.sync(s,network,"others",false) end
end

-- Carry the visit across the early VMF update without retaining frame-local vectors or running native AI.
function M.advance(s,network)
    requested_visit,requested_epoch,requested_network=s,s.epoch,network
end

-- Install only visit-bound movement and kill hooks; all other native monsters retain their own behavior.
function M.install(owner,current,army_module)
    mod,visit,army=owner,current,army_module
    layout=mod:dofile(module_path.."siege_wave_layout")
    approach=mod:dofile(module_path.."siege_approach")
    audio=mod:dofile(module_path.."balrog_audio")
    audio.install(mod,current)
    appearance=mod:dofile(module_path.."balrog_appearance")
    appearance.install(mod)
    mod:hook_safe("ConflictDirector","update",function(director,dt,t)
        local s,epoch,network=requested_visit,requested_epoch,requested_network
        requested_visit,requested_epoch,requested_network=nil,nil,nil
        if s and dt>0 and s.epoch==epoch and s==visit() and director==Managers.state.conflict
                and network==Managers.state.network and network.is_server then
            advance(s,network,t)
        end
    end)
    mod:hook("BTMeleeOverlapAttackAction","weapon_sweep_overlap",M.fair_sweep)
    mod:hook("AiUtils","bot_melee_aim_pos",M.bot_aim)
    mod:hook("BTMoveToGoalAction","start_move_animation",function(original,node,unit,bb,...)
        if not bb.helms_balrog_marching then return original(node,unit,bb,...) end
        bb.move_state,bb.start_anim_done="moving",true
        -- Name the start this march uses (the plain forward one) and drop a turn cue left over from what the fighter
        -- was doing (the user, 2026-11-23: "skippiong to balrog caused me to crashed": a fighter halfway up a ladder
        -- when the Balrog came kept its climb's turn cue, the game's move action then turned it with the start
        -- animation named here, which was never named, and indexed nothing: ai_anim_utils.lua:15).
        bb.move_animation_name,bb.anim_cb_rotation_start="move_start_fwd",nil
        bb.navigation_extension:set_max_speed(bb.breed.run_speed or AiUtils.get_default_breed_move_speed(unit,bb))
        Managers.state.network:anim_event(unit,"move_fwd")
    end)
    -- And for any fighter at all: the game's move action turns a fighter with its start animation's own data. With
    -- no start animation named, or none of that name in the action's data, it would index nothing and the game
    -- would crash; the turn is skipped instead (the fighter walks on and its steering turns it). Wherever the game
    -- would not crash, it runs as it always did.
    mod:hook("BTMoveToGoalAction","start_move_rotation",function(original,node,unit,bb,...)
        local name = bb.move_animation_name
        local data = bb.action and bb.action.start_anims_data
        if name ~= "move_start_fwd" and not bb.skip_move_rotation and (name == nil or type(data) ~= "table" or data[name] == nil) then
            bb.anim_cb_rotation_start = false
            if not M.turn_guarded and mod.info then
                M.turn_guarded = true
                mod:info("HD_TURN_GUARD skipped a start turn with no start animation (%s, %s)", tostring(name),
                    bb.breed and bb.breed.name or "?")
            end
            return
        end
        return original(node,unit,bb,...)
    end)
    mod.helms_balrog_killed=function(unit,bb)
        local s=visit()
        if s and s.balrog_unit==unit and bb.optional_spawn_data and bb.optional_spawn_data.helms_balrog==s.epoch then
            s.balrog_defeated=true
        end
    end
end

-- Release per-peer sound and visual objects on VMF reload and on mission teardown.
function M.reset(world)
    requested_visit,requested_epoch,requested_network=nil,nil,nil
    if world then audio.reset(world) end
    appearance.reset()
    visible_actor=nil
end

return M

