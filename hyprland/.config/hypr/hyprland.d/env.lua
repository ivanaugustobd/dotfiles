return function()
    -- See https://wiki.hypr.land/configuring/core/environment-variables/

    hl.env("XCURSOR_SIZE", "24")
    hl.env("HYPRCURSOR_SIZE", "24")
    hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
    hl.env("QS_ICON_THEME", "Soul-Hackers")
end
