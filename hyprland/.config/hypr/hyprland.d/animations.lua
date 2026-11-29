return function()
    local durationMs = 300
    local speed = durationMs / 100 -- Hyprland takes animation speed in deciseconds.

    hl.animation({ leaf = "global", enabled = true, speed = speed, bezier = "default" })
    hl.animation({ leaf = "border", enabled = false })
    hl.animation({ leaf = "windows", enabled = true, speed = speed, bezier = "default", style = "popin" })
    hl.animation({ leaf = "layers", enabled = false })
    hl.animation({ leaf = "workspaces", enabled = true, speed = speed, bezier = "default", style = "slide" })
end
