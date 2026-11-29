pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property color surface: "#010101"
    readonly property color border: "#313244"
    readonly property color hoverSurface: border
    readonly property color accent: "#3566f0"
    readonly property color focusRing: "#89b4fa"
    readonly property color mutedText: "#a6adc8"
    readonly property color accentText: "#ffffff"
    readonly property color urgent: "#f38ba8"
    readonly property color urgentText: "#000000"

    readonly property string menuFont: "Iosevka Nerd Font Propo"
    readonly property int menuRowHeight: 24
    readonly property color menuSurface: "#dc080d2c"
    readonly property color menuBorder: "#506da2"
    readonly property color menuFrameHighlight: "#6f92c7"
    readonly property color menuFrameShadow: "#172948"
    readonly property color menuHeading: "#b9caff"
    readonly property color menuHeadingText: "#354777"
    readonly property color menuText: "#f2f5ff"
    readonly property color menuSelection: "#007ac5"
    readonly property color menuSelectionText: "#e4fbff"
    readonly property color meterTrack: "#080d2c"
    readonly property color meterLow: "#ef6243"
    readonly property color meterWarm: "#ffcf60"
    readonly property color meterMid: "#60d981"
    readonly property color meterCool: "#44cdee"
    readonly property color meterFull: "#e4fbff"
}
