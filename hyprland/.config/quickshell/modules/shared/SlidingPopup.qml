import QtQuick
import Quickshell

PopupWindow {
    id: root

    default property alias contents: slideContent.data
    property bool requestedOpen: false
    property bool waitingForFrame: false
    property real reveal: 0

    visible: false
    grabFocus: true
    color: "transparent"

    function toggleMenu(): void {
        if (requestedOpen) {
            closeMenu()
            return
        }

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
        Shortcut {
            sequence: "Escape"
            onActivated: root.closeMenu()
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
