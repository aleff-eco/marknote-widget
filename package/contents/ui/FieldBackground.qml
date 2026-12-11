import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    property bool active: false
    property color ink: Kirigami.Theme.textColor

    radius: Kirigami.Units.cornerRadius
    color: Qt.rgba(ink.r, ink.g, ink.b, 0.07)
    border.width: 1
    border.color: active ? Kirigami.Theme.highlightColor : Qt.rgba(ink.r, ink.g, ink.b, 0.14)

    Behavior on border.color {
        ColorAnimation { duration: Kirigami.Units.shortDuration }
    }
}
