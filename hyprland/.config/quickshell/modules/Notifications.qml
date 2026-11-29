import QtQuick
import QtQuick.Controls.Basic
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Wayland
import Quickshell.Widgets

import qs

Scope {
    id: root

    required property int bottomMargin
    required property bool doNotDisturb
    readonly property ShellScreen screen: popup.screen
    readonly property var windows: Hyprland.toplevels.values
    property var cards: []

    onDoNotDisturbChanged: {
        if (doNotDisturb) {
            for (const card of cards)
                card.notice?.expire();
        }
    }

    function removeCard(card: Item): void {
        cards = cards.filter(entry => entry !== card);
        card.destroy();
    }

    function appIdentity(value: string): string {
        return value.trim().toLowerCase().replace(/\.desktop$/, "");
    }

    function focusNotificationApp(notice: Notification): void {
        const desktopId = notice.desktopEntry.trim().replace(/\.desktop$/i, "");
        const appName = appIdentity(notice.appName);
        let entry = DesktopEntries.byId(desktopId) ?? DesktopEntries.byId(appName);
        if (!entry && appName) {
            const entries = DesktopEntries.applications.values.filter(app => appIdentity(app.name) === appName);
            if (entries.length === 1)
                entry = entries[0];
        }

        const identities = [desktopId, entry?.startupClass ?? "", entry?.id ?? "", appName]
            .map(value => appIdentity(value)).filter(Boolean);
        const candidates = Array.from(new Set(identities), identity => [identity]);
        // Some senders use a name that differs from their desktop entry and window class.
        const aliases = [
            ["chatgpt", "codex", "codex desktop", "com.openai.chatgpt"],
            ["signal", "signal desktop", "signal-desktop", "org.signal.signal"],
        ];
        candidates.push(...aliases.filter(group => group.some(alias => identities.includes(alias))));

        for (const classes of candidates) {
            const matches = windows.filter(window => {
                const client = window.lastIpcObject;
                return window.workspace && client && client.acceptsInput !== false
                    && (classes.includes(appIdentity(client.class ?? ""))
                        || classes.includes(appIdentity(client.initialClass ?? "")));
            });
            if (matches.length === 0)
                continue;

            const window = matches.find(match => match === Hyprland.activeToplevel) ?? matches[0];
            // The notification identifies an app, so different workspaces are ambiguous.
            if (matches.every(match => match.workspace === window.workspace)) {
                const address = window.lastIpcObject.address;
                if (/^0x[0-9a-f]+$/i.test(address))
                    Hyprland.dispatch(`hl.dsp.focus({ window = "address:${address}" })`);
            }
            return;
        }
    }

    NotificationServer {
        id: server
        actionsSupported: true
        imageSupported: true

        onNotification: notification => {
            if (root.doNotDisturb)
                return;

            if (root.cards.length === 0) {
                popup.screen = Quickshell.screens.find(screen => screen.name === Hyprland.focusedMonitor?.name)
                    ?? Quickshell.screens[0] ?? null;
            }
            notification.tracked = true;
            const card = notificationCard.createObject(stack, { notice: notification });
            if (card)
                root.cards = [...root.cards, card];
        }
    }

    PanelWindow {
        id: popup

        visible: !root.doNotDisturb && root.cards.length > 0
        anchors { bottom: true; right: true }
        margins.right: 5
        implicitWidth: 360
        // Resize with the clearance so the layer surface updates even when only the offset changes.
        implicitHeight: stack.implicitHeight + root.bottomMargin
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        mask: Region { item: stack }

        WlrLayershell.namespace: "quickshell-notifications"

        Column {
            id: stack
            width: parent.width
            spacing: 6

            Component {
                id: notificationCard

                Control {
                    id: card
                    required property Notification notice

                    readonly property bool critical: notice?.urgency === NotificationUrgency.Critical
                    readonly property int cornerRadius: 7
                    property bool closing
                    readonly property int stackIndex: root.cards.indexOf(card)
                    readonly property bool shown: !closing && stackIndex >= 0
                        && stackIndex >= root.cards.length - 4

                    visible: shown || opacity > 0
                    opacity: shown ? 1 : 0
                    layer.enabled: fade.running
                    width: stack.width
                    padding: 12
                    topPadding: 1
                    implicitHeight: contentItem.implicitHeight + topPadding + bottomPadding

                    Behavior on opacity {
                        NumberAnimation {
                            id: fade
                            duration: 200
                            easing.type: Easing.InOutQuad
                        }
                    }

                    onOpacityChanged: {
                        if (closing && opacity === 0)
                            root.removeCard(card);
                    }

                    // Keep the notification contents available until the card finishes fading.
                    RetainableLock {
                        object: card.notice
                        locked: true
                    }

                    background: Rectangle {
                        radius: card.cornerRadius
                        border.color: card.critical ? Theme.notificationUrgent : Theme.notificationBorder

                        color: Theme.notificationSurface
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: card.shown
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.notice?.dismiss()
                    }

                    Timer {
                        id: expiry
                        interval: card.notice?.urgency === NotificationUrgency.Low ? 5000 : 15000
                        running: card.notice !== null && !card.closing && !card.critical && !hover.hovered
                        onTriggered: card.notice?.expire()
                    }

                    Connections {
                        target: card.notice

                        function onClosed(): void {
                            card.closing = true;
                            if (card.opacity === 0 && card.stackIndex >= 0)
                                root.removeCard(card);
                        }

                        function onSummaryChanged(): void {
                            if (expiry.running)
                                expiry.restart();
                        }

                        function onBodyChanged(): void {
                            if (expiry.running)
                                expiry.restart();
                        }
                    }

                    HoverHandler { id: hover }

                    contentItem: Column {
                        id: dialogue
                        // Keep the action buttons above the card's dismissal area.
                        z: 1
                        spacing: 10

                        Rectangle {
                            x: 1 - card.leftPadding
                            width: card.width - 2
                            height: 19
                            color: Theme.notificationTitleStrip
                            topLeftRadius: card.cornerRadius - 1
                            topRightRadius: card.cornerRadius - 1

                            DialogueText {
                                anchors.fill: parent
                                anchors.leftMargin: card.leftPadding - 1
                                anchors.rightMargin: card.rightPadding - 1
                                color: card.critical ? Theme.notificationUrgent : Theme.notificationSource
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                font.capitalization: Font.AllUppercase
                                font.letterSpacing: 1
                                horizontalAlignment: Text.AlignRight
                                verticalAlignment: Text.AlignVCenter
                                text: (card.critical ? "Urgent · " : "") + (card.notice?.appName || "Notification")
                            }
                        }

                        Row {
                            width: dialogue.width
                            spacing: 10

                            IconImage {
                                id: icon
                                readonly property string appIcon: card.notice?.appIcon ?? ""

                                visible: source.toString() !== ""
                                implicitSize: 40
                                source: card.notice?.image || (appIcon ? Quickshell.iconPath(appIcon, true) : "")
                            }

                            Column {
                                width: parent.width - (icon.visible ? icon.width + parent.spacing : 0)
                                spacing: 3

                                DialogueText {
                                    visible: text !== ""
                                    width: parent.width
                                    font.weight: Font.DemiBold
                                    wrapMode: Text.Wrap
                                    maximumLineCount: 2
                                    text: card.notice?.summary ?? ""
                                }

                                DialogueText {
                                    visible: text !== ""
                                    width: parent.width
                                    wrapMode: Text.Wrap
                                    maximumLineCount: 4
                                    text: card.notice?.body ?? ""
                                }
                            }
                        }

                        Grid {
                            id: actionGrid

                            readonly property real choiceWidth: (width - columnSpacing) / columns

                            visible: actions.count > 0
                            width: dialogue.width
                            columns: 2
                            columnSpacing: 8
                            rowSpacing: 2

                            Repeater {
                                id: actions
                                model: card.notice?.actions ?? []

                                delegate: DialogueAction {
                                    required property NotificationAction modelData

                                    width: actionGrid.choiceWidth
                                    enabled: !card.closing
                                    text: modelData.text || "Open"
                                    onClicked: {
                                        if (/^(open|show)$/i.test(text.trim()) && card.notice)
                                            root.focusNotificationApp(card.notice);
                                        modelData.invoke();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
