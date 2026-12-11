import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: block

    required property int index
    required property string type
    required property string prefix
    required property string text
    required property int level
    required property bool done
    property bool hidden: false
    property color ink: Kirigami.Theme.textColor
    property bool editing: false

    readonly property bool marked: type === "task" || type === "bullet" || type === "numbered"
    readonly property int indent: (prefix.match(/^\s*/) || [""])[0].length

    signal toggled()
    signal edited(string text)
    signal removed()
    signal moved(int from, int to)
    signal dropped()
    signal focused(var field)
    signal unfocused(var field)
    signal keyPressed(var event)

    width: ListView.view ? ListView.view.width : 0
    height: hidden ? 0 : content.height
    visible: !hidden

    function startEditing() {
        editing = true
        editor.text = text
        editor.forceActiveFocus()
        editor.cursorPosition = editor.length
    }

    function stopEditing() {
        if (!editing) return
        editing = false
        unfocused(editor)
        edited(editor.text)
    }

    Item {
        id: content
        width: block.width
        height: block.type === "empty" && !block.editing
            ? Kirigami.Units.largeSpacing
            : Math.max(block.marked ? Kirigami.Units.gridUnit * 2 : Kirigami.Units.gridUnit * 1.5, row.implicitHeight + Kirigami.Units.smallSpacing)

        HoverHandler { id: hover }

        RowLayout {
            id: row
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: block.indent * Kirigami.Units.gridUnit / 2
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents.CheckBox {
                visible: block.type === "task"
                checked: block.done
                focusPolicy: Qt.NoFocus
                onToggled: block.toggled()
            }

            PlasmaComponents.Label {
                visible: block.type === "bullet" || block.type === "numbered"
                Layout.preferredWidth: Kirigami.Units.gridUnit * 1.4
                horizontalAlignment: Text.AlignHCenter
                text: block.type === "bullet" ? "•" : block.prefix.trim()
                font.features: ({ "tnum": 1 })
                opacity: 0.7
            }

            Rectangle {
                visible: block.type === "quote"
                Layout.fillHeight: true
                implicitWidth: 3
                radius: 1.5
                color: Kirigami.Theme.textColor
                opacity: 0.3
            }

            Item {
                Layout.fillWidth: true
                implicitHeight: block.editing ? editor.implicitHeight : view.implicitHeight

                PlasmaComponents.Label {
                    id: view
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !block.editing
                    leftPadding: block.marked ? 0 : Kirigami.Units.smallSpacing
                    text: block.text
                    textFormat: block.type === "code" ? Text.PlainText : Text.MarkdownText
                    wrapMode: Text.Wrap
                    font.family: block.type === "code" ? Kirigami.Theme.fixedWidthFont.family : Kirigami.Theme.defaultFont.family
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * (block.type !== "heading" ? 1 : block.level === 1 ? 1.45 : block.level === 2 ? 1.25 : 1.1)
                    font.weight: block.type === "heading" ? Font.DemiBold : Font.Normal
                    font.italic: block.type === "quote"
                    font.strikeout: block.done
                    opacity: block.done ? 0.55 : 1
                    onLinkActivated: link => Qt.openUrlExternally(link)

                    HoverHandler { cursorShape: view.hoveredLink ? Qt.PointingHandCursor : Qt.IBeamCursor }
                    TapHandler { onTapped: if (!view.hoveredLink) block.startEditing() }
                }

                QQC2.TextArea {
                    id: editor
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    visible: block.editing
                    wrapMode: TextEdit.Wrap
                    font: view.font
                    color: block.ink
                    selectedTextColor: Kirigami.Theme.highlightedTextColor
                    background: FieldBackground {
                        active: editor.activeFocus
                        ink: block.ink
                    }
                    Keys.onReturnPressed: block.ListView.view.forceActiveFocus()
                    Keys.onEnterPressed: block.ListView.view.forceActiveFocus()
                    Keys.onEscapePressed: {
                        text = block.text
                        block.ListView.view.forceActiveFocus()
                    }
                    Keys.onPressed: event => block.keyPressed(event)
                    onActiveFocusChanged: {
                        if (activeFocus) block.focused(editor)
                        else block.stopEditing()
                    }
                }
            }

            Kirigami.ListItemDragHandle {
                Layout.preferredWidth: Kirigami.Units.gridUnit * 1.6
                Layout.preferredHeight: Kirigami.Units.gridUnit * 1.6
                visible: block.type !== "empty"
                listItem: content
                listView: block.ListView.view
                opacity: hover.hovered ? 0.7 : 0
                onMoveRequested: (from, to) => block.moved(from, to)
                onDropped: block.dropped()

                Behavior on opacity {
                    NumberAnimation { duration: Kirigami.Units.shortDuration }
                }
            }

            PlasmaComponents.ToolButton {
                id: removeButton
                Layout.preferredWidth: Kirigami.Units.gridUnit * 1.6
                Layout.preferredHeight: Kirigami.Units.gridUnit * 1.6
                visible: block.type !== "empty"
                icon.name: "edit-delete-remove"
                text: i18n("Remove")
                display: PlasmaComponents.AbstractButton.IconOnly
                focusPolicy: Qt.NoFocus
                opacity: hover.hovered ? 1 : 0
                onClicked: block.removed()

                Behavior on opacity {
                    NumberAnimation { duration: Kirigami.Units.shortDuration }
                }

                PlasmaComponents.ToolTip { text: removeButton.text }
            }
        }
    }
}
