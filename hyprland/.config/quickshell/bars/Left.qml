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
            title: "Workspaces"
            emblem: "󰕰"
            pinned: root.pinned
            forceShow: root.forceShow
            statusLevel: sampler.level

            StatusSampler {
                id: sampler
                battery: false
                sampling: panel.shouldShow
            }

            content: WorkspaceSwitcher { sizeMultiplier: panel.sizeMultiplier }
        }
    }
}
