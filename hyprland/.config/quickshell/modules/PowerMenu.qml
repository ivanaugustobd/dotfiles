import QtQuick
import Quickshell
import Quickshell.Hyprland

import qs
import qs.modules.shared

Rectangle {
    id: root
    required property real sizeMultiplier
    readonly property bool menuOpen: menu.visible
    readonly property bool highlighted: pointer.containsMouse || menuOpen

    implicitWidth: implicitHeight
    implicitHeight: 22 * sizeMultiplier
    color: highlighted ? Theme.menuSelection : "transparent"

    Text {
        anchors.centerIn: parent
        text: "\uF011"
        color: root.highlighted ? Theme.menuSelectionText : Theme.mutedText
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
        implicitHeight: commands.implicitHeight
        color: "transparent"

        Shortcut {
            sequence: "Escape"
            onActivated: menu.visible = false
        }

        CommandMenu {
            id: commands
            anchors.fill: parent
            title: "Power"

            Repeater {
                model: [
                    { label: "Log Out", run: () => Hyprland.dispatch("hl.dsp.exit()") },
                    { label: "Reboot", run: () => Quickshell.execDetached(["systemctl", "reboot"]) },
                    { label: "Power Off", run: () => Quickshell.execDetached(["systemctl", "poweroff"]) }
                ]

                CommandRow {
                    required property var modelData
                    width: commands.availableWidth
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
