<div align="center">

<img src="assets/logo.png" width="160" alt="Nought logo">

# Nought

**The Nothing phone's desktop, on Linux.**

![Linux](https://img.shields.io/badge/Linux-Wayland-18181b)
![Hyprland](https://img.shields.io/badge/Hyprland-%E2%89%A50.56-d71921)
![Quickshell](https://img.shields.io/badge/Quickshell-QML-00d68f)
![License](https://img.shields.io/badge/license-MIT-ffffff?labelColor=18181b)

[Screenshots](#screenshots) · [Pages](#pages) · [Install](#install)

</div>

Hyprland + Quickshell, built to the letter of **Nothing OS**: matte black,
concrete grey, red `#d71921`, tight radii, the Ndot face, and a Glyph
Matrix that actually runs toys instead of sitting there as a picture of
one.

> [!NOTE]
> Unofficial. Not affiliated with Nothing Technology Limited. Upstream
> **Nought** by [0xbbuddha](https://github.com/0xbbuddha/Nought) targets
> **Arch / EndeavourOS**. This checkout is a **Kali / Debian port** that
> still supports Arch, with **Hyprland ≥ 0.56** (Lua config) and
> **Quickshell ≥ 0.3**.

## Kali / Debian port (this fork)

The upstream project is built around Arch and the AUR. This fork keeps
that path, but adds an installer that looks at the host and chooses the
right package manager, plus the Kali/Debian pieces the upstream install
does not carry.

- `./install` runs on Arch/EndeavourOS (`pacman` + AUR) and on
  Debian/Kali/Ubuntu (`apt`). It refuses to guess when neither exists.
- `install-kali.sh` is the interactive fresh-Kali bootstrap: it asks for
  terminal, file manager, browser, editor, IDE, image viewer, player and
  music player, installs the choices, then runs the fixed config from this
  checkout. It does not clone the upstream repo.
- Debian packages are filtered through `apt-cache policy`; a name that
  does not exist on a given release is skipped rather than aborting the
  whole install. Tested on **Kali 2026.4 / Hyprland 0.57.2 /
  Quickshell 0.3.2**. Debian and Ubuntu are expected to work through the
  same apt path, but are not as thoroughly tested here.
- Assets that are not in Debian repos are fetched per user: Nothing
  typefaces, JetBrains Mono Nerd Font, Bibata cursor, Qogir icons, and
  `hyprshot`. `songrec` is optional and built from source if you want
  song recognition; SDDM, KDE Connect and WARP are offered, not forced.

### Fixes in this checkout

| Area | Change |
|---|---|
| Screenshot/record | `screenshot.sh` and `record.sh` are bash scripts; the QML services launch them with `bash`, not `sh`. Dash was failing on bash syntax, which made the screenshot buttons look dead. |
| Screenshot output | Saves to `~/Pictures/Screenshot` instead of `~/Pictures/Captures`; `copy`/`save`/`edit` put `image/png` on the clipboard; OCR/cancel/lens no longer delete the file. |
| Recording output | Stopping a recording prints the saved file path (`Saved: ...`) when the file exists. |
| Clock | `services/Time.qml` exposes a 12/24-hour formatter, IANA time zone, and separate `digits` + `period` values. Bar, desktop clocks, lock screen and session menu use them. |
| Lock screen | The dot matrix receives only digits/colon; AM/PM is a normal text label beside it. This removes the two empty matrix cells that appeared for `h:mm a`. |
| Clipboard | Pinned entries persist in `~/.config/nothing/config.json`; launcher and edge island show pin/remove/clear controls. Text and image history watchers are started independently. |
| Bar | Added a `light` brightness slot (click for slider, scroll to change) in the right bar. |
| Keybinds | Fixed `SUPER+W` so it passes a space before the browser command. Added `ALT+Space` play/pause, `ALT+Next` / `ALT+Right` / `ALT+XF86AudioNext` next track, `ALT+Prior` / `ALT+Left` / `ALT+XF86AudioPrev` previous track, `ALT+Up` / `ALT+Down` volume, and `ALT+M` speaker mute/unmute. Mic mute moved to `ALT+SHIFT+M`. |
| Hypr settings | Generated `input.lua`, `layout.lua`, `accent.lua` and `keybind-overrides.lua` are shipped as defaults; the installer copies them only if they do not already exist, so later Settings edits survive. |
| Defaults | `config/nothing/config.json` ships with the light bar slot and the `Asia/Karachi` / `h:mm a` clock settings. Personal scratchpad text and MAC-keyed galaxy pins are blanked in the public copy. |
| Secrets | The old `quickNotes` value (an API key) and `galaxyPins` MAC key are not included in this repo. Re-add them in Settings if you still use them. |

### Keybinds added / changed

- `SUPER+W` now runs `open-default.sh web <browser>` with the space
  intact. The old command concatenated the words and never launched.
- `ALT+Space` - play/pause
- `ALT+Next` - next track
- `ALT+Prior` - previous track (keyboard Previous / Page Up name)
- `ALT+Left` - previous track (left arrow)
- `ALT+Right` - next track (right arrow)
- `ALT+Up` / `ALT+Down` - volume up / down
- `ALT+XF86AudioNext` / `ALT+XF86AudioPrev` - next/previous on keyboards
  whose media keys use the XF86 audio names
- `ALT+M` - mute/unmute the speaker
- `ALT+SHIFT+M` - mute/unmute the microphone

Hyprland does not accept `Previous` as a key name; it accepted `Prior`.
That is why the cheatsheet lists `ALT+Prior` and `ALT+Left` for the
previous-track action. `ALT+Right` and the `XF86AudioNext` media key are
both bound to next track.

The `SUPER+/` cheatsheet now lists these under System, including the
media-key variants and the microphone mute moved to `ALT+SHIFT+M`.


## Screenshots

| Desktop | Nothing Launcher |
|:---:|:---:|
| ![Desktop](assets/global.jpg) | ![Nothing Launcher](assets/nothing-launcher.jpg) |
| **Glyph Matrix** | **Glyph Bar** |
| ![Glyph Matrix](assets/glyph-matrix.jpg) | ![Glyph Bar](assets/glyph-bar.jpg) |
| **Glyph Strip** | **Glyph, in the launcher** |
| ![Glyph Strip](assets/glyph-strip.jpg) | ![Glyph settings](assets/glyph-settings.jpg) |
| **Control centre** | **Settings** |
| ![Control centre](assets/cc.jpg) | ![Settings](assets/settings.jpg) |
| **Lock screen** | **Wi-Fi & Bluetooth, as a galaxy** |
| ![Lock screen](assets/lock.jpg) | ![Network galaxy](assets/network.jpg) |
| **Edge rail** | **Notifications** |
| ![Edge rail](assets/edge-rail.jpg) | ![Notifications](assets/notifications.jpg) |
| **Settings, System** | **Equalizer** |
| ![System](assets/settings-system.jpg) | ![Equalizer](assets/equalizer.jpg) |
| **Essential Search** | **Essential Space + Key** |
| ![Essential Search](assets/essential-search.jpg) | ![Essential Space + Key](assets/essential-space-key.jpg) |
| **Essential Apps** | **Game bar** |
| ![Essential Apps](assets/essential-apps.jpg) | ![Game bar](assets/game-bar.jpg) |
| **Dolphin** | **Displays** |
| ![File explorer](assets/file-explorer.jpg) | ![Displays](assets/displays.jpg) |
| **fastfetch** | |
| ![fastfetch](assets/fetch.jpg) | |

## Pages

Every surface below is Quickshell, not a picture of a feature - the
Glyph Matrix really lights up, Essential Apps really builds a widget
from what you type.

| Page | Opens with | What it does |
|---|---|---|
| **Launcher** | `SUPER` | Search on top, 10-workspace overview under it. `#` lists every Nothing app and surface |
| **Nothing Launcher** | `SUPER+ALT+L`, or the dot button on the dock | Where widgets and the Glyph are chosen - for the desktop or, with the **Lock** tab, the lock screen. Every preview is the real widget at its real size |
| **Essential Space** | `SUPER+A` | The phone's capture vault - clips, screenshots, voice notes, song recognition - searchable, optionally enriched by AI |
| **Essential Apps** | `SUPER+ALT+A`, or the dot grid left of the clock | A conversation that builds a homescreen widget. Describe it, iterate, pin it. 2×2, 2×4 and 4×4 |
| **Glyph Interface** | `SUPER+SHIFT+G` cycles the surface | Matrix (489-dot disc, running toys), Bar (six segments + camera light), Strip (three arcs) - one lit at a time, nine rhythms ship |
| **Control centre** | `SUPER+N` | Wi‑Fi, Bluetooth (each a little galaxy: what the radio reaches orbits a core, nearest = strongest), sound, brightness, night light, caffeine, WARP, the usual |
| **Edge rail** | rest on the left or right edge, touch the handle | A rail glued to the edge that unfolds into media, weather, notifications, clipboard and system. Scroll to change tab, the dot pins it |
| **Notifications** | `SUPER+B` | History + an **Open message** action for Vesktop / Discord |
| **Settings** | `SUPER+I` | Everything below, plus live previews of the bar and control centre you're editing |
| **Displays** | `SUPER+P` | Arrangement, resolution, refresh, scale, rotation per screen, dragged on a map. Undoes itself after 15 seconds if a mode leaves you on a black screen |
| **Game bar** | `SUPER+G` | Overlay widgets you pin over a game |
| **Dictation** | `SUPER+ALT+D`, again to stop | Speak and the words are typed where the cursor is, and put on the clipboard. Local with whisper.cpp, nothing leaves the machine; once: `~/.config/scripts/dictate.sh setup` for the model |
| **Screenshots** | `SUPER+SHIFT+S` region · `SUPER+SHIFT+X` OCR | Click a window, drag a rect, or click empty for the output. OCR and **Translate** (local, then your AI backend) live in the same panel |
| **Wallpaper picker** | `SUPER+SHIFT+T` | Four shipped defaults (Nothing or manga, dark or light), or your own picture - per screen, crop or fit |
| **Clipboard** | `SUPER+V` | History via cliphist. A copy that's a hex colour shows the real swatch; a bare URL gets a link icon - still copies on click either way |
| **Processes** | `CTRL+SHIFT+Esc` | What's using CPU/memory, end a frozen app |
| **Session / Lock** | `SUPER+Esc` / `SUPER+L` | Power menu / lock screen, drawn by the shell itself, with your own widgets down the right |

Apps (terminal, browser, editor, file manager) are detected among what's
installed, not hardcoded.

### Glyph Interface

Three surfaces, one lit at a time:

- **Matrix** - the 489-dot disc, running toys (clock, battery, dice, cava…)
- **Bar** - six segments and the camera light, Phone (4a)
- **Strip** - three arcs around where the camera would be, Phone (3a)

The Bar and the Strip are dark until something happens. Which events may
light them, and the rhythm each one plays, is yours to set: nine rhythms
ship, and you can tap your own on the pads.

### AI, two ways

One setting (**Settings > Essential > Mind**) drives Essential Apps'
conversation, Essential Search's `Ask` (`SUPER`, then type a question),
and the screenshot panel's **Translate** action.

- **Gemini** - a free key from Google AI Studio
- **Ollama** - `ollama run llama3.2` or any model you already have, fully
  local, nothing leaves the machine

Stub (the default) turns all three off rather than silently failing.

### Screen translation

The screenshot panel's **Translate** action: region select, then
Translate. OCRs the crop locally (tesseract), then sends the text
through whichever Mind backend is set above. Target language in
**Settings > Essential**, English by default. Also reachable without
the panel - the `screenshot` IPC target's `translate` function, for a
keybind of your own in `~/.config/hypr/custom.lua`.

### Three window layouts

In **Settings > Interface > Windows**:

- **tiling** - Hyprland's dwindle, the default
- **scrolling** - the niri-style tape where a new window arrives at its
  own width instead of shrinking everything else
- **essential** - one window in front of you, every other one parked as
  a sliver down one side; the phone's Essential Space, applied to windows

No plugin for either of the last two: scrolling has been in Hyprland
since 0.54, and essential is 180 lines of Lua in `hypr/hyprland/layouts/`.
`SUPER+,` and `SUPER+.` mean narrower and wider in all three.

### Nothing is hardcoded

The bar's three islands and the control centre are both built from a
registry: 19 bar elements across left, centre and right; 14 control
centre tiles, 8 footer buttons, 5 blocks, 2 to 4 tiles per row. **Settings
> Interface** edits both, with a live preview of each.

### Desktop widgets

46 of them in 12 families: dot-matrix and dial clocks, date and calendar,
Quick Look, weather, photos, media, a countdown on any of Nothing's
twelve shapes, breathing exercises, battery, network, screen time, world
clock. A different look is a separate widget, never a setting, so
nothing changes size underneath you.

### Spotify, in the same palette

No green anywhere - Ndot on the page titles and the track name, hairlines
instead of gaps, and the play button in whatever accent the shell is set
to. Turned on from **Settings > Appearance > Spotify**, which handles the
one thing that needs root (Spotify is patched in place) through the
shell's own polkit prompt, and notices when you change your accent.
`./scripts/apply-spicetify.sh` does the same from a terminal.

### Wallpapers

Four ship in `hypr/wallpapers/` - Nothing or manga, each dark or light.

| Nothing, dark | Nothing, light |
|:---:|:---:|
| ![Nothing, dark](hypr/wallpapers/nothing-dark.png) | ![Nothing, light](hypr/wallpapers/nothing-light.png) |
| **Manga, dark** | **Manga, light** |
| ![Manga, dark](hypr/wallpapers/manga-dark.png) | ![Manga, light](hypr/wallpapers/manga-light.png) |

`scripts/dot-wallpaper.py` makes more of them from any picture: black
ground, one red kept from the source, manga concentration lines, and a
vertical Japanese column set in Nothing's own dot face. What it lights is
the ink, not the luminance, which is what makes a drawing survive being
turned into dots.

`scripts/glass-wallpaper.py` runs a picture through Nothing's other
wallpaper style instead: fluted glass, vertical ribs each shifted and
lensed on their own, a highlight down the centre of each one and a
groove at its seam. Works best on an actual photo - fine detail (a
dot-matrix wallpaper, for one) turns to noise once it is sliced this
finely.

### A few more things

- **fastfetch** in the same language as the rest: tracked capitals, one
  red, and a dot-matrix logo. Install detects the distro: Arch gets its
  mark, Kali gets fastfetch's official `Kali_small` dragon in narrow
  terminals and the full dragon in wide ones, and other systems get the
  Nothing mark. `scripts/fetch-logo.sh` can pin or rotate Arch, Kali,
  Nothing and personal PNG logos.
- Optional **WARP** (1.1.1.1) tile in the control centre if `warp-cli` is
  installed - `./install` offers the AUR package `cloudflare-warp-bin`
- On an Asus ROG machine, `./install` offers the three asus-linux tools.
  It never touches your kernel

## What's inside

| | |
|---|---|
| **Compositor** | [Hyprland](https://hyprland.org) ≥ 0.56, Lua config |
| **Shell** | [Quickshell](https://quickshell.outfoxxed.me/) - every panel above, in QML |
| **Terminal / shell** | [kitty](https://sw.kovidgoyal.net/kitty/) · [fish](https://fishshell.com) + starship |
| **Player / file manager** | [mpv](https://mpv.io) · Dolphin, themed to match, file pickers through xdg-desktop-portal |
| **Lock / idle** | the shell's own lock screen, on ext-session-lock · hypridle |
| **Login** | SDDM, session named **Nothing**, astronaut greeter |
| **AI (optional)** | Gemini, or Ollama fully local - one setting drives both |

Settings live in `~/.config/nothing/config.json`.

## Install

### Install without cloning

On Kali/Debian, this downloads the installer and a source archive, then
runs the interactive app-choice setup. It keeps the small installer source
under `~/.local/share/nought-linux` so the registered session launcher
continues to work after bootstrap exits. The temporary download is removed.

```bash
curl -fsSL https://raw.githubusercontent.com/zudio-infosec/nought-linux/main/bootstrap.sh | bash
```

To use the standard installer instead, or to choose the mode explicitly:

```bash
curl -fsSL https://raw.githubusercontent.com/zudio-infosec/nought-linux/main/bootstrap.sh | bash -s -- --standard
curl -fsSL https://raw.githubusercontent.com/zudio-infosec/nought-linux/main/bootstrap.sh | bash -s -- --apps
```

The bootstrap uses HTTPS for the script and source archive, and does not
run `git clone`. It still needs `curl`, `tar`, and the same `sudo` access
as the normal installer. It refuses to replace an existing
`~/.local/share/nought-linux` directory unless that directory was created
by this bootstrap.

Clone the maintained fork:

```bash
git clone https://github.com/zudio-infosec/nought-linux.git
cd nought-linux
./install
```

That writes the rice into **your** config dirs as **copies** (rsync/cp,
no symlinks). Whatever was already there is moved to `*.bak-<date>`.
The installer detects `pacman` (Arch/EndeavourOS) or `apt`
(Kali/Debian/Ubuntu) and installs the matching dependency set.
It also picks the matching fastfetch logo; on Kali, the fish command uses
the compact dragon below 100 columns and the full dragon at 100 columns
or wider.

The main installer supports Arch/EndeavourOS and Debian-family systems
(including Kali and Ubuntu). On a fresh Kali/Debian system, use the
interactive bootstrap to choose the apps you want:

```bash
git clone https://github.com/zudio-infosec/nought-linux.git
cd nought-linux
./install-kali.sh
```

It asks for terminal / file manager / browser / editor / IDE / image
viewer / player / music player, installs what is missing, then installs
the fixed configs and writes your choices to
`$XDG_CONFIG_HOME/nothing/install-choices.sh` when set, or
`~/.config/nothing/install-choices.sh` otherwise. Existing
applications are detected and offered as defaults. The installer keeps
other installed file managers; it never removes packages as part of setup.
`--yes` accepts the displayed defaults and does not trigger package removal.

If you downloaded a ZIP/tarball, open a terminal in the extracted folder
and run `./install` (or `./install-kali.sh` on Kali); no clone is needed.

> [!WARNING]
> Needs `sudo` for packages and the session file. Do not run the script
> itself as root.

| Flag | What it does |
|---|---|
| *(none)* | packages + `~/.config` + SDDM session |
| `--deps` | packages only |
| `--files` | `~/.config` + theme, skip packages (use after a `git pull`) |
| `--uninstall` | restore the backups (not packages) |
| `--noconfirm` / `-y` | no prompts (the app-choice bootstrap accepts defaults) |
| `./install-kali.sh` | interactive Kali app-choice bootstrap; uses the local checkout |

After a `git pull`, run `./install --files` again to refresh the copies -
or let the shell do it: **Settings > System > Maintenance > Update**
checks GitHub when you open that page, and offers a one-click apply
once you're behind. Existing config paths are moved to timestamped
`.bak-*` siblings before the refreshed files are copied. The user's
`~/.config/nothing/config.json`, `custom.lua`, and generated Settings
files (`input.lua`, `layout.lua`, `accent.lua`, `keybind-overrides.lua`)
are kept in place; other tracked config files can be refreshed from the
repo and their previous copies remain in the backups.

Working on the shell itself? `./scripts/sync-live.sh` copies only what
changed into `~/.config`, reloads the running shell once everything is
in place, and says whether that reload worked (`--dry-run` to look
first).

Without SDDM, from a TTY:

```bash
./scripts/nothing-session.sh   # SUPER+SHIFT+M leaves it
```

## Repo layout

```
install                 distro-aware installer (pacman or apt)
bootstrap.sh            HTTPS bootstrap; persistent launcher source, no git clone
install-kali.sh         interactive Kali/Debian app-choice bootstrap
hypr/                   Hyprland Lua config, wallpapers, generated settings
quickshell/nothing/     the Quickshell shell and all screens
scripts/                dependency installers, screenshot/record, theme scripts
config/nothing/         default config.json and example app choices
docs/KALI.md            Kali/Debian notes and fix list
```

## Known limitations

- Debian and Ubuntu use the same apt path as Kali, but have not had the
  same level of testing. Kali 2026.4 is the tested target.
- The brightness bar/slot is wired, but writing to some backlight
  devices still needs a udev/polkit rule on the host. If the bar reports
  permission denied, that is a system permission issue, not a missing
  config file.
- AUR packages are Arch-only. Debian gets the equivalent assets from
  GitHub releases/clones or skips them if a download fails.
- `songrec`, SDDM/theming, KDE Connect and WARP are optional; declining
  them does not block the desktop.
- The public default config intentionally has no personal scratchpad text
  and no galaxy pins. Add them in Settings if you want them.
- This is an unofficial Nothing-OS-inspired desktop, not affiliated with
  Nothing Technology.

## Nested (dev)

```bash
./scripts/run-nested.sh
```

The host compositor eats `SUPER`. Optional passthrough: source
`hypr/passthrough.lua` in the host config, then `SUPER+ALT+P`.

### Shell only

```bash
./scripts/run-shell.sh          # overlay on the current session
./scripts/run-shell.sh --solo   # pause an illogical-impulse shell
```

## Shortcuts

Everything not already a page above:

| Keys | Action |
|---|---|
| `SUPER+Enter` / `SUPER+T` | terminal |
| `SUPER+E` | file manager |
| `SUPER+W` | browser |
| `SUPER+D` / `SUPER+F` | maximise / fullscreen |
| `SUPER+ALT+B` | night light on/off |
| `SUPER+ALT+I` | caffeine: keep the screen awake |
| `SUPER+ALT+W` | next wallpaper from the folder |
| `SUPER+SHIFT+R` | record a region |
| `CTRL+SHIFT+SUPER+Left/Right` | send the current workspace to the other monitor, and follow it there |
| `SUPER+.` | emoji |

Stock binds: `hypr/hyprland/keybinds.lua`. Personal ones go in
`~/.config/hypr/custom.lua` (created on install). Throwaway tests:
`~/.config/hypr/local.lua`.

## Fonts

```bash
yay -S ttf-nothing-font-git    # Ndot77 + Inter - pulled by ./install
```

Without that package the UI still runs, on system fonts.

## Performance

> [!NOTE]
> Measured in PSS, not RSS: RSS counts each shared library in full
> inside every process that maps it, which is the wrong metric here.

Measured on an AMD Ryzen 9 6900HS:

| Process | RAM |
|:---|:---:|
| Hyprland | ~118 MB |
| Quickshell (the rice itself) | ~470 MB |
| hypridle | ~1 MB |

Call it 600 MB total. Quickshell's own CPU sits at 2–5% idle, and climbs
to 20–25% while a widget is actively animating (media playing, the vinyl
disc turning, its bars moving) - bar, dock, desktop widgets, Glyph Matrix
and the wallpaper reveal all running either way. Hyprland's CPU load is
left out: it's whatever the windows open on top of it are doing, not the
config.

## Uninstall

```bash
./install --uninstall
```

Packages are left installed. App theme revert:

```bash
./scripts/apply-app-theme.sh --revert
./scripts/apply-spicetify.sh --revert
```

## Credits

- **Original Nought** by [0xbbuddha](https://github.com/0xbbuddha/Nought) -
  the Hyprland + Quickshell rice, its Glyph Matrix, and the original
  installer. Copyright (c) 2026 the Nothing rice contributors. MIT.
- **Kali/Debian port, installer, and fixes** in this fork by **zudio**.
  This includes the distro-aware installer, the apt dependency mapping,
  the screenshot/record fixes, clock/time-zone settings, the lock-screen
  AM/PM fix, clipboard pins, the brightness bar slot, and the sanitized
  default config.
- [Nothing OS](https://nothing.tech) for the language (again: unofficial)
- [end-4 / illogical-impulse](https://github.com/end-4/dots-hyprland) -
  that was my daily rice. I got used to a handful of its behaviours, and
  those habits steered the direction this took
- [Quickshell](https://quickshell.outfoxxed.me/)

This fork is not affiliated with Nothing Technology Limited, 0xbbuddha,
or the Nought contributors. It is an unofficial desktop theme/recreation.

Internals (file map, Hyprland Lua notes): [docs/internals.md](docs/internals.md).

## Licence

MIT - see [LICENSE](LICENSE).
