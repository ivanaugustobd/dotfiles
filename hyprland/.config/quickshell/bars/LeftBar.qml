import QtQuick
import Quickshell
import Quickshell.Wayland

import "../modules"

// Bottom-left auto-hiding bar (workspace switcher for now).
// Add more modules inside the pill Row as needed.
Item {
    id: root

    property bool pinned: false
    property bool forceShow: false

    readonly property int barHeight: 32
    readonly property int hideDelayMs: 500
    readonly property int peekMs: 3000          // show this long on empty desktop / startup
    readonly property int animMs: 220
    readonly property int edgeMargin: 8
    readonly property int triggerSize: 6
    readonly property color isleBg: "#010101"

    Variants {
        model: Quickshell.screens

        Scope {
            id: mon
            required property var modelData

            property bool revealed: false
            property bool shouldShow: root.pinned || root.forceShow || revealed

            // Brief peek when nothing is covering the bar (startup / empty desktop)
            Component.onCompleted: {
                revealed = true
                peekTimer.restart()
            }

            Timer {
                id: peekTimer
                interval: root.peekMs
                onTriggered: {
                    if (!root.pinned && !root.forceShow && !barHover.containsMouse)
                        mon.revealed = false
                }
            }

            // Always-on hot zone so the bar can be pulled up on an empty desktop
            PanelWindow {
                screen: mon.modelData
                anchors { bottom: true; left: true }
                implicitWidth: 80
                implicitHeight: root.triggerSize
                margins { bottom: 0; left: root.edgeMargin }
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore

                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: "qs-left-trigger"
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: {
                        hideTimer.stop()
                        peekTimer.stop()
                        mon.revealed = true
                    }
                }
            }

            // Sliding bar
            PanelWindow {
                id: bar
                screen: mon.modelData
                anchors { bottom: true; left: true }
                implicitWidth: pill.implicitWidth + 16
                implicitHeight: root.barHeight
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore

                margins {
                    left: root.edgeMargin
                    bottom: mon.shouldShow ? root.edgeMargin : -root.barHeight
                }

                Behavior on margins.bottom {
                    NumberAnimation {
                        duration: root.animMs
                        easing.type: Easing.OutCubic
                    }
                }

                WlrLayershell.layer: WlrLayer.Top
                WlrLayershell.namespace: "qs-left-bar"
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

                Timer {
                    id: hideTimer
                    interval: root.hideDelayMs
                    onTriggered: {
                        if (!root.pinned && !root.forceShow && !barHover.containsMouse)
                            mon.revealed = false
                    }
                }

                MouseArea {
                    id: barHover
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: {
                        hideTimer.stop()
                        peekTimer.stop()
                    }
                    onExited: {
                        if (!root.pinned && !root.forceShow)
                            hideTimer.restart()
                    }
                }

                // Visual isle — modules go in the Row
                Rectangle {
                    id: pill
                    anchors.centerIn: parent
                    implicitWidth: modules.implicitWidth + 16
                    implicitHeight: root.barHeight - 8
                    radius: 6
                    color: root.isleBg
                    border.color: "#313244"

                    Row {
                        id: modules
                        anchors.centerIn: parent
                        spacing: 8

                        WorkspaceSwitcher {}

                        // Future left-bar modules:
                        // WindowTitle {}
                    }
                }
            }
        }
    }
}
