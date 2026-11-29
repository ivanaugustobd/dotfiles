import QtQuick
import Quickshell

import qs.modules

Scope {
    id: root
    property bool pinned: false
    property bool forceShow: false

    Variants {
        model: Quickshell.screens

        Common {
            id: panel
            required property ShellScreen modelData
            screen: modelData
            edge: Edges.Left
            layerNamespace: "qs-left"
            pinned: root.pinned
            forceShow: root.forceShow
            peekOnWorkspaceSwitch: true

            content: WorkspaceSwitcher { sizeMultiplier: panel.sizeMultiplier }
        }
    }
}
