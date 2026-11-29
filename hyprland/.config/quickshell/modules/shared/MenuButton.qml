import QtQuick
import QtQuick.Controls.Basic

import qs

Button {
    id: root
    hoverEnabled: true

    background: Rectangle {
        implicitHeight: 30
        radius: 4
        color: root.down ? Theme.accent : root.hovered ? Theme.hoverSurface : Theme.buttonSurface
        border.color: root.visualFocus ? Theme.focusRing : Theme.border
    }
}
