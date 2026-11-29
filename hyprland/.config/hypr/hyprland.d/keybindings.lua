return function(programs)
    local terminal = programs.terminal
    local fileManager = programs.fileManager
    local menu = programs.menu
    local mainMod = programs.mainMod

    -- See https://wiki.hypr.land/configuring/core/binds/ for more
    hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(menu))
    hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
    hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))    -- dwindle only
    hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))
    hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
    hl.bind(mainMod .. " + V", function()
        local window = hl.get_active_window()
        if not window then return end

        local group = window.group
        if not window.floating and group then
            group:remove(window)
        end
        hl.dispatch(hl.dsp.window.float({ action = "toggle", window = window }))
    end)

    hl.bind(mainMod .. " + Comma", hl.dsp.exec_cmd("code ~/.dotfiles"))
    hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))

    hl.bind(mainMod .. " + C", hl.dsp.window.close())

    -- Move focus with mainMod + arrow keys
    hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
    hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
    hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
    hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

    -- Keep each group's tabs together in the workspace cycle.
    local function cycleWindow(step)
        local active = hl.get_active_window()
        local workspace = active and active.workspace or hl.get_active_workspace()
        if not workspace then return end

        local targets = {}
        local seenGroups = {}
        local activeIndex
        local function addTarget(window, groupIndex)
            targets[#targets + 1] = { window = window, groupIndex = groupIndex }
            if active and window.address == active.address then
                activeIndex = #targets
            end
        end

        for _, window in ipairs(hl.get_workspace_windows(workspace)) do
            local group = window.group
            if group then
                local members = group.members
                local first = members[1]
                if first and not seenGroups[first.address] then
                    seenGroups[first.address] = true
                    for index, member in ipairs(members) do
                        if member.mapped then addTarget(member, index) end
                    end
                end
            elseif window.mapped and not window.hidden then
                addTarget(window)
            end
        end

        if #targets == 0 then return end
        local start = activeIndex or (step == 1 and 0 or 1)
        local target = targets[(start - 1 + step) % #targets + 1]
        if target.groupIndex then
            local group = target.window.group
            hl.dispatch(hl.dsp.focus({ window = group.current }))
            hl.dispatch(hl.dsp.group.active({ window = target.window, index = target.groupIndex }))
        else
            hl.dispatch(hl.dsp.focus({ window = target.window }))
        end
    end
    hl.bind("ALT + TAB",         function() cycleWindow(1) end)
    hl.bind("ALT + SHIFT + TAB", function() cycleWindow(-1) end)

    -- Cycle workspaces with mainMod + Tab (and reverse with Shift).
    hl.bind(mainMod .. " + TAB",             hl.dsp.focus({ workspace = "e+1" }))
    hl.bind(mainMod .. " + SHIFT + TAB",     hl.dsp.focus({ workspace = "e-1" }))

    -- Switch workspaces with mainMod + [0-9]
    -- Move active window to a workspace with mainMod + SHIFT + [0-9]
    for i = 1, 10 do
        local key = i % 10 -- 10 maps to key 0
        hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
        hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i, follow = false }))
    end

    -- Stash the active window when the scratchpad is empty, otherwise toggle it.
    hl.bind(mainMod .. " + minus", function()
        local scratchpad = hl.get_workspace("special:magic")
        if scratchpad and (scratchpad.visible or not scratchpad.is_empty) then
            hl.dispatch(hl.dsp.workspace.toggle_special("magic"))
            return
        end

        local window = hl.get_active_window()
        if not window then return end

        local group = window.group
        if group then group:remove(window) end
        if not window.floating then
            hl.dispatch(hl.dsp.window.float({ action = "toggle", window = window }))
        end
        hl.dispatch(hl.dsp.window.move({ window = window, workspace = "special:magic", follow = false }))
    end)

    -- Scroll through existing workspaces with mainMod + scroll
    hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
    hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

    -- Move/resize windows with mainMod + LMB/RMB and dragging
    hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
    hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

    -- Laptop multimedia keys for volume and LCD brightness
    local showVolume = " && quickshell ipc call volume reveal"
    local showInputVolume = " && quickshell ipc call input-volume reveal"
    hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+" .. showVolume), { locked = true, repeating = true })
    hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-" .. showVolume),      { locked = true, repeating = true })
    hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle" .. showVolume),     { locked = true, repeating = true })
    hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle" .. showInputVolume), { locked = true, repeating = true })
    hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
    hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

    -- Requires playerctl
    hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
    hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
    hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
    hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
end
