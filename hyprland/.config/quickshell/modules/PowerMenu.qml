import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland

Rectangle {
    id: root
    required property real sizeMultiplier
    readonly property bool menuOpen: menu.visible

    implicitWidth: implicitHeight
    implicitHeight: 22 * sizeMultiplier
    radius: 4 * sizeMultiplier
    color: pointer.containsMouse || menuOpen ? "#313244" : "transparent"

    Text {
        anchors.centerIn: parent
        text: "\uF011"
        color: "#a6adc8"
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

        Rectangle {
            anchors.fill: parent
            color: "#010101"
            border.color: "#313244"
            radius: 6 * root.sizeMultiplier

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

                    Button {
                        id: actionButton
                        required property var modelData
                        width: options.width
                        text: modelData.label
                        hoverEnabled: true

                        background: Rectangle {
                            implicitHeight: 30
                            radius: 4
                            color: actionButton.hovered ? "#3566f0" : "#181825"
                            border.color: actionButton.visualFocus ? "#89b4fa" : "#313244"
                        }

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
