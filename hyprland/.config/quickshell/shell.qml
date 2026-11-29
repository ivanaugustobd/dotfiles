//@ pragma UseQApplication
import Quickshell
import Quickshell.Io

import qs.bars
import qs.modules

Scope {
    id: root

    // Shared state / IPC for all bars
    property bool pinned: false
    property bool forceShow: false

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
        pinned: root.pinned
        forceShow: root.forceShow
    }

    AppLauncher {
        terminal: "foot"
    }
}
