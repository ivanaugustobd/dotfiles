pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property color focusRing: "#a6c6ff"
    readonly property color mutedText: "#a8bde0"
    readonly property color urgent: "#ffcf7a"
    readonly property color urgentText: "#000000"

    readonly property string menuFont: "Iosevka Nerd Font Propo"
    readonly property int menuRowHeight: 24
    readonly property color menuSurface: "#000000"
    readonly property color widgetPopupSurface: "#d9080d2c"
    readonly property color menuBorder: "#506da2"
    readonly property color menuFrameHighlight: "#6f92c7"
    readonly property color menuFrameShadow: "#172948"
    readonly property color menuHeading: "#b9caff"
    readonly property color menuHeadingText: "#354777"
    readonly property color menuText: "#f2f5ff"
    readonly property color menuSelection: "#007ac5"
    readonly property color inactiveBackground: "#080d2c"
    readonly property color menuSelectionText: "#ffffff"

    readonly property color notificationSurface: menuSurface
    readonly property color notificationBorder: "#568ab1"
    readonly property color notificationText: "#f1f5fc"
    readonly property color notificationTitleStrip: "#18345d"
    readonly property color notificationSource: "#738fb0"
    readonly property color notificationUrgent: "#ffcf7a"
    readonly property color notificationActionActive: menuSelection

    readonly property color meterTrack: "#080d2c"
    readonly property color meterLow: "#ef6243"
    readonly property color meterWarm: "#ffcf60"
    readonly property color meterMid: "#60d981"
    readonly property color meterCool: "#44cdee"
    readonly property color meterFull: "#e4fbff"
}
