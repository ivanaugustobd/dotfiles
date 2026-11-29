import QtQuick
import Quickshell
import Quickshell.Hyprland

import qs
import qs.modules.shared

Rectangle {
    id: root
    required property real sizeMultiplier
    readonly property bool menuOpen: menu.visible

    implicitWidth: implicitHeight
    implicitHeight: 22 * sizeMultiplier
    radius: 4 * sizeMultiplier
    color: pointer.containsMouse || menuOpen ? Theme.hoverSurface : "transparent"

    Text {
        anchors.centerIn: parent
        text: "\uF011"
        color: Theme.mutedText
        font.family: "Symbols Nerd Font"
        font.pixelSize: 14 * root.sizeMultiplier
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: menu.visible = true
    }

    Accessible.role: Accessible.Button
    Accessible.name: "Power menu"
    Accessible.onPressAction: menu.visible = true

    PopupWindow {
        id: menu
        visible: false
        grabFocus: true
        anchor.item: root
        anchor.edges: Edges.Top | Edges.Right
        anchor.gravity: Edges.Top | Edges.Left
        implicitWidth: 140 * root.sizeMultiplier
        implicitHeight: options.implicitHeight + 12
        color: "transparent"

        Shortcut {
            sequence: "Escape"
            onActivated: menu.visible = false
        }

        PopupSurface {
            anchors.fill: parent
            sizeMultiplier: root.sizeMultiplier

            Column {
                id: options
                anchors { top: parent.top; left: parent.left; right: parent.right; margins: 6 }
                spacing: 4

                Repeater {
                    model: [
                        { label: "Log Out", run: () => Hyprland.dispatch("hl.dsp.exit()") },
                        { label: "Reboot", run: () => Quickshell.execDetached(["systemctl", "reboot"]) },
                        { label: "Power Off", run: () => Quickshell.execDetached(["systemctl", "poweroff"]) }
                    ]

                    MenuButton {
                        required property var modelData
                        width: options.width
                        text: modelData.label

                        onClicked: {
                            menu.visible = false
                            modelData.run()
                        }
                    }
                }
            }
        }
    }
}
