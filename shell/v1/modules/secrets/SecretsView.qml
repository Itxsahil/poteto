pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.components
import qs.services

// Searches the secrets file (services/Secrets.qml) and copies a value. Typing KEY=value instead
// of a search adds it (or updates KEY), optionally under a group: api/KEY=value.
Item {
    id: root

    property bool active: false
    property int selected: 0
    // The key whose value is shown in full; everything else is masked
    property string revealed: ""
    // Delete asks twice: the key the first Del was pressed on
    property string confirmDelete: ""
    property string flash: ""

    readonly property string query: search.text.trim()
    // "api/OPENAI_KEY=sk-..." → { group: "api", key: "OPENAI_KEY", value: "sk-...", valid, exists }
    readonly property var draft: {
        const eq = query.indexOf("=");
        if (eq <= 0)
            return null;
        let name = query.slice(0, eq).trim().replace(/^export\s+/, "");
        const value = query.slice(eq + 1).trim();
        const slash = name.lastIndexOf("/");
        const group = slash > 0 ? name.slice(0, slash).trim() : "";
        name = name.slice(slash + 1).trim();
        return {
            group: group,
            key: name,
            value: value,
            valid: Secrets.validKey(name) && value !== "",
            exists: Secrets.entries.some(e => e.key === name)
        };
    }
    readonly property var results: {
        const words = (draft ? draft.key : query).toLowerCase().split(/\s+/).filter(w => w);
        if (!words.length)
            return Secrets.entries;
        const scored = [];
        for (const e of Secrets.entries) {
            const s = score(e, words);
            if (s > 0)
                scored.push({ e: e, s: s });
        }
        scored.sort((a, b) => b.s - a.s || a.e.line - b.e.line);
        return scored.map(x => x.e);
    }
    readonly property var current: results[selected] ?? null

    signal closeRequested()

    implicitWidth: 720
    implicitHeight: 460

    // Every word has to match somewhere: the key counts most, then its group, then the value
    function score(e: var, words: var): real {
        const key = e.key.toLowerCase();
        const group = e.group.toLowerCase();
        const value = e.value.toLowerCase();
        let total = 0;
        for (const w of words) {
            if (key.startsWith(w))
                total += 4;
            else if (key.includes(w))
                total += 3;
            else if (group.includes(w))
                total += 2;
            else if (subsequence(key, w))
                total += 1;
            else if (value.includes(w))
                total += 0.5;
            else
                return 0;
        }
        return total;
    }

    // "oak" finds OPENAI_API_KEY: the letters in order, anything between them
    function subsequence(text: string, word: string): bool {
        let at = 0;
        for (const ch of word) {
            at = text.indexOf(ch, at);
            if (at < 0)
                return false;
            at++;
        }
        return true;
    }

    function masked(value: string): string {
        if (value.length <= 10)
            return "•".repeat(Math.min(value.length, 8));
        return value.slice(0, 4) + "••••••" + value.slice(-4);
    }

    function move(delta: int): void {
        if (results.length === 0)
            return;
        selected = Math.max(0, Math.min(results.length - 1, selected + delta));
        list.positionViewAtIndex(selected, ListView.Contain);
        confirmDelete = "";
    }

    function copyCurrent(asLine: bool): void {
        if (!current)
            return;
        Secrets.copy(current.key, asLine ? `${current.key}=${current.value}` : current.value);
        closeRequested();
    }

    function saveDraft(): void {
        if (!draft?.valid)
            return;
        const key = draft.key;
        Secrets.set(key, draft.value, draft.group);
        search.text = key;
        showFlash(draft?.exists ? `Updated ${key}` : `Saved ${key}`);
    }

    function deleteCurrent(): void {
        if (!current)
            return;
        if (confirmDelete !== current.key) {
            confirmDelete = current.key;
            confirmReset.restart();
            return;
        }
        const key = current.key;
        confirmDelete = "";
        Secrets.remove(key);
        selected = Math.min(selected, Math.max(0, results.length - 1));
        showFlash(`Deleted ${key}`);
    }

    function showFlash(text: string): void {
        flash = text;
        flashTimer.restart();
    }

    onActiveChanged: {
        if (active) {
            search.clear();
            selected = 0;
            revealed = "";
            confirmDelete = "";
            list.positionViewAtBeginning();
            search.focusInput();
        } else {
            // Nothing stays readable on screen once the view is gone
            revealed = "";
        }
    }
    onResultsChanged: {
        selected = 0;
        list.positionViewAtBeginning();
    }

    Timer {
        id: flashTimer
        interval: 1600
        onTriggered: root.flash = ""
    }

    Timer {
        id: confirmReset
        interval: 3000
        onTriggered: root.confirmDelete = ""
    }

    SearchField {
        id: search
        width: parent.width
        placeholder: "Search secrets, or type KEY=value to add one"
        onKeyPressed: event => {
            const ctrl = event.modifiers & Qt.ControlModifier;
            const shift = event.modifiers & Qt.ShiftModifier;
            if (event.key === Qt.Key_Escape) {
                root.closeRequested();
            } else if (event.key === Qt.Key_Down || (ctrl && event.key === Qt.Key_J)) {
                root.move(1);
            } else if (event.key === Qt.Key_Up || (ctrl && event.key === Qt.Key_K)) {
                root.move(-1);
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                if (root.draft)
                    root.saveDraft();
                else
                    root.copyCurrent(shift);
            } else if (event.key === Qt.Key_Tab) {
                if (root.current)
                    root.revealed = root.revealed === root.current.key ? "" : root.current.key;
            } else if (ctrl && event.key === Qt.Key_E) {
                Secrets.openFile(root.current ? root.current.line + 1 : 1);
                root.closeRequested();
            } else if (event.key === Qt.Key_Delete && !root.draft) {
                root.deleteCurrent();
            } else {
                return;
            }
            event.accepted = true;
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.flash || `${root.results.length}`
            color: root.flash ? Theme.accent : Theme.textSecondary
            font.pixelSize: root.flash ? 12 : 11
            font.weight: root.flash ? Font.DemiBold : Font.Normal
            font.family: Theme.fontFamily
        }
    }

    // What Enter will do with KEY=value
    Rectangle {
        id: draftCard
        anchors.top: search.bottom
        anchors.topMargin: 10
        width: parent.width
        height: root.draft ? 52 : 0
        visible: height > 0
        radius: Tokens.radius.row
        color: Theme.tileBg
        border.width: 1
        border.color: root.draft?.valid ? Theme.accent : Theme.danger
        clip: true

        Column {
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Text {
                width: parent.width
                elide: Text.ElideRight
                text: !root.draft ? ""
                    : !Secrets.validKey(root.draft.key) ? "Keys use letters, digits and _ (OPENAI_API_KEY)"
                    : !root.draft.value ? `Type the value after ${root.draft.key}=`
                    : root.draft.exists ? `↵ update ${root.draft.key}`
                    : `↵ save ${root.draft.key}` + (root.draft.group ? ` in ${root.draft.group}` : "")
                color: root.draft?.valid ? Theme.textPrimary : Theme.danger
                font.pixelSize: 13
                font.weight: Font.DemiBold
                font.family: Theme.fontFamily
            }

            Text {
                text: root.draft?.exists ? "It already exists: its old value is replaced" : "Added to ~/.config/poteto/secrets.env"
                color: Theme.textSecondary
                font.pixelSize: 11
                font.family: Theme.fontFamily
            }
        }
    }

    Item {
        id: body
        anchors.top: draftCard.bottom
        anchors.topMargin: 10
        anchors.bottom: footer.top
        anchors.bottomMargin: 8
        width: parent.width

        Column {
            anchors.centerIn: parent
            width: parent.width - 40
            spacing: 6
            visible: root.results.length === 0 && !root.draft

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: root.query ? "Nothing matches" : "No secrets yet"
                color: Theme.textPrimary
                font.pixelSize: 14
                font.weight: Font.DemiBold
                font.family: Theme.fontFamily
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: "Type  KEY=value  and press Enter to add one, or  group/KEY=value  to file it under a group"
                color: Theme.textSecondary
                font.pixelSize: 12
                font.family: Theme.fontFamily
            }
        }

        ListView {
            id: list
            anchors.fill: parent
            clip: true
            spacing: 4
            visible: root.results.length > 0
            model: root.results
            boundsBehavior: Flickable.StopAtBounds
            reuseItems: true

            delegate: Rectangle {
                id: row

                required property var modelData
                required property int index
                readonly property bool isSelected: index === root.selected
                readonly property bool isRevealed: root.revealed === modelData.key
                readonly property bool isDeleting: root.confirmDelete === modelData.key

                width: ListView.view.width
                height: 48
                radius: Tokens.radius.row
                color: isDeleting ? Qt.alpha(Theme.danger, 0.18)
                    : isSelected ? Theme.tileHover
                    : rowMouse.containsMouse ? Qt.alpha(Theme.tileHover, 0.5) : "transparent"
                Behavior on color { CAnim {} }

                Rectangle {
                    width: 3
                    height: parent.height - 20
                    radius: width / 2
                    anchors.left: parent.left
                    anchors.leftMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    color: row.isDeleting ? Theme.danger : Theme.accent
                    opacity: row.isSelected ? 1 : 0
                }

                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 18
                    anchors.right: groupChip.left
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: row.isDeleting ? `Press Del again to delete ${row.modelData.key}` : row.modelData.key
                        color: row.isDeleting ? Theme.danger : Theme.textPrimary
                        font.pixelSize: 13
                        font.weight: row.isSelected ? Font.DemiBold : Font.Normal
                        font.family: Theme.monoFamily
                    }

                    Text {
                        width: parent.width
                        elide: Text.ElideMiddle
                        text: row.isRevealed ? row.modelData.value : root.masked(row.modelData.value)
                        color: row.isRevealed ? Theme.accent : Theme.textSecondary
                        font.pixelSize: 11
                        font.family: Theme.monoFamily
                    }
                }

                Rectangle {
                    id: groupChip
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    visible: row.modelData.group !== ""
                    width: visible ? groupText.implicitWidth + 18 : 0
                    height: 22
                    radius: height / 2
                    color: Theme.controlBg

                    Text {
                        id: groupText
                        anchors.centerIn: parent
                        text: row.modelData.group
                        color: Theme.textSecondary
                        font.pixelSize: 10
                        font.family: Theme.fontFamily
                    }
                }

                MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onEntered: root.selected = row.index
                    onClicked: event => {
                        if (event.button === Qt.RightButton) {
                            root.revealed = row.isRevealed ? "" : row.modelData.key;
                            search.focusInput();
                        } else {
                            root.copyCurrent(event.modifiers & Qt.ShiftModifier);
                        }
                    }
                }
            }
        }
    }

    Item {
        id: footer
        anchors.bottom: parent.bottom
        width: parent.width
        height: 28

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            text: root.draft ? "↵ save   Esc close"
                : "↵ copy   ⇧↵ copy KEY=value   Tab show   Del delete   ^E edit file   Esc close"
            color: Theme.textSecondary
            font.pixelSize: 11
            font.family: Theme.fontFamily
        }
    }
}
