# poteto

An opinionated Hyprland desktop built around a **dynamic island**: a notch hanging from the top
edge of the screen that shows the time, grows down into a control center on hover, and morphs
into the app launcher, clipboard history, emoji picker, wallpaper switcher, theme switcher and power menu.

Everything lives in this repository and is symlinked into `~/.config`.

```
poteto/
├── shell/
│   └── v1/            the shell (Quickshell / QML)            → ~/.config/quickshell
├── dotfiles/
│   ├── hypr/          Hyprland, keybinds, hyprlock            → ~/.config/hypr
│   └── firefox/       Firefox chrome and prefs                → your Firefox profile
├── themes/            color schemes + default wallpapers (found by the shell, no link)
├── login/             SDDM login themes, their setup script and root helper
├── apps/
│   └── settings/      the Settings launcher entry and icon    → ~/.local/share/applications
├── tools/             check (run before committing), notif-test
└── docs/              TODO.md, plan.txt
```

---

## Features

| | |
|---|---|
| **Simple bar mode** | `mod + Shift + B` swaps the notches for one flat bar across the top — workspaces, the playing track and status in a single strip that reserves its own space. The bar is the top of the screen frame, which carries on below it; everything the island opens still opens, hanging from the bottom of the bar; click the right of the bar for the control center. The choice is remembered (`style` in `~/.config/poteto/shell.json`; also in the settings drawer) |
| **Settings drawer** (`Super + ,`) | Slides in from the left edge as part of the surface: layout (island or bar), the workspaces and music pills, the theme and the dynamic theme's mode and style, night light and its warmth, Do Not Disturb and test notifications, and the low-battery warning levels. Every change is saved to `~/.config/poteto/shell.json` at once; Esc or a click outside closes it |
| **One surface** | A 10px frame around the whole screen with rounded inside corners, and the island and the side pills hanging from it, drawn as one shape by a shader (`shell/v1/shaders/surface.frag`): where a pill meets the frame it flows in with a round curve the size of the screen's corners, so the wallpaper showing through reads as one hole with every corner rounded alike, computed so it holds at any size and through every animation, under one shared shadow. Windows keep clear of the frame; it is not drawn over a fullscreen window. `Tokens.frameWidth` sets the width (0 turns it off), `Tokens.radius.screen` the corners, `Tokens.radius.flare` the curves where pills meet it |
| **Island (idle)** | A notch hanging from the top edge, flowing into the frame in round curves at both sides. The 12-hour clock, plus a red mic icon while the mic is muted and a pulsing dot while recording. Wi-Fi, battery and unread notifications are in the control center (and in bar mode, on the bar) |
| **Control center** (rest the pointer on the island, or click it to keep it open) | A compact bento grid: clock (click it for the calendar), battery with health, Wi-Fi, Bluetooth, Notifications and Night Light tiles (Night Light opens a warmth slider), and brightness, volume and microphone sliders (click the mic icon or right click to mute). The button beside volume and mic opens the Sound page, which lists every output and input, with unplugged ones greyed out |
| **Window switcher** (`mod + Tab`) | [snappy-switcher](https://github.com/OpalAayan/snappy-switcher), started with Hyprland: hold Alt, Tab / Shift+Tab through your windows, most recently used first, let go of Alt to go there. Its colors follow the theme; sizes and fonts are `~/.config/snappy-switcher/config.ini` |
| **Workspace overview** (`qs ipc call overview next`, unbound) | The screen dimmed, with a card per workspace that has windows (and the current one), each showing its windows live where they sit on the wallpaper. Tab / Shift+Tab or arrows move, Enter goes there |
| **Performance monitor** (`Super + M`) | Its own island view, like the control center: CPU with a one-minute graph, every thread's load and each core's temperature; memory and swap; the NVIDIA GPU (usage, VRAM, temperature, power; left asleep when it is, rather than woken to ask) and the Intel GPU's clock; disk space, SSD temperature and read/write speed; network speed; load, fan and battery draw; the busiest processes, with End (asked twice) for your own, never for the session's own (Hyprland, the shell, audio). It samples only while open (`scripts/sysstats`) |
| **Audio devices** | The button beside the volume and mic sliders opens the Sound page: every output and input as a row with an icon, the one in use checked, unplugged ones greyed out |
| **Wi-Fi page** | Scan, connect (with password), disconnect, forget |
| **Bluetooth page** | Scan, pair + connect, disconnect, forget, device battery |
| **OSD** | Volume, brightness and mic changes (including the Fn mic-mute key) briefly turn the island into a level bar |
| **Low-battery warnings** | On battery, a notification at 15% and a critical one at 5%, both shown even in Do Not Disturb, once per discharge; plugging in resets them. Levels are `batteryLow` / `batteryCritical` in `shell.json` (0 turns one off) |
| **Notifications** | Popups grow out of the bottom-right corner of the frame as part of the surface, newest nearest the corner. Each starts compact (title and one line): its chevron or a drag down opens it to the full text and its action buttons; swipe it sideways or middle-click it to dismiss; it times out on its own, pausing while the pointer is on it. A header with the count, a Do Not Disturb toggle and Clear all shows while the pointer is on the panel or two or more are up (Clear all only takes the popups off the screen; the history keeps them, and turning Do Not Disturb on there also clears the non-critical ones). Icons, images and markup are shown; history page and Do Not Disturb in the control center (remembered across restarts; also in the settings drawer); unread dot in the island |
| **Workspaces** | Separate notch top-left: click to switch, scroll to cycle. Settings (`Super + ,`) → Workspaces turns it off |
| **Music pill** | Small pill left of the center island: circular MPD album art (music icon when unavailable), four live visualizer bars while playing; click for media controls, right click for play/pause, Esc or click outside to close. Shown in island mode |
| **Status pill** | A notch top-right: MPD track with a live cava visualizer (click play/pause, right click next, middle click previous) and the date. Settings → Music and date turns it off; while recording, the stop button stays |
| **Media panel** (hover the status pill) | Album art, track, seek bar, play/pause, next/previous, shuffle, repeat (all / one) and MPD volume |
| **Launcher** | Fuzzy app search, terminal apps open in kitty, built-in calculator, and a **Keybindings** card when you type `key` |
| **Keybindings** | Searchable cheatsheet parsed live from `dotfiles/hypr/bindings.lua` plus the shell's own keys; flags combos bound twice |
| **Videos** | Every video under `~/Videos` in one grid with poster frames and durations, filtered by folder chips, like the wallpaper switcher |
| **Video player** | Qt Multimedia (FFmpeg) in its own window: seek bar, volume, speed, loop (off / one / all), subtitle tracks, the folder as playlist, `O` or the mpv button hands the file to mpv |
| **Camera** | Webcam in the island: live mirrored preview, shutter, 3s / 10s self-timer, photos to `~/Pictures/Camera`, thumbnail of the last shot; the camera is only powered while the view is open |
| **Emoji picker** | 1,900 emoji (Unicode 17) in 9 categories plus recently used, search by name, Enter to copy |
| **Secrets** (`mod + Shift + P`) | Your API keys and passwords in one `KEY=value` file, with search by key, group or value. Enter copies (masked on screen, kept out of clipboard history, cleared after 45 s); typing `KEY=value` adds or updates one (see [Secrets](#secrets)) |
| **Clipboard** | cliphist history with text and image previews, search, filters, delete |
| **Wallpapers** | Thumbnail grid of your wallpaper folders, applied with awww |
| **Themes** | Sixteen hand-made color schemes plus **Dynamic**, generated from the wallpaper (Material You through matugen), picked from a scrolling row of palette cards that preview on the whole shell as you browse. They restyle Quickshell, Hyprland borders, kitty, NvChad, VS Code, rmpc, hyprlock and (when supplied) the wallpaper; colors fade instead of jumping |
| **Power menu** | Lock, logout, suspend, hibernate, reboot, shutdown with letter keys; logout/reboot/shutdown ask for a second press |
| **Color picker** | Frozen-screen picker with a pixel magnifier, arrow-key nudging, HEX / RGB / HSL copy, a notification swatch and a recent-colors bar |
| **Screen recorder** | Whole screen or a region at native resolution and 60 fps (NVENC, falls back to x264), system audio and/or mic mixed in, recording timer with a stop button, a name prompt while it saves (Enter to save, Esc keeps the date name), notification with Open / Show in folder |
| **Screenshots** | Frozen-screen region / window / full-screen capture, saved and copied, with a draggable preview |
| **Login screen** | Switch the SDDM theme from a scrolling row of previews; asks for your password each time (see [Login screen](#login-screen-sddm)) |
| **Login video** | Pick the video that plays behind the login screen from `~/Videos/Hidamari`, as a grid of poster frames like the wallpaper switcher. The greeter cannot read a 700 home directory, so the file is published into the live theme by the same root helper, and asks for your password |
| **Password prompts** | Built-in polkit agent: any app asking for admin rights gets its password prompt in the island |

---

## Keybinds

`mod` is **Alt** (`var_mainMod` in `dotfiles/hypr/bindings.lua`).

| Keys | Action |
|---|---|
| `mod + Space` | App launcher / calculator |
| `mod + Tab` / `mod + Shift + Tab` | Window switcher (snappy-switcher): hold Alt, Tab through your windows, let go of Alt to go there |
| `mod + W` | Wallpaper switcher |
| `mod + T` | Theme switcher |
| `mod + Shift + T` | Login screen (SDDM) theme switcher |
| `mod + Shift + W` | Login screen background video |
| `mod + Shift + P` | Secrets: search, copy, add |
| `mod + Shift + V` | Videos |
| `mod + Shift + C` | Camera |
| `mod + /` | Keybinding cheatsheet |
| `Super + M` | Performance monitor |
| `Super + P` | Music player on its own: Space play/pause, ← → seek, N / P skip |
| `Super + ,` | Settings drawer, from the left edge |
| `Super + V` | Clipboard history |
| `Super + .` | Emoji picker |
| `Super + Shift + C` | Color picker |
| `Super + Shift + R` | Screen recorder (again to stop) |
| `Super + Shift + 3` | Screenshot (full screen) |
| `Super + Shift + 4` | Screenshot (region) |
| `mod + X` | Power menu (L lock · E logout · S suspend · H hibernate · R reboot · P shutdown) |
| `mod + Shift + ;` | Lock screen |
| `mod + B` | Border around the focused window on / off (remembered across reloads) |
| `mod + Shift + B` | Simple bar instead of the island's notches, and back |
| `mod + S` | Scrolling layout (columns on an endless strip) instead of dwindle, and back |
| Hover the island | Control center (opens after a moment, closes when the pointer leaves) |
| Click the island | Control center, kept open until you click elsewhere or press Esc |

The table above is the shell's own keys. `mod + /` lists **every** bind, window management
included, parsed live from `dotfiles/hypr/bindings.lua`, and flags any combo bound twice.

Window management worth knowing, since these moved: groups are `mod + G` (toggle),
`mod + Shift + G` (move out), `Super + H/J/K/L` (move into) and `Super + Tab` (cycle inside).
Fine resize is `mod + Ctrl + Shift + H/J/K/L`. These were written as `mod + ALT + …`, which folds
back to plain `mod` when `mainMod` is Alt, so they silently collided with the focus, workspace and
resize binds and never fired.

Inside the island views: arrows (or `Ctrl+H/J/K/L`) move, `Enter` applies, `Esc` or clicking
outside closes. The footer of each view lists its extra keys.

In the videos grid: `Enter` plays, `Shift+Enter` (or right click) hands it to mpv, `Tab` cycles the
folder chips, and typing filters by name or folder.

In the video window: `Space` play/pause, `←`/`→` 5s (`Shift` 60s), `↑`/`↓` volume, `M` mute,
`F` fullscreen, `N`/`P` next and previous, `R` loop (off → this video → the whole list),
`[`/`]` speed, `C` subtitle track, `O` reopen in mpv, `Esc` close.

---

## Requirements

Arch packages:

```sh
sudo pacman -S quickshell hyprland hyprlock awww kitty neovim \
  networkmanager bluez bluez-utils wireplumber upower brightnessctl \
  cliphist wl-clipboard grim imagemagick glib2 xdg-utils libnotify playerctl mpd cava \
  wf-recorder ffmpeg qt6-multimedia-ffmpeg \
  breeze-icons ttf-jetbrains-mono-nerd noto-fonts-emoji inter-font matugen
```

- **snappy-switcher** (AUR) is the Alt + Tab window switcher; Hyprland starts its daemon. Set
  `name = poteto.ini` under `[theme]` in `~/.config/snappy-switcher/config.ini` (and remove its
  color lines) so it follows the theme.
- **Quickshell 0.3+** is required: the code uses `import qs.*` modules and the built-in Bluetooth,
  PipeWire and UPower services.
- **Hyprland with the Lua config** (`hyprland.lua` / `bindings.lua`). Workspace clicks send Lua
  dispatches (`hl.dsp.focus({ workspace = N })`).
- **NvChad** (base46 themes) and **VS Code** (`code` on `PATH`) are optional; themes skip them if
  they are missing.
- `inter-font` is optional; without it the shell falls back to the default sans-serif font.
- **matugen** is optional: the Dynamic theme uses it for Material You colors, and falls back to a
  simpler built-in palette (ImageMagick only) without it.
- **MPD + cava** are optional. The shell talks to MPD on `127.0.0.1:6600` (or `MPD_HOST` / `MPD_PORT`).
  The visualizer needs a fifo output in `mpd.conf`:

  ```conf
  audio_output {
      type   "fifo"
      name   "Visualizer feed"
      path   "/tmp/mpd.fifo"
      format "44100:16:2"
  }
  ```
- **No other notification daemon** may run (dunst, mako, swaync). Quickshell registers
  `org.freedesktop.Notifications` itself. If dunst is installed, mask it so D-Bus cannot start it:
  `systemctl --user mask --now dunst.service`.
- **No other polkit agent** may run (hyprpolkitagent, polkit-gnome, polkit-kde-agent). Quickshell
  registers itself as the session's agent; a second one would take the prompts instead.
- **The camera** needs `qt6-multimedia-ffmpeg` (the same backend the video player uses) and a
  V4L2 webcam. Without one the view opens and says so.
- **SDDM** is optional; the login screen switcher needs `sddm` with its Qt 6 greeter and `polkit`.

---

## Installation

```sh
git clone <this repo> ~/Templates/poteto
cd ~/Templates/poteto

# Link the configs (back up anything that is already there first)
ln -s "$PWD/shell/v1"      ~/.config/quickshell
ln -s "$PWD/dotfiles/hypr" ~/.config/hypr
```

`themes/` and `login/` do **not** need a link. The shell finds them at the repo root, two folders
up from its own (`shell/v1/../../themes`, `shell/v1/../../login`).

The settings drawer is part of the shell (`Super + ,`). For a "Settings" entry in the launcher too:

```sh
ln -s "$PWD/apps/settings/dev.poteto.Settings.desktop" ~/.local/share/applications/
ln -s "$PWD/apps/settings/dev.poteto.Settings.svg" ~/.local/share/icons/hicolor/scalable/apps/
```

### Autostart

`dotfiles/hypr/hyprland.lua` already starts everything once Hyprland is up:

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("quickshell")
end)

hl.on("hyprland.start", function()
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)
```

Always start the shell as plain `quickshell` (or `qs`), never with `-p <path>`. The keybinds call
`qs ipc call …`, which only reaches the instance started from `~/.config/quickshell`.

The autostart sets `QT_FFMPEG_DECODING_HW_DEVICE_TYPES=vaapi` for the shell. Without it, the video
player asks the NVIDIA GPU to decode AV1; GPUs before RTX 30 cannot, and it plays nothing at all
rather than falling back. VAAPI keeps hardware h264 and lets AV1 decode in software. Start it the
same way by hand: `env QT_FFMPEG_DECODING_HW_DEVICE_TYPES=vaapi quickshell`.

### One-time app configuration

The theme system switches apps by pointing symlinks in `~/.cache/quickshell/theme/` at the chosen
theme. Each app has to read from those links once:

**kitty**: at the end of `~/.config/kitty/kitty.conf`, and remove any other color `include`:

```conf
include ~/.cache/quickshell/theme/kitty.conf
```

The terminal is frosted glass: see-through, with Hyprland blurring whatever is behind it
(`decoration:blur` in `dotfiles/hypr/hyprland.lua`). That covers everything running in it too — Neovim,
rmpc, btop. Set the opacity here rather than per theme, so every theme gets it; a theme can still
override it in its own `kitty/<id>.conf`. kitty only reads `dynamic_background_opacity` when a
window starts, so reopen any open terminals once after adding it:

```conf
background_opacity          0.80
dynamic_background_opacity  yes
```

**NvChad**: in `~/.config/nvim/lua/chadrc.lua`:

```lua
local ok, theme = pcall(dofile, vim.fn.expand("~/.cache/quickshell/theme/nvim.lua"))
local transparent = vim.uv.fs_stat(vim.fn.expand("~/.cache/quickshell/theme/nvim-transparent")) ~= nil

M.base46 = {
    theme = ok and theme or "gruvbox-material",
    transparency = transparent,   -- only themes with an nvim/transparent marker (anime)
}
```

**rmpc**: link the active theme into rmpc's theme folder and select it in `~/.config/rmpc/config.ron`:

```sh
ln -s ~/.cache/quickshell/theme/rmpc.ron ~/.config/rmpc/themes/quickshell.ron
```

```ron
theme: Some("quickshell"),
```

**Hyprland borders**: already done. `dotfiles/hypr/hyprland.lua` reads `active_border` and
`inactive_border` from `~/.cache/quickshell/theme/hyprland.lua`, falling back to fixed colors.

**hyprlock**: already done. `dotfiles/hypr/hyprlock.conf` starts with
`source = ~/.cache/quickshell/theme/hyprlock.conf` and uses `$accent`, `$surface`, `$text`,
`$time`, `$date`, `$warning` and `$danger`. Its background is `$wallpaper`, from
`~/.cache/quickshell/hyprlock-wallpaper.conf`, which the shell writes whenever the wallpaper changes
(and at start), so `hyprlock.conf` itself never changes.

**VS Code**: nothing to set up. `workbench.colorTheme` in `~/.config/Code/User/settings.json` is
rewritten on every switch. Install the VS Code theme extensions you want (see the table below).

On first start, if no theme has been applied yet, the shell applies **gruvbox-material**
automatically.

### Firefox (optional)

`dotfiles/firefox/` is a clean chrome for Firefox: compact tabs, square fields in the address bar, the page
as a rounded card inset under the toolbars, no lines between them, and only the buttons that earn
their place. It follows the system's light/dark mode live, and uses an accent color for focus rings,
selections, menu hover and Firefox's own buttons when one is supplied (below).
`userContent.css` does the same for Firefox's own pages (new tab, settings).

Link the three files into your profile — `about:profiles` shows its path,
`~/.config/mozilla/firefox/…` on current Firefox and `~/.mozilla/firefox/…` before that:

```sh
profile=~/.config/mozilla/firefox/xxxxxxxx.default-release
mkdir -p "$profile/chrome"
ln -s "$PWD/dotfiles/firefox/userChrome.css"  "$profile/chrome/userChrome.css"
ln -s "$PWD/dotfiles/firefox/userContent.css" "$profile/chrome/userContent.css"
ln -s "$PWD/dotfiles/firefox/user.js"         "$profile/user.js"
```

`user.js` turns on `toolkit.legacyUserProfileCustomizations.stylesheets`, lets websites follow
Firefox's light/dark mode, and asks for the theme's accent. Firefox re-applies it on every start,
so those prefs win over `about:preferences`; delete a line to hand it back. Changes land after a
full restart (`about:profiles` → **Restart normally…**), not a new window.

The accent comes from `chrome/poteto-accent.css` in the profile when that file exists (quickshell
v2 used to write it; v2 is gone, see the `v2-final` git tag). Without it, Firefox keeps its own
accent.

If Firefox stays dark in light mode, an older `user.js` forced it: reset `ui.systemUsesDarkTheme`
in `about:config`. Setting a pref in `user.js` stores it in the profile, so taking the line out of
`user.js` alone does not undo it.

---

## Themes

Each theme is a folder of ready-made files, and switching only moves symlinks. The one exception is
**Dynamic** (see below), whose folder is generated from the wallpaper.

```
themes/everforest-dark/
├── kitty/everforest-dark.conf   kitty colors (file name must match the folder name)
├── hyprland/colors.lua          return { active_border = "rgba(…ff)", inactive_border = "rgba(…aa)" }
├── hyprlock/colors.conf         $accent, $surface, $text, $time, $date, $warning, $danger
├── quickshell/colors.json       shell colors (see below)
├── nvim/theme.lua               return "everforest"     (NvChad base46 theme name)
├── nvim/transparent             optional marker: see-through Neovim while this theme is active
├── rmpc/theme.ron               rmpc theme
├── vscode/theme                 Everforest Night Medium  (exact VS Code theme label)
└── wallpaper/wall.jpg           optional default wallpaper (.jpg / .png / .webp)
```

Switching a theme (`mod + T`, or `qs ipc call theme apply <id>`):

1. links `colors.json`, `kitty.conf`, `hyprland.lua`, `hyprlock.conf`, `nvim.lua`, `nvim-transparent`, `rmpc.ron` and `current` into `~/.cache/quickshell/theme/`
2. reloads every open kitty window (`SIGUSR1`), runs `hyprctl reload` for the new border colors, and sends the new theme to every running rmpc (`rmpc remote --pid … set theme`)
3. recolors every running Neovim through its socket (theme and transparency), then rebuilds NvChad's
   highlight cache once more headlessly, so Neovims started later get the new theme too
4. replaces `workbench.colorTheme` in VS Code's `settings.json`
5. sets the theme wallpaper with awww, and points the lock screen at it (`hyprlock-wallpaper.conf`)
6. writes snappy-switcher's colors from `colors.json` (`shell/v1/scripts/snappy-theme`) to
   `~/.cache/quickshell/theme/snappy.ini`, links it as `~/.config/snappy-switcher/themes/poteto.ini`
   and reloads the daemon. Themes need no file of their own for it; `config.ini` loads it with
   `name = poteto.ini` under `[theme]`, and must not set colors of its own there, or they win

| Theme | NvChad | VS Code theme (extension) |
|---|---|---|
| anime | vscode_dark | Dark Modern (built in) |
| catppuccin-latte | catppuccin-latte | Catppuccin Latte (`catppuccin.catppuccin-vsc`) |
| catppuccin-macchiato | catppuccin | Catppuccin Macchiato (`catppuccin.catppuccin-vsc`) |
| dracula | chadracula | Dracula Theme (`dracula-theme.theme-dracula`) |
| everforest-dark | everforest | Everforest Night Hard (`jarith.everforest-night-vscode`) |
| gruvbox-material | gruvbox-material | Gruvbox Dark Hard (`jdinhlife.gruvbox`) |
| horizon | horizon | Dark Modern (built in) |
| osaka-jade | scaryforest | Ocean Green: Dark (`jovejonovski.ocean-green`) |
| rose-pine | rosepine | Rosé Pine Moon (`mvllow.rose-pine`) |
| rxyhn | rxyhn | Dark Modern (built in; no matching VS Code theme bundled) |
| solitude | monochrome | Noctokai (`farigab.noctokai-theme`) |
| tokyo-night-storm | tokyonight | Tokyo Night Storm (`enkia.tokyo-night`) |

While the picker is open, the selected card's colors are shown on the whole shell (a preview: no
links move until Enter). Esc fades back to the active theme.

### Dynamic theme (from the wallpaper)

`themes/dynamic/` is built by `shell/v1/scripts/theme-from-wallpaper` and kept out of git. It has
every file a hand-made theme has, except `wallpaper/`: it follows the wallpaper instead of setting
one. It is rebuilt when you apply it, and every time the wallpaper changes while it is active.

- **Colors**: matugen's Material You scheme of the wallpaper (surfaces, text, accent, error).
  Material has no success / warning / caution, so those keep fixed green / yellow / orange hues,
  moved until they read on the background. Without matugen, a built-in palette is used instead
  (OKLCH, the most colorful well-represented color as the accent).
- **Mode**: `dark`, `light` or `auto` (light for a bright wallpaper). **Style**: matugen's scheme
  type, `tonal-spot` (default), `vibrant`, `expressive`, `fidelity`, `content`, `fruit-salad`,
  `rainbow`, `neutral` or `monochrome`. Both are remembered.
- In the picker, with Dynamic selected: **Ctrl + D** cycles the mode, **Ctrl + S** the style.
  From a terminal: `qs ipc call theme dynamic light ""`, `qs ipc call theme dynamic "" vibrant`.
- **Neovim**: a base46 theme `poteto-dynamic` is written next to it and linked as
  `~/.config/nvim/lua/themes/poteto-dynamic.lua` (once; an existing file there is never replaced).
- **VS Code**: Default Dark Modern / Default Light Modern, by mode.

## Login screen (SDDM)

Login themes are standalone: they don't follow the color themes above.

```
login/
├── setup                       one-time system setup (run as your user; it asks for sudo)
├── system/
│   ├── poteto-login-theme      helper, installed root-owned to /usr/local/bin
│   └── dev.poteto.login-theme.policy   polkit action: admin password, every time
├── rover-in-rain/              a theme: metadata.desktop, Main.qml, bg.mp4, ...
├── cloth-tiearing-anime/
└── reverse-1999-ii/            from qylock by Darkkal44 (GPL-3.0)
```

**How it works.** SDDM is configured once to always load `/usr/share/sddm/themes/poteto`
(`Current=poteto` in `/etc/sddm.conf.d/theme.conf`). Switching themes never touches that config:
it replaces the contents of the `poteto` folder with the chosen theme. So there's no theme name
to type, and nothing to misspell.

**One-time setup:**

```sh
login/setup rover-in-rain
```

This installs the helper and the polkit action, writes the config, removes copies left by the old
`install` script, and activates the theme you name. Re-run it after moving the repo or editing
anything in `login/system/`. `login/setup --uninstall` removes all of it.

**Changing just the video:** `mod + Shift + W` opens a grid of the videos in `~/Videos/Hidamari`
(including subfolders; MP4, WebM and MKV, up to 1 GiB). Poster frames come from the same scan the
video browser uses. Picking one copies it over the live theme's `bg.mp4` and asks for your password,
leaving the rest of the theme alone. Switching themes
afterwards brings that theme's own video back. The folder is `folder` in `services/LoginVideo.qml`.
Re-run `login/setup <theme>` after updating the helper to enable video switching.

**Switching:** `mod + Shift + T`, pick a theme, enter your password in the island. It shows at the
next login screen. Press `P` in the switcher to preview a theme in a window first.

**Why it asks every time, and what the password allows.** Copying into `/usr/share` needs root.
Quickshell never gets root itself: it runs `pkexec /usr/local/bin/poteto-login-theme <name>`,
polkit asks for the admin password (never cached), and only that helper runs as root. The helper:

- accepts only a theme name (`a-z`, `0-9`, `-`); the repo path is fixed when `setup` installs it
- reads the theme with your own permissions, so it can never publish a file you couldn't read
- refuses themes containing symlinks, devices or other special files
- makes the installed copy root-owned and read-only for everyone else
- builds the new theme next to the live one and swaps them atomically, so the login screen is
  never left half-copied

**Adding a theme:** create a folder in `login/` with `metadata.desktop` and `Main.qml`
(folder name in lowercase letters, digits and dashes). The switcher previews `bg.mp4`, or the
first video or image it finds. Test it without installing anything:

```sh
sddm-greeter-qt6 --test-mode --theme login/<name>
```

---

## Secrets

API keys, tokens and passwords live in one plain text file, `~/.config/poteto/secrets.env`, readable
only by you (mode 600). It is an ordinary `.env` file, so you can also edit it by hand or `source` it:

```sh
# comments start with #
## api                        ← a "## " line starts a group
OPENAI_API_KEY=sk-...
RESEND_API_KEY=re_...

## work
DB_PASSWORD=hunter2
```

`mod + Shift + P` opens the picker:

| | |
|---|---|
| type | search by key, group or value; letters in order also match (`oak` finds `OPENAI_API_KEY`) |
| `Enter` | copy the value |
| `Shift + Enter` | copy `KEY=value` |
| `Tab` / right click | show the whole value (values are masked: `sk-p••••••b1c2`) |
| type `KEY=value`, `Enter` | add it, or update it if the key exists |
| type `api/KEY=value`, `Enter` | add it under the `api` group (made if it is new) |
| `Del`, `Del` | delete the selected key |
| `Ctrl + E` | open the file in your editor at that line |

Copied values are marked sensitive, so cliphist doesn't keep them, and are cleared from the clipboard
after 45 seconds unless you copied something else since (`SECRET_CLEAR_AFTER` changes it). The file
is not encrypted: anyone who can read your home folder can read it.

---

## Project structure

```
shell/v1/
├── shell.qml                  entry point: creates the windows for every screen
├── config/
│   └── Theme.qml              all colors (read from the active theme) and fonts
├── services/                  system backends, no UI (singletons)
│   ├── AlbumArt.qml           album art for the playing track (embedded, or a cover file)
│   ├── Audio.qml              audio devices and sound-card ports, and which is in use
│   ├── Battery.qml            UPower
│   ├── BluetoothManager.qml   Quickshell.Bluetooth (BlueZ)
│   ├── Brightness.qml         brightnessctl + udev backlight events
│   ├── Cava.qml               cava on the MPD fifo, only while MPD is playing
│   ├── Emoji.qml              emoji search and recently used (~/.cache/quickshell/emoji-recent.json)
│   ├── Secrets.qml            the secrets file (~/.config/poteto/secrets.env): read, add, update, remove
│   ├── Keybinds.qml           cheatsheet parsed from dotfiles/hypr/bindings.lua
│   ├── Layout.qml             island or simple bar, remembered between restarts
│   ├── LoginTheme.qml         SDDM themes from ../../login, switched through pkexec
│   ├── LoginVideo.qml         the login screen's background video, swapped through the same helper
│   ├── Clipboard.qml          cliphist
│   ├── ColorPicker.qml        screen freeze, color formats, recent colors (~/.cache/quickshell/color-picker.json)
│   ├── Mpd.qml                MPD protocol client (idle events, play/pause/next/previous)
│   ├── Notifications.qml      notification server, popups, history, Do Not Disturb
│   ├── Player.qml             what the video window plays, and the folder playlist
│   ├── Polkit.qml             polkit authentication agent (password prompts)
│   ├── Recorder.qml           wf-recorder video + ffmpeg audio, merged into ~/Videos/Recordings
│   ├── Screenshot.qml         grim freeze → ImageMagick crop → wl-copy
│   ├── Videos.qml             ~/Videos scan, ffmpeg poster frames and durations
│   ├── Webcam.qml             webcam list, mirror, self-timer, photo folder
│   ├── Session.qml            power actions and logind capabilities, uptime
│   ├── ShellState.qml         which island view is open
│   ├── ThemeManager.qml       lists themes and applies them
│   ├── Wallpaper.qml          awww, wallpaper folders, thumbnails, lock screen wallpaper
│   └── Wifi.qml               nmcli
├── assets/
│   └── emoji.json             emoji, names and categories (generated from Unicode emoji-test.txt)
├── utils/
│   └── Calc.js                safe expression parser for the launcher
├── components/                reusable UI
│   ├── CircleButton  ControlSlider  PillButton  Shadow  Spinner  Tile  Toggle
│   └── icons/                 Battery, Bell, Bluetooth, Check, Speaker, Sun, Wifi
└── modules/                   one folder per feature
    ├── ipc/Ipc.qml            every `qs ipc` target and global shortcut
    ├── bar/                   workspace pill (left), MusicPill beside the center island,
    │                          status pill with MPD and date (right),
    │                          media panel it expands into on hover, and the flat SimpleBar
    │                          that replaces all three in bar mode
    ├── island/                island window, idle row, volume/brightness OSD
    ├── controlcenter/         grid, tiles/, controls/, wifi/, bluetooth/, notifications/, audio/
    ├── notifications/         notification card + the popup panel in the bottom-right corner
    ├── launcher/  clipboard/  emoji/  wallpaper/  themes/  power/
    ├── logintheme/            login screen (SDDM) theme switcher
    ├── loginvideo/            login screen background video picker
    ├── secrets/               secrets picker
    ├── keybinds/              keybinding cheatsheet
    ├── perf/                  performance monitor (services/SystemStats.qml, scripts/sysstats)
    ├── media/                 the music player on its own (Super + P)
    ├── overview/              workspace overview with live previews (IPC only; services/Overview.qml)
    ├── videos/                video grid with folder chips
    ├── camera/                webcam preview, shutter and self-timer
    ├── player/                video window (QtMultimedia)
    ├── polkit/                password prompt
    ├── screenshot/            overlay + floating preview
    ├── colorpicker/           color picker overlay
    └── recorder/              recording mode bar and region selection
```

Conventions:

- Services never draw anything; modules never run commands directly unless it is view-local.
- Colors always come from `Theme`. Content drawn on `Theme.accent` uses `Theme.onAccent`.
- A new island view: add a component to `modules/island/Island.qml` (`viewItem` + an instance),
  open it with `ShellState.open("name")`, and add an `IpcHandler` in `modules/ipc/Ipc.qml`.

---

## IPC

```sh
qs ipc show                               # list everything

qs ipc call launcher   toggle|open|close
qs ipc call clipboard  toggle|open|close
qs ipc call emoji      toggle|open|close
qs ipc call colorpicker pick|cancel|last
qs ipc call recorder   toggle|stop|status
qs ipc call wallpaper  toggle|open|close|random
qs ipc call theme      toggle|open|close|list|current
qs ipc call theme      apply gruvbox-material
qs ipc call theme      dynamic <dark|light|auto|""> <scheme|"">   # rebuild from the wallpaper and apply
qs ipc call logintheme toggle|open|close|list|current
qs ipc call logintheme apply rover-in-rain
qs ipc call loginvideo toggle|open|close|current
qs ipc call secrets    toggle|open|close|list
qs ipc call screenshot region|window|screen|cancel
qs ipc call notifications toggleDnd|dnd|clear|count|unread
qs ipc call session    toggle|open|close|lock
qs ipc call mpd        toggle|next|previous|status
qs ipc call keybinds   toggle|open|close
qs ipc call performance toggle|open|close
qs ipc call media      toggle|open|close           # the music player on its own (Super + P)
qs ipc call overview   next|prev|commit|cancel     # the workspace overview (no key; mod + Tab is snappy-switcher)
qs ipc call videos     toggle|open|close
qs ipc call camera     toggle|open|close
qs ipc call bar        toggle|simple|island|status|panel
qs ipc call layout     toggle|pill|bar|status       # Alt + Shift + B
qs ipc call controlcenter toggle|open|close        # Super + C
qs ipc call nightlight toggle|on|off|status        # saved in shell.json
qs ipc call settings   toggle|open|close           # the settings drawer (Super + ,)
qs ipc call battery    status|testLow|testCritical  # level and warning levels; send a sample warning
qs ipc call player     play <path>|stop|next|previous|loop|status
qs ipc call player     speed 1        # or -1, steps 0.5×…2×
```

The same actions are registered as Hyprland global shortcuts named `quickshell:launcher`,
`quickshell:clipboard`, `quickshell:wallpaper`, `quickshell:themes`, `quickshell:power` and
`quickshell:screenshot`.

---

## Customizing

| What | Where |
|---|---|
| Wallpaper folders | `folders` in `shell/v1/services/Wallpaper.qml` |
| Videos folder | `rootDir` in `shell/v1/services/Videos.qml` (default `~/Videos`) |
| Terminal for terminal apps | `terminal` in `shell/v1/modules/launcher/Launcher.qml` |
| Always-visible workspaces | `persistentCount` in `shell/v1/modules/bar/Workspaces.qml` |
| Default theme on first run | `defaultTheme` in `shell/v1/services/ThemeManager.qml` |
| VS Code settings path | `vscodeSettings` in `shell/v1/services/ThemeManager.qml` |
| Power menu actions and commands | `actions` / `commands` in `shell/v1/services/Session.qml` |
| Popup timeout, history size, max popups | `defaultTimeout`, `criticalTimeout`, `maxHistory`, `maxPopups` in `shell/v1/services/Notifications.qml` |
| Screenshot folder | `saveDir` in `shell/v1/services/Screenshot.qml` (default `~/Pictures/Screenshots`) |
| Camera photo folder | `saveDir` in `shell/v1/services/Webcam.qml` (default `~/Pictures/Camera`) |
| Login video folder | `folder` in `shell/v1/services/LoginVideo.qml` (default `Hidamari`, under `~/Videos`) |
| Icon theme | first line of `shell/v1/shell.qml` (`//@ pragma IconTheme breeze-dark`) |
| Fonts | `fontFamily` in `shell/v1/config/Theme.qml` |
| Window corners, shadows, blur, gaps, borders | `general` and `decoration` in `dotfiles/hypr/hyprland.lua` |
| Screen frame width and its corners | `frameWidth` (0 turns it off) and `radius.screen` in `shell/v1/config/Tokens.qml` |
| Corner rounding and animation speed of the whole shell | `scale` in `radius` / `duration` in `shell/v1/config/Tokens.qml` (1.2 rounder, 0.7 faster); the named sizes and timings are there too |
| Shadow under the shell's own surfaces | `shadow` in `shell/v1/config/Theme.qml`, shape in `shell/v1/components/Shadow.qml` |

---

## Caches and state

| Path | Contents |
|---|---|
| `~/.cache/quickshell/theme/` | symlinks to the active theme's files, and `snappy.ini`, snappy-switcher's colors written from the active theme |
| `~/.cache/quickshell/hyprlock-wallpaper.conf` | `$wallpaper = <path>`: the lock screen background, sourced by `hyprlock.conf` |
| `themes/dynamic/` (in the repo, gitignored) | the Dynamic theme, generated from the wallpaper; its `colors.json` remembers the mode and style |
| `~/.config/nvim/lua/themes/poteto-dynamic.lua` | link to the Dynamic theme's NvChad theme |
| `~/.cache/quickshell/wallpaper-thumbs/` | wallpaper grid thumbnails |
| `~/.cache/quickshell/login-thumbs/` | login theme stills |
| `~/.cache/quickshell/video-thumbs/` | video poster frames and durations |
| `~/.cache/quickshell/album-art/` | album art extracted from the playing track |
| `~/.cache/quickshell/border` | `on` / `off` for the focused window's border (`mod + B`) |
| `~/.config/poteto/shell.json` | settings, written by the settings drawer and the shell: `style` (`pill` / `bar`, `mod + Shift + B`), `quiet` (Do Not Disturb), `nightLight`, `nightTemperature`, `showWorkspaces`, `showMusic`, `batteryLow`, `batteryCritical`. Read and written only by `config/Settings.qml`. The older `~/.cache/quickshell/layout` is carried over once and removed |
| `~/.cache/quickshell/hypr-layout` | `dwindle` / `scrolling`, Hyprland's window layout (`mod + S`) |
| `~/.config/poteto/secrets.env` | your secrets, `KEY=value` (mode 600), written by the secrets picker. **Not** rebuilt: back it up, don't delete it |
| `$XDG_RUNTIME_DIR/qs-cliphist/` | decoded clipboard images (private: folder 0700, files 0600, cleared at logout) |

All of them can be deleted safely; they are rebuilt on demand, and `border` falls back to `on`.

---

## Checking changes

`tools/check` runs every check the repo has in about seven seconds: Qt 6's qmllint on the shell
(new warnings fail; known false alarms are kept in `tools/qmllint-baseline.txt`), `bash -n` and
shellcheck on the scripts, `luac -p`, JSON and Python parsing, and that every theme has all its
files and colors. qmllint needs Quickshell's import paths: with the shell running, run
`touch shell/v1/.qmlls.ini shell/v1/shell.qml` once. To run it on every commit:

```sh
ln -s ../../tools/check .git/hooks/pre-commit
```

## Troubleshooting

- **Logs**: `qs log` (add `-f` to follow).
- **Keybinds do nothing**: check `qs list`. There must be one instance whose config path is
  `~/.config/quickshell/shell.qml`. Restart it with `pkill quickshell; quickshell -d`.
- **After editing shell files**: Quickshell hot-reloads on save. If a singleton starts throwing
  `TypeError` after a reload, restart the shell once.
- **Theme didn't reach an app**: `ls -l ~/.cache/quickshell/theme/` should show links into the
  active theme folder. kitty only picks up opacity changes in new windows.
- **Wallpaper cards are blank**: delete the matching thumbnail folder and reopen the view.
- **Testing notifications**: `tools/notif-test` sends one of each shape (browser push with a site
  image, unescaped `&`/`<`, multi-line bodies, markup, critical, actions). Run it with no arguments
  for all of them, or name cases (`tools/notif-test chrome entities`). `qs ipc call notifications
  clear` clears the popups.
- **A video plays no picture** (black window, audio may work): the file's codec is being sent to a
  GPU that cannot decode it. Check `qs log` for `Failed setup for format cuda`, and make sure the
  shell was started with `QT_FFMPEG_DECODING_HW_DEVICE_TYPES=vaapi` (see Autostart). Press `O` in
  the player to hand the file to mpv meanwhile.
- **Chrome stops sending notifications**: Chrome picks the notification service once at startup, so
  it falls back to drawing its own if the shell reloaded at the wrong moment (only happens while
  editing the shell). Restart Chrome. Firefox re-checks per notification and is unaffected.
- **Login screen shows the plain default theme**: SDDM logs why on each boot:
  `journalctl -b -u sddm | grep -i theme`. `grep -r Current= /etc/sddm.conf.d/ /etc/sddm.conf`
  should print only `Current=poteto`; if not, re-run `login/setup`.
- **No password prompt appears** (a switch fails with "Not authorized"): another polkit agent may
  own the session. Stop it, then restart Quickshell.

## Known limitations

- Bluetooth pairing has no PIN or passkey prompt. Headphones, speakers and mice pair fine; devices
  that ask you to confirm a code need `bluetoothctl` once.
- The Wi-Fi password is passed to `nmcli` as an argument, so it is briefly visible in the process list.
- Screenshots capture only the focused monitor.
- Notification history lives in memory: it survives shell reloads but not a restart or logout.
  Inline replies are not supported.

---

## License

Copyright (C) 2026 Itxsahil

poteto is free software: you can redistribute it and/or modify it under the terms of the GNU
General Public License as published by the Free Software Foundation, either version 3 of the
License, or (at your option) any later version.

It is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the
implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public
License in [`LICENSE`](LICENSE) for more details.

The login themes' fonts and videos, and the wallpapers in `themes/`, keep their own authors'
terms.
