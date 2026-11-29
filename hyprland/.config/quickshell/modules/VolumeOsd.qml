import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Wayland

import qs.modules.shared

Scope {
    id: root

    required property int bottomMargin
    readonly property ShellScreen screen: osd.screen
    readonly property int occupiedHeight: osd.visible ? osd.implicitHeight : 0

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property PwNodeAudio outputAudio: sink?.ready ? sink.audio : null
    readonly property PwNodeAudio inputAudio: source?.ready ? source.audio : null
    property bool showingInput: false
    readonly property PwNodeAudio audio: showingInput ? inputAudio : outputAudio

    function show(input: bool): void {
        if (!(input ? inputAudio : outputAudio))
            return;

        showingInput = input;
        osd.screen = Quickshell.screens.find(screen => screen.name === Hyprland.focusedMonitor?.name)
            ?? Quickshell.screens[0] ?? null;
        hideTimer.restart();
    }

    PwObjectTracker {
        objects: [root.sink, root.source].filter(node => node !== null)
    }

    Connections {
        target: root.outputAudio

        function onVolumeChanged(): void { root.show(false); }
        function onMutedChanged(): void { root.show(false); }
    }

    Connections {
        target: root.inputAudio

        function onVolumeChanged(): void { root.show(true); }
        function onMutedChanged(): void { root.show(true); }
    }

    IpcHandler {
        target: "volume"
        function reveal(): void { root.show(false); }
    }

    IpcHandler {
        target: "input-volume"
        function reveal(): void { root.show(true); }
    }

    Timer {
        id: hideTimer
        interval: 5000
    }

    PanelWindow {
        id: osd

        visible: hideTimer.running && root.audio !== null
        anchors { bottom: true; right: true }
        margins { bottom: root.bottomMargin; right: 5 }
        implicitWidth: 260
        implicitHeight: frame.implicitHeight
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        mask: Region {}

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-volume-osd"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        CommandMenu {
            id: frame
            anchors.fill: parent
            title: root.showingInput ? "Input volume" : "Output volume"
            padding: 8
            headingSpacing: padding

            RowLayout {
                width: frame.availableWidth
                spacing: frame.padding

                CommandMeter {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 12
                    fraction: root.audio?.volume ?? 0
                    enabled: root.audio !== null && !root.audio.muted
                }

                CommandText {
                    text: root.audio?.muted ? "Muted" : Math.round((root.audio?.volume ?? 0) * 100) + "%"
                }
            }
        }
    }
}
