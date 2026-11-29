return function()
    -----------------------
    ---- LOOK AND FEEL ----
    -----------------------

    -- Catppuccin Mocha with a blue accent and the same near-black backgrounds as VS Code.
    local accent = "rgb(3566f0)"
    local muted_accent = "rgba(3566f066)"
    local teal = "rgb(94e2d5)"
    local muted_teal = "rgba(94e2d566)"

    -- Refer to https://wiki.hypr.land/configuring/core/config-options/
    hl.config({
        general = {
            gaps_in  = 5,
            gaps_out = 20,

            border_size = 2,
            col = {
                active_border = accent,
                inactive_border = muted_accent,
                nogroup_border_active = "rgb(fab387)",
                nogroup_border = "rgba(fab38766)",
            },

            -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
            resize_on_border = false,

            -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
            allow_tearing = false,

            layout = "dwindle",
        },

        group = {
            col = {
                border_active = accent,
                border_inactive = muted_accent,
                border_locked_active = teal,
                border_locked_inactive = muted_teal,
            },
            groupbar = {
                disable_when_only = true,
                font_size = 12,
                height = 24,
                indicator_height = 0,
                gradients = true,
                gradient_rounding = 0,
                gaps_in = 0,
                gaps_out = 0,
                text_padding = 8,
                col = {
                    active = accent,
                    inactive = "rgba(3566f033)",
                    locked_active = teal,
                    locked_inactive = "rgba(94e2d533)",
                },
                text_color = "rgb(ffffff)",
                text_color_inactive = "rgb(a6adc8)",
            },
        },

        decoration = {
            rounding         = 0,
            active_opacity   = 1.0,
            inactive_opacity = 1.0,
            dim_inactive     = false,
            shadow           = { enabled = false },
            blur             = { enabled = false },
        },

        render = {
            direct_scanout = 1,
        },
    })

    -- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more
    hl.config({
        dwindle = {
            preserve_split = true, -- You probably want this
        },
    })

    -- See https://wiki.hypr.land/configuring/layouts/master-layout/ for more
    hl.config({
        master = {
            new_status = "master",
        },
    })

    -- See https://wiki.hypr.land/configuring/layouts/scrolling-layout/ for more
    hl.config({
        scrolling = {
            fullscreen_on_one_column = true,
        },
    })

    ----------------
    ----  MISC  ----
    ----------------

    hl.config({
        misc = {
            disable_hyprland_logo    = true,
            disable_splash_rendering = true,
            background_color         = "rgb(020202)",
        },
    })

    ---------------
    ---- INPUT ----
    ---------------

    hl.config({
        input = {
            kb_layout  = "us",
            kb_variant = "altgr-intl",
            kb_model   = "",
            kb_options = "",
            kb_rules   = "",

            follow_mouse = 1,

            sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

            touchpad = {
                natural_scroll = true,
            },
        },
    })

end
