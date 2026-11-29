return function()
    -- Swipe horizontally with three fingers to switch workspaces.
    hl.gesture({
        fingers = 3,
        direction = "horizontal",
        action = "workspace",
    })
end
