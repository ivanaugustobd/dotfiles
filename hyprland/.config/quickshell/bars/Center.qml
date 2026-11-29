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
            edge: 0
            layerNamespace: "qs-center"
            horizontalContentPadding: 4 * sizeMultiplier
            pinned: root.pinned
            forceShow: root.forceShow

            content: Clock {
                sizeMultiplier: panel.sizeMultiplier
                onHourChanged: panel.peekFor(60000)
            }
        }
    }
}
