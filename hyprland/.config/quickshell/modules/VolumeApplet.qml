import QtQuick
import QtQuick.Controls.Basic
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Widgets

import qs
import qs.modules.shared

Rectangle {
    id: root

    required property real sizeMultiplier
    readonly property bool menuOpen: menu.visible
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNodeAudio audio: sink?.ready ? sink.audio : null
    readonly property int percent: Math.round((audio?.volume ?? 0) * 100)
    readonly property string iconName: {
        if (!audio || audio.muted || percent === 0)
            return "audio-volume-muted"
        if (percent < 34)
            return "audio-volume-low"
        if (percent < 67)
            return "audio-volume-medium"
        return "audio-volume-high"
    }
    readonly property var outputs: Pipewire.nodes.values.filter(node =>
        node.isSink && !node.isStream && node.audio
    ).map(node => ({
        node: node,
        label: node.description || node.nickname || node.name
    }))

    implicitWidth: implicitHeight
    implicitHeight: 22 * sizeMultiplier
    color: pointer.containsMouse || menuOpen ? Theme.menuSelection : "transparent"

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    IconImage {
        anchors.centerIn: parent
        implicitSize: 16 * root.sizeMultiplier
        source: Quickshell.iconPath(root.iconName)
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton)
                menu.visible = !menu.visible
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

    Timer {
        readonly property bool hovering: pointer.containsMouse && !pointer.pressed && !root.menuOpen

        interval: 500
        onHoveringChanged: {
            if (hovering) {
                restart()
            } else {
                stop()
                tooltip.visible = false
            }
        }
        onTriggered: tooltip.visible = true
    }

    PopupWindow {
        id: tooltip
        visible: false
        grabFocus: false
        mask: Region {}
        anchor.item: root
        anchor.edges: Edges.Top | Edges.Right
        anchor.gravity: Edges.Top | Edges.Left
        implicitWidth: tooltipLabel.implicitWidth + 16
        implicitHeight: tooltipLabel.implicitHeight + 16
        color: "transparent"

        CommandMenu {
            anchors { fill: parent; bottomMargin: 6 }

            CommandText {
                id: tooltipLabel
                width: parent.width
                height: implicitHeight + 2
                horizontalAlignment: Text.AlignHCenter
                text: !root.audio ? "No audio output" : root.audio.muted ? "Output muted" : root.percent + "%"
            }
        }
    }

    Accessible.role: Accessible.Button
    Accessible.name: "Audio controls"
    Accessible.onPressAction: menu.visible = !menu.visible

    PopupWindow {
        id: menu
        visible: false
        grabFocus: true
        anchor.item: root
        anchor.edges: Edges.Top | Edges.Right
        anchor.gravity: Edges.Top | Edges.Left
        implicitWidth: 240 * root.sizeMultiplier
        implicitHeight: commands.implicitHeight
        color: "transparent"

        Shortcut {
            sequence: "Escape"
            onActivated: menu.visible = false
        }

        CommandMenu {
            id: commands
            anchors.fill: parent
            title: "Audio"

            CommandText {
                width: commands.availableWidth
                height: Theme.menuRowHeight
                leftPadding: 8
                rightPadding: 8
                text: !root.audio ? "No audio output" :
                    root.audio.muted ? "Volume · " + root.percent + "% (muted)" : "Volume · " + root.percent + "%"
            }

            CommandSlider {
                x: 8
                width: commands.availableWidth - 16
                enabled: root.audio !== null
                to: 100
                stepSize: 1
                value: root.percent
                onMoved: {
                    if (root.audio)
                        root.audio.volume = value / 100
                }
                Accessible.name: "Output volume"
            }

            CommandText {
                width: commands.availableWidth
                height: Theme.menuRowHeight
                leftPadding: 8
                text: "Output device"
            }

            ComboBox {
                id: outputPicker
                width: commands.availableWidth
                height: Theme.menuRowHeight + 4
                palette.dark: Theme.menuText
                enabled: count > 0
                model: root.outputs
                textRole: "label"
                currentIndex: root.outputs.findIndex(output => output.node === root.sink)
                onActivated: index => Pipewire.preferredDefaultAudioSink = root.outputs[index].node
                Accessible.name: "Output device"

                contentItem: CommandText {
                    leftPadding: 8
                    rightPadding: 8
                    text: outputPicker.displayText
                }

                delegate: CommandRow {
                    required property var modelData
                    required property int index

                    width: ListView.view.width
                    text: modelData.label
                    selected: outputPicker.highlightedIndex === index
                }
            }

            CommandRow {
                width: commands.availableWidth
                enabled: root.audio !== null
                text: root.audio?.muted ? "Unmute" : "Mute"
                onClicked: root.audio.muted = !root.audio.muted
            }

            CommandRow {
                width: commands.availableWidth
                text: "Sound settings"
                onClicked: {
                    menu.visible = false
                    Quickshell.execDetached(["pavucontrol"])
                }
            }
        }
    }
}
