return function()
    -- Open Satty as a standalone floating window on the graphics workspace.
    hl.window_rule({
        name  = "screenshot-tool",
        match = { class = "com.gabm.satty" },
        workspace = "7",
        float = true,
        group = "override barred",
    })

    -- Grimblast owns frozen-frame area selection and removes its overlay after capture.
    hl.layer_rule({
        name = "screenshot-no-animation",
        match = { namespace = "^(selection|hyprpicker)$" },
        no_anim = true,
    })

    -- Capture and annotate a selected area.
    hl.bind("Print", hl.dsp.exec_cmd(
      'SLURP_RECTS="" grimblast --freeze --filetype ppm save area - | ' ..
      'satty --filename - --copy-command wl-copy ' ..
      '--actions-on-escape="save-to-clipboard,exit" ' ..
      '--initial-tool=arrow --disable-notifications'
    ))
end
