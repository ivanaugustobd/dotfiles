import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

import qs.modules

Scope {
    id: root
    property bool pinned: false
    property bool forceShow: false
    readonly property ObjectModel trayItems: SystemTray.items

    function bottomClearance(screen: ShellScreen): int {
        return panels.instances.find(panel => panel.screen === screen)?.bottomClearance ?? 0;
    }

    Variants {
        id: panels
        model: Quickshell.screens

        Common {
            id: panel
            required property ShellScreen modelData
            screen: modelData
            edge: Edges.Right
            layerNamespace: "qs-right"
            pinned: root.pinned
            forceShow: root.forceShow
            keepOpen: power.menuOpen || volume.menuOpen

            content: [
                TrayIcons {
                    items: root.trayItems
                    sizeMultiplier: panel.sizeMultiplier
                },
                VolumeApplet {
                    id: volume
                    sizeMultiplier: panel.sizeMultiplier
                },
                PowerMenu {
                    id: power
                    sizeMultiplier: panel.sizeMultiplier
                }
            ]

            Connections {
                target: root.trayItems
                function onObjectInsertedPost() { panel.peek() }
                function onObjectRemovedPost() { panel.peek() }
            }
        }
    }
}
