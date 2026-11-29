import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import qs.modules.shared

Item {
    id: root

    required property ShellScreen screen
    required property int edge
    required property string layerNamespace
    property bool pinned: false
    property bool forceShow: false
    property bool keepOpen: false
    property bool peekOnWorkspaceSwitch: false
    property alias content: contents.data

    readonly property real sizeMultiplier: 1.25
    readonly property int peekMs: 2000
    readonly property int slideMs: 300
    readonly property int edgeMargin: 4 * sizeMultiplier
    readonly property int bottomClearance: Math.max(0, bar.margins.bottom + bar.implicitHeight)
    readonly property var activeWorkspace: Hyprland.monitorFor(screen)?.activeWorkspace ?? null
    readonly property var emptyWorkspace: activeWorkspace && activeWorkspace.toplevels.values.length === 0
        ? activeWorkspace : null

    property bool revealed: false
    readonly property bool shouldShow: pinned || forceShow || keepOpen || revealed || emptyWorkspacePeek.running

    function peek(): void {
        revealed = true
        peekTimer.restart()
    }

    Component.onCompleted: peek()

    onActiveWorkspaceChanged: {
        if (peekOnWorkspaceSwitch && activeWorkspace)
            peek()
    }

    onEmptyWorkspaceChanged: {
        if (emptyWorkspace)
            emptyWorkspacePeek.restart()
        else
            emptyWorkspacePeek.stop()
    }

    Timer {
        id: emptyWorkspacePeek
        interval: 10000
    }

    Timer {
        id: peekTimer
        interval: root.peekMs
        onTriggered: {
            if (!barHover.hovered)
                root.revealed = false
        }
    }

    // Always-on hot zone so the bar can be pulled up on an empty desktop
    PanelWindow {
        screen: root.screen
        anchors { bottom: true; left: root.edge === Edges.Left; right: root.edge === Edges.Right }
        implicitWidth: bar.implicitWidth
        implicitHeight: 1
        margins { bottom: 0; left: root.edgeMargin; right: root.edgeMargin }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: root.layerNamespace + "-trigger"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: root.peek()
        }
    }

    // Floating bar
    PanelWindow {
        id: bar
        screen: root.screen
        anchors { bottom: true; left: root.edge === Edges.Left; right: root.edge === Edges.Right }
        implicitWidth: pill.implicitWidth
        implicitHeight: pill.implicitHeight + 4 * root.sizeMultiplier
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        mask: Region { item: pill }

        margins {
            left: root.edgeMargin
            right: root.edgeMargin
            bottom: root.shouldShow ? root.edgeMargin : -bar.implicitHeight
        }

        Behavior on margins.bottom {
            NumberAnimation {
                duration: root.slideMs
                easing.type: Easing.OutCubic
            }
        }

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: root.layerNamespace + "-bar"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Item {
            anchors.fill: parent

            HoverHandler {
                id: barHover
                onHoveredChanged: {
                    peekTimer.stop()
                    root.revealed = hovered
                }
            }

            CommandFrame {
                id: pill
                anchors.centerIn: parent
                implicitWidth: contents.implicitWidth + leadingInset + trailingInset
                implicitHeight: contents.implicitHeight + leadingInset + trailingInset

                Row {
                    id: contents
                    anchors { left: parent.left; top: parent.top }
                    anchors.leftMargin: pill.leadingInset
                    anchors.topMargin: pill.leadingInset
                    spacing: 4 * root.sizeMultiplier
                }
            }
        }
    }
}
