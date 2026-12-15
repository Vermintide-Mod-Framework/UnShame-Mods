local M = {}
local BANK = "wwise/the_last_stronghold/hornburg"
local EVENT = "lotr_hornburg_blast"
local requested = false
local mod, running, bank_loaded, bank_warning
local playing

-- Return the mouth of the original octagonal horn pipe in the uppermost tower room.
local function horn_position()
    return Vector3(-32.334, -57.264, 73.241)
end

-- Accept only living players on the summit, on the mouthpiece side of the instrument.
local function in_reach(unit)
    if not unit or not ALIVE[unit] or not HEALTH_ALIVE[unit] then
        return false
    end
    local p = Unit.world_position(unit, 0)
    return math.abs(p.z - 71.933) < .6 and p.x < -32.23 and Vector3.distance(p, horn_position()) < 2.65
end

-- Use the actual first-person aim and defer to a native interaction already in progress.
local function targeting(unit)
    if not in_reach(unit) then
        return false
    end
    local interact = ScriptUnit.has_extension(unit, "interactor_system")
    local view = ScriptUnit.has_extension(unit, "first_person_system")
    if not interact or not view or interact:is_interacting() or interact:can_interact() then
        return false
    end
    local direction = horn_position() - view:current_position()
    return Vector3.dot(Quaternion.forward(view:current_rotation()), Vector3.normalize(direction)) > .76
end

-- Share one bank reference between the summit horn and the live door impact, including on a late join.
local function bank_ready()
    if bank_loaded then return true end
    local ok, result = pcall(Wwise.load_bank, BANK)
    bank_loaded = ok and result ~= false
    if not bank_loaded and not bank_warning and mod.warning then
        bank_warning = true
        mod:warning("Could not load the Hornburg soundbank: %s", tostring(result))
    end
    return bank_loaded
end

-- Post the complete horn recording from the specified location.
local function sound(world, room)
    if not bank_ready() then return end
    local wwise = Managers.world:wwise_world(world)
    if playing and WwiseWorld.is_playing(wwise, playing) then
        WwiseWorld.stop_event(wwise, playing)
    end
    local position = room and Vector3(-63.60, -82.50, 21.15) or horn_position()
    playing = WwiseWorld.trigger_event(wwise, EVENT, position)
    return playing
end

-- Keep the host's progression independent of any peer's audio device.
local function play_activation(world, room)
    local ok, id = pcall(sound, world, room)
    if (not ok or not id or id == 0) and mod.warning then
        mod:warning("Horn of Helm Hammerhand could not play %s: %s", EVENT, tostring(id))
    end
    if ok then return id end
end

-- Only offer the horn once the host has released the Horn Tower for this visit.
local function available()
    return running() and mod.helms_fort_horn_available and mod.helms_fort_horn_available()
end

-- Register the normal bound-use prompt and keep a navmesh-free walkthrough out of enemy graph code.
function M.install(owner, level_running)
    mod, running = owner, level_running
    mod.helms_fort_horn_reachable = in_reach
    mod.helms_fort_horn_sound = play_activation
    mod.helms_horn_bank_ready = bank_ready
    local shared_hook = mod.helms_hook or function(...) return mod:hook(...) end
    shared_hook("InteractionUI", "_get_interaction_text", function(func, self, unit, channeling, ...)
        if mod.helms_siege_interaction then
            local title, action, binding = mod.helms_siege_interaction(unit, channeling)
            if title then return title, action, binding end
        end
        if not channeling and available() and targeting(unit) then
            return "lotr_hornburg_horn_title", "lotr_hornburg_horn_blow", "interact"
        end
        return func(self, unit, channeling, ...)
    end)
    mod:hook("BotNavTransitionManager", "register_ladder", function(func, self, unit, ...)
        local config = LevelSettings[mod.helms_level_key]
        if Unit.get_data(unit, "lotr_climb") and (not self._nav_world or (config and config.no_nav_mesh)) then
            self._ladder_transitions[unit] = {
                failed = true,
                from = Vector3Box(Unit.world_position(unit, Unit.node(unit, "node_bottom"))),
                to = Vector3Box(Unit.world_position(unit, Unit.node(unit, "node_top"))),
            }
            return
        end
        return func(self, unit, ...)
    end)
    mod:hook_safe("LadderExtension", "init", function(self, context, unit)
        if self._is_server and Unit.get_data(unit, "lotr_climb") then
            local graph = Managers.state.entity:system("nav_graph_system")
            if graph and not graph.no_nav_mesh and graph.smart_objects[Unit.get_data(unit, "smart_object_id")] then
                graph:on_add_extension(context.world, unit, "NavGraphConnectorExtension", {})
                self._lotr_enemy_graph = graph
            end
        end
    end)
    mod:hook("LadderExtension", "destroy", function(func, self, ...)
        if self._lotr_enemy_graph then
            self._lotr_enemy_graph:on_remove_extension(self._unit, "NavGraphConnectorExtension")
            self._lotr_enemy_graph = nil
        end
        return func(self, ...)
    end)
end

-- Handle the same bound keyboard/controller input as a native VT2 interaction.
function M.update()
    if not available() then
        requested = false
        return
    end
    local player = Managers.player:local_player()
    local unit = player and player.player_unit
    if not targeting(unit) then
        requested = false
        return
    end
    local input = ScriptUnit.extension(unit, "input_system")
    local pressed = input:get("interact", true)
    if pressed and not requested then
        mod.helms_fort_horn_request()
    end
    requested = pressed
end

-- Release this level's bank and interaction state when the party returns to the Keep.
function M.reset()
    if bank_loaded then
        Wwise.unload_bank(BANK)
        bank_loaded = false
    end
    requested, playing, bank_warning = false, nil, nil
end

return M
