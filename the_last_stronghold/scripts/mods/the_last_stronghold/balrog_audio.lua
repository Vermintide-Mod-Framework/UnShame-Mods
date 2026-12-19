local Audio = {}
local BANK = "wwise/the_last_stronghold/helms_deep_balrog"
local ARRIVAL = "lotr_balrog_arrival_roar"
local COMBAT = "lotr_balrog_combat_roar"
local CHARGE = "lotr_balrog_charge_roar"
-- The Minotaur's own charge cue. The Balrog's charge roar is posted in its place, at the same moment.
local CHARGE_VOICE = "Play_enemy_minotaur_charge_loop_start_vce"
-- Measured in play: the cue arrives about 2.3 s after the charge animation starts, when he breaks into his run,
-- and then repeats about every 1.8 s for as long as he runs. One charge is one roar, on its first cue.
-- If no cue arrives at all (animation Flow events can be skipped), roar this long after the animation starts.
local CHARGE_FALLBACK = 3.2
-- A new charge cannot begin this soon after a charge roar; a second animation report inside it is the same charge.
local CHARGE_MIN_INTERVAL = 6
-- With no animation report, a cue counts as a new charge only after this long without cues or charges.
local CHARGE_QUIET = 8
-- Seconds after the Balrog first engages in which his combat roar may still begin.
local ENGAGE_WINDOW = 1.5
local challenge_voice = {Play_sfx_enemy_minotaur_alert_vce=true, Play_enemy_minotaur_alert_vce=true}
-- Seconds of each recording before its echo tail. While a roar is in this span he is already roaring, so no other
-- roar starts. Roars are never stopped: a later one may begin over an earlier one's fading echo.
local BODY = {[ARRIVAL]=3.9, [COMBAT]=2.3, [CHARGE]=2.0}
local stock_voice = {
    Play_enemy_minotaur_spawn=true, Play_sfx_enemy_minotaur_alert_vce=true, Play_enemy_minotaur_alert_vce=true,
    Play_enemy_minotaur_die_vce=true, Play_enemy_minotaur_short_breath_vce=true, Play_enemy_minotaur_abdominal_sound_loop=true,
    Play_enemy_minotaur_hunger_expressions_vce=true, Play_enemy_minotaur_charge_loop_start_vce=true,
    Play_enemy_minotaur_charge_loop_grunts_vce=true, Play_enemy_minotaur_pre_heavy_attack_vce=true,
    Play_enemy_minotaur_hurt_vce=true, Play_enemy_minotaur_long_attack_vce=true,
    Play_enemy_minotaur_head_butt_attack_vce=true, Play_enemy_minotaur_short_attack_vce=true,
    -- The Minotaur's own charge bellow and the bellow he gives as the charge closes on its target. Both are named
    -- "beastmen_minotaur" rather than "minotaur", were missing from this list, and so played under the Balrog's
    -- charge roar. (The unit's animations name 17 sound events in all. With these two, its 14 voices and loops are
    -- silenced; its weapon whoosh, its necklace foley and one stop event are left alone.)
    Play_enemy_beastmen_minotaur_charge_start=true, Play_enemy_beastmen_minotaur_charge_proximity=true,
}
local mod, current, visit
local silent = {playing_id=0,source_id=0,Playing_Id=0,Source_Id=0}
local play_challenge, play_charge, charge_cue

