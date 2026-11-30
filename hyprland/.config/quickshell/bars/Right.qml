import QtQuick
import QtQuick.Controls.Basic
import Quickshell
import Quickshell.Services.SystemTray

import qs.modules
import qs.modules.shared
import qs

Scope {
    id: root
    property bool pinned
    property bool forceShow
    required property bool doNotDisturb
    signal toggleDoNotDisturb()
    readonly property ObjectModel trayItems: SystemTray.items

    function bottomClearance(screen: ShellScreen): int {
        return panels.instances.find(panel => panel.screen === screen)?.bottomClearance ?? 0;
    }

    Variants {
        id: panels
        model: Quickshell.screens

        Common {
            id: panel
            required property ShellScreen modelData
            screen: modelData
            screenEdge: Edges.Bottom
            alignment: Common.End
            layerNamespace: "qs-right"
            title: "System"
            emblem: "󰒓"
            pinned: root.pinned
            forceShow: root.forceShow
            statusLevel: sampler.level

            StatusSampler {
                id: sampler
                battery: true
                sampling: panel.shouldShow
            }
            keepOpen: power.menuOpen || outputVolume.menuOpen || inputVolume.menuOpen

            function switchPopup(target: Item): void {
                if (power.confirmationVisible)
                    return

                const current = [inputVolume, outputVolume, power].find(applet => applet.popupRequested)
                if (!current || current === target)
                    return

                // Release the current focus grab before opening the next one.
                current.hidePopup()
                target.openPopup()
            }

            content: [
                TrayIcons {
                    items: root.trayItems
                    sizeMultiplier: panel.sizeMultiplier
                },
                Button {
                    id: dnd
                    implicitWidth: implicitHeight
                    implicitHeight: 22 * panel.sizeMultiplier
                    padding: 0
                    hoverEnabled: true
                    onClicked: root.toggleDoNotDisturb()
                    Accessible.name: dndTooltip.text

                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                    }

                    CommandTooltip {
                        id: dndTooltip
                        target: dnd
                        hovering: dnd.hovered && !dnd.pressed
                        text: root.doNotDisturb ? "Do Not Disturb is on" : "Do Not Disturb is off"
                    }

                    background: Rectangle {
                        color: dnd.hovered || dnd.visualFocus || dnd.down
                            ? Theme.hudSurface : "transparent"
                    }

                    contentItem: Text {
                        text: root.doNotDisturb ? "\uF1F6" : "\uF0F3"
                        color: dnd.hovered || dnd.visualFocus || dnd.down
                            ? Theme.menuSelectionText : Theme.barIcon
                        font.family: "Symbols Nerd Font"
                        font.pixelSize: 16 * panel.sizeMultiplier
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                },
                VolumeApplet {
                    id: inputVolume
                    onPointerEntered: panel.switchPopup(inputVolume)
                    input: true
                    sizeMultiplier: panel.sizeMultiplier
                },
                VolumeApplet {
                    id: outputVolume
                    onPointerEntered: panel.switchPopup(outputVolume)
                    input: false
                    sizeMultiplier: panel.sizeMultiplier
                },
                PowerMenu {
                    id: power
                    onPointerEntered: panel.switchPopup(power)
                    sizeMultiplier: panel.sizeMultiplier
                }
            ]

            Connections {
                target: root.trayItems
                function onObjectInsertedPost() { panel.peek() }
                function onObjectRemovedPost() { panel.peek() }
            }
        }
    }
}
