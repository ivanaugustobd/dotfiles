import QtQuick
import QtQuick.Controls.Basic
import Quickshell.Services.Pipewire

import qs
import qs.modules.shared

Column {
    id: controls

    required property bool input
    required property PwNode node
    property real actionTopPadding: 0
    signal settingsRequested()
    readonly property PwNodeAudio audio: node?.ready ? node.audio : null
    readonly property string direction: input ? "Input" : "Output"
    readonly property int percent: Math.round((audio?.volume ?? 0) * 100)
    readonly property var devices: Pipewire.nodes.values.filter(candidate =>
        candidate.isSink === !input && !candidate.isStream && candidate.audio
    ).map(candidate => ({
        node: candidate,
        label: candidate.description || candidate.nickname || candidate.name
    }))

    CommandSlider {
        x: 8
        width: parent.width - 16
        enabled: controls.audio !== null
        to: 100
        stepSize: 1
        value: controls.percent
        onMoved: {
            if (controls.audio)
                controls.audio.volume = value / 100
        }
        Accessible.name: controls.direction + " volume"
    }

    Row {
        width: parent.width
        spacing: 8

        CommandText {
            id: deviceLabel
            height: picker.height
            leftPadding: 8
            text: "Device"
        }

        ComboBox {
            id: picker
            width: parent.width - deviceLabel.width - parent.spacing
            height: Theme.menuRowHeight + 4
            palette.dark: Theme.menuText
            enabled: count > 0
            model: controls.devices
            textRole: "label"
            currentIndex: controls.devices.findIndex(device => device.node === controls.node)
            onActivated: index => {
                const device = controls.devices[index]
                if (!device)
                    return

                if (controls.input)
                    Pipewire.preferredDefaultAudioSource = device.node
                else
                    Pipewire.preferredDefaultAudioSink = device.node
            }
            Accessible.name: controls.direction + " device"

            popup.padding: 5
            popup.background: CommandFrame {
                inset: true
                color: Theme.menuSurface
                border.color: Theme.menuBorder
            }

            background: Rectangle {
                color: picker.down ? Theme.menuSelection : Theme.menuSurface
                border.color: picker.visualFocus ? Theme.focusRing : Theme.menuBorder
                border.width: 1
            }

            HoverHandler {
                cursorShape: Qt.PointingHandCursor
            }

            contentItem: CommandText {
                leftPadding: 8
                rightPadding: picker.indicator ? picker.indicator.width + 8 : 8
                text: picker.displayText || "No device"
            }

            delegate: CommandRow {
                required property var modelData
                required property int index

                width: ListView.view.width
                text: modelData.label
                statusText: index === picker.currentIndex ? "Active" : ""
                selected: picker.highlightedIndex === index
            }
        }
    }

    Row {
        width: parent.width
        spacing: 8
        topPadding: controls.actionTopPadding

        DialogueAction {
            width: (parent.width - parent.spacing) / 2
            framed: false
            enabled: controls.audio !== null
            text: controls.audio?.muted ? "Unmute" : "Mute"
            Accessible.name: text + " " + controls.direction.toLowerCase()
            onClicked: {
                if (controls.audio)
                    controls.audio.muted = !controls.audio.muted
            }
        }

        DialogueAction {
            width: (parent.width - parent.spacing) / 2
            framed: false
            text: "Settings"
            onClicked: controls.settingsRequested()
        }
    }
}
