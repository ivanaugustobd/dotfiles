import QtQuick
import Quickshell

import qs.modules

Scope {
    id: root
    property bool pinned
    property bool forceShow

    Variants {
        model: Quickshell.screens

        Common {
            id: panel
            required property ShellScreen modelData
            screen: modelData
            screenEdge: Edges.Bottom
            alignment: Common.Start
            layerNamespace: "qs-left"
            pinned: root.pinned
            forceShow: root.forceShow
            peekOnWorkspaceSwitch: true

            content: WorkspaceSwitcher { sizeMultiplier: panel.sizeMultiplier }
        }
    }
}
