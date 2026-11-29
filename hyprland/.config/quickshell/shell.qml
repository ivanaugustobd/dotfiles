//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io

import "bars"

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

    // ── Bars ──────────────────────────────────────────────────────────
    // Each bar is self-contained and loads its own modules.
    LeftBar {
        pinned: root.pinned
        forceShow: root.forceShow
    }

    // RightBar {
    //     pinned: root.pinned
    //     forceShow: root.forceShow
    // }
}
