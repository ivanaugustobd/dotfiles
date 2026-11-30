return function()
    -- Remove gaps for a lone visible tiled window or a maximized workspace.
    hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
    hl.workspace_rule({ workspace = "f[1]", gaps_out = 0, gaps_in = 0 })

    -- Hide the border only when the workspace contains a single tiled window.
    hl.window_rule({
        name = "single-window-no-border",
        match = { float = false, workspace = "w[1]" },
        border_size = 0,
    })
end
