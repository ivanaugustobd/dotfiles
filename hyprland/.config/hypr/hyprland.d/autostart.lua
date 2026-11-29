return function()
    hl.on("hyprland.start", function()
        hl.exec_cmd("hypridle")
        -- Dunst may already have been activated on the session bus.
        hl.exec_cmd("pkill -x -u $(id -u) dunst; exec quickshell")
        hl.exec_cmd("nm-applet --indicator")
        hl.exec_cmd("blueman-applet")
    end)
end
