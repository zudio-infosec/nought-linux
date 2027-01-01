# Kali / Debian port

This is the same rice, installed by the same `./install`. Only the package
step differs: on an apt host `./install` calls
`scripts/install-deps-kali.sh` instead of the pacman one. `install-kali.sh`
is the optional interactive bootstrap that asks for your terminal, file
manager, browser, editor, IDE, viewer, player and music player before
installing.

    ./install              # deps, config, session entry
    ./install-kali.sh      # same, with app-choice prompts
    ./install --files      # config only (what to re-run after a git pull)

`install-kali.sh` must be run from the root of this checkout; it installs
the fixed configs from the checkout and never clones upstream.

## What differs from the Arch instructions

| Arch | Here |
|---|---|
| `pacman` | `apt`, names mapped one-to-one; missing names are skipped |
| AUR `ttf-nothing-font-git` | fonts from github.com/xeji01/nothingfont |
| AUR `bibata-cursor-theme-bin` | release tarball, per-user |
| AUR `qogir-icon-theme` | repo clone, dark variant, per-user |
| `hyprshot` (script) | fetched from GitHub into `~/.local/bin` |
| `fd` | `fdfind`, symlinked to `~/.local/bin/fd` |
| fastfetch logo | Kali's built-in small dragon in narrow terminals; full dragon in wide terminals. Debian and Arch use their matching Fastfetch logos. |
| `dyndarkly`/`darkly-bin` Qt style | not packaged: `kdeglobals` falls back to Breeze |
| `hyprcursor` | not packaged: Xcursor theme (Bibata) is used instead |
| `whisper-cpp` | `whisper.cpp` (same `whisper-cli`) |
| `songrec` | Ubuntu-only: offered as a `cargo install` build |
| SDDM + astronaut greeter | optional; the session entry also shows in GDM |

Everything else is upstream: 297 QML files compile, the shell loads, the
bar/lock/idle chain comes up. Verified nested on Kali 2026.4, Hyprland
0.57.2, Quickshell 0.3.2. Debian and Ubuntu use the same apt path but
have not had the same level of testing.

## Fixes included in this fork

- `screenshot.sh` / `record.sh` run under `bash` from QML; dash previously
  failed on bash syntax and made screenshot actions silently fail.
- Screenshots save to `~/Pictures/Screenshot`, copy `image/png` to the
  clipboard, and are kept after OCR/cancel/lens.
- Recording stop prints `Saved: <path>` when the file exists.
- Clock/time-zone/time-format settings, and a lock-screen AM/PM text label
  instead of empty matrix cells.
- Clipboard pins persisted in `config.json`.
- Brightness slot added to the right bar.
- `SUPER+W` browser launch fixed; `ALT+Space`, `ALT+Next`, `ALT+Left`
  and `ALT+M` media binds added (mic mute on `ALT+SHIFT+M`).
- Generated Hypr settings are shipped as defaults and not overwritten on
  re-run.
- Public default config blanks personal `quickNotes` and `galaxyPins`.

## Backups

`~/.config` entries that existed are `*.bak-<date>-<time>`. Undo with
`./install --uninstall`.
