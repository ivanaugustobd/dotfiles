//@ pragma UseQApplication
import Quickshell
import Quickshell.Io

import qs
import qs.bars
import qs.modules

Scope {
    id: root

    // Shared state / IPC for all bars
    property bool pinned
    property bool forceShow
    property bool doNotDisturb

    IpcHandler {
        target: "bar"
        function show(): void { root.forceShow = true }
        function hide(): void { root.forceShow = false; root.pinned = false }
        function pin(): void  { root.pinned = !root.pinned }
    }

    Left {
        pinned: root.pinned
        forceShow: root.forceShow
    }

    Right {
        id: rightBar
        pinned: root.pinned
        forceShow: root.forceShow
        doNotDisturb: root.doNotDisturb
        onToggleDoNotDisturb: root.doNotDisturb = !root.doNotDisturb
    }

    VolumeOsd {
        bottomMargin: rightBar.bottomClearance(screen) + 6
    }

    Notifications {
        doNotDisturb: root.doNotDisturb
    }

    AppLauncher {
        terminal: "foot"
    }
}
