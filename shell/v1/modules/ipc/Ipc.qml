import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.config
import qs.services

Scope {
    Connections {
        target: Recorder
        function onNameRequested() { ShellState.open("recordname"); }
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { ShellState.toggle("launcher"); }
        function open(): void { ShellState.open("launcher"); }
        function close(): void { ShellState.close("launcher"); }
    }

    IpcHandler {
        target: "clipboard"
        function toggle(): void { ShellState.toggle("clipboard"); }
        function open(): void { ShellState.open("clipboard"); }
        function close(): void { ShellState.close("clipboard"); }
    }

    IpcHandler {
        target: "wallpaper"
        function toggle(): void { ShellState.toggle("wallpaper"); }
        function open(): void { ShellState.open("wallpaper"); }
        function close(): void { ShellState.close("wallpaper"); }
        function random(): void { Wallpaper.applyRandom(); }
    }

    IpcHandler {
        target: "theme"
        function toggle(): void { ShellState.toggle("themes"); }
        function open(): void { ShellState.open("themes"); }
        function close(): void { ShellState.close("themes"); }
        function apply(id: string): void { ThemeManager.apply(id); }
        // Rebuild the dynamic theme from the wallpaper and apply it. mode: dark | light | auto,
        // scheme: tonal-spot | vibrant | expressive | fidelity | content | fruit-salad | rainbow |
        // neutral | monochrome; "" keeps the last one
        function dynamic(mode: string, scheme: string): void { ThemeManager.applyDynamic(mode, scheme, ""); }
        function current(): string { return ThemeManager.current; }
        function list(): string { return ThemeManager.themes.map(t => t.id).join("\n"); }
    }

    IpcHandler {
        target: "logintheme"
        function toggle(): void { ShellState.toggle("logintheme"); }
        function open(): void { ShellState.open("logintheme"); }
        function close(): void { ShellState.close("logintheme"); }
        function apply(id: string): void { LoginTheme.apply(id); }
        function current(): string { return LoginTheme.active; }
        function list(): string { return LoginTheme.themes.map(t => t.id).join("\n"); }
    }

    // Referenced here so the polkit agent registers at startup, not on first use.
    readonly property bool polkitAgent: Polkit.registered

    // qs ipc call overview next|prev|commit|cancel (no key; Alt + Tab is snappy-switcher): the
    // workspace overview, opened by next or prev and moved through by them while open
    IpcHandler {
        target: "overview"
        function next(): void { Overview.next(); }
        function prev(): void { Overview.prev(); }
        function commit(): void { Overview.commit(); }
        function cancel(): void { Overview.cancel(); }
    }

    // qs ipc call media toggle|open|close (Super + P): the music player on its own
    IpcHandler {
        target: "media"
        function toggle(): void { ShellState.toggle("media"); }
        function open(): void { ShellState.open("media"); }
        function close(): void { ShellState.close("media"); }
    }

    // qs ipc call performance toggle|open|close (Super + M)
    IpcHandler {
        target: "performance"
        function toggle(): void { ShellState.toggle("performance"); }
        function open(): void { ShellState.open("performance"); }
        function close(): void { ShellState.close("performance"); }
    }

    IpcHandler {
        target: "keybinds"
        function toggle(): void { ShellState.toggle("keybinds"); }
        function open(): void { ShellState.open("keybinds"); }
        function close(): void { ShellState.close("keybinds"); }
    }

    IpcHandler {
        target: "videos"
        function toggle(): void { ShellState.toggle("videos"); }
        function open(): void { ShellState.open("videos"); }
        function close(): void { ShellState.close("videos"); }
    }

    IpcHandler {
        target: "bar"
        function toggle(): string { Layout.toggle(); return Layout.mode; }
        function simple(): string { Layout.setMode("bar"); return Layout.mode; }
        function island(): string { Layout.setMode("island"); return Layout.mode; }
        function status(): string { return Layout.mode; }
        // The control center, which bar mode otherwise only opens by clicking the bar
        function panel(): string { ShellState.panel = !ShellState.panel; return ShellState.panel ? "open" : "closed"; }
    }

    // pill / bar: the names shell.json uses for the shape; hypr/bindings.lua calls this
    // target (Alt + Shift + B)
    IpcHandler {
        target: "layout"
        function toggle(): string { Layout.toggle(); return status(); }
        function pill(): string { Layout.setMode("island"); return status(); }
        function bar(): string { Layout.setMode("bar"); return status(); }
        function status(): string { return Layout.mode === "bar" ? "bar" : "pill"; }
    }

    IpcHandler {
        target: "controlcenter"
        function toggle(): void { ShellState.panel = !ShellState.panel; }
        function open(): void { ShellState.panel = true; }
        function close(): void { ShellState.panel = false; }
    }

    // qs ipc call nightlight toggle|on|off|status
    IpcHandler {
        target: "nightlight"
        function toggle(): bool { NightLight.toggle(); return NightLight.enabled; }
        function on(): bool { NightLight.setEnabled(true); return true; }
        function off(): bool { NightLight.setEnabled(false); return false; }
        function status(): bool { return NightLight.enabled; }
    }

    // qs ipc call settings toggle|open|close: the settings drawer (Super + ,)
    IpcHandler {
        target: "settings"
        function toggle(): void { ShellState.toggleSettings(); }
        function open(): void { ShellState.openSettings(); }
        function close(): void { ShellState.settings = false; }
    }

    // qs ipc call battery status | testLow | testCritical: the level and the warning levels, and
    // the two low-battery notifications sent now, to see what they look like
    IpcHandler {
        target: "battery"
        function status(): string {
            return `${Battery.percent}% ${Battery.discharging ? "discharging" : "not discharging"}; `
                + `warns at ${Settings.batteryLow}% and ${Settings.batteryCritical}%`;
        }
        function testLow(): void { Battery.warn(1); }
        function testCritical(): void { Battery.warn(2); }
    }

    IpcHandler {
        target: "loginvideo"
        function toggle(): void { ShellState.toggle("loginvideo"); }
        function open(): void { ShellState.open("loginvideo"); }
        function close(): void { ShellState.close("loginvideo"); }
        function current(): string { return LoginVideo.current; }
    }

    IpcHandler {
        target: "camera"
        function toggle(): void { ShellState.toggle("camera"); }
        function open(): void { ShellState.open("camera"); }
        function close(): void { ShellState.close("camera"); }
    }

    IpcHandler {
        target: "player"
        function play(path: string): void { Player.play(path, [path]); }
        function stop(): void { Player.close(); }
        function next(): void { Player.next(); }
        function previous(): void { Player.previous(); }
        function loop(): string { Player.cycleLoop(); return Player.loop; }
        function speed(step: int): string { Player.cycleSpeed(step); return Player.speed + "x"; }
        function status(): string { return Player.playing ? `${Player.title} · loop ${Player.loop} · ${Player.speed}x` : "idle"; }
    }

    IpcHandler {
        target: "session"
        function toggle(): void { ShellState.toggle("power"); }
        function open(): void { ShellState.open("power"); }
        function close(): void { ShellState.close("power"); }
        function lock(): void { Session.run("lock"); }
    }

    IpcHandler {
        target: "recorder"
        function toggle(): void { Recorder.toggle(); }
        function stop(): void { Recorder.stop(); }
        function status(): string { return Recorder.recording ? `recording ${Recorder.formatElapsed(Recorder.elapsed)}` : Recorder.finishing ? "saving" : "idle"; }
    }

    IpcHandler {
        target: "colorpicker"
        function pick(): void { ColorPicker.start(); }
        function cancel(): void { ColorPicker.cancel(); }
        function last(): string { return ColorPicker.history[0] ?? ""; }
    }

    IpcHandler {
        target: "emoji"
        function toggle(): void { ShellState.toggle("emoji"); }
        function open(): void { ShellState.open("emoji"); }
        function close(): void { ShellState.close("emoji"); }
    }

    IpcHandler {
        target: "secrets"
        function toggle(): void { ShellState.toggle("secrets"); }
        function open(): void { ShellState.open("secrets"); }
        function close(): void { ShellState.close("secrets"); }
        function list(): string { return Secrets.entries.map(e => e.key).join("\n"); }
    }

    IpcHandler {
        target: "mpd"
        function toggle(): void { Mpd.toggle(); }
        function next(): void { Mpd.next(); }
        function previous(): void { Mpd.previous(); }
        function status(): string { return Mpd.connected ? `${Mpd.state}: ${Mpd.title}` : "disconnected"; }
    }

    IpcHandler {
        target: "notifications"
        function toggleDnd(): void { Notifications.toggleDnd(); }
        function dnd(): bool { return Notifications.dnd; }
        function clear(): void { Notifications.clearAll(); }
        function count(): int { return Notifications.count; }
        function unread(): int { return Notifications.unread; }
    }

    IpcHandler {
        target: "screenshot"
        function region(): void { Screenshot.start("region"); }
        function window(): void { Screenshot.start("window"); }
        function screen(): void { Screenshot.start("screen"); }
        function cancel(): void { Screenshot.cancel(); }
    }

    GlobalShortcut {
        name: "launcher"
        description: "Toggle the app launcher"
        onPressed: ShellState.toggle("launcher")
    }

    GlobalShortcut {
        name: "clipboard"
        description: "Toggle clipboard history"
        onPressed: ShellState.toggle("clipboard")
    }

    GlobalShortcut {
        name: "wallpaper"
        description: "Toggle wallpaper switcher"
        onPressed: ShellState.toggle("wallpaper")
    }

    GlobalShortcut {
        name: "themes"
        description: "Toggle theme switcher"
        onPressed: ShellState.toggle("themes")
    }

    GlobalShortcut {
        name: "recorder"
        description: "Start or stop screen recording"
        onPressed: Recorder.toggle()
    }

    GlobalShortcut {
        name: "colorpicker"
        description: "Pick a color from the screen"
        onPressed: ColorPicker.start()
    }

    GlobalShortcut {
        name: "emoji"
        description: "Toggle emoji picker"
        onPressed: ShellState.toggle("emoji")
    }

    GlobalShortcut {
        name: "secrets"
        description: "Toggle the secrets picker"
        onPressed: ShellState.toggle("secrets")
    }

    GlobalShortcut {
        name: "power"
        description: "Toggle power menu"
        onPressed: ShellState.toggle("power")
    }

    GlobalShortcut {
        name: "screenshot"
        description: "Take a screenshot"
        onPressed: Screenshot.start("region")
    }
}
