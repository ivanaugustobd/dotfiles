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

    visible: false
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

    CommandMenu {
        id: menu
        anchors.fill: parent
        title: "Apps"
        surfaceColor: Theme.widgetPopupSurface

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
            height: Math.max(1, Math.min(count, 7)) * Theme.menuRowHeight
            clip: true
            model: root.matches
            keyNavigationWraps: true
            boundsBehavior: Flickable.StopAtBounds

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
