return function()
    -----------------------
    ---- LOOK AND FEEL ----
    -----------------------

    local theme = require("soul-hackers")

    -- Refer to https://wiki.hypr.land/configuring/core/config-options/
    hl.config({
        general = {
            gaps_in  = 5,
            gaps_out = 13,

            border_size = 2,
            col = {
                active_border = theme.menu_selection,
                inactive_border = theme.inactive_background,
                nogroup_border_active = theme.menu_selection,
                nogroup_border = theme.inactive_background,
            },

            -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
            resize_on_border = false,

            -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
            allow_tearing = false,

            layout = "dwindle",
        },

        group = {
            col = {
                border_active = theme.tab_active_background,
                border_inactive = theme.inactive_background,
                border_locked_active = theme.menu_frame_highlight,
                border_locked_inactive = theme.menu_frame_shadow,
            },
            groupbar = {
                disable_when_only = true,
                font_size = 12,
                height = 24,
                indicator_height = 0,
                -- Hyprland uses this switch for title fills. One color per state stays solid.
                gradients = true,
                gradient_rounding = 0,
                gaps_in = 0,
                gaps_out = 0,
                text_padding = 8,
                col = {
                    active = theme.groupbar_fill(theme.tab_active_background),
                    inactive = theme.groupbar_fill(theme.inactive_background),
                    locked_active = theme.groupbar_fill(theme.menu_frame_highlight),
                    locked_inactive = theme.groupbar_fill(theme.menu_frame_shadow),
                },
                text_color = theme.tab_active_text,
                text_color_inactive = theme.tab_inactive_text,
                text_color_locked_active = theme.tab_active_text,
                text_color_locked_inactive = theme.tab_inactive_text,
            },
        },

        decoration = {
            active_opacity   = 1.0,
            inactive_opacity = 1.0,
            dim_inactive     = false,
            shadow           = { enabled = false },
            blur             = { enabled = true, size = 8, passes = 3 },
        },

        xwayland = {
            -- Expose native display modes to XWayland games on HiDPI outputs.
            force_zero_scaling = true,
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
            background_color        = "rgb(000000)",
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

    -- Keep the DualSense touchpad from controlling the desktop cursor.
    hl.device({
        name = "dualsense-wireless-controller-touchpad",
        enabled = false,
    })

end
