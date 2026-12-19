local M = {}
local objectives = {
    stairs = {{-29.80, -75.36, 19.64}, "Fall back! Take the cliff stairs through the open arch."},
    hallway = {{-42.875, -40.780, 21.60}, "Follow the protected passage to the gate checkpoint."},
    gate_approach = {{-63.60, -13.00, 8.60}, "Rally at the timber gate."},
    gate_defense = {nil, "Protect the gate! Stop the Bomb Rats before they reach the doors."},
    gate_breached = {nil, "The gate has fallen! Hold the breach."},
    hall_retreat = {{-63.60, -63.00, 20.15}, "The castle doors are open. Fall back through the Great Hall doors."},
    hall_defense = {nil, "Defend the Great Hall."},
    upper_retreat = {{-75.00, -60.20, 29.20}, "The upstairs passage is open. Climb the stair to the upper room and hold."},
    upper_defense = {nil, "Hold the upper floor until the Horn Room door opens."},
    -- Everyone still standing has to be at the top to blow it (siege_sequence.lua; the user, 2026-11-24).
    horn = {{-32.334, -57.264, 73.241}, "Climb the Horn Tower together and blow the horn."},
    returning = {nil, "The horn has sounded! Regroup in the Great Hall."},
    hall_horn = {nil, "Stand ready at the Great Hall doors."},
    boss_ready = {nil, "Something is striking the Great Hall doors!"},
    boss_fighting = {nil, "Sauron has breached the Great Hall! Defeat him."},
    -- The marker floats at the same height above the mud as the others do above their floors (siege_fortress.lua
    -- places the way out itself at this spot).
    boss_defeated = {{5.90, 26.00, -4.50}, "Sauron has fallen and day is breaking! Leave by the gate and walk out to the portal on the field."},
}

-- Place the native objective at the current checkpoint, defended position or released exit.
function M.position(stage)
    local objective = objectives[stage]
    if objective and objective[1] then return Vector3(unpack(objective[1])) end
end

-- Supply the current order when a stage changes or a joining player receives their first snapshot.
function M.announcement(stage)
    local objective = objectives[stage]
    return objective and objective[2]
end

local challenge_areas = {
    outer_wall = "Deeping Wall", wall_breached = "Deeping Wall breach",
    gate_defense = "Timber gate", gate_breached = "Timber gate breach",
    hall_defense = "Great Hall", upper_defense = "Upper room",
}

-- Describe the active defense and the two conditions the party must fulfill to advance.
function M.challenge_text(key, kills, target, monsters, required)
    local area = challenge_areas[key]
    if not area then return end
    local progress = string.format("%s   |   Kills  %d/%d", area, kills, target)
    if required > 0 then
        progress = progress .. string.format("   |   Monsters  %d/%d", monsters, required)
    end
    return progress
end

local medals = {
    { at = 60000, name = "lotr_siege_timer_gold", color = {255, 255, 211, 97} },
    { at = 42000, name = "lotr_siege_timer_silver", color = {255, 216, 227, 238} },
    { at = 24000, name = "lotr_siege_timer_bronze", color = {255, 224, 159, 108} },
    { at = 0, color = {255, 166, 211, 148} },
}

-- Build a centered, shadowed text widget using the adventure HUD's typeface.
local function timer_text(node, font, size, align)
    local style = {
        font_type = font, font_size = size, text_color = {255, 255, 255, 255},
        horizontal_alignment = align or "center", vertical_alignment = "center",
        use_shadow = true, shadow_offset = {1, 2, 0}, offset = {0, 0, 2},
        localize = false, word_wrap = false,
    }
    return UIWidget.init(UIWidgets.create_simple_text("", node, nil, nil, style))
end

-- Anchor both lines above the default boss health bar across aspect ratios.
local function create_timer()
    local graph = UISceneGraph.init_scenegraph({
        screen = { scale = "fit", size = {1920, 1080}, position = {0, 0, UILayer.default} },
        time = { parent = "screen", horizontal_alignment = "center", vertical_alignment = "top",
            size = {240, 36}, position = {0, -6, 0} },
        medal = { parent = "time", horizontal_alignment = "center", vertical_alignment = "bottom",
            size = {240, 18}, position = {0, -17, 0} },
        challenge = { parent = "screen", horizontal_alignment = "left", vertical_alignment = "top",
            size = {740, 32}, position = {34, -124, 0} },
    })
    return { graph = graph, clock = timer_text("time", "hell_shark", 32),
        label = timer_text("medal", "hell_shark_header", 17),
        challenge = timer_text("challenge", "hell_shark", 22, "left") }
end

-- Draw the local player's clock during gameplay and spectating using the shared siege time.
function M.install_timer(mod)
    mod:hook_safe("IngameHud", "update", function(hud, dt)
        local group = hud._current_group_name
        if group ~= "alive" and group ~= "dead" then return end
        local elapsed = mod.helms_siege_elapsed()
        local show_clock = elapsed and mod:get("show_siege_timer")
        local challenge, inside
        if mod.helms_challenge_hud then challenge, inside = mod.helms_challenge_hud() end
        if not show_clock and not challenge then return end

        local timer = hud.helms_deep_timer
        if not timer or not timer.challenge then
            timer = create_timer()
            hud.helms_deep_timer = timer
        end
        local ticks = show_clock and math.floor(math.max(0, elapsed) * 100 + 0.0000001)
        -- Endless has no medals: the clock alone shows how long the run has lasted.
        local endless = mod.helms_endless_active and mod.helms_endless_active()
        if show_clock and timer.endless ~= endless then timer.endless, timer.ticks = endless, nil end
        if show_clock and timer.ticks ~= ticks then
            timer.ticks = ticks
            timer.clock.content.text = string.format("%02d:%02d.%02d", math.floor(ticks/6000), math.floor(ticks/100)%60, ticks%100)
            for _, medal in ipairs(medals) do
                if ticks >= medal.at then
                    if timer.medal ~= medal then
                        timer.medal = medal
                        timer.clock.style.text.text_color = medal.color
                        timer.label.style.text.text_color = medal.color
                        timer.label.content.text = medal.name and mod:localize(medal.name) or ""
                    end
                    break
                end
            end
        end

        local renderer = hud._ingame_ui_context.ui_renderer
        UIRenderer.begin_pass(renderer, timer.graph, nil, dt)
        if show_clock then
            UIRenderer.draw_widget(renderer, timer.clock)
            if timer.medal.name and not endless then UIRenderer.draw_widget(renderer, timer.label) end
        end
        if challenge then
            if timer.last_challenge ~= challenge or timer.last_inside ~= inside then
                local status = ""
                if inside ~= nil then status = inside and "   |   In defense area" or "   |   Outside defense area" end
                timer.challenge.content.text = challenge .. status
                timer.last_challenge, timer.last_inside = challenge, inside
            end
            UIRenderer.draw_widget(renderer, timer.challenge)
        end
        UIRenderer.end_pass(renderer)
    end)
end

return M
