import QtQuick
import QtQuick.Controls.Basic

import qs

Rectangle {
    id: root

    required property string actionLabel
    signal cancelled()
    signal confirmed()

    implicitHeight: content.implicitHeight + 28
    color: Theme.confirmationSurface
    radius: 11
    border.color: Theme.confirmationRim
    border.width: 5

    function focusNo(): void {
        Qt.callLater(() => {
            if (root.visible && root.enabled)
                actions.itemAt(1).forceActiveFocus(Qt.TabFocusReason)
        })
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: root.border.width
        radius: 6
        color: "transparent"
        border.color: Theme.confirmationInset
        border.width: 3
    }

    Column {
        id: content
        anchors {
            top: parent.top
            topMargin: 14
            left: parent.left
            right: parent.right
            leftMargin: Math.round(parent.width * 0.12)
            rightMargin: Math.round(parent.width * 0.12)
        }
        spacing: 5

        DialogueText {
            width: parent.width
            text: root.actionLabel + "?"
            color: Theme.menuSelectionText
            font.pixelSize: 17
            font.weight: Font.DemiBold
            wrapMode: Text.WordWrap
            elide: Text.ElideNone
        }

        Row {
            id: choices
            width: parent.width
            spacing: 8

            Repeater {
                id: actions
                model: 2

                Button {
                    id: choice
                    required property int index
                    readonly property bool highlightedChoice: {
                        const other = actions.itemAt(1 - index)
                        return hovered || (!other?.hovered &&
                            (activeFocus || (index === 1 && !other?.activeFocus)))
                    }

                    width: (choices.width - choices.spacing) / 2
                    implicitHeight: 29
                    padding: 2
                    hoverEnabled: true
                    text: index === 0 ? "Yes" : "No"
                    focusPolicy: Qt.StrongFocus

                    Keys.onLeftPressed: actions.itemAt(0).forceActiveFocus(Qt.TabFocusReason)
                    Keys.onRightPressed: actions.itemAt(1).forceActiveFocus(Qt.TabFocusReason)
                    Keys.onReturnPressed: click()
                    Keys.onEnterPressed: click()

                    HoverHandler {
                        cursorShape: Qt.PointingHandCursor
                    }

                    background: Rectangle {
                        color: "transparent"
                        border.width: choice.highlightedChoice ? 2 : 0
                        border.color: Theme.confirmationSelectionEdge
                    }

                    contentItem: DialogueText {
                        text: choice.text
                        color: choice.highlightedChoice ? Theme.confirmationSelectionText : Theme.notificationText
                        font.pixelSize: 16
                        font.weight: Font.DemiBold
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        if (index === 0)
                            root.confirmed()
                        else
                            root.cancelled()
                    }
                }
            }
        }
    }
}
