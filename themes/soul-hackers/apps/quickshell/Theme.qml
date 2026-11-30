pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property color focusRing: "#a6c6ff"
    readonly property color mutedText: "#a8bde0"
    readonly property color urgent: "#ffcf7a"
    readonly property color urgentText: "#000000"

    readonly property string menuFont: "Pixel Operator Mono"
    readonly property string launcherFont: "VT323"
    readonly property string readoutFont: "Terminus (TTF)"
    readonly property int menuRowHeight: 24
    readonly property color surface: "#080d2c"
    readonly property color menuSurface: "#d9030d60"
    readonly property int borderWidth: 3
    readonly property int screenEdgeGap: 13
    readonly property int standardTimeoutMs: 15000
    readonly property color menuBorder: "#28477d"
    readonly property color menuFrameInset: "#4471c2"
    readonly property color menuFrameHighlight: "#6f92c7"
    readonly property color menuHeadingSurface: "#afc0ff"
    readonly property color menuHeadingText: "#28477d"
    readonly property color menuText: "#fdfdfd"
    readonly property color menuDisabledText: "#818195"
    readonly property color menuSelection: "#0154c4"
    readonly property color menuSelectionText: "#50fdfb"
    readonly property color menuSelectionEdge: "#92edff"
    readonly property color hudSurface: "#0b1429"
    readonly property color hudHighlight: "#568ab1"
    readonly property color barFrame: "#090f22"
    readonly property color barFrameShadow: "#040714"
    readonly property color barFrameInset: "#526b9c"
    readonly property color barActiveFrame: "#07847d"
    readonly property color barIcon: "#73c3ff"
    readonly property color barInactiveText: mutedText
    readonly property color barGradientTop: "#ef17244a"
    readonly property color barGradientBottom: "#ef293f73"
    readonly property color confirmationSurface: "#d91e5a4a"
    readonly property color confirmationRim: "#9e3883"
    readonly property color confirmationInset: "#227790"
    readonly property color confirmationSelectionEdge: "#c69d50"
    readonly property color confirmationSelectionText: "#ffef28"

    // Battle dialogue colors from the shared palette.
    readonly property color notificationSurface: "#d4000000"
    readonly property color notificationBorder: menuFrameInset
    readonly property color notificationUrgentBorder: "#c24447"
    readonly property color notificationText: "#fdfdfd"
    readonly property color notificationLowText: "#6495fd"
    readonly property color notificationTitleStrip: "#124092"
    readonly property color notificationUrgentStrip: "#66160d"
    readonly property color notificationSource: Qt.lighter("#34a7d3", 1.25)
    readonly property color notificationUrgent: Qt.lighter(notificationUrgentBorder, 1.5)
    readonly property color notificationActionActive: menuSelection

    readonly property color meterLow: "#ff2900"
    readonly property color meterWarm: "#fff821"
    readonly property color meterMid: "#10f821"
    readonly property color meterCyan: "#31bebe"
    readonly property color meterCool: "#085aff"
    readonly property color meterFull: "#e8f3fd"
}
