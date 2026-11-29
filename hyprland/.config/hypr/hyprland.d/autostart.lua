return function()
    -- Start the idle daemon when Hyprland starts.
    hl.on("hyprland.start", function()
        hl.exec_cmd("hypridle")
    end)
end
