import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

import qs
import qs.modules.shared

Rectangle {
    id: root
    required property real sizeMultiplier
    signal pointerEntered()
    readonly property bool popupRequested: menu.requestedOpen

    function openPopup(): void { menu.openMenu() }
    function hidePopup(): void { menu.visible = false }

    readonly property bool menuOpen: menu.visible || confirmationVisible
    readonly property bool confirmationVisible: confirmationWindow.visible
    readonly property bool highlighted: pointer.containsMouse || menuOpen
    property var pendingAction: null

    function toggleMenu(): void {
        if (confirmationWindow.visible)
            confirmationPop.opened = false
        else
            menu.toggleMenu()
    }

    implicitWidth: implicitHeight
    implicitHeight: 22 * sizeMultiplier
    color: highlighted ? Theme.hudSurface : "transparent"

    Text {
        anchors.centerIn: parent
        text: "\uF011"
        color: root.highlighted ? Theme.menuSelectionText : Theme.barIcon
        font.family: "Symbols Nerd Font"
        font.pixelSize: 14 * root.sizeMultiplier
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        onEntered: root.pointerEntered()
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggleMenu()
    }

    Accessible.role: Accessible.Button
    Accessible.name: "Power menu"
    Accessible.onPressAction: root.toggleMenu()

    SlidingPopup {
        id: menu
        anchorItem: root
        implicitWidth: 140 * root.sizeMultiplier
        implicitHeight: commands.implicitHeight

        CommandMenu {
            id: commands
            anchors.fill: parent
            title: "Power"

            Repeater {
                model: [
                    { label: "Log Out",
                        run: () => Hyprland.dispatch("hl.dsp.exit()") },
                    { label: "Reboot",
                        run: () => Quickshell.execDetached(["systemctl", "reboot"]) },
                    { label: "Shutdown",
                        run: () => Quickshell.execDetached(["systemctl", "poweroff"]) }
                ]

                CommandRow {
                    required property var modelData
                    width: commands.availableWidth
                    text: modelData.label

                    onClicked: {
                        menu.visible = false
                        root.pendingAction = modelData
                        confirmationPop.opened = true
                        confirmation.focusNo()
                    }
                }
            }
        }
    }

    PanelWindow {
        id: confirmationWindow

        screen: root.QsWindow.window?.screen ?? null
        visible: confirmationPop.presented
        implicitWidth: 260 * root.sizeMultiplier
        implicitHeight: confirmation.implicitHeight
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "quickshell-power-confirmation"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        HyprlandFocusGrab {
            windows: [confirmationWindow]
            active: confirmationPop.opened
            onCleared: confirmationPop.opened = false
        }

        Shortcut {
            sequence: "Escape"
            enabled: confirmationPop.opened
            autoRepeat: false
            onActivated: confirmationPop.opened = false
        }

        PopTransition {
            id: confirmationPop
            anchors.fill: parent

            onPresentedChanged: {
                if (!presented)
                    root.pendingAction = null
            }

            PowerConfirmation {
                id: confirmation
                anchors.fill: parent
                actionLabel: root.pendingAction?.label ?? ""

                onCancelled: confirmationPop.opened = false
                onConfirmed: {
                    if (!confirmationPop.opened)
                        return

                    const action = root.pendingAction
                    confirmationPop.opened = false
                    action.run()
                }
            }
        }
    }
}
