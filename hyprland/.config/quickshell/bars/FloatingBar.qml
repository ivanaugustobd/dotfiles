import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

Item {
    id: root

    property bool pinned: false
    property bool forceShow: false
    property bool rightSide: false
    required property Component content

    readonly property real sizeMultiplier: 1.25
    readonly property int barHeight: 32 * sizeMultiplier
    readonly property int peekMs: 1000
    readonly property int slideMs: 300
    readonly property int edgeMargin: 4 * sizeMultiplier
    readonly property color isleBg: "#010101"

    Variants {
        model: Quickshell.screens

        Scope {
            id: mon
            required property var modelData
            readonly property HyprlandMonitor monitor: Hyprland.monitorFor(modelData)

            property bool revealed: false
            property bool shouldShow: root.pinned || root.forceShow || revealed
                || modules.item?.keepOpen === true

            function peek(): void {
                revealed = true
                peekTimer.restart()
            }

            Component.onCompleted: peek()

            Connections {
                target: mon.monitor
                function onActiveWorkspaceChanged() { mon.peek() }
            }

            Timer {
                id: peekTimer
                interval: root.peekMs
                onTriggered: {
                    if (!barHover.hovered)
                        mon.revealed = false
                }
            }

            // Always-on hot zone so the bar can be pulled up on an empty desktop
            PanelWindow {
                screen: mon.modelData
                anchors { bottom: true; left: !root.rightSide; right: root.rightSide }
                implicitWidth: 80 * root.sizeMultiplier
                implicitHeight: 1
                margins { bottom: 0; left: root.edgeMargin; right: root.edgeMargin }
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore

                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: root.rightSide ? "qs-right-trigger" : "qs-left-trigger"
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: mon.peek()
                }
            }

            // Floating bar
            PanelWindow {
                id: bar
                screen: mon.modelData
                anchors { bottom: true; left: !root.rightSide; right: root.rightSide }
                implicitWidth: pill.implicitWidth
                implicitHeight: pill.implicitHeight + 4 * root.sizeMultiplier
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore
                mask: Region { item: pill }

                margins {
                    left: root.edgeMargin
                    right: root.edgeMargin
                    bottom: mon.shouldShow ? root.edgeMargin : -bar.implicitHeight
                }

                Behavior on margins.bottom {
                    NumberAnimation {
                        duration: root.slideMs
                        easing.type: Easing.OutCubic
                    }
                }

                WlrLayershell.layer: WlrLayer.Top
                WlrLayershell.namespace: root.rightSide ? "qs-right-bar" : "qs-left-bar"
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

                Item {
                    anchors.fill: parent

                    HoverHandler {
                        id: barHover
                        onHoveredChanged: {
                            peekTimer.stop()
                            mon.revealed = hovered
                        }
                    }

                    Rectangle {
                        id: pill
                        anchors.centerIn: parent
                        implicitWidth: modules.implicitWidth
                        implicitHeight: root.barHeight - 8 * root.sizeMultiplier
                        radius: 6 * root.sizeMultiplier
                        color: root.isleBg
                        border.color: "#313244"

                        Loader {
                            id: modules
                            anchors.centerIn: parent
                            sourceComponent: root.content
                        }
                    }
                }
            }
        }
    }
}
