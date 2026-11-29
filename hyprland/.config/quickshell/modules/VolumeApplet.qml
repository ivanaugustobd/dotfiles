import QtQuick
import QtQuick.Controls.Basic
import Quickshell
import Quickshell.Services.Pipewire

import qs
import qs.modules.shared

Rectangle {
    id: root

    required property real sizeMultiplier
    readonly property bool menuOpen: menu.visible
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNodeAudio audio: sink?.ready ? sink.audio : null
    readonly property int percent: Math.round((audio?.volume ?? 0) * 100)
    readonly property string icon: {
        if (!audio || audio.muted || percent === 0)
            return "\uF026"
        if (percent < 34)
            return "\uF027"
        return "\uF028"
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

    Text {
        anchors.centerIn: parent
        text: root.icon
        color: pointer.containsMouse || root.menuOpen ? Theme.menuSelectionText : Theme.mutedText
        font.family: "Symbols Nerd Font"
        font.pixelSize: 16 * root.sizeMultiplier
    }

    Text {
        anchors { right: parent.right; bottom: parent.bottom }
        visible: root.audio?.muted ?? false
        text: "\uF00D"
        color: pointer.containsMouse || root.menuOpen ? Theme.menuSelectionText : Theme.mutedText
        font.family: "Symbols Nerd Font"
        font.pixelSize: 8 * root.sizeMultiplier
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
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
        text: !root.audio ? "No audio output" : root.audio.muted ? "Output muted" : root.percent + "%"
    }

    Accessible.role: Accessible.Button
    Accessible.name: "Audio controls"
    Accessible.onPressAction: menu.toggleMenu()

    SlidingPopup {
        id: menu
        anchor.item: root
        anchor.edges: Edges.Top | Edges.Right
        anchor.gravity: Edges.Top | Edges.Left
        implicitWidth: 240 * root.sizeMultiplier
        implicitHeight: commands.implicitHeight

        CommandMenu {
            id: commands
            anchors.fill: parent
            title: "Audio"
            surfaceColor: Theme.widgetPopupSurface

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

                HoverHandler {
                    cursorShape: Qt.PointingHandCursor
                }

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

            Row {
                width: commands.availableWidth
                spacing: 8

                DialogueAction {
                    width: (parent.width - parent.spacing) / 2
                    enabled: root.audio !== null
                    text: root.audio?.muted ? "Unmute" : "Mute"
                    onClicked: root.audio.muted = !root.audio.muted
                }

                DialogueAction {
                    width: (parent.width - parent.spacing) / 2
                    text: "Sound settings"
                    onClicked: {
                        menu.closeMenu()
                        Quickshell.execDetached(["pavucontrol"])
                    }
                }
            }
        }
    }
}
