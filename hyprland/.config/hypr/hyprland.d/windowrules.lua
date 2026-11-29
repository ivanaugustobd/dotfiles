return function()
    -- Ignore maximize requests from every application.
    hl.window_rule({
        name  = "suppress-maximize-events",
        match = { class = ".*" },

        suppress_event = "maximize",
    })

    hl.window_rule({
        name = "float-steam-secondary-windows",
        match = { class = "^steam$", initial_title = "negative:^Steam$", xwayland = true },
        float = true,
    })

    -- Prevent anonymous floating XWayland windows from stealing focus.
    hl.window_rule({
        name  = "fix-xwayland-drags",
        match = {
            class      = "^$",
            title      = "^$",
            xwayland   = true,
            float      = true,
            fullscreen = false,
            pin        = false,
        },

        no_focus = true,
    })

    -- Float Hyprland-run near the top of the monitor.
    hl.window_rule({
        name  = "move-hyprland-run",
        match = { class = "hyprland-run" },

        move  = "20 monitor_h-120",
        float = true,
    })

    -- Open 1Password as a floating window.
    hl.window_rule({
        name  = "password-manager",
        match = { class = "com.onepassword.OnePassword" },
        float = true,
    })
end
