pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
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
    required property string title
    required property string emblem
    property bool pinned
    property bool forceShow
    property bool keepOpen
    property real statusLevel: 0
    property alias content: contents.data

    readonly property real sizeMultiplier: 1.25
    readonly property int peekMs: 2000
    readonly property int edgeMargin: Theme.screenEdgeGap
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

    Component.onCompleted: {
        if (emptyWorkspace)
            emptyWorkspacePeek.restart()
    }

    onEmptyWorkspaceChanged: {
        if (emptyWorkspace)
            emptyWorkspacePeek.restart()
        else
            emptyWorkspacePeek.stop()
    }

    Timer {
        id: emptyWorkspacePeek
        interval: Theme.standardTimeoutMs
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
        implicitWidth: frame.implicitWidth
        implicitHeight: frame.implicitHeight
        mask: Region { item: frame }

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

            Item {
                id: frame
                anchors.centerIn: parent

                readonly property int inset: 4
                readonly property bool highlighted: barHover.hovered || root.keepOpen
                implicitWidth: Math.ceil(Math.max(header.implicitWidth, contents.implicitWidth)) + 2 * inset
                implicitHeight: header.height + statusRail.height + contents.implicitHeight + 2 * inset

                Rectangle {
                    anchors.fill: parent
                    color: Theme.barFrameShadow
                    border.width: 2
                    border.color: frame.highlighted ? Theme.barActiveFrame : Theme.barFrame
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 2
                    border.width: 1
                    border.color: frame.highlighted ? Theme.menuSelectionEdge : Theme.barFrameInset
                    gradient: Gradient {
                        GradientStop { position: 0; color: Theme.barGradientTop }
                        GradientStop { position: 0.5; color: Theme.barGradientTop }
                        GradientStop { position: 1; color: Theme.barGradientBottom }
                    }
                }

                Item {
                    id: header
                    readonly property int titlePadding: 5
                    readonly property int minimumEmblemWidth: 40
                    implicitWidth: titleMetrics.advanceWidth + 2 * titlePadding + minimumEmblemWidth
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                        margins: frame.inset
                    }
                    height: 22

                    TextMetrics {
                        id: titleMetrics
                        font: caption.font
                        text: root.title
                    }

                    CommandText {
                        id: caption
                        anchors {
                            left: parent.left
                            leftMargin: header.titlePadding
                            right: emblemFrame.left
                            rightMargin: header.titlePadding
                            verticalCenter: parent.verticalCenter
                        }
                        text: root.title
                        font.pixelSize: 16
                        style: Text.Raised
                        styleColor: Theme.barFrameShadow
                    }

                    Shape {
                        id: emblemFrame
                        anchors.right: parent.right
                        width: Math.max(header.minimumEmblemWidth, Math.min(110, Math.round(header.width * 0.3),
                            header.width - titleMetrics.advanceWidth - 2 * header.titlePadding))
                        height: header.height
                        preferredRendererType: Shape.CurveRenderer

                        ShapePath {
                            strokeColor: frame.highlighted ? Theme.menuSelectionEdge : Theme.barFrameInset
                            strokeWidth: 1
                            fillGradient: LinearGradient {
                                x2: emblemFrame.width
                                y2: 0
                                GradientStop { position: 0; color: Theme.barFrameShadow }
                                GradientStop { position: 1; color: Theme.barGradientBottom }
                            }
                            startX: 1; startY: 1
                            PathLine { x: emblemFrame.width - 1; y: 1 }
                            PathLine { x: emblemFrame.width - 1; y: emblemFrame.height - 1 }
                            PathLine { x: 11; y: emblemFrame.height - 1 }
                            PathLine { x: 1; y: 1 }
                        }

                        Text {
                            anchors.centerIn: parent
                            anchors.horizontalCenterOffset: 3
                            text: root.emblem
                            color: frame.highlighted ? Theme.menuSelectionText : Theme.barIcon
                            font.family: "Symbols Nerd Font"
                            font.pixelSize: 15
                        }
                    }
                }

                Rectangle {
                    id: statusRail
                    anchors.top: header.bottom
                    anchors.left: header.left
                    width: Math.round(header.width * 0.78)
                    height: 5
                    color: Theme.barFrameShadow

                    Item {
                        clip: true
                        width: Math.round((statusRail.width - 1) * root.statusLevel)
                        height: statusRail.height - 1

                        Row {
                            width: statusRail.width - 1
                            height: parent.height
                            spacing: 1

                            Repeater {
                                model: [
                                    [Theme.meterLow, Theme.meterWarm],
                                    [Theme.meterWarm, Theme.meterMid],
                                    [Theme.meterMid, Theme.meterCool],
                                    [Theme.meterCool, Theme.meterFull]
                                ]

                                Rectangle {
                                    required property var modelData
                                    width: (parent.width - 3 * parent.spacing) / 4
                                    height: parent.height
                                    gradient: Gradient {
                                        orientation: Gradient.Horizontal
                                        GradientStop { position: 0; color: modelData[0] }
                                        GradientStop { position: 1; color: modelData[1] }
                                    }
                                }
                            }
                        }
                    }
                }

                Grid {
                    id: contents
                    rows: root.horizontal ? 1 : -1
                    columns: root.horizontal ? -1 : 1
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: statusRail.bottom
                }
            }
        }
    }
}
