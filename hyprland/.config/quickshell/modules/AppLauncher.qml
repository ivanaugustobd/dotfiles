import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

import qs
import qs.modules.shared

PanelWindow {
    id: root

    required property string terminal
    readonly property var focusedMonitor: Hyprland.focusedMonitor
    readonly property var focusedWorkspace: focusedMonitor?.activeWorkspace ?? null
    readonly property var emptyWorkspace: focusedWorkspace && focusedWorkspace.toplevels.values.length === 0
        ? focusedWorkspace : null

    Component.onCompleted: Qt.callLater(root.syncEmptyWorkspacePeek)
    onEmptyWorkspaceChanged: Qt.callLater(root.syncEmptyWorkspacePeek)
    readonly property var matches: {
        const query = search.text.trim().toLocaleLowerCase();
        const words = query.split(/\s+/);
        return DesktopEntries.applications.values.filter(app => {
            const fields = [app.name, app.genericName, app.id, ...app.keywords];
            const text = fields.join(" ").toLocaleLowerCase();
            return words.every(word => text.includes(word));
        }).sort((a, b) => {
            const aStarts = a.name.toLocaleLowerCase().startsWith(query);
            const bStarts = b.name.toLocaleLowerCase().startsWith(query);
            return Number(bStarts) - Number(aStarts) || a.name.localeCompare(b.name);
        });
    }

    visible: launcherPop.presented
    implicitWidth: 280
    implicitHeight: stack.implicitHeight
    color: "transparent"
    mask: Region {
        Region { item: weatherDate }
        Region { item: menu }
    }
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        left: true
    }

    margins {
        top: Theme.screenEdgeGap
        left: Theme.screenEdgeGap
    }

    WlrLayershell.namespace: "quickshell-app-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    function launch(index: int): void {
        const app = root.matches[index];
        if (!app)
            return;

        launcherPop.opened = false;
        if (app.runInTerminal) {
            Quickshell.execDetached({
                command: [root.terminal, ...app.command],
                workingDirectory: app.workingDirectory
            });
        } else {
            app.execute();
        }
    }

    function openOnFocusedMonitor(): void {
        root.screen = Quickshell.screens.find(screen => screen.name === root.focusedMonitor?.name)
            ?? Quickshell.screens[0] ?? null;
        search.clear();
        results.currentIndex = root.matches.length ? 0 : -1;
        results.positionViewAtBeginning();
        launcherPop.opened = true;
        search.forceActiveFocus();
    }

    function syncEmptyWorkspacePeek(): void {
        if (!root.emptyWorkspace) {
            if (emptyWorkspacePeek.running)
                launcherPop.opened = false;
            return;
        }

        if (!launcherPop.opened || emptyWorkspacePeek.running) {
            root.openOnFocusedMonitor();
            emptyWorkspacePeek.restart();
        }
    }

    Timer {
        id: emptyWorkspacePeek
        interval: Theme.standardTimeoutMs
        onTriggered: launcherPop.opened = false
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void {
            if (launcherPop.opened)
                launcherPop.opened = false;
            else
                root.openOnFocusedMonitor();
        }
    }

    HyprlandFocusGrab {
        windows: [root]
        active: launcherPop.opened
        onCleared: launcherPop.opened = false
    }

    Shortcut {
        sequence: "Escape"
        enabled: launcherPop.opened
        autoRepeat: false
        onActivated: launcherPop.opened = false
    }

    PopTransition {
        id: launcherPop
        onOpenedChanged: {
            if (!opened)
                emptyWorkspacePeek.stop();
        }
        anchors.fill: parent

        Column {
            id: stack
            width: parent.width
            spacing: Theme.screenEdgeGap

            WeatherDate {
                id: weatherDate
            }

            CommandMenu {
                id: menu
                width: stack.width
                title: "Apps"
                font.family: Theme.launcherFont

                TextInput {
                    id: search
                    width: parent.width
                    height: Theme.menuRowHeight
                    leftPadding: 8
                    rightPadding: 8
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    color: Theme.menuText
                    font.family: Theme.launcherFont
                    font.pixelSize: 18
                    font.capitalization: Font.AllUppercase
                    Accessible.name: "Search apps"

                    CommandText {
                        anchors.fill: parent
                        leftPadding: search.leftPadding
                        visible: search.text.length === 0 && !search.inputMethodComposing
                        font: search.font
                        text: "Type to search.."
                        color: Theme.mutedText
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 1
                        color: Theme.menuBorder
                    }

                    onTextChanged: {
                        results.currentIndex = root.matches.length ? 0 : -1;
                        results.positionViewAtBeginning();
                    }
                    onAccepted: root.launch(results.currentIndex)

                    Keys.onUpPressed: results.moveSelection(-1)
                    Keys.onDownPressed: results.moveSelection(1)
                }

                ListView {
                    id: results
                    width: parent.width
                    height: Math.max(1, Math.min(count, 7)) * Theme.menuRowHeight
                    clip: true
                    model: root.matches
                    boundsBehavior: Flickable.StopAtBounds

                    function moveSelection(direction: int): void {
                        if (count <= 1)
                            return;

                        const next = currentIndex + direction;
                        if (next < 0) {
                            currentIndex = count - 1;
                            positionViewAtEnd();
                        } else if (next >= count) {
                            currentIndex = 0;
                            positionViewAtBeginning();
                        } else {
                            currentIndex = next;
                        }
                    }

                    CommandText {
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        visible: results.count === 0
                        font: search.font
                        text: "NO MATCHES"
                        color: Theme.mutedText
                    }

                    delegate: CommandRow {
                        required property DesktopEntry modelData
                        required property int index

                        width: ListView.view.width
                        text: modelData.name
                        font.family: Theme.launcherFont
                        font.pixelSize: 20
                        font.weight: Font.Normal
                        iconSource: Quickshell.iconPath(modelData.icon, "application-x-executable")
                        selected: ListView.isCurrentItem
                        focusPolicy: Qt.NoFocus
                        hoverEnabled: false
                        onClicked: root.launch(index)
                    }
                }
            }
        }
    }
}