-- The bosses' volume sliders (the user, 2026-11-23: "Can you also hadd differnt volumn controles for the balrog and
-- sauron audio?"): the mod options balrog_volume and sauron_volume, 0-100 %. The bank's three Balrog roars and Sauron's
-- entrance screech each carry an RTPC on their volume (work/map-boss-volume/audio/build_volume.py): the game parameters
-- below, a cut of 0 to 100 (0, the value until it is set, plays a sound as made; 50 % is -10 dB, 0 % is silent). Each
-- player's own game sets them from its own sliders: before every boss sound and whenever a slider moves.
local VOLUME_CUT = {balrog_volume = "lotr_balrog_volume_cut", sauron_volume = "lotr_sauron_volume_cut"}
local function apply_volume(audio_world)
    if not audio_world or not (WwiseWorld and WwiseWorld.set_global_parameter) then return end
    for setting, parameter in pairs(VOLUME_CUT) do
        local percent = mod and tonumber(mod:get(setting)) or 100
        WwiseWorld.set_global_parameter(audio_world, parameter, 100 - math.max(0, math.min(100, percent)))
    end
end

-- The level's Wwise world, when there is one.
local function level_audio_world()
    local worlds = Managers.world
    if not worlds or not worlds:has_world("level_world") then return nil end
    return worlds:wwise_world(worlds:world("level_world"))
end

function Audio.apply_volume()
    pcall(apply_volume, level_audio_world())
end

-- Identify only this visit's native actor on the host or its exact replicated game object on a guest.
local function owns(s, unit)
    if not unit then return false end
    if unit == s.balrog_unit then return true end
    local storage = Managers.state.unit_storage
    if s.balrog_id and storage and storage:unit(s.balrog_id) == unit then return true end
    local bb = BLACKBOARDS and BLACKBOARDS[unit]
    return bb and bb.optional_spawn_data and bb.optional_spawn_data.helms_balrog == s.epoch
end

-- Record the first suppressed instance of each authored voice in the local game log.
local function suppressed(s, name)
    s.balrog_muted_voices = s.balrog_muted_voices or {}
    if not s.balrog_muted_voices[name] then
        s.balrog_muted_voices[name] = true
        if mod.info then mod:info("Balrog native voice suppressed: %s", name) end
    end
end

-- Silence stock voices coming from the marked unit's animation Flow while preserving physical impacts and foley.
local function filter_flow(original, params, ...)
    local name = params.name or params.Name
    if not stock_voice[name] then return original(params, ...) end
    local s = current()
    if not s or not s.timer_started_at then return original(params, ...) end
    local unit = params.unit or params.Unit or Application.flow_callback_context_unit()
    if s.balrog_spawning or owns(s, unit) then
        suppressed(s, name)
        if not s.balrog_spawning then
            if name == CHARGE_VOICE then charge_cue(s,unit)
            elseif challenge_voice[name] then play_challenge(s,unit,name) end
        end
        return silent
    end
    local out = original(params, ...)
    local network = Managers.state.network
    if unit and out and out.playing_id and out.playing_id ~= 0 and network and not network.is_server
            and not s.balrog_unit and (not s.fort_stage or s.helms_endless) then
        s.balrog_early_voices = s.balrog_early_voices or {}
        local playing = s.balrog_early_voices[unit] or {}
        playing[out.playing_id] = name
        s.balrog_early_voices[unit] = playing
    end
    return out
end

-- Cancel any still-playing vocals emitted by the precise guest replica before its host identity arrived.
-- Called every frame while the actor exists, so it also delivers a charge roar whose own cue did not arrive.
function Audio.bind(s, unit)
    local now = Managers.time:time("game")
    if s.balrog_charge_open and now >= s.balrog_charge_due then
        play_charge(s, unit, "charge_start")
    end
    -- The combat roar answers the moment the Balrog turns from his march to fight. A player who joins a fight
    -- already under way never sees that moment, and a roar that cannot start within the window is dropped
    -- rather than played late.
    if not s.balrog_combat then
        s.balrog_awaiting_engage = true
    elseif s.balrog_awaiting_engage then
        s.balrog_awaiting_engage, s.balrog_engage_until = nil, now + ENGAGE_WINDOW
    end
    if s.balrog_engage_until then
        if now > s.balrog_engage_until or s.balrog_combat_roar_id or s.balrog_charge_at then
            s.balrog_engage_until = nil
        else
            play_challenge(s, unit, "engage")
        end
    end
    if not s.balrog_early_voices then return end
    local playing = s.balrog_early_voices[unit]
    s.balrog_early_voices = nil
    if not playing then return end
    local world = Managers.world:wwise_world(s.world)
    for id, name in pairs(playing) do
        if WwiseWorld.is_playing(world, id) then
            WwiseWorld.stop_event(world, id)
            suppressed(s, name)
        end
    end
