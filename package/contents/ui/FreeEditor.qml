import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "Markdown.js" as Markdown

QQC2.ScrollView {
    id: sheet

    property string text
    property int reload
    property string folder
    property color ink: Kirigami.Theme.textColor
    property bool editing: false
    property string source: ""

    signal edited(string text)
    signal focused(var field)
    signal unfocused(var field)
    signal keyPressed(var event)

    QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff

    onReloadChanged: if (!editing) show(text)

    Component.onCompleted: show(text)
    Component.onDestruction: if (saveTimer.running) edited(source)

    function show(value) {
        source = value
        editor.textFormat = TextEdit.MarkdownText
        editor.text = Markdown.withoutTitle(value)
    }

    function edit(point) {
        if (editing) return
        const value = source
        editor.textFormat = TextEdit.PlainText
        editor.text = value
        editing = true
        editor.forceActiveFocus()
        editor.cursorPosition = point ? editor.positionAt(point.x, point.y) : editor.length
    }

    function finish() {
        if (!editing) return
        editing = false
        if (saveTimer.running) {
            saveTimer.stop()
            edited(source)
        }
        show(source)
    }

    QQC2.TextArea {
        id: editor
        readOnly: !sheet.editing
        activeFocusOnPress: sheet.editing
        wrapMode: TextEdit.Wrap
        baseUrl: sheet.folder ? "file://" + sheet.folder.split("/").map(encodeURIComponent).join("/") + "/" : ""
        color: sheet.ink
        selectedTextColor: Kirigami.Theme.highlightedTextColor
        placeholderText: i18n("Write here")
        placeholderTextColor: Qt.rgba(sheet.ink.r, sheet.ink.g, sheet.ink.b, 0.6)
        leftPadding: Kirigami.Units.smallSpacing
        rightPadding: Kirigami.Units.smallSpacing
        background: FieldBackground {
            active: editor.activeFocus
            ink: sheet.ink
            opacity: sheet.editing ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic }
            }
        }
        onLinkActivated: link => Qt.openUrlExternally(link)
        Keys.onPressed: event => sheet.keyPressed(event)
        Keys.onEscapePressed: sheet.forceActiveFocus()
        onTextChanged: {
            if (!sheet.editing) return
            sheet.source = text
            saveTimer.restart()
        }
        onActiveFocusChanged: {
            if (activeFocus) {
                sheet.edit(null)
                sheet.focused(editor)
                return
            }
            sheet.unfocused(editor)
            sheet.finish()
        }

        HoverHandler {
            cursorShape: editor.hoveredLink ? Qt.PointingHandCursor : Qt.IBeamCursor
        }

        TapHandler {
            enabled: !sheet.editing
            onTapped: eventPoint => {
                if (!editor.hoveredLink) sheet.edit(eventPoint.position)
            }
        }

        Timer {
            id: saveTimer
            interval: 700
            onTriggered: sheet.edited(sheet.source)
        }
    }
}
