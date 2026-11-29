import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

import qs

PanelWindow {
    id: root

    required property string terminal
    readonly property string launcherFont: "Iosevka Nerd Font Propo"
    readonly property int rowHeight: 24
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

    visible: false
    implicitWidth: 280
    implicitHeight: 8 + heading.height + search.height + results.height
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell-app-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    function launch(index: int): void {
        const app = root.matches[index];
        if (!app)
            return;

        root.visible = false;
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
            if (root.visible) {
                root.visible = false;
                return;
            }

            const monitor = Hyprland.focusedMonitor;
            root.screen = Quickshell.screens.find(screen => screen.name === monitor?.name) ?? null;
            search.clear();
            results.currentIndex = root.matches.length ? 0 : -1;
            results.positionViewAtBeginning();
            root.visible = true;
            search.forceActiveFocus();
        }
    }

    HyprlandFocusGrab {
        windows: [root]
        active: root.visible
        onCleared: root.visible = false
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.launcherSurface
        border.color: Theme.launcherBorder
        border.width: 3

        Column {
            anchors.fill: parent
            anchors.margins: 4

            Rectangle {
                id: heading
                width: parent.width
                height: 20
                color: Theme.launcherHeading

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: "APPS"
                    color: Theme.launcherHeadingText
                    font.family: root.launcherFont
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    font.letterSpacing: 2
                }
            }

            TextInput {
                id: search
                width: parent.width
                height: 24
                leftPadding: 8
                rightPadding: 8
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                color: Theme.launcherText
                font.family: root.launcherFont
                font.pixelSize: 14
                font.capitalization: Font.AllUppercase
                Accessible.name: "Search apps"

                onTextChanged: {
                    results.currentIndex = root.matches.length ? 0 : -1;
                    results.positionViewAtBeginning();
                }
                onAccepted: root.launch(results.currentIndex)

                Keys.onEscapePressed: root.visible = false
                Keys.onUpPressed: results.decrementCurrentIndex()
                Keys.onDownPressed: results.incrementCurrentIndex()
            }

            ListView {
                id: results
                width: parent.width
                height: Math.max(1, Math.min(count, 7)) * root.rowHeight
                clip: true
                model: root.matches
                keyNavigationWraps: true
                boundsBehavior: Flickable.StopAtBounds

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    visible: results.count === 0
                    text: "NO MATCHES"
                    color: Theme.mutedText
                    font.family: root.launcherFont
                    font.pixelSize: 14
                }

                delegate: Rectangle {
                    id: row
                    required property DesktopEntry modelData
                    required property int index
                    readonly property bool selected: ListView.isCurrentItem

                    width: ListView.view.width
                    height: root.rowHeight
                    color: selected ? Theme.launcherSelection : "transparent"

                    Image {
                        id: icon
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                    }

                    Text {
                        anchors.left: icon.right
                        anchors.leftMargin: 7
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.name.toLocaleUpperCase()
                        elide: Text.ElideRight
                        color: row.selected ? Theme.launcherSelectionText : Theme.launcherText
                        font.family: root.launcherFont
                        font.pixelSize: 17
                        font.weight: Font.DemiBold
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.launch(row.index)
                    }

                    Accessible.role: Accessible.Button
                    Accessible.name: row.modelData.name
                    Accessible.onPressAction: root.launch(row.index)
                }
            }
        }
    }
}
