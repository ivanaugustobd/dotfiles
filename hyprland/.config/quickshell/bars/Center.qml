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
            layerNamespace: "qs-center"
            pinned: root.pinned
            forceShow: root.forceShow

            content: Clock {
                sizeMultiplier: panel.sizeMultiplier
                onHourRolledOver: panel.revealUntilHoverLeaves()
            }
        }
    }
}
