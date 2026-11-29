import QtQuick
import Quickshell.Hyprland

import qs

// Workspace pills show the name beside the focused workspace's icon.
Row {
    id: root
    required property real sizeMultiplier
    spacing: 4 * sizeMultiplier

    // id → icon and optional label for workspaces Hyprland leaves numbered.
    readonly property var workspaceMeta: ({
        1:  { name: "www",      icon: "󰖟" },
        2:  { name: "aux",      icon: "" },
        3:  { name: "dev",      icon: "" },
        4:  { name: "tools",    icon: "󱁤" },
        5:  { name: "messages", icon: "󰍡" },
        6:  { name: "media",    icon: "" },
        7:  { name: "office",   icon: "󰈙" },
        8:  { name: "graphics", icon: "" },
        9:  { name: "gaming",   icon: "󰊴" },
        10: { name: "system",   icon: "" }
    })
    readonly property string defaultIcon: ""

    function metaFor(ws) {
        // Prefer numeric id
        if (ws.id > 0 && workspaceMeta[ws.id])
            return workspaceMeta[ws.id]
        // Fallback: match by name fragment (e.g. "1: www" or "www")
        const n = (ws.name || "").toLowerCase()
        for (const id in workspaceMeta) {
            const m = workspaceMeta[id]
            if (m.name && (n === m.name || n.endsWith(": " + m.name) || n.endsWith(":" + m.name)))
                return m
        }
        return { icon: defaultIcon }
    }

    Repeater {
        model: Hyprland.workspaces

        Rectangle {
            required property var modelData

            // Skip special / negative-id workspaces
            visible: modelData.id > 0

            readonly property var meta: root.metaFor(modelData)
            readonly property bool focused: modelData.focused
            readonly property bool urgent: modelData.urgent === true

            implicitWidth: implicitHeight + (focused ? nameText.implicitWidth + 6 * root.sizeMultiplier : 0)
            implicitHeight: 22 * root.sizeMultiplier
            radius: 4 * root.sizeMultiplier
            color: focused ? Theme.accent
                 : urgent  ? Theme.urgent
                 : "transparent"

            Text {
                id: iconText
                anchors.left: parent.left
                anchors.leftMargin: (parent.height - width) / 2
                anchors.verticalCenter: parent.verticalCenter
                text: meta.icon
                color: focused ? Theme.accentText : urgent ? Theme.urgentText : Theme.mutedText
                // Nerd Font — change if you use a different one
                font.family: "Symbols Nerd Font"
                font.pixelSize: 14 * root.sizeMultiplier
            }

            Text {
                id: nameText
                anchors.left: parent.left
                anchors.leftMargin: parent.height
                anchors.verticalCenter: parent.verticalCenter
                visible: focused
                text: modelData.name && modelData.name !== String(modelData.id)
                    ? modelData.name
                    : (meta.name || String(modelData.id))
                color: Theme.accentText
                font.pixelSize: 12 * root.sizeMultiplier
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${modelData.id} })`)
            }
        }
    }
}
