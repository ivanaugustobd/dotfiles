import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Wayland

import qs
import qs.modules.shared

Scope {
    id: root

    required property int bottomMargin
    readonly property ShellScreen screen: osd.screen
    readonly property int occupiedHeight: osd.visible ? osd.implicitHeight : 0

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNodeAudio audio: sink?.ready ? sink.audio : null

    function show(): void {
        if (!audio)
            return;

        osd.screen = Quickshell.screens.find(screen => screen.name === Hyprland.focusedMonitor?.name)
            ?? Quickshell.screens[0] ?? null;
        hideTimer.restart();
    }

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    Connections {
        target: root.audio

        function onVolumeChanged(): void { root.show(); }
        function onMutedChanged(): void { root.show(); }
    }

    IpcHandler {
        target: "volume"
        function reveal(): void { root.show(); }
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
            title: "Output volume"

            CommandText {
                width: frame.availableWidth
                height: Theme.menuRowHeight
                leftPadding: 8
                text: root.audio?.muted ? "Muted" : Math.round((root.audio?.volume ?? 0) * 100) + "%"
            }

            CommandMeter {
                x: 8
                width: frame.availableWidth - 16
                height: 12
                fraction: root.audio?.volume ?? 0
                enabled: root.audio !== null && !root.audio.muted
            }

            Item { height: 8 }
        }
    }
}
