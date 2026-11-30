local layout = require("layout")

local function route(name, workspace, match, effects)
    hl.window_rule({
        name = name,
        match = match,
        workspace = workspace .. " silent",
        tile = effects.tile,
        float = effects.float,
        group = effects.group,
    })
end

return function()
    local editorClass = [[(?i)^(code(-oss|-insiders)?|com\.microsoft\.vscode(-insiders)?|codex)$]]

    local destinations = {
        { name = "dev", workspace = 3, class = [[(?i)^(code(-oss|-insiders)?|com\.microsoft\.vscode(-insiders)?|dbeaver|io\.dbeaver\.dbeaver|meld|org\.gnome\.meld)$]] },
        { name = "tools", workspace = 4, class = [[(?i)^(chatgpt|com\.openai\.chatgpt)$]] },
        { name = "messages", workspace = 5, class = [[(?i)^(slack|com\.slack\.slack|telegramdesktop|org\.telegram\.desktop|signal(-desktop)?|org\.signal\.signal)$]] },
        { name = "media", workspace = 6, class = [[(?i)^(mpv|io\.mpv\.mpv)$]] },
        { name = "office", workspace = 7, class = [[(?i)^(libreoffice([.-].*)?|soffice(\.bin)?|org\.libreoffice\.libreoffice([.-].*)?)$]] },
        { name = "graphics", workspace = 8, class = [[(?i)^(gimp([.-].*)?|org\.gimp\.gimp([.-].*)?|inkscape|org\.inkscape\.inkscape|krita|org\.kde\.krita)$]] },
        { name = "gaming", workspace = 9, class = [[(?i)^(steam|steam_app_.*|steamwebhelper|gamescope|heroic|com\.heroicgameslauncher\.hgl|dolphin-emu|org\.dolphin_emu\.dolphin-emu|xemu|app\.xemu\.xemu)$]] },
        { name = "system", workspace = 10, class = [[(?i)^(btop|htop|amdgpu_top|io\.github\.umio[-_]yasuno\.amdgpu_top|lstopo|nm-connection-editor|org\.gnome\.(diskutility|firmware)|gnome-(disks|firmware)|qt6ct)$]] },
    }

    for _, destination in ipairs(destinations) do
        local effects = layout.effectsFor(destination.workspace)
        route("route-apps-to-" .. destination.name, destination.workspace, { class = destination.class }, effects)

        -- Static rules can see the launch workspace before the route takes effect.
        if not effects.group then
            hl.window_rule({
                name = "group-routed-apps-for-" .. destination.name,
                match = { class = destination.class, float = false },
                group = "override set",
            })
        end
    end

    local footClass = "^(foot|footclient)$"

    hl.window_rule({
        name = "editor-opacity",
        match = { class = editorClass },
        opacity = "0.90 0.90 1.0",
    })

    hl.window_rule({
        name = "float-foot",
        match = { class = footClass },
        float = true,
        tile = false,
        group = "override deny",
    })

    local systemEffects = layout.effectsFor(10)
    hl.window_rule({
        name = "tile-foot-on-system",
        match = { class = footClass, workspace = "10" },
        float = false,
        tile = systemEffects.tile,
        group = systemEffects.group,
    })

    -- Terminal launchers can identify the monitor by the initial window title.
    route("route-terminal-monitors-to-system", 10, {
        class = "^(foot|footclient|kitty)$",
        initial_title = [[(?i)^(btop(\+\+)?|htop)$]],
    }, {
        float = false,
        tile = systemEffects.tile,
        group = systemEffects.group,
    })

    -- Ignore maximize requests from every application.
    hl.window_rule({
        name  = "suppress-maximize-events",
        match = { class = ".*" },

        suppress_event = "maximize",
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

    -- Keep the audio controls floating on the workspace where they are opened.
    hl.window_rule({
        name  = "float-pavucontrol",
        match = { class = [[(?i)^(pavucontrol|org\.pulseaudio\.pavucontrol)$]] },
        float = true,
    })

    -- Keep PCManFM-Qt's Preferences dialog separate from its file manager window.
    hl.window_rule({
        name  = "float-pcmanfm-qt-preferences",
        match = { class = "^pcmanfm-qt$", initial_title = "^Preferences$" },
        float = true,
        tile = false,
        group = "override deny",
    })

    -- Keep Bluetooth utilities floating on the workspace where they are opened.
    hl.window_rule({
        name  = "float-bluetooth-utilities",
        match = { class = [[(?i)^(blueman-(manager|adapters)|org\.blueman\.(manager|adapters))$]] },
        float = true,
        tile = false,
        group = "override deny",
    })
end
