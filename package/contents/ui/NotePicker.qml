import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami

PlasmaComponents.Popup {
    id: picker

    property var notes: []
    property var freeNotes: []
    property string current
    property bool freeForm: false

    readonly property int maxRows: 10
    readonly property int rowHeight: Kirigami.Units.gridUnit * 2

    signal chosen(string note)
    signal modeToggled()
    signal createRequested(string kind)
    signal openRequested()

    padding: Kirigami.Units.smallSpacing
    margins: Kirigami.Units.smallSpacing
    focus: true
    transformOrigin: Item.Top

    enter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic }
            NumberAnimation { property: "scale"; from: 0.96; to: 1; duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic }
        }
    }

    exit: Transition {
        NumberAnimation { property: "opacity"; to: 0; duration: Kirigami.Units.shortDuration; easing.type: Easing.InCubic }
    }

    onOpened: {
        search.text = ""
        filter()
        search.forceActiveFocus()
        if (list.currentIndex >= 0) list.positionViewAtIndex(list.currentIndex, ListView.Center)
    }

    onNotesChanged: if (opened) filter()

    function simplify(text) {
        const lower = text.toLowerCase()
        return typeof lower.normalize === "function" ? lower.normalize("NFD").replace(/[̀-ͯ]/g, "") : lower
    }

    function filter() {
        const words = simplify(search.text).split(/\s+/).filter(w => w)
        matches.clear()
        for (const path of notes) {
            const target = simplify(path.replace(/\.md$/, ""))
            if (!words.every(w => target.indexOf(w) >= 0)) continue
            const slash = path.lastIndexOf("/")
            matches.append({
                path: path,
                name: path.substring(slash + 1).replace(/\.md$/, ""),
                notebook: slash > 0 ? path.substring(0, slash) : i18nc("@title notes outside any notebook", "Other notes"),
                free: freeNotes.indexOf(path) >= 0
            })
        }
        const i = words.length ? 0 : indexOf(current)
        list.currentIndex = matches.count ? Math.max(i, 0) : -1
        if (words.length) list.positionViewAtBeginning()
    }

    function indexOf(path) {
        for (let i = 0; i < matches.count; i++)
            if (matches.get(i).path === path) return i
        return -1
    }

    function choose(i) {
        if (i < 0 || i >= matches.count) return
        chosen(matches.get(i).path)
        close()
    }

    ListModel { id: matches }

    contentItem: ColumnLayout {
        spacing: Kirigami.Units.smallSpacing

        PlasmaExtras.SearchField {
            id: search
            Layout.fillWidth: true
            visible: picker.notes.length > 0
            onTextChanged: picker.filter()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onReturnPressed: picker.choose(list.currentIndex)
            Keys.onEnterPressed: picker.choose(list.currentIndex)
            Keys.onEscapePressed: picker.close()
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: picker.rowHeight * 3
            Layout.preferredHeight: matches.count
                ? Math.min(list.contentHeight, picker.rowHeight * picker.maxRows)
                : picker.rowHeight * 3
            visible: picker.notes.length > 0

            PlasmaComponents.ScrollView {
                anchors.fill: parent
                PlasmaComponents.ScrollBar.horizontal.policy: PlasmaComponents.ScrollBar.AlwaysOff

                ListView {
                    id: list
                    model: matches
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    highlightMoveDuration: 0
                    keyNavigationEnabled: true
                    section.property: picker.notes.some(n => n.indexOf("/") > 0) ? "notebook" : ""
                    section.delegate: PlasmaExtras.ListSectionHeader {
                        required property string section
                        width: ListView.view.width
                        text: section
                    }

                    delegate: PlasmaComponents.ItemDelegate {
                        id: row
                        required property int index
                        required property string path
                        required property string name
                        required property bool free
                        width: ListView.view.width
                        implicitHeight: picker.rowHeight
                        text: name
                        icon.name: free ? "story-editor" : "checkbox"
                        highlighted: ListView.isCurrentItem
                        font.weight: path === picker.current ? Font.DemiBold : Font.Normal
                        onHoveredChanged: if (hovered) list.currentIndex = index
                        onClicked: picker.choose(index)

                        Kirigami.Icon {
                            anchors.right: parent.right
                            anchors.rightMargin: Kirigami.Units.largeSpacing
                            anchors.verticalCenter: parent.verticalCenter
                            implicitWidth: Kirigami.Units.iconSizes.small
                            implicitHeight: implicitWidth
                            visible: row.path === picker.current
                            source: "checkmark"
                        }
                    }
                }
            }

            PlasmaExtras.PlaceholderMessage {
                anchors.centerIn: parent
                width: parent.width - Kirigami.Units.gridUnit * 2
                visible: matches.count === 0
                iconName: "edit-none"
                text: i18n("No matches")
            }
        }

        Kirigami.Separator {
            Layout.fillWidth: true
            visible: picker.notes.length > 0
        }

        PlasmaComponents.CheckDelegate {
            Layout.fillWidth: true
            text: i18n("Free-form mode")
            icon.name: "story-editor"
            checked: picker.freeForm
            enabled: picker.current !== ""
            onToggled: {
                picker.modeToggled()
                checked = Qt.binding(() => picker.freeForm)
                picker.close()
            }
        }

        PlasmaComponents.ItemDelegate {
            Layout.fillWidth: true
            text: i18n("New list…")
            icon.name: "checkbox"
            onClicked: {
                picker.createRequested("list")
                picker.close()
            }
        }

        PlasmaComponents.ItemDelegate {
            Layout.fillWidth: true
            text: i18n("New free-form note…")
            icon.name: "document-new"
            onClicked: {
                picker.createRequested("free")
                picker.close()
            }
        }

        PlasmaComponents.ItemDelegate {
            Layout.fillWidth: true
            text: i18n("Open in Marknote")
            icon.name: "org.kde.marknote"
            onClicked: {
                picker.openRequested()
                picker.close()
            }
        }
    }
}
