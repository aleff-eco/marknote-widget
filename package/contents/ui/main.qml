import QtQuick
import QtCore
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami
import "Colors.js" as Colors
import "Markdown.js" as Markdown

PlasmoidItem {
    id: root

    readonly property string customFolder: Plasmoid.configuration.folder.trim().replace(/\/+$/, "")
    property string base: ""
    readonly property string note: Plasmoid.configuration.note
    readonly property string path: base + "/" + note
    readonly property string folder: path.substring(0, path.lastIndexOf("/"))
    readonly property string notebook: note.indexOf("/") > 0 ? note.substring(0, note.lastIndexOf("/")) : ""
    readonly property string noteName: note ? note.substring(note.lastIndexOf("/") + 1).replace(/\.md$/, "") : i18n("Choose a list")
    readonly property bool valid: base !== "" && /\.md$/.test(note) && !note.startsWith("/") && !/(^|\/)\.\.(\/|$)/.test(note)
    readonly property bool freeForm: Plasmoid.configuration.freeNotes.indexOf(note) >= 0
    readonly property var noteColor: Colors.find(Plasmoid.configuration.color)
    readonly property color ink: noteColor ? noteColor.text : Kirigami.Theme.textColor

    property var notes: []
    property bool newBase: false
    property string noteTitle: noteName
    property int titleIndex: -1
    property int doneCount: 0
    property int total: 0
    property string saved: ""
    property string latest: ""
    property string stamp: ""
    property string freeText: ""
    property int reload: 0
    property bool loaded: false
    property bool exists: true
    property bool writing: false
    property bool reordered: false
    property string error: ""
    property var activeField: null
    property int activeRow: -1
    property var callbacks: ({})
    property var queue: []
    property int sequence: 0
    property int generation: 0
    property int revision: 0

    preferredRepresentation: Plasmoid.formFactor === PlasmaCore.Types.Planar ? fullRepresentation : compactRepresentation
    Plasmoid.icon: "org.kde.marknote"
    Plasmoid.backgroundHints: noteColor ? PlasmaCore.Types.NoBackground : (PlasmaCore.Types.DefaultBackground | PlasmaCore.Types.ConfigurableBackground)
    toolTipMainText: noteTitle
    toolTipSubText: total ? i18n("%1 of %2 done", doneCount, total) : ""

    onNoteChanged: restart()

    onBaseChanged: {
        notes = []
        newBase = true
        restart()
        listNotes()
    }

    onCustomFolderChanged: resolveBase()

    onFreeFormChanged: Qt.callLater(() => load(latest))

    Component.onCompleted: resolveBase()

    ListModel { id: blocks }

    P5Support.DataSource {
        id: shell
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            const done = root.callbacks[source]
            delete root.callbacks[source]
            if (done) done(data["exit code"] === 0, data.stdout, data["exit code"])
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.read()
    }

    Timer {
        id: errorTimer
        interval: 8000
        onTriggered: root.error = ""
    }

    function quote(text) {
        return "'" + text.replace(/'/g, "'\\''") + "'"
    }

    function run(command, done) {
        const source = command + " #" + (++sequence)
        callbacks[source] = done
        shell.connectSource(source)
    }

    function localPath(url) {
        return decodeURIComponent(url.toString().replace(/^file:\/\//, ""))
    }

    function resolveBase() {
        const home = localPath(StandardPaths.writableLocation(StandardPaths.HomeLocation))
        if (customFolder) {
            base = customFolder.replace(/^~(?=\/|$)/, home)
            return
        }
        const fallback = localPath(StandardPaths.writableLocation(StandardPaths.DocumentsLocation)) + "/Notes"
        run("for f in \"${XDG_CONFIG_HOME:-$HOME/.config}/marknoterc\" \"$HOME/.var/app/org.kde.marknote/config/marknoterc\"; do [ -f \"$f\" ] && exec kreadconfig6 --file \"$f\" --group General --key storage; done", (ok, output) => {
            if (customFolder) return
            const line = output.replace(/\n+$/, "")
            const stored = (line.startsWith("file://") ? localPath(line) : line).replace(/\/+$/, "")
            base = ok && stored.startsWith("/") ? stored : fallback
        })
    }

    function restart() {
        generation++
        loaded = false
        saved = ""
        latest = ""
        stamp = ""
        blocks.clear()
        count()
        read()
    }

    function read() {
        if (!valid || newBase || writing || queue.length) return
        const gen = generation, rev = revision
        run("[ -e " + quote(path) + " ] || exit 3; stat -L -c '%y %s' " + quote(path) + " && cat " + quote(path), (ok, output, code) => {
            if (gen !== generation || rev !== revision || writing) return
            const first = !loaded
            if (!ok && code !== 3) {
                if (first) error = i18n("Couldn't read the note")
                return
            }
            exists = ok
            if (!ok && !first) return
            loaded = true
            if (first) error = ""
            const lineBreak = output.indexOf("\n")
            const fileStamp = ok ? output.substring(0, lineBreak) : ""
            if (!ok) output = ""
            else output = output.substring(lineBreak + 1)
            if (!first && (editing() || (output === saved && fileStamp === stamp))) return
            stamp = fileStamp
            saved = output
            latest = output
            load(output)
        })
    }

    function listNotes() {
        if (!base) return
        const from = base
        run("[ -d " + quote(base) + " ] || exit 4; cd " + quote(base) + " && find . -mindepth 1 -name '.*' -prune -o -xtype f -name '*.md' -printf '%P\\n' 2>/dev/null; exit 0", (ok, output, code) => {
            if (from !== base) return
            const check = newBase
            newBase = false
            if (!ok) {
                notes = []
                if (check) read()
                return
            }
            notes = output.split("\n").filter(n => n).sort(naturalCompare)
            if (!note || (check && notes.indexOf(note) < 0)) {
                const chosen = notes.length ? notes[0] : ""
                if (chosen !== note) {
                    Plasmoid.configuration.note = chosen
                    return
                }
            }
            if (check) read()
        })
    }

    function naturalCompare(a, b) {
        const x = a.toLowerCase().split(/(\d+)/), y = b.toLowerCase().split(/(\d+)/)
        for (let i = 0; i < Math.min(x.length, y.length); i++) {
            if (x[i] === y[i]) continue
            return i % 2 ? Number(x[i]) - Number(y[i]) : x[i].localeCompare(y[i])
        }
        return x.length - y.length
    }

    function openMarknote() {
        run("kstart marknote", () => {})
    }

    function save(content) {
        if (!loaded || !valid) {
            load(saved)
            return
        }
        revision++
        latest = content.endsWith("\n") ? content : content + "\n"
        const request = { path: path, folder: folder, generation: generation, text: latest, stamp: stamp }
        queue = queue.filter(r => r.path !== request.path).concat([request])
        if (!writing) flushQueue()
    }

    function flushQueue() {
        if (!queue.length) return
        const request = queue[0]
        queue = queue.slice(1)
        writing = true
        const temp = request.path + ".tmp"
        const steps = chunks(request.text).map((part, n) => "printf '%s' " + quote(part) + (n ? " >> " : " > ") + quote(temp))
        steps[0] = "mkdir -p " + quote(request.folder) + " && " + steps[0]
        const expected = request.generation === generation ? stamp : request.stamp
        steps[steps.length - 1] += " && { [ ! -e " + quote(request.path) + " ] || [ \"$(stat -L -c '%y %s' " + quote(request.path) + ")\" = " + quote(expected) + " ] || { rm -f " + quote(temp) + "; exit 5; }; }"
            + " && t=$(readlink -f -- " + quote(request.path) + ") && { [ ! -e \"$t\" ] || chmod --reference=\"$t\" " + quote(temp) + " 2>/dev/null || true; } && mv -f " + quote(temp) + " \"$t\" && stat -L -c '%y %s' \"$t\""
        runInOrder(steps, (ok, output, code) => {
            writing = false
            if (request.generation === generation) {
                if (ok) {
                    saved = request.text
                    stamp = output.replace(/\n+$/, "")
                    exists = true
                    error = ""
                } else if (code === 5) {
                    saved = ""
                    error = i18n("The note changed outside the widget, so your last edit wasn't saved.")
                    errorTimer.restart()
                } else
                    error = i18n("Couldn't save the change")
            }
            flushQueue()
            if (!writing) read()
        })
    }

    function chunks(text) {
        const parts = []
        for (let i = 0; i < text.length;) {
            let end = Math.min(i + 20000, text.length)
            const c = text.charCodeAt(end - 1)
            if (end < text.length && c >= 0xD800 && c <= 0xDBFF) end--
            parts.push(text.slice(i, end))
            i = end
        }
        return parts
    }

    function runInOrder(steps, done) {
        run(steps[0], (ok, output, code) => ok && steps.length > 1 ? runInOrder(steps.slice(1), done) : done(ok, output, code))
    }

    function createNote(text, kind) {
        const clean = text.replace(/[\/\\]/g, "-").trim()
        if (!clean || !base) return
        const withNotebook = notes.find(n => n.indexOf("/") > 0)
        const targetNotebook = notebook || (withNotebook ? withNotebook.split("/")[0] : i18nc("@title default notebook folder", "Notes"))
        const relative = targetNotebook + "/" + clean + ".md"
        const target = base + "/" + relative
        const from = base
        run("mkdir -p " + quote(base + "/" + targetNotebook) + " && { [ -e " + quote(target) + " ] || printf '%s' " + quote("# " + clean + "\n\n") + " > " + quote(target) + "; }", ok => {
            if (from !== base) return
            if (!ok) {
                error = i18n("Couldn't create the list")
                return
            }
            if (kind === "free" && Plasmoid.configuration.freeNotes.indexOf(relative) < 0)
                Plasmoid.configuration.freeNotes = Plasmoid.configuration.freeNotes.concat([relative])
            Plasmoid.configuration.note = relative
            listNotes()
        })
    }

    function toggleMode() {
        const freeNotes = Plasmoid.configuration.freeNotes.slice()
        const i = freeNotes.indexOf(note)
        if (i >= 0) freeNotes.splice(i, 1)
        else freeNotes.push(note)
        Plasmoid.configuration.freeNotes = freeNotes
    }

    function editing() {
        const window = activeField ? activeField.Window.window : null
        return !!(window && window.active && activeField.activeFocus)
    }

    function load(text) {
        if (freeForm) {
            noteTitle = Markdown.freeTitle(text, noteName)
            total = 0
            freeText = text
            reload++
            return
        }
        blocks.clear()
        Markdown.parse(text).forEach(b => blocks.append(b))
        count()
    }

    function count() {
        let tasks = 0, done = 0, first = -1
        for (let i = 0; i < blocks.count; i++) {
            const b = blocks.get(i)
            if (b.type === "task") {
                tasks++
                if (b.done) done++
            }
            if (first === -1 && b.type !== "empty") first = i
        }
        total = tasks
        doneCount = done
        titleIndex = first >= 0 && blocks.get(first).type === "heading" && blocks.get(first).level === 1 ? first : -1
        noteTitle = titleIndex >= 0 ? blocks.get(titleIndex).text : noteName
    }

    function write() {
        count()
        const list = []
        for (let i = 0; i < blocks.count; i++) list.push(blocks.get(i))
        save(Markdown.serialize(list))
    }

    function isHidden(i, type) {
        return i === titleIndex || (titleIndex >= 0 && i === titleIndex + 1 && type === "empty")
    }

    function firstEditable() {
        if (titleIndex < 0) return 0
        const next = titleIndex + 1
        return next + (next < blocks.count && blocks.get(next).type === "empty" ? 1 : 0)
    }

    function toggle(i) {
        blocks.setProperty(i, "done", !blocks.get(i).done)
        write()
    }

    function edit(i, text) {
        if (i < 0 || i >= blocks.count) return
        const b = blocks.get(i)
        const clean = text.replace(/\n+/g, " ")
        if (!clean.trim() && b.type !== "empty" && b.type !== "code") return remove(i)
        if (clean === b.text) return
        if (b.type === "text" || b.type === "empty") blocks.set(i, Markdown.fromLine(clean))
        else blocks.setProperty(i, "text", clean)
        write()
    }

    function remove(i) {
        blocks.remove(i)
        if (i < activeRow) activeRow--
        else if (i === activeRow) activeRow = -1
        write()
    }

    function add(text) {
        const clean = text.trim()
        if (!clean) return
        const b = Markdown.create(clean)
        const i = b.type === "task" ? newTaskPosition() : blocks.count
        blocks.insert(i, b)
        write()
        return i
    }

    function newTaskPosition() {
        let firstDone = -1
        for (let i = blocks.count - 1; i >= firstEditable(); i--) {
            const b = blocks.get(i)
            if (b.type !== "task" || indentOf(b)) continue
            if (!b.done) return endOfItem(i)
            firstDone = i
        }
        return firstDone >= 0 ? firstDone : blocks.count
    }

    function indentOf(b) {
        return ((b.prefix + b.text).match(/^\s*/) || [""])[0].length
    }

    function endOfItem(i) {
        let j = i + 1
        while (j < blocks.count && blocks.get(j).type !== "empty" && indentOf(blocks.get(j)) > 0) j++
        return j
    }

    function convert(type) {
        if (freeForm) return convertLine(type)
        if (activeRow < 0 || activeRow >= blocks.count) return
        blocks.set(activeRow, Markdown.convert(blocks.get(activeRow), type))
        write()
    }

    function convertLine(type) {
        const field = activeField
        if (!field) return
        const text = field.text, cursor = field.cursorPosition
        const start = text.lastIndexOf("\n", cursor - 1) + 1
        const lineBreak = text.indexOf("\n", cursor)
        const end = lineBreak < 0 ? text.length : lineBreak
        const line = Markdown.convertLine(text.substring(start, end), type)
        field.remove(start, end)
        field.insert(start, line)
        field.cursorPosition = start + line.length
    }

    function move(from, to, saveNow) {
        if (from === to || to < firstEditable() || to >= blocks.count) return
        blocks.move(from, to, 1)
        if (activeRow === from) activeRow = to
        else if (from < activeRow && to >= activeRow) activeRow--
        else if (from > activeRow && to <= activeRow) activeRow++
        if (saveNow) write()
        else reordered = true
    }

    function drop() {
        if (!reordered) return
        reordered = false
        write()
    }

    function applyMark(mark) {
        const field = activeField
        if (!field) return
        const start = field.selectionStart, end = field.selectionEnd, size = mark.length
        if (start >= size && field.getText(start - size, start) === mark && field.getText(end, end + size) === mark) {
            field.remove(end, end + size)
            field.remove(start - size, start)
            field.select(start - size, end - size)
            return
        }
        const selection = field.selectedText
        field.remove(start, end)
        field.insert(start, mark + selection + mark)
        if (selection) field.select(start, start + selection.length + size * 2)
        else field.cursorPosition = start + size
    }

    function handleKey(event) {
        const step = event.key === Qt.Key_Up ? -1 : event.key === Qt.Key_Down ? 1 : 0
        if ((event.modifiers & Qt.AltModifier) && step && activeRow >= 0) {
            move(activeRow, activeRow + step, true)
            event.accepted = true
        } else if ((event.modifiers & Qt.ControlModifier) && (event.key === Qt.Key_B || event.key === Qt.Key_I)) {
            applyMark(event.key === Qt.Key_B ? "**" : "*")
            event.accepted = true
        }
    }

    function focusField(field, row) {
        activeField = field
        activeRow = row
    }

    function blurField(field) {
        if (activeField !== field) return
        activeField = null
        activeRow = -1
    }

    fullRepresentation: Item {
        id: canvas

        Layout.preferredWidth: Kirigami.Units.gridUnit * 20
        Layout.preferredHeight: Kirigami.Units.gridUnit * 18
        Layout.minimumWidth: Kirigami.Units.gridUnit * 12
        Layout.minimumHeight: Kirigami.Units.gridUnit * 9
        Kirigami.Theme.inherit: !root.noteColor

        Binding {
            target: canvas.Kirigami.Theme
            property: "textColor"
            value: root.ink
            when: !!root.noteColor
        }

        Binding {
            target: canvas.Kirigami.Theme
            property: "backgroundColor"
            value: root.noteColor ? root.noteColor.background : "transparent"
            when: !!root.noteColor
        }

        Kirigami.ShadowedRectangle {
            anchors.fill: parent
            visible: !!root.noteColor
            color: root.noteColor ? root.noteColor.background : "transparent"
            radius: Kirigami.Units.cornerRadius * 2
            shadow.size: Kirigami.Units.gridUnit / 2
            shadow.yOffset: 2
            shadow.color: Qt.rgba(0, 0, 0, 0.22)

            Behavior on color {
                ColorAnimation { duration: Kirigami.Units.longDuration }
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: root.noteColor ? Kirigami.Units.largeSpacing : 0
            spacing: Kirigami.Units.smallSpacing

            Header {
                Layout.fillWidth: true
                title: root.noteTitle
                notes: root.notes
                freeNotes: Plasmoid.configuration.freeNotes
                note: root.note
                freeForm: root.freeForm
                editing: !!root.activeField
                canConvert: root.activeRow >= 0 || (root.freeForm && !!root.activeField)
                doneCount: root.doneCount
                total: root.total
                onMenuOpened: root.listNotes()
                onNoteChosen: n => Plasmoid.configuration.note = n
                onModeToggled: root.toggleMode()
                onCreated: (name, kind) => root.createNote(name, kind)
                onMarkRequested: mark => root.applyMark(mark)
                onTypeRequested: type => root.convert(type)
                onOpenRequested: root.openMarknote()
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: !root.freeForm
                enabled: root.loaded

                PlasmaComponents.ScrollView {
                    anchors.fill: parent
                    PlasmaComponents.ScrollBar.horizontal.policy: PlasmaComponents.ScrollBar.AlwaysOff

                    ListView {
                        id: list
                        model: blocks
                        clip: true
                        contentWidth: width
                        boundsBehavior: Flickable.StopAtBounds

                        add: Transition {
                            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic }
                        }
                        remove: Transition {
                            NumberAnimation { property: "opacity"; to: 0; duration: Kirigami.Units.shortDuration; easing.type: Easing.InCubic }
                        }
                        displaced: Transition {
                            NumberAnimation { property: "y"; duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic }
                        }

                        delegate: Block {
                            hidden: root.isHidden(index, type)
                            ink: root.ink
                            onToggled: root.toggle(index)
                            onEdited: text => root.edit(index, text)
                            onRemoved: root.remove(index)
                            onMoved: (from, to) => root.move(from, to, false)
                            onDropped: root.drop()
                            onFocused: field => root.focusField(field, index)
                            onUnfocused: field => root.blurField(field)
                            onKeyPressed: event => root.handleKey(event)
                        }
                    }
                }

                PlasmaExtras.PlaceholderMessage {
                    anchors.centerIn: parent
                    width: parent.width - Kirigami.Units.gridUnit * 2
                    visible: root.total === 0 && blocks.count <= root.firstEditable()
                    iconName: !root.note ? "org.kde.marknote" : root.exists ? "checkmark" : "document-close"
                    text: !root.note ? i18n("No lists yet") : root.exists ? i18n("Empty list") : i18n("Note not found")
                    explanation: !root.note ? i18n("Create one from the menu above") : root.exists ? i18n("Type below to add a task") : root.path
                }
            }

            FreeEditor {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: root.freeForm
                enabled: root.loaded
                text: root.freeText
                folder: root.folder
                reload: root.reload
                ink: root.ink
                onEdited: text => root.save(text)
                onFocused: field => root.focusField(field, -1)
                onUnfocused: field => root.blurField(field)
                onKeyPressed: event => root.handleKey(event)
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                visible: root.error !== ""
                text: root.error
                color: Kirigami.Theme.negativeTextColor
                wrapMode: Text.Wrap
            }

            QQC2.TextField {
                id: newTask
                Layout.fillWidth: true
                visible: !root.freeForm
                enabled: root.loaded
                implicitHeight: Kirigami.Units.gridUnit * 2
                leftPadding: Kirigami.Units.largeSpacing
                placeholderText: i18n("Add a task")
                placeholderTextColor: Qt.rgba(root.ink.r, root.ink.g, root.ink.b, 0.6)
                color: root.ink
                background: FieldBackground {
                    active: newTask.activeFocus
                    ink: root.ink
                }
                Keys.onPressed: event => root.handleKey(event)
                onActiveFocusChanged: activeFocus ? root.focusField(newTask, -1) : root.blurField(newTask)
                onAccepted: {
                    if (text.trim().toLowerCase() === "aleff eco") {
                        text = ""
                        credits.open()
                        return
                    }
                    const i = root.add(text)
                    text = ""
                    if (i !== undefined) list.positionViewAtIndex(i, ListView.Contain)
                }
            }
        }

        Credits {
            id: credits
            anchors.fill: parent
        }
    }
}
