local M = {}
local running, preparation_open
local session

local sword = "units/props/weapons/weapon_prop_sword_01"
local greatsword = "units/props/weapons/weapon_prop_2h_sword_01"
local hammer = "units/weapons/player/wpn_empire_2h_hammer_01_t1/wpn_2h_hammer_01_t1_3p"
local axe = "units/weapons/player/wpn_dw_axe_01_t1/wpn_dw_axe_01_t1_3p"
local bow = "units/weapons/player/wpn_emp_bow_01/wpn_emp_bow_01_3p"
local crossbow = "units/weapons/player/wpn_dw_xbow_01_t1/wpn_dw_xbow_01_t1_3p"
M.packages = {hammer, axe, bow, crossbow}

local weapons = {
    {sword, -95.84, 19.21}, {hammer, -96.13, 19.22}, {greatsword, -96.43, 19.24},
    {axe, -96.74, 19.35}, {sword, -97.05, 19.21},
    {crossbow, -97.58, 19.78}, {bow, -98.05, 20.14}, {bow, -98.35, 20.14},
    {greatsword, -98.64, 19.24}, {axe, -95.84, 20.42}, {axe, -96.73, 20.26},
}

-- Mount real weapon models on the original two wooden stands along the west armory wall.
local function draw_rack(world)
    session.world = world
    session.rack_ready = true
    for index, row in ipairs(weapons) do
        if not session.display_units[index] and Application.can_get("unit", row[1]) then
            local rotation = Quaternion.identity()
            local x = -80.83
            if row[1] == crossbow then
                rotation = Quaternion.multiply(Quaternion(Vector3.right(), math.pi/2), Quaternion(Vector3.forward(), math.pi/2))
                x = -80.77
            end
            session.display_units[index] = World.spawn_unit(world, row[1], Vector3(x, row[2], row[3]), rotation)
        end
        if not session.display_units[index] then session.rack_ready = false end
    end
end

-- Require an alive local owner on the aisle side of the rack throughout weapon selection.
local function beside_rack(unit)
    if not unit or not HEALTH_ALIVE[unit] or not preparation_open() then return false end
    local pos = Unit.world_position(unit, 0)
    return pos.x > -80.88 and pos.x < -78.10 and pos.y > -100 and pos.y < -94.7
        and math.abs(pos.z - 18.80) < .85
end

-- Intersect the player's look ray with the two rack faces to select a weapon slot.
local function aimed_slot(unit)
    if not beside_rack(unit) then return end
    local interactor = ScriptUnit.has_extension(unit, "interactor_system")
    local view = ScriptUnit.has_extension(unit, "first_person_system")
    if not interactor or not view or interactor:is_interacting() or interactor:can_interact() then return end
    local eye = view:current_position()
    local direction = Quaternion.forward(view:current_rotation())
    if direction.x >= -.20 then return end
    local distance = (-80.78 - eye.x) / direction.x
    if distance <= 0 or distance > 2.65 then return end
    local y, z = eye.y + direction.y*distance, eye.z + direction.z*distance
    if y < -98.86 or y > -95.65 or z < 19 or z > 21.15 then return end
    return y < -97.24 and 2 or 1
end

-- Show the native owned-item grid for the active career, using the current input device's layout.
local function open_menu(ui, unit, slot)
    local visit = {ui=ui, unit=unit, slot=slot}
    session.menu = visit
    ui:handle_transition("hero_view_force", {
        menu_state_name = "overview", menu_sub_state_name = "equipment", helms_armory = visit,
        on_exit_callback = function() if session.menu == visit then session.menu = nil end end,
    })
    if ui.current_view ~= "hero_view" then session.menu = nil end
end

-- Keep both stock inventory grids filtered to this career's primary and secondary weapon categories.
local function weapon_categories(func, window, ...)
    local categories = func(window, ...)
    if session.menu and window.parent and window.parent.helms_armory == session.menu then
        return {categories[1], categories[2]}
    end
    return categories
end

