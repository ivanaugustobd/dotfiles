import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

import qs
import qs.modules.shared

Rectangle {
    id: root

    required property real sizeMultiplier
    required property bool input
    signal pointerEntered()
    readonly property bool popupRequested: menu.requestedOpen

    function openPopup(): void { menu.openMenu() }
    function hidePopup(): void { menu.visible = false }

    readonly property bool menuOpen: menu.visible
    readonly property string direction: input ? "Input" : "Output"
    readonly property PwNode node: input ? Pipewire.defaultAudioSource : Pipewire.defaultAudioSink
    readonly property PwNodeAudio audio: node?.ready ? node.audio : null
    readonly property int percent: Math.round((audio?.volume ?? 0) * 100)
    readonly property string icon: {
        if (input)
            return "\uF130"

        const properties = node?.properties ?? {}
        const deviceLabel = [node?.description, node?.nickname,
            properties["device.form-factor"], properties["device.icon-name"]].join(" ")
        if (/headphones?|headsets?|earbuds?|earphones?|\bbuds?\d*\b|airpods/i.test(deviceLabel))
            return "\uF025"
        if (!/speakers?/i.test(deviceLabel)
            && (properties["device.api"] === "bluez5" || node?.name.startsWith("bluez_output.")))
            return "\uF293"

        if (!audio || audio.muted || percent === 0)
            return "\uF026"
        if (percent < 34)
            return "\uF027"
        return "\uF028"
    }

    implicitWidth: Math.max(value.implicitWidth, valueMetrics.advanceWidth)
        + implicitHeight + Math.round(4 * sizeMultiplier)
    implicitHeight: 22 * sizeMultiplier
    color: pointer.containsMouse || menuOpen ? Theme.hudSurface : "transparent"

    PwObjectTracker {
        objects: root.node ? [root.node] : []
    }

    Text {
        id: icon
        x: (root.height - width) / 2
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        color: pointer.containsMouse || root.menuOpen ? Theme.menuSelectionText : Theme.barIcon
        font.family: "Symbols Nerd Font"
        font.pixelSize: 16 * root.sizeMultiplier
    }

    Text {
        anchors { left: icon.horizontalCenter; bottom: icon.bottom }
        visible: root.audio?.muted ?? false
        text: "\uF00D"
        color: pointer.containsMouse || root.menuOpen ? Theme.menuSelectionText : Theme.urgent
        font.family: "Symbols Nerd Font"
        font.pixelSize: 8 * root.sizeMultiplier
    }

    CommandText {
        id: value
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        anchors.rightMargin: Math.round(4 * root.sizeMultiplier)
        text: root.audio ? root.percent + "%" : "—"
        color: root.audio?.muted ? Theme.barInactiveText : Theme.menuText
        font.family: Theme.readoutFont
        font.pixelSize: 16
    }

    TextMetrics {
        id: valueMetrics
        font: value.font
        text: "000%"
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        onEntered: root.pointerEntered()
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton)
                menu.toggleMenu()
            else if (root.audio)
                root.audio.muted = !root.audio.muted
        }
        onWheel: wheel => {
            if (!root.audio || wheel.angleDelta.y === 0) {
                wheel.accepted = false
                return
            }

            const step = Math.sign(wheel.angleDelta.y) * 0.05
            const limit = step > 0 ? Math.max(1, root.audio.volume) : root.audio.volume
            root.audio.volume = Math.max(0, Math.min(limit, root.audio.volume + step))
        }
    }

    CommandTooltip {
        target: root
        hovering: pointer.containsMouse && !pointer.pressed && !root.menuOpen
        text: !root.audio ? "No audio " + root.direction.toLowerCase()
            : root.direction + (root.audio.muted ? " muted" : " · " + root.percent + "%")
    }

    Accessible.role: Accessible.Button
    Accessible.name: root.direction + " audio controls"
    Accessible.onPressAction: menu.toggleMenu()

    SlidingPopup {
        id: menu
        anchorItem: root
        implicitWidth: 240 * root.sizeMultiplier
        implicitHeight: commands.implicitHeight

        CommandMenu {
            id: commands
            anchors.fill: parent
            title: "Audio " + root.direction
            headingStatus: (root.audio
                ? root.percent + "%" + (root.audio.muted ? " · Muted" : "")
                : "Unavailable") + " ·"
            headingIcon: root.icon

            AudioControls {
                width: commands.availableWidth
                input: root.input
                node: root.node
                actionTopPadding: commands.bottomFrameGap
                onSettingsRequested: {
                    menu.closeMenu()
                    Quickshell.execDetached(["pavucontrol"])
                }
            }
        }
    }
}
