return function()
    -- Start tiled windows in groups so Dwindle can open new windows as tabs.
    hl.window_rule({
        name = "group-tiled-windows",
        match = { float = false },
        group = "set",
    })

    hl.window_rule({
        name = "keep-floating-windows-ungrouped",
        match = { float = true },
        group = "override deny",
    })
end
