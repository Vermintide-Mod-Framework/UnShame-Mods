local M = {}
local breed_name = "chaos_exalted_champion_warcamp"
local mod, current_visit, approach, appearance, visible_unit
local concealed_unit,concealed_world
local screech_seconds = 3.2
local entrance_lead = screech_seconds + 1

-- Both entry points approach the Great Hall through the same bannered doorway.
local entry_y = {-59.80, -51.00}

-- From the horn's recall onwards the Great Hall belongs to the encounter's own boss.
local finale_stages = {returning=true, hall_horn=true, boss_ready=true, boss_fighting=true, boss_defeated=true}

-- Sauron's health in the finale as a multiple of the War Camp champion's own for the difficulty being played,
-- applied by the game when he is spawned (the conflict director's max_health_modifier).
local boss_health = 1.2

-- On Champion Sauron has Legend's health (the user, 2026-11-30: "on champion difficulty can you make sauron and the balrog
-- have the same hp they do in legend"): the multiple above, times the War Camp champion's own Legend health over its Champion
-- health (the game's boss steps, 3.0 and 2.0 of its base: half as much again). Keys and values are the game's
-- difficulty ranks (4 Champion, 5 Legend); an empty table gives every difficulty its own health again. balrog_encounter.lua has the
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
-- Sauron cannot be staggered in the finale. As on the Balrog (balrog_encounter.lua), this is the record the game's
-- own Chaos Wastes "Unstaggerable" mark puts on a monster's blackboard; it is put back if anything replaces it.
-- Set unstaggerable to false to give him back the War Camp champion's own stagger windows.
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
-- Sauron shadow-steps as a Chaos Wastes monster with the "Warping" mark does (the user, 2026-11-21: "Make sauron
-- have the shadowstep that monsters in caise wastes have"). The game's own rule, read from its grudge-mark settings
-- (buff `grudge_mark_warping`, function `random_teleport_ai`): when the monster is hurt, one time in ten and not
-- within ten seconds of the last time, it vanishes and reappears 3 to 8 m away on walkable floor at least 3 m from
-- every player, with the mark's own sound and smoke. The same numbers and the same game calls are used here, in the
-- finale only (not for the summoned look-check copy). Two differences: a "hurt" is a host tick in which his damage
-- rose, and the new place is looked for within `level` metres above or below him (the game allows 8, and this
-- castle has rooms stacked 9 m apart). The effect's package, resource_packages/dlcs/grudge_marks, is loaded at
-- start-up on every PC. Set chance to 0 to switch the step off.
--
-- The place must also be open floor he could have walked to in a straight line (the user, an hour after the step
-- shipped: "Sauron is teleporting into walls now"). The game's rule takes the middle of any walkable triangle in
-- reach, which is enough for a monster of ordinary size in an open arena; here it put him against the Great Hall's
-- walls and pillars and on walkable floor behind them. A place now counts only if
--   the walkable mesh runs unbroken in a straight line from his feet to it (no wall, pillar or drop between),
--   nothing solid stands between his chest and the same height there,
--   nothing solid is within `room` metres of it on any of eight sides, at knee and at chest height,
--   and the map's own standing check for his breed passes there.
-- With the stricter test `tries` places are tried instead of the game's five.
local shadow_step = {chance=.1, cooldown=10, near=3, far=8, clear=3, tries=14, level=2, room=1.6,
    sound="enemy_grudge_warping", effect="fx/grudge_marks_shadow_step"}
M.shadow_step = shadow_step
local sides = {{1,0},{.707,.707},{0,1},{-.707,.707},{-1,0},{-.707,-.707},{0,-1},{.707,-.707}}
local function solid(physics,origin,direction,length)
    return PhysicsWorld.immediate_raycast(physics,origin,direction,length,"closest","collision_filter","filter_ai_mover",
        "types","statics")
end
local function clear_of_defenders(position,data)
    for _,hero in ipairs(data.heroes) do
        if HEALTH_ALIVE[hero] and Unit.alive(hero)
                and Vector3.distance_squared(position,Unit.world_position(hero,0)) < data.clear then
            return false
        end
    end
    local from = data.from
    if not GwNavQueries.raycango(data.nav,from,position) then return false end
    local dx,dy,dz = position.x-from.x,position.y-from.y,position.z-from.z
    local length = math.sqrt(dx*dx+dy*dy+dz*dz)
    if length > .1 and solid(data.physics,Vector3(from.x,from.y,from.z+1.3),Vector3(dx/length,dy/length,dz/length),length) then
        return false
    end
    for _,height in ipairs({.5,1.3}) do
        local origin = Vector3(position.x,position.y,position.z+height)
        for _,side in ipairs(sides) do
            if solid(data.physics,origin,Vector3(side[1],side[2],0),shadow_step.room) then return false end
        end
    end
    return true
end
local function step_now(s,unit,bb)
    if not HEALTH_ALIVE[unit] or not Unit.alive(unit) or BLACKBOARDS[unit] ~= bb or not bb.nav_world then return end
    local side = Managers.state.side:get_side_from_name("heroes")
    local from = Unit.world_position(unit,0)
    local data = {heroes=side and side.PLAYER_AND_BOT_UNITS or {},clear=shadow_step.clear^2,from=from,
        nav=bb.nav_world,physics=World.get_data(s.world,"physics_world")}
    local position = ConflictUtils.get_spawn_pos_on_circle_with_func_range(bb.nav_world,from,shadow_step.near,
        shadow_step.far,shadow_step.tries,clear_of_defenders,data,shadow_step.level,shadow_step.level)
    if not position then return end
    -- The standing check he was spawned with, at the chosen place; it also seats him on the stone floor.
    position = approach.supported_floor(s.world,bb.nav_world,position,Breeds[breed_name],.60,.60,false)
    if not position then return end
    local effect = shadow_step.effect
    if not (NetworkLookup.effects[effect] and Application.can_get("particles",effect)) then effect = nil end
    ConflictUtils.teleport_ai_unit(unit,position,shadow_step.sound,effect)
    if mod and mod.info then
        mod:info("HD_SAURON epoch=%s event=shadow_step from=%.1f,%.1f,%.1f to=%.1f,%.1f,%.1f",tostring(s.epoch),
            from.x,from.y,from.z,position.x,position.y,position.z)
    end
end
-- Called on the host each tick of the fight with his damage so far. Nothing here may stop the fight: an error
-- switches the step off for the rest of the session and is written to the log once.
local function shadow_step_tick(s,unit,bb,now)
    local damage = s.sauron_damage or 0
    local hurt = damage > (s.sauron_step_damage or damage)
    s.sauron_step_damage = damage
    if not hurt or shadow_step.chance <= 0 or now < (s.sauron_step_at or 0) or math.random() >= shadow_step.chance then
        return
    end
    s.sauron_step_at = now+shadow_step.cooldown
    local function failed(err)
        shadow_step.chance = 0
        if mod and mod.info then mod:info("HD_SAURON event=shadow_step_off error=%s",tostring(err)) end
    end
    local ok,err = pcall(function()
        -- The game moves a fighter's navigation only between its own navigation updates.
        Managers.state.entity:system("ai_navigation_system"):add_safe_navigation_callback(function()
            local done,why = pcall(step_now,s,unit,bb)
            if not done then failed(why) end
        end)
    end)
    if not ok then failed(err) end
end

-- Distances ahead of the summoner and turns away from their view, tried in this order.
local summon_reach = {6, 4.5, 8, 3.2}
local summon_turn = {0, .42, -.42, .84, -.84}

-- Keep the War Camp champion's native moves and hit zones while giving this encounter its own boss lifecycle.
local function encounter_breed()
    local native = Breeds[breed_name]
    local boss = {}
    for key,value in pairs(native) do boss[key] = value end
    boss.run_on_spawn = function(unit,bb)
        native.run_on_spawn(unit,bb)
        bb.intro_timer,bb.override_spawn_allies_call_position = nil,nil
        Managers.state.conflict:add_angry_boss(1,bb)
        bb.is_angry = true
    end
    boss.run_on_death = AiBreedSnippets.on_chaos_exalted_champion_norsca_death
    return boss
end

-- The encounter boss and a summoned copy both carry this map's marker in their native spawn data.
local function marked(bb)
    local data = bb.optional_spawn_data
    return data and (data.helms_sauron or data.helms_sauron_preview)
end

-- How much harder Sauron presses in the finale, by difficulty (the user's ask of 2026-11-21 for Cataclysm: "make him
-- more aggressive if possible"). The game picks his next move by weighing each one; these change the weights:
--   haste      his attacks come off their own cooldowns this many times as fast,
--   eagerness  an attack that is available is this many times as likely to be picked over closing the distance,
--   guard      he stands on guard (the champion's defensive idle) this many times as often.
-- A difficulty with no row fights as the War Camp champion does. To press on Legend too, add a `hardest` row.
local press = {cataclysm = {haste = 1.6, eagerness = 2.5, guard = .25}}
press.cataclysm_2, press.cataclysm_3 = press.cataclysm, press.cataclysm
local function pressing(bb)
    local harder = bb.helms_press
    if harder == nil then
        local data = bb.optional_spawn_data
        local difficulty = Managers.state.difficulty
        local name = difficulty and difficulty.get_difficulty and difficulty:get_difficulty()
        harder = data and data.helms_sauron and press[name] or false
        bb.helms_press = harder
    end
    return harder
end
M.press = press

-- Bind encounter-only combat and HUD hooks to the marked actor, retaining the retail behavior on other maps.
function M.install(owner,visit)
    mod,current_visit = owner,visit
    approach = mod:dofile("scripts/mods/the_last_stronghold/siege_approach")
    appearance = mod:dofile("scripts/mods/the_last_stronghold/sauron_appearance")
    mod:hook("Utility","get_action_utility",function(original,action,name,bb,...)
        if not marked(bb) then return original(action,name,bb,...) end
        if name=="throw_weapon" or name=="spawn_sequence" then return 0 end
        local harder = pressing(bb)
        if not harder then return original(action,name,bb,...) end
        if name=="defensive_idle" or name=="intro_idle" then return original(action,name,bb,...)*harder.guard end
        if name~="charge" and name~="angry_charge" and name:sub(1,15)~="special_attack_" then
            return original(action,name,bb,...)
        end
        -- The game recomputes both times on its next update of him; they are put back here all the same.
        local times = bb.utility_actions[name]
        local since,done = times.time_since_last,times.time_since_last_done
        if type(since)=="number" then times.time_since_last = since*harder.haste end
        if type(done)=="number" then times.time_since_last_done = done*harder.haste end
        local utility = original(action,name,bb,...)
        times.time_since_last,times.time_since_last_done = since,done
        return utility*harder.eagerness
    end)
    mod:hook("AiBreedSnippets","update_exalted_champion_cheer_state",function(original,unit,bb,...)
        if marked(bb) then return end
        return original(unit,bb,...)
    end)
    mod:hook_safe("ConflictDirector","register_unit_killed",function(director,unit,bb,killer,blow)
        if mod.helms_challenge_killed then mod.helms_challenge_killed(director,unit,bb,killer,blow) end
        if bb.optional_spawn_data and bb.optional_spawn_data.helms_challenge_monster then
            mod.helms_challenge_monster_killed(unit,bb,killer,blow)
        end
        if mod.helms_balrog_killed then mod.helms_balrog_killed(unit,bb) end
        if mod.helms_endless_killed then mod.helms_endless_killed(director,unit,bb,killer,blow) end
        local data = bb.optional_spawn_data
        if not (data and data.helms_sauron) then return end
        local s = current_visit()
        if s and s.sauron_unit==unit and s.epoch==data.helms_sauron then s.sauron_killed=true end
    end)
    mod:hook_safe("BossHealthUI","_set_portrait_and_title",function(ui,boss)
        if mod.helms_balrog_title then mod.helms_balrog_title(ui,boss) end
        if visible_unit and boss.unit==visible_unit then
            local widget = ui._widgets_by_name[boss.widget_name]
            if widget then widget.content.title_text="SAURON" end
        end
    end)
    mod.helms_summon_sauron = function() return M.summon() end
end

-- Create the native enemy only after its assets have reached every peer.
local function champion_ready(director)
    local loader = director and director.enemy_package_loader
    if not loader or not director.nav_world then return false end
    if not loader:is_breed_processed(breed_name) and not loader:request_breed(breed_name,true,"event") then return false end
    return loader:is_breed_loaded_on_all_peers(breed_name) and Application.can_get("unit",Breeds[breed_name].base_unit)
end

-- Recognise this visit's summoned copy while it is alive and has not already been handed back to the director.
local function summoned_copy(s)
    local unit = s.sauron_unit
    local bb = unit and Unit.alive(unit) and HEALTH_ALIVE[unit] and BLACKBOARDS[unit]
    local data = bb and not bb.about_to_be_destroyed and bb.optional_spawn_data
    if data and data.helms_sauron_preview==s.epoch then return unit,bb end
end

-- Send a living copy away through its owning director's own despawn, which also settles its boss bookkeeping.
local function dismiss(s)
    local unit,bb = summoned_copy(s)
    local director = Managers.state.conflict
    local spawner = Managers.state.unit_spawner
    if not unit or not director or not spawner or spawner.world~=s.world or not spawner.game_session then return false end
    local side = Managers.state.side.side_by_unit[unit]
    local roster = side and director._conflict_data_by_side[side.side_id]
    if not roster or not roster.spawned_lookup[unit] or not director._all_spawned_units_lookup[unit] then return false end
    director:destroy_unit(unit,bb,"helms_look_check")
    return true
end

-- The open-field battle belongs to the Balrog event, which orders every living enemy back to the field. A copy of
-- the champion has no part in that, so none may stand between the start of the charge and the first fortress stage.
local function field_battle(s)
    return s.timer_started_at~=nil and s.fort_stage==nil
end

-- Clear a copy that is still standing when the charge begins: by despawn or, failing that, by a native kill.
local function stand_down(s)
    local unit = summoned_copy(s)
    if not unit then return end
    if not dismiss(s) then AiUtils.kill_unit(unit) end
    mod:echo("Sauron withdraws as the charge begins.")
end

-- Take the outfit off an earlier body before another one wears it. A body that is dead or being removed stays
-- out of sight; a host enemy that is somehow still fighting gets its native look back instead of turning invisible.
local function retire_outfit()
    local old = visible_unit
    if not old then return end
    -- Only the host keeps AI blackboards; a guest's replica of the earlier body is always left hidden.
    local boards = rawget(_G,"BLACKBOARDS")
    local bb = boards and Unit.alive(old) and HEALTH_ALIVE[old] and boards[old]
    if bb and not bb.about_to_be_destroyed then appearance.reset() else appearance.abandon() end
    visible_unit = nil
end

-- Take the outfit off just before the engine deletes the body it is linked to, on the host and on every guest,
-- whether that body was sent away, despawned or cleared as a corpse.
local function watch_removal(unit)
    local spawner = Managers.state.unit_spawner
    if not spawner or not spawner.add_destroy_listener then return end
    local listeners = spawner.unit_destroy_listeners and spawner.unit_destroy_listeners[unit]
    if listeners and listeners.helms_sauron_outfit then spawner:remove_destroy_listener(unit,"helms_sauron_outfit") end
    spawner:add_destroy_listener(unit,"helms_sauron_outfit",function(removed)
        if visible_unit==removed then
            appearance.abandon()
            visible_unit = nil
        end
    end)
end

-- Keep Sauron behind the doors through the whole screech and one second of silence after its echo.
local function start_entrance(s,unit,now)
    appearance.conceal(unit)
    concealed_unit,concealed_world=unit,s.world
    if not s.sauron_voice_pending or now<(s.sauron_audio_retry_at or 0) then return end
    if s.fort_wait_for_local_arrival then return end
    if s.fort_local_screech_at and now<s.fort_local_screech_at then
        s.sauron_intro_deadline=math.max(s.sauron_intro_deadline,s.fort_local_screech_at+1)
        s.sauron_reveal_at=math.max(s.sauron_reveal_at,s.fort_local_screech_at+entrance_lead)
        return
    end
    if now>=s.sauron_intro_deadline then s.sauron_voice_pending=nil;return end
    s.sauron_audio_retry_at=now+.1
    if mod.helms_sauron_entrance_audio(s.world,unit) then
        s.sauron_voice_pending=nil
        s.sauron_reveal_at=now+entrance_lead
    end
end

-- Bound audio/device and replication retries so they cannot hold the doors closed indefinitely.
function M.waiting_for_reveal(s,now)
    if s.sauron_hold_for_arrival and s.sauron_voice_pending then
        if s.fort_wait_for_local_arrival then return true end
        local earliest=s.fort_local_screech_at or now
        s.sauron_intro_deadline=math.max(s.sauron_intro_deadline,earliest+1)
        s.sauron_reveal_at=math.max(s.sauron_reveal_at,earliest+entrance_lead)
        s.sauron_hold_for_arrival=nil
    end
    return s.sauron_intro_generation~=nil and s.sauron_intro_generation==s.sauron_generation
        and ((s.sauron_voice_pending and now<s.sauron_intro_deadline) or now<(s.sauron_reveal_at or 0))
end

-- His mark (the user, 2026-11-23: "give sauron the leg braking curse too please", then "actually instead do shield
-- sahtter"): the game's own Chaos Wastes "Shield-Shatter" (grudge_mark_crushing_blow), put on him by the host as the
-- game marks a monster (TerrorEventUtils.apply_breed_enhancements: add_buff(unit, name, unit, true)), and on the host's
-- preview copy. The game does the rest (work/map-balrog-curse/sauron_shield_shatter.lua): a hero who blocks one of his
-- swings pays the block's stamina and takes no damage, but the swing is not stopped (it pushes or knocks the hero back
-- as an unblocked one would, and a sweep goes on to the next hero) and the hero loses a point of maximum stamina for
-- 8 s, refreshed, up to 20 (the mark's own icon); an unblocked swing hits as before. Each of his hits on a hero plays
-- the mark's own sound on every peer. Bots stop trying to block him. The mark goes with him when he dies.
local SHATTER = "grudge_mark_crushing_blow"
local function shatter_mark(unit)
    if not BuffTemplates[SHATTER] or not (Managers.state.network and Managers.state.network.is_server) then return end
    local buffs = Managers.state.entity:system("buff_system")
    local ok,mark = pcall(buffs.add_buff,buffs,unit,SHATTER,unit,true)
    if mod.info then mod:info("HD_SAURON_SHATTER applied=%s id=%s",tostring(ok and mark ~= nil),tostring(mark)) end
end

-- Resolve a supported spawn outside the Great Hall only after the native enemy assets have reached every peer.
local function spawn(s,network)
    local director = Managers.state.conflict
    if not champion_ready(director) then return end
    -- A summoned copy that is still standing leaves first; the next attempt finds the visit clear for the boss.
    if summoned_copy(s) and dismiss(s) then return end
    local heroes = Managers.state.side:get_side_from_name("heroes")
    if not heroes then return end
    local position, target
    for _, y in ipairs(entry_y) do
        local point = Vector3(-63.60, y, 18.80)
        position = approach.supported_floor(s.world, director.nav_world, point, Breeds[breed_name], .60, .60, false)
        if position then
            target = mod.helms_spawn_target(heroes.PLAYER_AND_BOT_UNITS, position, 8)
            if target then break end
        end
    end
    if not target then return end
    local entrance=s.fort_stage=="boss_ready" and not s.sauron_intro_generation
    local data = {helms_sauron=s.epoch,side_id=director.default_enemy_side_id,max_health_modifier=spawn_health(),
        ignore_event_counter=true,ignore_breed_limits=true,force_boss_health_ui=not entrance,far_off_despawn_immunity=true}
    data.despawned_func = function(unit)
        if s.sauron_unit==unit and HEALTH_ALIVE[unit] then
            local health = ScriptUnit.has_extension(unit,"health_system")
            if health then s.sauron_damage = health:get_damage_taken() end
        end
    end
    local unit,id = director:spawn_unit_immediate(encounter_breed(),position,Quaternion.look(Vector3(0,-1,0)),
        "event",nil,nil,data)
    if not unit then return end
    retire_outfit()
    s.sauron_unit,s.sauron_id = unit,id
    s.sauron_generation = (s.sauron_generation or 0)+1
    s.sauron_announce = true
    shatter_mark(unit)
    if entrance then
        local now=Managers.time:time("game")
        s.sauron_intro_generation,s.sauron_intro_at=s.sauron_generation,now
        s.sauron_intro_deadline,s.sauron_reveal_at=now+1,now+entrance_lead
        s.sauron_voice_pending,s.sauron_entry_target=true,target
        start_entrance(s,unit,now)
        M.sync(s,network,"others")
    end
    if s.sauron_damage and s.sauron_damage>0 then
        local health = ScriptUnit.extension(unit,"health_system")
        local damage = math.min(s.sauron_damage,health:get_max_health()-1)
        health:set_current_damage(damage)
        if id then
            network.network_transmit:send_rpc_clients("rpc_sync_damage_taken",id,false,false,
                NetworkUtils.get_network_safe_damage_hotjoin_sync(damage),NetworkLookup.health_statuses.alive)
        end
    end
    if not entrance then
        s.sauron_entry_target=nil
        if id then GameSession.set_game_object_field(network:game(),id,"show_health_bar",true) end
        AiUtils.aggro_unit_of_enemy(unit,target)
    end
end

-- Choose the first supported spot in the summoner's view that keeps a body's width from every hero.
local function summon_position(s,director,heroes,hero)
    local feet = Unit.world_position(hero,0)
    local view = ScriptUnit.has_extension(hero,"first_person_system")
    local eye = view and view:current_position() or Vector3(feet.x,feet.y,feet.z+1.5)
    local ahead = Quaternion.forward(view and view:current_rotation() or Unit.local_rotation(hero,0))
    local length = math.sqrt(ahead.x*ahead.x+ahead.y*ahead.y)
    if length<.05 then
        -- Looking straight up or down: fall back to the way the body itself is turned.
        ahead = Quaternion.forward(Unit.local_rotation(hero,0))
        length = math.sqrt(ahead.x*ahead.x+ahead.y*ahead.y)
        if length<.05 then return end
    end
    local fx,fy = ahead.x/length,ahead.y/length
    local physics = World.get_data(s.world,"physics_world")
    for _,reach in ipairs(summon_reach) do
        for _,turn in ipairs(summon_turn) do
            local c,d = math.cos(turn),math.sin(turn)
            local point = Vector3(feet.x+(fx*c-fy*d)*reach,feet.y+(fx*d+fy*c)*reach,feet.z)
            local floor = approach.supported_floor(s.world,director.nav_world,point,Breeds[breed_name],1.5,1.5,false)
            local target = floor and mod.helms_spawn_target(heroes,floor,2.5)
            if target then
                local sight = Vector3(floor.x-eye.x,floor.y-eye.y,floor.z+1.4-eye.z)
                local distance = Vector3.length(sight)
                if distance<1 or not PhysicsWorld.immediate_raycast(physics,eye,Vector3.normalize(sight),distance,
                        "any","collision_filter","filter_player_ray_projectile_static_only") then
                    return floor,target
                end
            end
        end
    end
end

-- Host chat command: bring a copy of the boss to the host for a look at any time before the finale, or send a
-- living copy away. The copy fights like the boss but is not the encounter's actor, so killing it wins nothing.
function M.summon()
    local s = current_visit and current_visit()
    local network = s and Managers.state.network
    if not network or not s.epoch then return "not_ready" end
    if not network.is_server then return "host_only" end
    -- A living copy can be sent away at any time; new copies wait out the field battle and stop at the recall.
    if summoned_copy(s) then return dismiss(s) and "dismissed" or "not_ready" end
    if field_battle(s) then return "siege" end
    if finale_stages[s.fort_stage] then return "finale" end
    local director = Managers.state.conflict
    if not champion_ready(director) then return "not_ready" end
    local heroes = Managers.state.side:get_side_from_name("heroes")
    local player = Managers.player:local_player()
    local hero = player and player.player_unit
    if not heroes or not hero or not ALIVE[hero] or not HEALTH_ALIVE[hero] then return "no_hero" end
    local position,target = summon_position(s,director,heroes.PLAYER_AND_BOT_UNITS,hero)
    if not position then return "no_floor" end
    local feet = Unit.world_position(hero,0)
    local data = {helms_sauron_preview=s.epoch,side_id=director.default_enemy_side_id,
        ignore_event_counter=true,ignore_breed_limits=true,force_boss_health_ui=true,far_off_despawn_immunity=true}
    local unit,id = director:spawn_unit_immediate(encounter_breed(),position,
        Quaternion.look(Vector3(feet.x-position.x,feet.y-position.y,0)),"event",nil,nil,data)
    if not unit then return "not_ready" end
    retire_outfit()
    s.sauron_unit,s.sauron_id = unit,id
    s.sauron_generation = (s.sauron_generation or 0)+1
    s.sauron_announce = true
    shatter_mark(unit)
    if id then GameSession.set_game_object_field(network:game(),id,"show_health_bar",true) end
    AiUtils.aggro_unit_of_enemy(unit,target)
    M.sync(s,network,"others")
    return "summoned"
end

-- Advance only after the native spawn or kill succeeds. A silently despawned enemy is replaced on the same visit.
function M.advance(s,network,now)
    local stage = s.fort_stage
    -- The mission no longer ends here: siege_sequence.lua completes it when the party reaches the way out.
    if stage=="boss_defeated" then return end
    if stage~="boss_ready" and stage~="boss_fighting" then return end
    if s.sauron_killed then return "boss_defeated" end
    if not s.fort_doors_ready then return end
    local unit = s.sauron_unit
    local bb = unit and Unit.alive(unit) and BLACKBOARDS[unit]
    if bb and not bb.about_to_be_destroyed and bb.optional_spawn_data and bb.optional_spawn_data.helms_sauron==s.epoch then
        stand_fast(bb)
        if HEALTH_ALIVE[unit] then
            local health = ScriptUnit.has_extension(unit,"health_system")
            if health then s.sauron_damage = health:get_damage_taken() end
        end
        if stage=="boss_fighting" and network.is_server and HEALTH_ALIVE[unit] then shadow_step_tick(s,unit,bb,now) end
        if stage=="boss_ready" and not M.waiting_for_reveal(s,now) then
            if s.sauron_entry_target then
                if s.sauron_id then GameSession.set_game_object_field(network:game(),s.sauron_id,"show_health_bar",true) end
                Managers.state.event:trigger("force_add_boss_health_ui",unit)
                if HEALTH_ALIVE[s.sauron_entry_target] then AiUtils.aggro_unit_of_enemy(unit,s.sauron_entry_target) end
                s.sauron_entry_target=nil
            end
            return "boss_fighting"
        end
        return
    end
    if now<(s.sauron_retry_at or 0) then return end
    s.sauron_retry_at = now+1
    spawn(s,network)
    if s.sauron_unit and s.sauron_unit~=unit and stage=="boss_ready" and not M.waiting_for_reveal(s,now) then
        return "boss_fighting"
    end
end

-- Endless (host): Sauron as a round's monster, at a place siege_army.lua found: the finale's boss (health, costume,
-- Shield-Shatter, unstaggerable, the shadow step, Cataclysm's press), with no door entrance. Returns the unit and data.
function M.endless_spawn(s,network,director,position,hero)
    if not champion_ready(director) then return end
    local data = {helms_sauron=s.epoch,helms_endless=s.epoch,side_id=director.default_enemy_side_id,
        max_health_modifier=spawn_health(),ignore_event_counter=true,ignore_breed_limits=true,force_boss_health_ui=true,
        far_off_despawn_immunity=true}
    local facing = hero and Unit.alive(hero) and Unit.world_position(hero,0)-position or Vector3(0,-1,0)
    local unit,id = director:spawn_unit_immediate(encounter_breed(),position,Quaternion.look(Vector3(facing.x,facing.y,0.001)),
        "event",nil,nil,data)
    if not unit then return end
    retire_outfit()
    s.sauron_unit,s.sauron_id = unit,id
    s.sauron_generation = (s.sauron_generation or 0)+1
    s.sauron_killed,s.sauron_damage,s.sauron_step_damage,s.sauron_step_at = nil,nil,nil,nil
    s.sauron_intro_generation,s.sauron_entry_target = nil,nil
    s.sauron_announce = true
    shatter_mark(unit)
    if id then GameSession.set_game_object_field(network:game(),id,"show_health_bar",true) end
    if hero and HEALTH_ALIVE[hero] then AiUtils.aggro_unit_of_enemy(unit,hero) end
    M.sync(s,network,"others")
    if mod.info then mod:info("HD_ENDLESS epoch=%s sauron x=%.1f y=%.1f z=%.1f",tostring(s.epoch),position.x,position.y,position.z) end
    return unit,data
end

-- Endless (host), each frame: keep him unstaggerable, follow his damage and let him shadow-step.
function M.endless_tend(s,network,now)
    local unit = s.sauron_unit
    local bb = unit and Unit.alive(unit) and BLACKBOARDS[unit]
    if not bb or bb.about_to_be_destroyed or not bb.optional_spawn_data or bb.optional_spawn_data.helms_sauron~=s.epoch
            or not HEALTH_ALIVE[unit] then return end
    stand_fast(bb)
    local health = ScriptUnit.has_extension(unit,"health_system")
    if health then s.sauron_damage = health:get_damage_taken() end
    shadow_step_tick(s,unit,bb,now)
end

-- Send a visit-bound game object ID for initial entry, replacement and late joining peers.
function M.sync(s,network,recipient)
    if not s.sauron_unit or not Unit.alive(s.sauron_unit) then return end
    local id = s.sauron_id
    if not id and Unit.alive(s.sauron_unit) then
        id = network:unit_game_object_id(s.sauron_unit)
        s.sauron_id = id
        if id and not s.sauron_entry_target then GameSession.set_game_object_field(network:game(),id,"show_health_bar",true) end
    end
    local opening=s.sauron_intro_generation==s.sauron_generation
    local live=opening and recipient=="others" and not s.sauron_intro_notified
    if id or live then
        local age=opening and math.max(0,Managers.time:time("game")-s.sauron_intro_at) or 0
        mod:network_send("helms_sauron_actor",recipient,s.epoch,s.sauron_generation,id or -1,opening,live==true,age)
        if recipient=="others" then
            if opening then s.sauron_intro_notified=true end
            if id then s.sauron_announce=nil end
        end
    end
end

-- Accept newer actor identities and resolve the replicated unit independently of the arrival order of engine RPCs.
function M.receive(s,generation,id,opening,live,age)
    if type(generation)~="number" or generation%1~=0 or generation<1 or generation<(s.sauron_generation or 0)
            or type(id)~="number" or id%1~=0 or id < -1 then return end
    if opening and (type(age)~="number" or not (age>=0 and age<math.huge)) then return end
    if generation~=(s.sauron_generation or 0) then
        retire_outfit()
        s.sauron_generation,s.sauron_id,s.sauron_unit=generation,nil,nil
        s.sauron_voice_pending,s.sauron_hold_for_arrival=nil,nil
        if opening then
            local now=Managers.time:time("game")
            s.sauron_intro_generation=generation
            s.sauron_intro_deadline=now+math.max(0,2-age)
            s.sauron_reveal_at=now+math.max(0,entrance_lead-age)
            s.sauron_voice_pending=live==true and age<2 and s.fort_stage~="boss_defeated"
            s.sauron_hold_for_arrival=s.sauron_voice_pending and s.fort_wait_for_local_arrival
            if s.sauron_voice_pending and s.fort_local_screech_at and s.fort_local_screech_at>now then
                s.sauron_intro_deadline=s.fort_local_screech_at+1
                s.sauron_reveal_at=s.fort_local_screech_at+entrance_lead
            end
        end
    end
    if id>=0 and (not s.sauron_id or s.sauron_id==id) then s.sauron_id=id end
end

-- Maintain the outfit through its host or replicated death animation and release it when the corpse is removed.
function M.present(s,network,now)
    if network.is_server then
        -- This runs on the frame the charge begins, minutes before the Balrog event gathers the field.
        if field_battle(s) and not s.helms_endless then stand_down(s) end
        -- A copy summoned outside the attack phase is announced from here until its game object ID is known.
        if s.sauron_announce then M.sync(s,network,"others") end
    end
    if not network.is_server and not s.sauron_unit and s.sauron_id then
        local unit = Managers.state.unit_storage:unit(s.sauron_id)
        if unit and Unit.alive(unit) then
            local breed = Unit.get_data(unit,"breed")
            if breed and breed.name==breed_name then
                s.sauron_unit=unit
                s.sauron_guest_hud_pending=HEALTH_ALIVE[unit]
            end
        end
    end
    local unit = s.sauron_unit
    if unit and Unit.alive(unit) then
        if M.waiting_for_reveal(s,now) then
            start_entrance(s,unit,now)
            return
        end
        if concealed_unit==unit then
            appearance.remove_concealment(unit)
            concealed_unit,concealed_world=nil,nil
        end
        if s.sauron_guest_hud_pending then
            Managers.state.event:trigger("force_add_boss_health_ui",unit)
            s.sauron_guest_hud_pending=nil
        end
        if visible_unit~=unit then watch_removal(unit) end
        visible_unit = unit
        appearance.update(s.world,unit,now)
    elseif visible_unit then
        M.reset()
    end
end

-- Release local cosmetic units while the level world is still valid.
function M.reset()
    if concealed_unit and Managers.world:has_world("level_world") and Managers.world:world("level_world")==concealed_world then
        appearance.remove_concealment(concealed_unit)
    end
    concealed_unit,concealed_world=nil,nil
    appearance.reset()
    visible_unit = nil
end

return M
