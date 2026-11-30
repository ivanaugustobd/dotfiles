return function()
    hl.on("hyprland.start", function()
        hl.exec_cmd("hypridle")
        hl.exec_cmd("hyprpaper")
        hl.exec_cmd("quickshell")
        hl.exec_cmd("nm-applet --indicator")
        hl.exec_cmd("blueman-applet")
    end)
end
