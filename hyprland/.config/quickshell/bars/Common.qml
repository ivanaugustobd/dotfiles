pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import qs
import qs.modules.shared

Item {
    id: root

    required property ShellScreen screen
    enum Alignment { Start, Center, End }

    required property int screenEdge
    property int alignment: Common.Center
    required property string layerNamespace
    property bool pinned
    property bool forceShow
    property bool keepOpen
    property bool peekOnWorkspaceSwitch
    property int horizontalContentPadding
    property alias content: contents.data

    readonly property real sizeMultiplier: 1.25
    readonly property int peekMs: 2000
    readonly property int edgeMargin: 4 * sizeMultiplier
    readonly property var horizontalAlignment: ({
        [Common.Start]: { left: true },
        [Common.Center]: {},
        [Common.End]: { right: true }
    })
    readonly property var verticalAlignment: ({
        [Common.Start]: { top: true },
        [Common.Center]: {},
        [Common.End]: { bottom: true }
    })
    readonly property var edgePlacement: ({
        [Edges.Top]: { side: "top", horizontal: true, alignments: horizontalAlignment },
        [Edges.Bottom]: { side: "bottom", horizontal: true, alignments: horizontalAlignment },
        [Edges.Left]: { side: "left", horizontal: false, alignments: verticalAlignment },
        [Edges.Right]: { side: "right", horizontal: false, alignments: verticalAlignment }
    }[screenEdge])
    readonly property var panelAnchors: Object.assign(
        { [edgePlacement.side]: true }, edgePlacement.alignments[alignment])
    readonly property bool horizontal: edgePlacement.horizontal
    readonly property int maximumBottomClearance: screenEdge === Edges.Bottom
        ? edgeMargin + bar.implicitHeight : 0
    readonly property int bottomClearance: screenEdge === Edges.Bottom
        ? Math.max(0, slideMargin + bar.implicitHeight) : 0

    property real slideMargin: shouldShow ? edgeMargin : -(horizontal ? bar.implicitHeight : bar.implicitWidth)
    Behavior on slideMargin { VerticalSlide {} }
    readonly property var activeWorkspace: Hyprland.monitorFor(screen)?.activeWorkspace ?? null
    readonly property var emptyWorkspace: activeWorkspace && activeWorkspace.toplevels.values.length === 0
        ? activeWorkspace : null

    property bool revealed
    readonly property bool shouldShow: pinned || forceShow || keepOpen || revealed || emptyWorkspacePeek.running

    function peek(): void {
        if (revealed && !peekTimer.running)
            return

        revealed = true
        peekTimer.restart()
    }

    function revealUntilHoverLeaves(): void {
        peekTimer.stop()
        revealed = true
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

    // Always-on hover trigger along the selected screen edge
    EdgeWindow {
        screen: root.screen
        panelAnchors: root.panelAnchors
        edgeSide: root.edgePlacement.side
        edgeMargin: root.edgeMargin
        screenEdgeMargin: 0
        implicitWidth: root.horizontal ? bar.implicitWidth : 1
        implicitHeight: root.horizontal ? 1 : bar.implicitHeight

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: root.layerNamespace + "-trigger"

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: root.peek()
        }
    }

    // Floating bar
    EdgeWindow {
        id: bar
        screen: root.screen
        panelAnchors: root.panelAnchors
        edgeSide: root.edgePlacement.side
        edgeMargin: root.edgeMargin
        screenEdgeMargin: root.slideMargin
        implicitWidth: pill.implicitWidth + (root.horizontal ? 0 : 4 * root.sizeMultiplier)
        implicitHeight: pill.implicitHeight + (root.horizontal ? 4 * root.sizeMultiplier : 0)
        mask: Region { item: pill }

        WlrLayershell.namespace: root.layerNamespace + "-bar"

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
                radius: 3
                gradient: Gradient {
                    GradientStop { position: 0; color: Theme.barGradientTop }
                    GradientStop { position: 0.25; color: Theme.barGradientTop }
                    GradientStop { position: 1; color: Theme.barGradientBottom }
                }
                border.color: Theme.barFrame
                border.width: 1
                implicitWidth: contents.implicitWidth + 2 * border.width
                    + 2 * root.horizontalContentPadding
                implicitHeight: contents.implicitHeight + 2 * border.width

                Grid {
                    id: contents
                    rows: root.horizontal ? 1 : -1
                    columns: root.horizontal ? -1 : 1
                    anchors { left: parent.left; top: parent.top }
                    anchors.leftMargin: pill.border.width + root.horizontalContentPadding
                    anchors.topMargin: pill.border.width
                }
            }
        }
    }
}
