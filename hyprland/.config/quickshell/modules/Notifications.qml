import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Wayland
import Quickshell.Widgets

import qs
import qs.modules.shared

Scope {
    id: root

    required property int bottomMargin
    readonly property ShellScreen screen: popup.screen

    NotificationServer {
        id: server
        actionsSupported: true
        imageSupported: true

        onNotification: notification => {
            if (server.trackedNotifications.values.length === 0) {
                popup.screen = Quickshell.screens.find(screen => screen.name === Hyprland.focusedMonitor?.name)
                    ?? Quickshell.screens[0] ?? null;
            }
            notification.tracked = true;
        }
    }

    PanelWindow {
        id: popup

        visible: server.trackedNotifications.values.length > 0
        anchors { bottom: true; right: true }
        margins { bottom: root.bottomMargin; right: 5 }
        implicitWidth: 360
        implicitHeight: stack.implicitHeight
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "quickshell-notifications"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Column {
            id: stack
            width: parent.width
            spacing: 6

            Repeater {
                model: server.trackedNotifications

                delegate: CommandMenu {
                    id: card
                    required property Notification modelData
                    required property int index

                    readonly property Notification notice: modelData
                    readonly property bool critical: notice?.urgency === NotificationUrgency.Critical
                    readonly property real timeout: notice?.expireTimeout ?? -1

                    visible: index >= server.trackedNotifications.values.length - 4
                    width: stack.width
                    title: (critical ? "Urgent · " : "") + (notice?.appName || "Notification")

                    Timer {
                        id: expiry
                        interval: card.timeout > 0 ? Math.max(5000, card.timeout)
                            : card.critical ? 0 : 5000
                        running: card.timeout !== 0 && interval > 0 && !hover.hovered
                        onTriggered: card.notice?.expire()
                    }

                    Connections {
                        target: card.notice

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

                    Row {
                        x: 8
                        width: card.availableWidth - 16
                        topPadding: 8
                        bottomPadding: 8
                        spacing: 8

                        IconImage {
                            id: icon
                            readonly property string appIcon: card.notice?.appIcon ?? ""

                            visible: source.toString() !== ""
                            implicitSize: 36
                            source: card.notice?.image || (appIcon ? Quickshell.iconPath(appIcon, true) : "")
                        }

                        Column {
                            width: parent.width - (icon.visible ? icon.width + parent.spacing : 0)
                            spacing: 4

                            CommandText {
                                width: parent.width
                                font.capitalization: Font.MixedCase
                                font.weight: Font.DemiBold
                                textFormat: Text.PlainText
                                wrapMode: Text.Wrap
                                maximumLineCount: 2
                                text: card.notice?.summary ?? ""
                            }

                            CommandText {
                                visible: text !== ""
                                width: parent.width
                                font.capitalization: Font.MixedCase
                                textFormat: Text.PlainText
                                wrapMode: Text.Wrap
                                maximumLineCount: 4
                                text: card.notice?.body ?? ""
                            }
                        }
                    }

                    Repeater {
                        model: card.notice?.actions ?? []

                        delegate: CommandRow {
                            required property NotificationAction modelData

                            width: card.availableWidth
                            text: modelData.text || "Open"
                            onClicked: modelData.invoke()
                        }
                    }

                    CommandRow {
                        width: card.availableWidth
                        text: "Dismiss"
                        onClicked: card.notice?.dismiss()
                    }
                }
            }
        }
    }
}
