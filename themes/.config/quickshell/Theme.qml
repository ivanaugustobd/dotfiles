pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property color surface: "#010101"
    readonly property color buttonSurface: "#181825"
    readonly property color border: "#313244"
    readonly property color hoverSurface: border
    readonly property color accent: "#3566f0"
    readonly property color focusRing: "#89b4fa"
    readonly property color text: "#f2f5ff"
    readonly property color mutedText: "#a6adc8"
    readonly property color accentText: "#ffffff"
    readonly property color urgent: "#f38ba8"
    readonly property color urgentText: "#000000"

    readonly property color launcherSurface: "#dc080d2c"
    readonly property color launcherBorder: "#506da2"
    readonly property color launcherHeading: "#b9caff"
    readonly property color launcherHeadingText: "#354777"
    readonly property color launcherText: "#f2f5ff"
    readonly property color launcherSelection: "#007ac5"
    readonly property color launcherSelectionText: "#e4fbff"
}