-- Narrow the local equipment view for this visit while retaining native grid input and the equip transaction.
function M.install(mod, level_running, is_preparing)
    running, preparation_open = level_running, is_preparing
    session = mod:persistent_table("helms_workshop_armory")
    session.display_units = session.display_units or {}
    local shared_hook = mod.helms_hook or function(...) return mod:hook(...) end
    shared_hook("InteractionUI", "_get_interaction_text", function(func, self, unit, channeling, ...)
        if running() and not channeling and not session.menu then
            local slot = aimed_slot(unit)
            if slot then return "lotr_armory_title", slot == 1 and "lotr_armory_primary" or "lotr_armory_secondary", "interact" end
        end
        return func(self, unit, channeling, ...)
    end)
    mod:hook("HeroViewStateOverview", "_setup_menu_layout", function(func, overview, params)
        local gamepad = func(overview, params)
        if session.menu and params.state_params and params.state_params.helms_armory == session.menu then
            overview.helms_armory = session.menu
            overview._selected_loadout_slot_index = session.menu.slot
            overview._window_layouts = {{
                name = "equipment", close_on_exit = true, input_focus_window = "loadout_inventory",
                sound_event_enter = "play_gui_equipment_button", windows = {loadout_inventory = 2},
            }}
        end
        return gamepad
    end)
    mod:hook("HeroWindowLoadoutInventory", "_create_item_categories", weapon_categories)
    mod:hook("HeroWindowLoadoutInventoryConsole", "_create_item_categories", weapon_categories)
    mod:hook("HeroViewStateOverview", "_set_loadout_item", function(func, overview, item, slot)
        local visit = overview.helms_armory
        if visit then
            if visit ~= session.menu or not running() or not beside_rack(visit.unit) then return end
            if slot ~= "slot_melee" and slot ~= "slot_ranged" then return end
            local player = Managers.player:local_player()
            if not player or player.player_unit ~= visit.unit or overview:is_bot_career() then return end
        end
        return func(overview, item, slot)
    end)
end

-- Close the inventory when deployment begins and open it only on an explicit local use at the rack.
function M.update(dt)
    if not Managers.world or not Managers.world:has_world("level_world") then return end
    local world = Managers.world:world("level_world")
    if session.world ~= world then M.reset() end
    if not session.rack_ready then draw_rack(world) end
    local player = Managers.player:local_player()
    local unit = player and player.player_unit
    if session.menu then
        local current_ui = Managers.ui and Managers.ui:temporary_get_ingame_ui_called_from_state_ingame_running()
        if current_ui ~= session.menu.ui or current_ui.current_view ~= "hero_view" then
            session.menu = nil
        elseif unit ~= session.menu.unit or not beside_rack(unit) then
            if not session.menu.ui:pending_transition() then session.menu.ui:handle_transition("exit_menu") end
        end
        return
    end
    local slot = aimed_slot(unit)
    if not slot then return end
    local input = ScriptUnit.has_extension(unit, "input_system")
    if not input or not input:get("interact", true) then return end
    local ui = Managers.ui and Managers.ui:temporary_get_ingame_ui_called_from_state_ingame_running()
    if ui and not ui.current_view and not ui.menu_active and not ui:pending_transition() and not ui:end_screen_active() then
        open_menu(ui, unit, slot)
    end
end

-- Destroy this visit's display units only while their original world is still accessible.
function M.reset()
    if not session or not session.world and not session.menu then return end
    local ui = session.menu and Managers.ui and Managers.ui:temporary_get_ingame_ui_called_from_state_ingame_running()
    if ui and ui == session.menu.ui and ui.current_view == "hero_view" and not ui:pending_transition() then
        ui:handle_transition("exit_menu")
    end
    if session.world and Managers.world and Managers.world:has_world("level_world")
            and Managers.world:world("level_world") == session.world then
        for _, unit in pairs(session.display_units) do
            if Unit.alive(unit) then World.destroy_unit(session.world, unit) end
        end
    end
    session.display_units = {}
    session.world, session.rack_ready, session.menu = nil, nil, nil
end

return M
