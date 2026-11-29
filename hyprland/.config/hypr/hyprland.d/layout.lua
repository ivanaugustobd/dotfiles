local layout = {}

-- Workspace-specific effects also apply to apps routed there at launch.
local workspaceEffects = {
    [5] = { name = "tile-ungrouped-workspace-5", tile = true, group = "override barred" },
    [9] = { name = "float-gaming-workspace", float = true, group = "override deny" },
    [10] = { name = "tile-ungrouped-workspace-10", tile = true, group = "override barred" },
}

function layout.effectsFor(workspace)
    return workspaceEffects[workspace] or {}
end

function layout.apply()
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

    for workspace, effects in pairs(workspaceEffects) do
        hl.window_rule({
            name = effects.name,
            match = { workspace = tostring(workspace) },
            tile = effects.tile,
            float = effects.float,
            group = effects.group,
        })
    end
end

return layout
