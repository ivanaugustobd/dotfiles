//@ pragma UseQApplication
import Quickshell
import Quickshell.Io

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

    Center {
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
        id: volumeOsd
        bottomMargin: rightBar.bottomClearance(screen) + 6
    }

    Notifications {
        readonly property int osdClearance: screen === volumeOsd.screen && volumeOsd.occupiedHeight > 0
            ? volumeOsd.occupiedHeight + 6 : 0

        doNotDisturb: root.doNotDisturb
        bottomMargin: rightBar.bottomClearance(screen) + 6 + osdClearance
        maximumBottomMargin: rightBar.maximumBottomClearance(screen) + 6 + osdClearance
    }

    AppLauncher {
        terminal: "foot"
    }
}
