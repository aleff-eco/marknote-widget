import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "Colors.js" as Colors

KCM.SimpleKCM {
    id: page

    property string cfg_folder
    property string cfg_folderDefault
    property string cfg_color
    property string cfg_colorDefault

    readonly property var colorNames: ({
        "": i18n("System theme"),
        yellow: i18n("Yellow"),
        green: i18n("Green"),
        blue: i18n("Blue"),
        pink: i18n("Pink"),
        lilac: i18n("Lilac"),
        graphite: i18n("Graphite")
    })

    FolderDialog {
        id: folderDialog
        title: i18n("Choose your Marknote notes folder")
        currentFolder: cfg_folder.startsWith("/") ? "file://" + cfg_folder.split("/").map(encodeURIComponent).join("/") : ""
        onAccepted: cfg_folder = decodeURIComponent(selectedFolder.toString().replace(/^file:\/\//, ""))
    }

    Kirigami.FormLayout {
        RowLayout {
            Kirigami.FormData.label: i18n("Notes folder:")
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            QQC2.TextField {
                Layout.fillWidth: true
                Layout.minimumWidth: Kirigami.Units.gridUnit * 14
                text: cfg_folder
                placeholderText: i18n("Same as Marknote")
                onTextEdited: cfg_folder = text
            }

            QQC2.Button {
                icon.name: "document-open-folder"
                text: i18n("Choose…")
                onClicked: folderDialog.open()
            }
        }

        QQC2.Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            text: i18n("Leave it empty to use the folder configured in Marknote.")
            opacity: 0.7
        }

        Item {
            Kirigami.FormData.isSection: true
        }

        Flow {
            Kirigami.FormData.label: i18n("Color:")
            Layout.fillWidth: true
            spacing: Kirigami.Units.largeSpacing

            Repeater {
                model: Colors.list

                delegate: QQC2.AbstractButton {
                    id: swatch
                    required property var modelData
                    readonly property bool selected: cfg_color === modelData.id
                    implicitWidth: Kirigami.Units.gridUnit * 2.5
                    implicitHeight: implicitWidth
                    hoverEnabled: true
                    onClicked: cfg_color = modelData.id
                    QQC2.ToolTip.visible: hovered
                    QQC2.ToolTip.text: page.colorNames[modelData.id]
                    Accessible.name: page.colorNames[modelData.id]

                    contentItem: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width - Kirigami.Units.smallSpacing * 2
                            height: width
                            radius: width / 2
                            color: swatch.modelData.background || Kirigami.Theme.backgroundColor
                            border.width: 1
                            border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.25)

                            Kirigami.Icon {
                                anchors.centerIn: parent
                                width: Kirigami.Units.iconSizes.small
                                height: width
                                visible: !swatch.modelData.background
                                source: "preferences-desktop-theme-global"
                            }
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: "transparent"
                            border.width: 2
                            border.color: Kirigami.Theme.highlightColor
                            opacity: swatch.selected ? 1 : (swatch.hovered ? 0.4 : 0)
                            Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic } }
                        }
                    }
                }
            }
        }

        QQC2.Label {
            Kirigami.FormData.label: i18n("Size:")
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            text: i18n("Drag the widget's corners on the desktop. If they don't show up, right-click the desktop and choose Enter Edit Mode.")
            opacity: 0.7
        }
    }
}