end

-- Cover the unit's two shipped Flow posting paths and explicit Wwise unit posts such as synchronized death voices.
function Audio.install(owner, current_visit)
    mod, current = owner, current_visit
    owner.helms_sauron_entrance_audio = Audio.sauron
    -- A moved slider takes effect at once, also on a sound already ringing.
    local previous_setting_changed = owner.on_setting_changed
    owner.on_setting_changed = function(setting_id, ...)
        if VOLUME_CUT[setting_id] then Audio.apply_volume() end
        if previous_setting_changed then return previous_setting_changed(setting_id, ...) end
    end
    if flow_callback_wwise_trigger_event_with_environment then
        mod:hook(_G,"flow_callback_wwise_trigger_event_with_environment",filter_flow)
    end
    if WwiseFlowCallbacks and WwiseFlowCallbacks.wwise_trigger_event then
        mod:hook(WwiseFlowCallbacks,"wwise_trigger_event",filter_flow)
    end
    mod:hook_safe("AnimationSystem","anim_event",function(_,unit,name)
        if name ~= "charge_start" then return end
        local s = current()
        if s and s.timer_started_at and owns(s,unit) then
            local now = Managers.time:time("game")
            if not (s.balrog_charge_at and now - s.balrog_charge_at < CHARGE_MIN_INTERVAL) then
                s.balrog_charge_open, s.balrog_charge_due, s.balrog_charge_seen = true, now + CHARGE_FALLBACK, now
            end
        end
    end)
    mod:hook(WwiseWorld,"trigger_event",function(original, world, name, ...)
        if stock_voice[name] then
            local s = current()
            local first, second = ...
            local source = type(first) == "boolean" and second or first
            if s and s.timer_started_at and (s.balrog_spawning or owns(s, source)) then
                suppressed(s, name)
                if not s.balrog_spawning then
                    if name == CHARGE_VOICE then charge_cue(s,source)
                    elseif challenge_voice[name] then play_challenge(s,source,name) end
                end
                return 0, 0
            end
        end
        return original(world, name, ...)
    end)
end

