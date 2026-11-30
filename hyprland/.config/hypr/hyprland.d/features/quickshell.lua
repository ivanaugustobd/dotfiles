return function()
    hl.layer_rule({
        name = "quickshell-backdrop-blur",
        match = {
            namespace = "^(qs-(left|right)-bar|quickshell-(app-launcher|bar-popup|notifications|power-confirmation|volume-osd))$",
        },
        blur = true,
        -- Skip fully transparent pixels around panels and between cards.
        ignore_alpha = 0.01,
    })
end
