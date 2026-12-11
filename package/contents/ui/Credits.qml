import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: credits

    property bool shown: false

    function open() {
        shown = true
        forceActiveFocus()
    }

    visible: opacity > 0
    opacity: shown ? 1 : 0
    Keys.onEscapePressed: shown = false

    Behavior on opacity {
        NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: credits.shown ? Easing.OutCubic : Easing.InCubic }
    }

    Rectangle {
        anchors.fill: parent
        radius: Kirigami.Units.cornerRadius * 2
        color: Kirigami.Theme.backgroundColor
        opacity: 0.96
    }

    TapHandler {
        onTapped: credits.shown = false
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width - Kirigami.Units.gridUnit * 2, Kirigami.Units.gridUnit * 15)
        spacing: Kirigami.Units.largeSpacing
        scale: credits.shown ? 1 : 0.96

        Behavior on scale {
            NumberAnimation { duration: Kirigami.Units.longDuration; easing.type: Easing.OutCubic }
        }

        Image {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Kirigami.Units.gridUnit * 4
            Layout.preferredHeight: Kirigami.Units.gridUnit * 4
            source: Qt.resolvedUrl("../images/aleff-eco.png")
            sourceSize.width: Kirigami.Units.gridUnit * 8
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true
        }

        Kirigami.Heading {
            Layout.fillWidth: true
            level: 2
            text: i18n("Hi, I'm Aleff!")
            horizontalAlignment: Text.AlignHCenter
        }

        PlasmaComponents.Label {
            Layout.fillWidth: true
            text: i18n("You probably found this while poking around. I'm a software engineer, architect and DevOps engineer. Thanks for using Marknote Widget, and don't forget to leave a star on the repo.")
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
            opacity: 0.75
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents.ToolButton {
                icon.name: "rating"
                text: i18n("Star the repo")
                onClicked: Qt.openUrlExternally("https://github.com/aleff-eco/marknote-widget")
            }

            PlasmaComponents.ToolButton {
                icon.name: "im-user"
                text: "github.com/aleff-eco"
                onClicked: Qt.openUrlExternally("https://github.com/aleff-eco")
            }
        }
    }
}
