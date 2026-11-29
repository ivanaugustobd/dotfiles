import QtQuick
import QtQuick.Controls.Basic

import qs

Control {
    id: root
    required property real sizeMultiplier

    palette.window: Theme.surface
    palette.windowText: Theme.mutedText
    palette.base: Theme.buttonSurface
    palette.button: Theme.buttonSurface
    palette.buttonText: Theme.text
    palette.text: Theme.text
    palette.highlight: Theme.focusRing
    palette.highlightedText: Theme.accentText
    palette.light: Theme.hoverSurface
    palette.midlight: Theme.border
    palette.mid: Theme.hoverSurface
    palette.dark: Theme.accent
    palette.disabled.buttonText: Theme.mutedText

    background: Rectangle {
        color: Theme.surface
        border.color: Theme.border
        radius: 6 * root.sizeMultiplier
    }
}
