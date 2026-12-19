local mod = get_mod("the_last_stronghold")

-- Adds the mod's levels
local levels = mod:dofile("scripts/mods/the_last_stronghold/levels")

if not levels then
    return
end

-- The siege of The Last Stronghold, from the shipped mod's scripts. Custom Missions Support adds the level to the game
-- and the map and loads its packages. The players start at the level's spawn points.

-- Several of this mod's scripts wrap the same game function. VMF keeps a single hook per function for a mod and
-- drops any later one with a warning, so they all go through here: the first request installs the one VMF hook,
-- and every wrapper runs in the order it was asked for, each handed the next as the function to call on.
local shared_hooks = {}
mod.helms_hook = function(class, method, wrapper)
    local key = class .. "." .. method
    local wrappers = shared_hooks[key]
    if not wrappers then
        wrappers = {}
        shared_hooks[key] = wrappers
        mod:hook(class, method, function(original, ...)
            local function call(index, ...)
                local wrap = wrappers[index]
                if not wrap then return original(...) end
                return wrap(function(...) return call(index + 1, ...) end, ...)
            end
            return call(1, ...)
        end)
    end
    wrappers[#wrappers + 1] = wrapper
end

-- The key the game knows the level by. The other scripts read it from here.
local level_key = levels.the_last_stronghold.key
mod.helms_level_key = level_key

local night_storm = mod:dofile("scripts/mods/the_last_stronghold/night_storm")
local storm_layout = mod:dofile("scripts/mods/the_last_stronghold/storm_layout")
local map_props = mod:dofile("scripts/mods/the_last_stronghold/map_props")
local prop_layout = mod:dofile("scripts/mods/the_last_stronghold/prop_layout")
local armory = mod:dofile("scripts/mods/the_last_stronghold/workshop_armory")
assert(type(night_storm) == "table" and type(night_storm.update) == "function", "Helm's Deep night_storm resource did not return its module")
assert(type(storm_layout) == "table" and #storm_layout.fires > 0 and #storm_layout.lights > 0, "Helm's Deep storm_layout resource is missing its source fire and light data")
assert(type(map_props) == "table" and type(map_props.update) == "function", "Helm's Deep map_props resource did not return its module")
assert(type(prop_layout) == "table" and #prop_layout.props > 0, "Helm's Deep prop_layout resource is missing its prop placements")

local function is_walkthrough()
    -- This level is the one being loaded or entered. The transition handler names it from the moment it is chosen,
    -- while the previous level's world can still be running: use this only for loading-time decisions.
    local transition = Managers.level_transition_handler
    return transition and transition:get_current_level_key() == level_key
end

-- Create the walkthrough's world without the visibility data bundled with Castle Drachenfels.
mod:hook("WorldManager", "create_world", function(func, self, name, environment, callback, layer, ...)
    if name == "level_world" and is_walkthrough() and select(1, ...) == Application.ENABLE_UMBRA then
        return func(self, name, environment, callback, layer, select(2, ...))
    end
    return func(self, name, environment, callback, layer, ...)
end)

local function level_running()
    -- This level's own StateIngame is the running one. Its game mode manager is created for exactly one level, so
    -- in the Keep's last frames after the vote (when the transition handler already names Helm's Deep) it still
    -- says inn_level; anything that touches the level world must use this check.
    local game_mode = Managers.state and Managers.state.game_mode
    return game_mode ~= nil and game_mode:level_key() == level_key
end

-- Apply the castle’s fire-lit rooms and outdoor storm light to the active mission camera.
mod:hook_safe("CameraManager", "shading_callback", function(self, world, shading_env, viewport)
    if self._world ~= world or not level_running() or World.get_data(world, "avoid_blend") then
        return
    end
    local camera = ScriptViewport.camera(viewport)
    if not camera then
        return
    end
    night_storm.shade(world, shading_env, Camera.world_position(camera), viewport)
end)

local reported_missing = {}
local hornburg = mod:dofile("scripts/mods/the_last_stronghold/hornburg_traversal")
hornburg.install(mod, level_running)
local siege = mod:dofile("scripts/mods/the_last_stronghold/siege_sequence")
siege.install(mod, level_running, {march = true})
local supplies = mod:dofile("scripts/mods/the_last_stronghold/workshop_supplies")
supplies.install(mod)
armory.install(mod, level_running, siege.preparation_open)

local function report_missing(names)
    -- Skipped native resources are reported once each, instead of crashing the engine.
    if not names then
        return
    end
    for _, name in ipairs(names) do
        if not reported_missing[name] then
            reported_missing[name] = true
            mod:echo("Helm's Deep: %s is not loaded, so it was left out.", name)
        end
    end
end

mod:hook("EnemyPackageLoader", "_get_startup_breeds", function(func, self, requested_level, ...)
    -- Give the native loader the siege roster before the level package mounts and let it synchronize peers.
    if requested_level == level_key then
        return {
            skaven_slave = true, skaven_clan_rat = true,
            chaos_fanatic = true, chaos_marauder = true,
            skaven_storm_vermin = true, skaven_storm_vermin_with_shield = true,
            chaos_warrior = true, chaos_troll = true, chaos_exalted_champion_warcamp = true,
            beastmen_minotaur = true,
            skaven_ratling_gunner = true, skaven_poison_wind_globadier = true,
            skaven_pack_master = true, chaos_corruptor_sorcerer = true,
            skaven_explosive_loot_rat = true, chaos_spawn = true, skaven_rat_ogre = true,
            -- The Great Room's Plague Monks and Savages.
            skaven_plague_monk = true, chaos_berzerker = true,
        }
    end
    return func(self, requested_level, ...)
end)

-- Allied bots fill the party's empty places here as in any adventure: the game's own bot handling runs untouched.
-- (This map began as a walk-through with no enemies and removed them; the siege's deployment, recall and enemy
-- targeting have counted bots since. siege_sequence.lua holds their attacks until a player starts the siege.)
-- The host can still play without them: /helms_bots off restores the human-only party, /helms_bots on undoes it.
mod:hook("GameModeAdventure", "_handle_bots", function(func, self, ...)
    if self._level_key == level_key and mod:get("allied_bots_off") then
        self:_clear_bots(true)
        return
    end
    return func(self, ...)
end)

if mod.command then
    mod:command("helms_bots", "Allied bots in Helm's Deep: on or off (mission host)", function(choice)
        choice = type(choice) == "string" and string.lower(choice) or nil
        if choice == "on" or choice == "off" then
            mod:set("allied_bots_off", choice == "off")
            mod:echo("Allied bots are %s for Helm's Deep.", choice)
        else
            mod:echo("Use /helms_bots on or /helms_bots off. Allied bots are %s.", mod:get("allied_bots_off") and "off" or "on")
        end
    end)
end

-- The chat command only leaves a request. It is served on this level's own update, at the point in the frame
-- where the encounter spawns its boss, so the copy is dressed by the siege update that follows.
local sauron_request = false
local sauron_replies = {
    summoned = "Sauron stands before you. Use /helms_deep_sauron again to send him away.",
    dismissed = "Sauron is gone.",
    host_only = "Only the host can summon Sauron.",
    siege = "Not during the field battle. Summon Sauron before the charge, or after the Balrog falls.",
    finale = "The finale has begun; Sauron will come by himself.",
    not_ready = "Sauron is not ready yet. Try again in a moment.",
    no_hero = "You must be alive in the level to summon Sauron.",
    no_floor = "There is no clear floor in front of you. Face an open stretch of ground and try again.",
    failed = "Sauron could not be summoned. The reason is in the mod log.",
}

local function serve_sauron_request()
    if not sauron_request then
        return
    end
    -- Clear the request first: whatever happens below, it is attempted once and the siege update still runs.
    sauron_request = false
    local summon = mod.helms_summon_sauron
    if not summon then
        mod:echo(sauron_replies.not_ready)
        return
    end
    local ok, answer = pcall(summon)
    if not ok then
        if mod.warning then
            mod:warning("Sauron look check failed: %s", tostring(answer))
        end
        mod:echo(sauron_replies.failed)
        return
    end
    mod:echo(sauron_replies[answer] or sauron_replies.not_ready)
end

mod.update = function(dt)
    -- The native night thunderstorm and the native set dressing exist only while this level's own world runs.
    if level_running() then
        -- Once Sauron has fallen the siege reports how long ago, and the storm gives way to daybreak.
        report_missing(night_storm.update(dt, storm_layout, mod.helms_daybreak_age and mod.helms_daybreak_age()))
        report_missing(map_props.update(prop_layout))
        hornburg.update(dt)
        serve_sauron_request()
        siege.update(dt)
        supplies.update(dt)
        armory.update(dt)
    else
        sauron_request = false
        night_storm.reset()
        map_props.reset()
        hornburg.reset()
        siege.reset()
        supplies.reset()
        armory.reset()
    end
end

mod.on_game_state_changed = function(status, state_name)
    -- The level world (and every storm unit, effect, volume and prop in it) is destroyed with StateIngame.
    if status == "exit" and state_name == "StateIngame" then
        night_storm.reset()
        map_props.reset()
        hornburg.reset()
        siege.reset()
        supplies.reset()
        armory.reset()
    end
end

mod:command("helms_deep_return", "Return from Helm's Deep to the Keep", function()
    -- Provide a native transition out of this inspection level before the siege ending exists.
    local game_mode = Managers.state.game_mode
    if level_running() and game_mode.is_server then
        game_mode:start_specific_level("inn_level")
    end
end)

mod:command("helms_deep_sauron", "Summon Sauron in front of the host for a look, or send him away again", function()
    -- A look-check copy of the finale boss; the encounter script keeps it apart from the real ending.
    if not level_running() or not mod.helms_summon_sauron then
        mod:echo("Enter Helm's Deep before summoning Sauron.")
        return
    end
    sauron_request = true
end)