-- Stop this visit's cue and release its bank reference when the matching world is torn down.
function Audio.reset(world)
    if not visit or (world and world ~= visit.world) then return end
    local old = visit
    visit = nil
    if (old.voices or old.screech) and Managers.world and Managers.world:has_world("level_world")
            and Managers.world:world("level_world") == old.world then
        pcall(function()
            local audio_world = Managers.world:wwise_world(old.world)
            local ringing = {old.screech}
            for _,id in ipairs(old.voices or {}) do ringing[#ringing+1] = id end
            for _,id in pairs(ringing) do
                if WwiseWorld.is_playing(audio_world,id) then WwiseWorld.stop_event(audio_world,id) end
            end
        end)
    end
    if old.loaded then pcall(Wwise.unload_bank, BANK) end
end

-- Share one bank reference between both creatures in this level world.
local function use_world(world)
    if not visit or world ~= visit.world then
        Audio.reset()
        visit = {world=world}
    end
end

-- Post a positional one-shot on a head bone and sample the room's acoustic environment.
local function post_on_head(world,unit,event)
    if not visit.loaded then
        Wwise.load_bank(BANK)
        visit.loaded = true
    end
    local audio_world = Managers.world:wwise_world(world)
    pcall(apply_volume, audio_world)
    local head = Unit.node(unit,"j_head")
    local source = WwiseWorld.make_auto_source(audio_world,unit,head)
    local environment = Managers.state.entity:system("sound_environment_system")
    environment:set_source_environment(source,Unit.world_position(unit,head))
    return WwiseWorld.trigger_event(audio_world,event,false,source)
end

-- Play the selected Balrog event with the encounter's independent overlap guard.
local function post(world, unit, now, event, reason)
    if not unit or not Unit.alive(unit) then return end
    use_world(world)
    if event == ARRIVAL and visit.arrival then return visit.arrival end
    if visit.body_until and now < visit.body_until then return end
    if visit.retry_at and now < visit.retry_at then return end
    visit.retry_at = now + .25
    local posted, id = pcall(post_on_head,world,unit,event)
    if posted and id and id ~= 0 then
        visit.voices = visit.voices or {}
        visit.voices[#visit.voices+1] = id
        visit.body_until = now + BODY[event]
        if event == ARRIVAL then visit.arrival = id end
        if mod.info then mod:info("Balrog custom roar on j_head: %s, playing ID %s, trigger %s", event, tostring(id), reason) end
        return id
    end
    if not visit.warned and mod.warning then
        visit.warned = true
        mod:warning("Balrog voice %s could not play: %s", event, tostring(id))
    end
end

-- Play the first combat challenge once per encounter, including across native actor replacements.
play_challenge = function(s, unit, reason)
    if s.balrog_combat and not s.balrog_combat_roar_id and not s.balrog_defeated and (not s.fort_stage or s.helms_endless)
            and HEALTH_ALIVE[unit] then
        s.balrog_combat_roar_id = post(s.world, unit, Managers.time:time("game"), COMBAT, reason)
    end
end

-- Roar once from the head bone for the charge now under way, unless he is already in the body of another roar.
play_charge = function(s, unit, reason)
    s.balrog_charge_open, s.balrog_charge_due = nil, nil
    if s.balrog_defeated or (s.fort_stage and not s.helms_endless) or not unit or not Unit.alive(unit)
            or not HEALTH_ALIVE[unit] then return end
    local now = Managers.time:time("game")
    if post(s.world, unit, now, CHARGE, reason) then
        s.balrog_charge_at = now
        s.balrog_charge_roars = (s.balrog_charge_roars or 0) + 1
    end
end

-- The Minotaur's charge cue: the first one of a charge roars, its repeats during the same run do not.
charge_cue = function(s, unit)
    local now = Managers.time:time("game")
    local last = s.balrog_charge_cue_at
    s.balrog_charge_cue_at = now
    if s.balrog_charge_open then
        play_charge(s, unit, CHARGE_VOICE)
    elseif (not s.balrog_charge_seen or now - s.balrog_charge_seen > CHARGE_QUIET)
            and (not last or now - last > CHARGE_QUIET)
            and (not s.balrog_charge_at or now - s.balrog_charge_at > CHARGE_QUIET) then
        -- No animation report reached this peer for the charge; the cue alone starts it.
        play_charge(s, unit, CHARGE_VOICE)
    end
end

-- Play the entrance recording once, independently of subsequent native combat challenges.
function Audio.roar(world, unit, now)
    return post(world, unit, now, ARRIVAL, "entrance")
end

-- Play the Great Hall screech once on the marked champion and retain the sound's attachment after the reveal.
function Audio.sauron(world,unit)
    if not unit or not Unit.alive(unit) then return end
    use_world(world)
    if visit.screech then return visit.screech end
    local ok,id=pcall(post_on_head,world,unit,"lotr_sauron_entrance_screech")
    if ok and id and id~=0 then
        visit.screech=id
        if mod.info then mod:info("Sauron entrance screech on j_head, playing ID %s",tostring(id)) end
        return id
    end
    if not visit.screech_warned and mod.warning then
        visit.screech_warned=true
        mod:warning("Sauron entrance audio could not play: %s",tostring(id))
    end
end

return Audio
