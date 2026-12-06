pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Secrets and API keys in one plain text file, ~/.config/poteto/secrets.env (mode 600):
//
//     ## api                       a "## " line names a group for the keys under it
//     OPENAI_API_KEY=sk-...
//     export GITHUB_TOKEN="ghp_..."  `export` and surrounding quotes are allowed
//
// Edits made by hand show up at once (the file is watched). The picker adds, updates and removes
// lines through here, keeping every other line, comment and blank as it was.
Singleton {
    id: root

    readonly property string file: Quickshell.env("HOME") + "/.config/poteto/secrets.env"
    readonly property string copyScript: Quickshell.shellDir + "/scripts/secret-copy"
    readonly property string terminal: "kitty"
    readonly property string editor: Quickshell.env("VISUAL") || Quickshell.env("EDITOR") || "nvim"

    // [{ key, value, group, line }] in file order; line is the 0-based line number
    property var entries: []
    property var lines: []
    property bool exists: false

    // KEY names as most .env files write them, so the file stays usable with `source` and dotenv
    function validKey(key: string): bool {
        return /^[A-Za-z_][A-Za-z0-9_.-]*$/.test(key);
    }

    function parse(text: string): void {
        const all = text.split("\n");
        if (all.length && all[all.length - 1] === "")
            all.pop();
        const list = [];
        let group = "";
        all.forEach((raw, i) => {
            const t = raw.trim();
            if (t.startsWith("## ")) {
                group = t.slice(3).trim();
                return;
            }
            if (!t || t.startsWith("#"))
                return;
            const body = t.replace(/^export\s+/, "");
            const eq = body.indexOf("=");
            if (eq <= 0)
                return;
            let value = body.slice(eq + 1).trim();
            if (value.length >= 2 && (value[0] === '"' || value[0] === "'") && value[value.length - 1] === value[0])
                value = value.slice(1, -1);
            list.push({ key: body.slice(0, eq).trim(), value: value, group: group, line: i });
        });
        lines = all;
        entries = list;
    }

    function write(newLines: var): void {
        fileView.setText(newLines.join("\n") + "\n");
        parse(newLines.join("\n"));
        exists = true;
    }

    // Adds KEY=value, or replaces the value of an existing KEY in place
    function set(key: string, value: string, group: string): void {
        if (!validKey(key) || value.includes("\n"))
            return;
        const next = lines.slice();
        const found = entries.find(e => e.key === key);
        if (found) {
            next[found.line] = `${key}=${value}`;
        } else {
            // New keys go at the end of their group, which is added at the end if it is new.
            // Keys without a group go above the first group, so they don't fall into one
            const isHeading = l => l.trim().startsWith("## ");
            const heading = group ? next.findIndex(l => l.trim() === `## ${group}`) : -1;
            if (group && heading < 0) {
                if (next.length && next[next.length - 1].trim() !== "")
                    next.push("");
                next.push(`## ${group}`, `${key}=${value}`);
            } else if (group) {
                let at = heading + 1;
                while (at < next.length && !isHeading(next[at]))
                    at++;
                while (at > heading + 1 && next[at - 1].trim() === "")
                    at--;
                next.splice(at, 0, `${key}=${value}`);
            } else {
                let at = next.findIndex(isHeading);
                if (at < 0) {
                    next.push(`${key}=${value}`);
                } else {
                    while (at > 0 && next[at - 1].trim() === "")
                        at--;
                    next.splice(at, 0, `${key}=${value}`);
                }
            }
        }
        write(next);
    }

    function remove(key: string): void {
        const found = entries.find(e => e.key === key);
        if (!found)
            return;
        const next = lines.slice();
        next.splice(found.line, 1);
        write(next);
    }

    // The value reaches the script on stdin, never on a command line
    function copy(label: string, text: string): void {
        if (!text)
            return;
        copyProc.running = false;
        copyProc.label = label;
        copyProc.payload = text;
        copyProc.command = [copyScript, label];
        copyProc.running = true;
    }

    // The whole file in your editor, at the given line (1-based)
    function openFile(line: int): void {
        if (!exists)
            write(["# Secrets for the shell's picker (Alt + Shift + P): one KEY=value per line.",
                   "# A line starting with '## ' names a group for the keys under it.", ""]);
        Quickshell.execDetached([terminal, "--class", "poteto-secrets", "--title", "Secrets",
            editor, `+${Math.max(1, line)}`, file]);
    }

    FileView {
        id: fileView
        path: root.file
        atomicWrites: true
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            root.exists = true;
            root.parse(text());
        }
        // Only you can read it, also when this write is the one that created it
        onSaved: Quickshell.execDetached(["chmod", "600", root.file])
        onLoadFailed: {
            root.exists = false;
            root.parse("");
        }
    }

    Process {
        id: copyProc
        property string label: ""
        property string payload: ""
        stdinEnabled: true
        onStarted: {
            write(payload);
            payload = "";
            stdinEnabled = false;
        }
        onExited: stdinEnabled = true
    }
}
