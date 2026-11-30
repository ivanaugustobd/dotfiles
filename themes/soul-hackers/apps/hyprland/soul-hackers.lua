-- Match the Soul Hackers command menu colors in Quickshell's Theme.qml.
-- On this SDR setup Hyprland converts window borders from sRGB to Gamma 2.2,
-- while the groupbar texture uses its RGB values directly.
local function groupbar_fill(color)
    local hex = color:match("^rgb%((%x%x%x%x%x%x)%)$")
    local function channel(offset)
        local srgb = tonumber(hex:sub(offset, offset + 1), 16) / 255
        local linear = srgb <= 0.04045 and srgb / 12.92 or ((srgb + 0.055) / 1.055) ^ 2.4
        return math.floor(255 * linear ^ (1 / 2.2) + 0.5)
    end
    return ("rgb(%02x%02x%02x)"):format(channel(1), channel(3), channel(5))
end

return {
    groupbar_fill = groupbar_fill,
    menu_selection = "rgb(007ac5)",
    menu_frame_highlight = "rgb(6f92c7)",
    menu_frame_shadow = "rgb(172948)",
    inactive_background = "rgb(080d2c)",
    tab_active_background = "rgb(0154c4)",
    tab_active_text = "rgb(50fdfb)",
    tab_inactive_text = "rgb(a8bde0)",
}
