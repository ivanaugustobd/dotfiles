import Quickshell

PanelWindow {
    id: edgeWindow
    required property var panelAnchors
    required property string edgeSide
    required property int edgeMargin
    required property real screenEdgeMargin
    readonly property var edgeMargins: ({
        top: edgeWindow.edgeMargin,
        bottom: edgeWindow.edgeMargin,
        left: edgeWindow.edgeMargin,
        right: edgeWindow.edgeMargin,
        [edgeWindow.edgeSide]: screenEdgeMargin
    })

    anchors: edgeWindow.panelAnchors
    margins {
        top: edgeWindow.edgeMargins.top
        bottom: edgeWindow.edgeMargins.bottom
        left: edgeWindow.edgeMargins.left
        right: edgeWindow.edgeMargins.right
    }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
}
