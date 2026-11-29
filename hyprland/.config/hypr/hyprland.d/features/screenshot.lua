return function()
    -- Keep Satty floating and ungrouped on the current workspace.
    hl.window_rule({
        name  = "screenshot-tool",
        match = { class = "com.gabm.satty" },
        float = true,
        tile = false,
        group = "override deny",
    })

    -- Grimblast owns frozen-frame area selection and removes its overlay after capture.
    hl.layer_rule({
        name = "screenshot-no-animation",
        match = { namespace = "^(selection|hyprpicker)$" },
        no_anim = true,
    })

    -- Copy the original capture before opening Satty with the same image.
    hl.bind("Print", hl.dsp.exec_cmd([[
        capture=$(mktemp) || exit 1
        trap 'rm -f -- "$capture"' EXIT
        SLURP_RECTS="" grimblast --freeze --filetype png save area - > "$capture" &&
            test -s "$capture" &&
            wl-copy --type image/png < "$capture" &&
            satty --filename - --copy-command wl-copy \
                --actions-on-escape="save-to-clipboard,exit" \
                --initial-tool=arrow --disable-notifications < "$capture"
    ]]))
end
