//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io

import "bars"
import "modules"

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

    FloatingBar {
        id: workspaceBar
        pinned: root.pinned
        forceShow: root.forceShow
        content: WorkspaceSwitcher { sizeMultiplier: workspaceBar.sizeMultiplier }
    }

    FloatingBar {
        id: trayBar
        rightSide: true
        pinned: root.pinned
        forceShow: root.forceShow
        content: Row {
            readonly property bool keepOpen: power.menuOpen
            spacing: 4 * trayBar.sizeMultiplier

            TrayIcons { sizeMultiplier: trayBar.sizeMultiplier }
            PowerMenu {
                id: power
                sizeMultiplier: trayBar.sizeMultiplier
            }
        }
    }
}
