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
    implicitHeight: menu.implicitHeight
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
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

    IpcHandler {
        target: "launcher"
        function toggle(): void {
            if (launcherPop.opened) {
                launcherPop.opened = false;
                return;
            }

            const monitor = Hyprland.focusedMonitor;
            root.screen = Quickshell.screens.find(screen => screen.name === monitor?.name) ?? null;
            search.clear();
            results.currentIndex = root.matches.length ? 0 : -1;
            results.positionViewAtBeginning();
            launcherPop.opened = true;
            search.forceActiveFocus();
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
        anchors.fill: parent

        CommandMenu {
            id: menu
            anchors.fill: parent
            title: "Apps"

            TextInput {
                id: search
                width: parent.width
                height: Theme.menuRowHeight
                leftPadding: 8
                rightPadding: 8
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                color: Theme.menuText
                font.family: Theme.menuFont
                font.pixelSize: 14
                font.capitalization: Font.AllUppercase
                Accessible.name: "Search apps"

                CommandText {
                    anchors.fill: parent
                    leftPadding: search.leftPadding
                    visible: search.text.length === 0 && !search.inputMethodComposing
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
                    text: "NO MATCHES"
                    color: Theme.mutedText
                }

                delegate: CommandRow {
                    required property DesktopEntry modelData
                    required property int index

                    width: ListView.view.width
                    text: modelData.name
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
