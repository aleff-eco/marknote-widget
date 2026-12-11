import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

RowLayout {
    id: header

    property string title
    property var notes: []
    property var freeNotes: []
    property string note
    property bool freeForm: false
    property bool editing: false
    property bool canConvert: false
    property int doneCount: 0
    property int total: 0
    property string creating: ""

    readonly property var formats: [
        { icon: "format-text-bold", name: i18n("Bold (Ctrl+B)"), mark: "**" },
        { icon: "format-text-italic", name: i18n("Italic (Ctrl+I)"), mark: "*" },
        { icon: "checkbox", name: i18n("Task"), type: "task" },
        { icon: "format-list-unordered", name: i18n("Bullet"), type: "bullet" },
        { icon: "format-font-size-more", name: i18n("Heading"), type: "heading" },
        { icon: "format-justify-left", name: i18n("Text"), type: "text" }
    ]

    signal menuOpened()
    signal noteChosen(string note)
    signal modeToggled()
    signal created(string name, string kind)
    signal markRequested(string mark)
    signal typeRequested(string type)
    signal openRequested()

    spacing: Kirigami.Units.smallSpacing

    Item {
        id: selector
        visible: header.creating === ""
        Layout.fillWidth: true
        Layout.minimumWidth: Kirigami.Units.gridUnit * 4
        implicitHeight: Kirigami.Units.gridUnit * 2
        Accessible.role: Accessible.Button
        Accessible.name: i18n("Switch list")

        Rectangle {
            width: Math.min(parent.width, titleRow.implicitWidth + Kirigami.Units.largeSpacing)
            height: parent.height
            radius: Kirigami.Units.cornerRadius
            color: Kirigami.Theme.textColor
            opacity: tap.pressed ? 0.14 : (hover.hovered ? 0.08 : 0)

            Behavior on opacity {
                NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic }
            }
        }

        RowLayout {
            id: titleRow
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Kirigami.Units.smallSpacing
            anchors.verticalCenter: parent.verticalCenter
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Heading {
                Layout.maximumWidth: selector.width - Kirigami.Units.iconSizes.small - Kirigami.Units.largeSpacing * 2
                level: 3
                text: header.title
                elide: Text.ElideRight
                color: Kirigami.Theme.textColor
            }

            Kirigami.Icon {
                implicitWidth: Kirigami.Units.iconSizes.small
                implicitHeight: implicitWidth
                source: "arrow-down"
                color: Kirigami.Theme.textColor
                isMask: true
            }

            Item { Layout.fillWidth: true }
        }

        HoverHandler {
            id: hover
            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            id: tap
            onTapped: {
                header.menuOpened()
                picker.open()
            }
        }

        NotePicker {
            id: picker
            y: selector.height + Kirigami.Units.smallSpacing
            width: Math.max(header.width, Kirigami.Units.gridUnit * 14)
            notes: header.notes
            freeNotes: header.freeNotes
            current: header.note
            freeForm: header.freeForm
            onChosen: note => header.noteChosen(note)
            onModeToggled: header.modeToggled()
            onCreateRequested: kind => header.creating = kind
            onOpenRequested: header.openRequested()
        }

        PlasmaComponents.ToolTip {
            text: i18n("Switch list")
            visible: hover.hovered
        }
    }

    PlasmaComponents.TextField {
        visible: header.creating !== ""
        Layout.fillWidth: true
        placeholderText: header.creating === "free" ? i18n("New note name") : i18n("New list name")
        property bool ready: false
        onVisibleChanged: {
            ready = false
            if (!visible) return
            text = ""
            Qt.callLater(() => {
                forceActiveFocus()
                ready = true
            })
        }
        onAccepted: {
            header.created(text, header.creating)
            header.creating = ""
        }
        Keys.onEscapePressed: header.creating = ""
        onActiveFocusChanged: if (!activeFocus && ready) header.creating = ""
    }

    Repeater {
        model: header.formats

        delegate: PlasmaComponents.ToolButton {
            id: formatButton
            required property var modelData
            readonly property bool isMark: modelData.mark !== undefined
            visible: header.editing && header.creating === ""
            enabled: isMark || header.canConvert
            icon.name: modelData.icon
            text: modelData.name
            display: PlasmaComponents.AbstractButton.IconOnly
            focusPolicy: Qt.NoFocus
            onClicked: isMark ? header.markRequested(modelData.mark) : header.typeRequested(modelData.type)

            PlasmaComponents.ToolTip { text: formatButton.text }
        }
    }

    PlasmaComponents.Label {
        visible: header.total > 0 && !header.freeForm && !header.editing && header.creating === ""
        text: header.doneCount + " / " + header.total
        opacity: 0.6
        font.features: ({ "tnum": 1 })
    }

    PlasmaComponents.ToolButton {
        id: openButton
        visible: !header.editing && header.creating === ""
        Layout.preferredWidth: Kirigami.Units.gridUnit * 2
        Layout.preferredHeight: Kirigami.Units.gridUnit * 2
        icon.name: "org.kde.marknote"
        text: i18n("Open in Marknote")
        display: PlasmaComponents.AbstractButton.IconOnly
        onClicked: header.openRequested()

        PlasmaComponents.ToolTip { text: openButton.text }
    }
}
