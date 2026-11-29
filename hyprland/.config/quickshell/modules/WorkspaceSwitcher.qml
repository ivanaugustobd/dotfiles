import QtQuick
import Quickshell.Hyprland

// Icon-only workspace pills (same mapping as your old polybar/i3 bar).
Row {
    id: root
    required property real sizeMultiplier
    spacing: 4 * sizeMultiplier

    readonly property color accent: "#3566f0"
    readonly property color muted: "#a6adc8"
    readonly property color urgent: "#f38ba8"

    // id → { name, icon }  (Nerd Font glyphs)
    readonly property var workspaceMeta: ({
        1:  { name: "www",      icon: "󰖟" },
        2:  { name: "aux",      icon: "" },
        3:  { name: "dev",      icon: "" },
        4:  { name: "tools",    icon: "󱁤" },
        5:  { name: "im",       icon: "󰍡" },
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
            if (n === m.name || n.endsWith(": " + m.name) || n.endsWith(":" + m.name))
                return m
        }
        return { name: ws.name || String(ws.id), icon: defaultIcon }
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

            implicitWidth: implicitHeight
            implicitHeight: 22 * root.sizeMultiplier
            radius: 4 * root.sizeMultiplier
            color: focused ? root.accent
                 : urgent  ? root.urgent
                 : "transparent"

            Text {
                id: iconText
                anchors.centerIn: parent
                text: meta.icon
                color: focused ? "#ffffff" : urgent ? "#000000" : root.muted
                // Nerd Font — change if you use a different one
                font.family: "Symbols Nerd Font"
                font.pixelSize: 14 * root.sizeMultiplier
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${modelData.id} })`)
            }
        }
    }
}
