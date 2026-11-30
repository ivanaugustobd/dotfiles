import QtQuick

Item {
    id: root

    property bool opened: false
    readonly property bool presented: opened || progress > 0
    property real progress: opened ? 1 : 0

    opacity: progress
    scale: 0.86 + 0.14 * progress
    enabled: opened

    Behavior on progress {
        NumberAnimation {
            duration: root.opened ? 180 : 130
            easing.type: root.opened ? Easing.OutCubic : Easing.InCubic
        }
    }
}
