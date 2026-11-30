import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

PanelWindow {
    id: root

    default property alias contents: slideContent.data
    property bool requestedOpen
    property bool waitingForFrame
    property real reveal

    required property Item anchorItem
    readonly property var barWindow: anchorItem.QsWindow.window
    // Track the grid and frame positions as the bar gets its Wayland geometry.
    readonly property point anchorCorner: {
        let x = anchorItem.width
        let y = 0
        for (let item = anchorItem; item && item !== barWindow?.contentItem; item = item.parent) {
            x += item.x
            y += item.y
        }
        return Qt.point(x, y)
    }

    visible: false
    screen: barWindow?.screen ?? null
    anchors { bottom: true; right: true }
    margins.bottom: barWindow
        ? Math.max(0, barWindow.margins.bottom + barWindow.height - anchorCorner.y) : 0
    margins.right: barWindow
        ? Math.max(0, barWindow.margins.right + barWindow.width - anchorCorner.x) : 0
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell-bar-popup"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    color: "transparent"

    function toggleMenu(): void {
        if (requestedOpen) {
            closeMenu()
            return
        }

        openMenu()
    }

    function openMenu(): void {
        if (requestedOpen)
            return

        requestedOpen = true
        if (visible) {
            slideTo(1)
        } else {
            waitingForFrame = true
            visible = true
        }
    }

    function closeMenu(): void {
        if (!requestedOpen)
            return

        requestedOpen = false
        if (waitingForFrame)
            visible = false
        else
            slideTo(0)
    }

    function slideTo(targetReveal: real): void {
        slide.stop()
        slide.from = reveal
        slide.to = targetReveal
        slide.start()
    }

    onVisibleChanged: {
        if (!visible) {
            requestedOpen = false
            waitingForFrame = false
            slide.stop()
            reveal = 0
        }
    }

    data: [
        HyprlandFocusGrab {
            // Keep the bar interactive while the popup owns keyboard focus.
            windows: [root, root.barWindow]
            active: root.visible && root.requestedOpen && !root.waitingForFrame
            onCleared: root.closeMenu()
        },
        VerticalSlide {
            id: slide
            target: root
            property: "reveal"
            onFinished: {
                if (!root.requestedOpen)
                    root.visible = false
            }
        },
        Item {
            id: viewport
            anchors.fill: parent
            clip: true
            focus: true

            Shortcut {
                sequence: "Escape"
                enabled: root.visible && root.requestedOpen
                autoRepeat: false
                onActivated: root.closeMenu()
            }

            Connections {
                target: viewport.Window.window
                enabled: root.waitingForFrame

                function onFrameSwapped(): void {
                    if (!root.waitingForFrame)
                        return

                    // Leave the content clipped until the popup has queued its first frame.
                    root.waitingForFrame = false
                    root.slideTo(1)
                }
            }

            Item {
                id: slideContent
                width: viewport.width
                height: viewport.height
                y: height * (1 - root.reveal)
            }
        }
    ]
}
