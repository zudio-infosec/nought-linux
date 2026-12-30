#!/usr/bin/env bash
# install-kali.sh - fresh Kali/Debian bootstrap with app choices.
#
#   bash install-kali.sh            asks for your apps, then sets everything up
#   bash install-kali.sh --yes      same, defaults for every question
#
# What it does, in order: asks which terminal / file manager / browser /
# editor / IDE / viewers you want, installs the ones that are missing (and
# offers to purge the file managers you did not pick), installs the fixed
# Kali/Debian dependencies from this checkout, copies the config, then
# points the config at your choices - keybinds, mime defaults, dock and
# settings - so the rice uses them instead of its own default apps.
#
# Run it from the root of this repository. It does not clone anything.
# Not for root. sudo is asked only for packages and the session file.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="$ROOT"
ASSUME_YES=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        -y|--yes) ASSUME_YES=true ;;
        -h|--help) sed -n '2,20p' "$0"; exit 0 ;;
        *) echo "unknown option: $1" >&2; exit 1 ;;
    esac
    shift
done

RED=$'\033[38;2;215;25;33m'; DIM=$'\033[2m'; BLD=$'\033[1m'; RST=$'\033[0m'
[[ -t 1 ]] || { RED=""; DIM=""; BLD=""; RST=""; }

die() { printf '  %sx%s %s\n' "$RED" "$RST" "$*" >&2; exit 1; }
note() { printf '  %s- %s%s\n' "$DIM" "$*" "$RST"; }

[[ ${EUID} -eq 0 ]] && die "Do not run this as root; it asks sudo itself."
have() { command -v "$1" >/dev/null 2>&1; }
have apt-get || die "This is the Kali / Debian bootstrap."
[[ -r /etc/os-release ]] && grep -qiE 'kali|debian' /etc/os-release \
    || note "not Kali/Debian by os-release; continuing anyway"

# ── The choices ───────────────────────────────────────────────────────
# bin|Label. The first one that is already installed becomes the default,
# so a box with preferences keeps them.

CHOICES_TERMINAL=(
    "kitty|kitty (the rice's own look)"
    "alacritty|alacritty"
    "foot|foot (lightest)"
)
CHOICES_FILES=(
    "thunar|Thunar (GTK, light)"
    "nautilus|Nautilus / Files (GNOME)"
    "nemo|Nemo (Cinnamon)"
    "dolphin|Dolphin (KDE, the rice's default)"
    "pcmanfm|pcmanfm"
    "caja|Caja (MATE)"
)
CHOICES_BROWSER=(
    "firefox-esr|Firefox ESR (apt)"
    "chromium|Chromium (apt)"
    "zen-browser|Zen Browser (GitHub build)"
    "brave-browser|Brave (apt repo)"
)
CHOICES_TEXTEDITOR=(
    "kate|Kate"
    "gnome-text-editor|GNOME Text Editor"
    "mousepad|Mousepad"
    "geany|Geany"
)
CHOICES_IDE=(
    "code|VS Code (Microsoft repo)"
    "zed|Zed (GitHub build)"
    "none|none"
)
CHOICES_IMAGE=(
    "imv|imv (Wayland, tiny)"
    "eog|Eye of GNOME"
    "gwenview|Gwenview"
    "loupe|Loupe"
)
CHOICES_VIDEO=(
    "mpv|mpv (the rice's player)"
    "celluloid|Celluloid"
    "vlc|VLC"
)
CHOICES_MUSIC=(
    "lollypop|Lollypop"
    "rhythmbox|Rhythmbox"
    "mpv|mpv"
)

CHOSEN_TERMINAL=""; CHOSEN_FILES=""; CHOSEN_BROWSER=""; CHOSEN_TEXTEDITOR=""
CHOSEN_IDE=""; CHOSEN_IMAGE=""; CHOSEN_VIDEO=""; CHOSEN_MUSIC=""

# A previous run's answers win over detection, so re-running does not
# quietly reset an app you already chose.
CHOOSEFILE="${HOME}/.config/nothing/install-choices.sh"
# shellcheck source=/dev/null
[[ -f "$CHOOSEFILE" ]] && source "$CHOOSEFILE" && note "re-using answers from $CHOOSEFILE"

def_for() {   # def_for VARNAME options... - saved answer if still sensible
    local saved="${!1:-}"
    local opt
    for opt in "${@:2}"; do
        [[ "${opt%%|*}" == "$saved" ]] && { printf '%s' "$saved"; return; }
    done
    first_installed "${@:2}"
}

first_installed() {
    local opt bin
    for opt in "$@"; do
        bin="${opt%%|*}"
        have "$bin" && { printf '%s' "$bin"; return; }
    done
    printf '%s' "${1%%|*}"
}

# ask_app <label> <default bin> <options...> - sets the variable named by $1
ask_app() {
    local label="$1" def="$2"; shift 2
    local -a opts=("$@")
    local i n=0 pick

    printf '\n  %s%s%s\n' "$BLD" "$label" "$RST"
    for i in "${opts[@]}"; do
        n=$((n + 1))
        local bin="${i%%|*}" lab="${i#*|}"
        local mark=""
        [[ "$bin" == "$def" ]] && mark="${DIM}  <- default${RST}"
        have "$bin" && mark="${mark} ${DIM}(installed)${RST}"
        printf '    %2d) %s%s\n' "$n" "$lab" "$mark"
    done
    printf '     0) skip\n'

    if [[ "$ASSUME_YES" == true ]]; then
        pick="$def"
        printf '  %s-> %s (default)%s\n' "$DIM" "$pick" "$RST"
    else
        local idx
        while :; do
            read -r -p "  choice [Enter = ${def:-skip}]: " pick
            [[ -z "$pick" ]] && { pick="$def"; break; }
            [[ "$pick" == 0 ]] && { pick="none"; break; }
            if [[ "$pick" =~ ^[0-9]+$ ]] && ((pick >= 1 && pick <= n)); then
                idx=$((pick - 1))
                pick="${opts[$idx]}"
                pick="${pick%%|*}"
                break
            fi
            printf '  %s1-%d, or 0%s\n' "$DIM" "$n" "$RST"
        done
    fi

    [[ "$pick" == "none" ]] && pick=""
    printf -v "CHOSEN_${label}" '%s' "$pick"
    # A fresh default that is not installed still needs the menu's own
    # answer to be a real option list, so keep the array name alongside.
    return 0
}

ask_app TERMINAL     "$(def_for CHOSEN_TERMINAL   "${CHOICES_TERMINAL[@]}")"   "${CHOICES_TERMINAL[@]}"
ask_app FILES        "$(def_for CHOSEN_FILES      "${CHOICES_FILES[@]}")"      "${CHOICES_FILES[@]}"
ask_app BROWSER      "$(def_for CHOSEN_BROWSER    "${CHOICES_BROWSER[@]}")"    "${CHOICES_BROWSER[@]}"
ask_app TEXTEDITOR   "$(def_for CHOSEN_TEXTEDITOR "${CHOICES_TEXTEDITOR[@]}")" "${CHOICES_TEXTEDITOR[@]}"
ask_app IDE          "$(def_for CHOSEN_IDE        "${CHOICES_IDE[@]}")"        "${CHOICES_IDE[@]}"
ask_app IMAGE        "$(def_for CHOSEN_IMAGE      "${CHOICES_IMAGE[@]}")"      "${CHOICES_IMAGE[@]}"
ask_app VIDEO        "$(def_for CHOSEN_VIDEO      "${CHOICES_VIDEO[@]}")"      "${CHOICES_VIDEO[@]}"
ask_app MUSIC        "$(def_for CHOSEN_MUSIC      "${CHOICES_MUSIC[@]}")"      "${CHOICES_MUSIC[@]}"

# The session needs a terminal; skipping it is not a valid state.
[[ -z "$CHOSEN_TERMINAL" ]] && CHOSEN_TERMINAL=kitty

# ── Confirm ───────────────────────────────────────────────────────────
printf '\n'
for c in TERMINAL FILES BROWSER TEXTEDITOR IDE IMAGE VIDEO MUSIC; do
    v="CHOSEN_$c"; printf '  %-12s %s\n' "${c,,}" "${!v:-none}"
done
printf '\n'
if [[ "$ASSUME_YES" != true ]]; then
    read -r -p "  Set up with these? [Y/n] " go
    [[ "${go:-y}" =~ ^[Yy] ]] || { echo "  Aborted."; exit 0; }
fi

mkdir -p "${HOME}/.config/nothing"
CHOSEFILE="${HOME}/.config/nothing/install-choices.sh"
{
    printf '# written by install-kali.sh, %s\n' "$(date +%F)"
    for c in TERMINAL FILES BROWSER TEXTEDITOR IDE IMAGE VIDEO MUSIC; do
        v="CHOSEN_$c"; printf 'CHOSEN_%s=%q\n' "$c" "${!v}"
    done
} > "$CHOSEFILE"

# ── This checkout ─────────────────────────────────────────────────────
[[ -f "$DEST/install" ]] || die "run this from the root of the nought-linux checkout"
cd "$DEST"

# ── Packages ──────────────────────────────────────────────────────────
# dolphin and kitty are in the dependency list; drop whichever of the two
# you did not choose, and keep the chosen file manager as the only one the
# install pulls.
SKIP=()
[[ "$CHOSEN_FILES"   != dolphin ]] && SKIP+=(dolphin)
[[ "$CHOSEN_TERMINAL" != kitty  ]] && SKIP+=(kitty)

apt_has() { apt-cache policy "$1" 2>/dev/null | grep -q 'Candidate: [0-9]'; }

install_apt_app() {
    local bin="$1"
    have "$bin" && { note "$bin already installed"; return; }
    apt_has "$bin" || die "$bin has no apt candidate"
    note "installing $bin"
    sudo apt-get install -y --no-install-recommends "$bin" \
        || { echo "  could not install $bin" >&2; return 1; }
}

install_zen() {
    have zen-browser && { note "zen-browser already installed"; return; }
    note "installing Zen Browser (GitHub build)"
    local tmp url
    tmp="$(mktemp -d)"
    url="$(curl -fsSL --max-time 30 \
        https://api.github.com/repos/zen-browser/desktop/releases/latest 2>/dev/null \
        | python3 -c 'import json,sys
try:
    d=json.load(sys.stdin)
    print(next(a["browser_download_url"] for a in d["assets"]
               if a["name"].endswith("linux-x86_64.tar.xz")))
except Exception: print("")')"
    [[ -n "$url" ]] || { rm -rf "$tmp"; echo "  zen download URL not found" >&2; return 1; }
    curl -fsSL --max-time 300 -o "$tmp/zen.tar.xz" "$url" || { rm -rf "$tmp"; return 1; }
    sudo mkdir -p /opt/zen-browser
    sudo tar -C /opt/zen-browser --strip-components=1 -xf "$tmp/zen.tar.xz"
    sudo ln -sf /opt/zen-browser/zen /usr/local/bin/zen-browser
    mkdir -p "${HOME}/.local/share/applications"
    cat > "${HOME}/.local/share/applications/zen-browser.desktop" <<'D'
[Desktop Entry]
Name=Zen Browser
Exec=/opt/zen-browser/zen %u
Icon=/opt/zen-browser/browser/chrome/icons/default/default128.png
Type=Application
Categories=Network;WebBrowser;
MimeType=text/html;x-scheme-handler/http;x-scheme-handler/https;
StartupWMClass=zen
D
    rm -rf "$tmp"
}

install_brave() {
    have brave-browser && { note "brave already installed"; return; }
    note "installing Brave (apt repo)"
    sudo curl -fsSL -o /usr/share/keyrings/brave-browser-archive-keyring.gpg \
        https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg
    echo "deb [signed-by=/usr/share/keyrings/brave-browser-archive-keyring.gpg] https://brave-browser-apt-release.s3.brave.com/ stable main" \
        | sudo tee /etc/apt/sources.list.d/brave-browser-release.list >/dev/null
    sudo apt-get update -qq
    sudo apt-get install -y --no-install-recommends brave-browser
}

install_vscode() {
    have code && { note "code already installed"; return; }
    note "installing VS Code (Microsoft repo)"
    sudo install -d -m 0755 /etc/apt/keyrings
    curl -fsSL https://packages.microsoft.com/keys/microsoft.asc \
        | sudo gpg --yes --dearmor -o /etc/apt/keyrings/microsoft.gpg
    echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/code stable main" \
        | sudo tee /etc/apt/sources.list.d/vscode.list >/dev/null
    sudo apt-get update -qq
    sudo apt-get install -y --no-install-recommends code
}

install_zed() {
    have zed && { note "zed already installed"; return; }
    note "installing Zed (GitHub build)"
    local tmp url
    tmp="$(mktemp -d)"
    url="$(curl -fsSL --max-time 30 \
        https://api.github.com/repos/zed-industries/zed/releases/latest 2>/dev/null \
        | python3 -c 'import json,sys
try:
    d=json.load(sys.stdin)
    print(next(a["browser_download_url"] for a in d["assets"]
               if a["name"].endswith("linux-x86_64.tar.gz")))
except Exception: print("")')"
    [[ -n "$url" ]] || { rm -rf "$tmp"; echo "  zed download URL not found" >&2; return 1; }
    curl -fsSL --max-time 300 -o "$tmp/zed.tar.gz" "$url" || { rm -rf "$tmp"; return 1; }
    sudo mkdir -p /opt/zed
    sudo tar -C /opt/zed -xzf "$tmp/zed.tar.gz"
    local bin
    bin="$(find /opt/zed -maxdepth 2 -name zed -type f | head -1)"
    [[ -n "$bin" ]] && sudo ln -sf "$bin" /usr/local/bin/zed
    rm -rf "$tmp"
}

choose_install() {   # bin -> apt, or the special fetcher
    local bin="$1"
    [[ -z "$bin" ]] && return 0
    have "$bin" && { note "$bin already installed"; return 0; }
    case "$bin" in
        zen-browser)   install_zen ;;
        brave-browser) install_brave ;;
        code)          install_vscode ;;
        zed)           install_zed ;;
        *)             install_apt_app "$bin" ;;
    esac
}

note "dependencies (this is the long part)"
NOTHING_SKIP="${SKIP[*]-}" NOTHING_NOCONFIRM="$ASSUME_YES" bash scripts/install-deps-kali.sh

for b in "$CHOSEN_TERMINAL" "$CHOSEN_FILES" "$CHOSEN_BROWSER" \
         "$CHOSEN_TEXTEDITOR" "$CHOSEN_IDE" "$CHOSEN_IMAGE" \
         "$CHOSEN_VIDEO" "$CHOSEN_MUSIC"; do
    choose_install "$b" || echo "  ! $b could not be installed; the config falls back" >&2
done

# ── Config ────────────────────────────────────────────────────────────
NOTHING_NOCONFIRM=true bash "$ROOT/install" --files --noconfirm

CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
VARS="$CONF/hypr/hyprland/variables.lua"

# Point the keybind defaults at the choice. firstAvailable() keeps the
# rest of its list as fallback if the app disappears later.
wire_var() {
    local name="$1" bin="$2"
    [[ -z "$bin" ]] && return 0
    [[ -f "$VARS" ]] || return 0
    # Chosen binary first, its old copy dropped so the list keeps no dupe.
    # The list may wrap over several lines, hence the whole-file rewrite.
    if ! python3 - "$VARS" "$name" "$bin" <<'PY'
import re, sys
path, name, b = sys.argv[1:4]
pat = re.compile(r'(?m)^([ \t]*%s[ \t]*=[ \t]*firstAvailable\(\{[ \t\r\n]*)'
                 r'("[^"]*"(?:[ \t\r\n]*,[ \t\r\n]*"[^"]*")*[ \t\r\n]*)(\})'
                 % re.escape(name))
text = open(path, encoding="utf-8").read()
def fix(m):
    items = [b] + [i for i in re.findall(r'"([^"]*)"', m.group(2)) if i != b]
    return m.group(1) + ", ".join('"%s"' % i for i in items) + " " + m.group(3)
new, hits = pat.subn(fix, text)
if not hits:
    sys.exit(1)
open(path, "w", encoding="utf-8").write(new)
PY
    then
        echo "  ! could not point $name at $bin" >&2
    fi
}
wire_var terminal    "$CHOSEN_TERMINAL"
wire_var fileManager "$CHOSEN_FILES"
wire_var browser     "$CHOSEN_BROWSER"
wire_var codeEditor  "$CHOSEN_IDE"
wire_var textEditor  "$CHOSEN_TEXTEDITOR"

# Desktop id for mime defaults and the dock: the .desktop file whose Exec
# is the chosen binary.
desktop_id() {
    local bin="$1" d f
    [[ -z "$bin" ]] && return 0
    # The app's own entry first: thunar.desktop before thunar-bulk-rename.
    for d in "$HOME/.local/share/applications" /var/lib/flatpak/exports/share/applications /usr/share/applications; do
        [[ -f "$d/$bin.desktop" ]] || continue
        grep -qE "^Exec=([^ ]*/)?$bin( |$)" "$d/$bin.desktop" 2>/dev/null \
            && { printf '%s\n' "$bin.desktop"; return 0; }
    done
    for d in "$HOME/.local/share/applications" /var/lib/flatpak/exports/share/applications /usr/share/applications; do
        [[ -d "$d" ]] || continue
        for f in "$d"/*.desktop; do
            [[ -e "$f" ]] || continue
            grep -qE "^Exec=([^ ]*/)?$bin( |$)" "$f" 2>/dev/null \
                && { basename "$f"; return 0; }
        done
    done
}

mid="$(desktop_id "$CHOSEN_FILES")"
bid="$(desktop_id "$CHOSEN_BROWSER")"
iid="$(desktop_id "$CHOSEN_IMAGE")"
vid="$(desktop_id "$CHOSEN_VIDEO")"
tid="$(desktop_id "$CHOSEN_TERMINAL")"

set_mime() {
    local cat="$1" id="$2" out
    [[ -z "$id" ]] && return 0
    out="$(python3 -I scripts/mime-defaults.py set "$cat" "$id" 2>&1)" \
        && note "default $cat -> $id" \
        || note "default $cat left alone ($out)"
}
set_mime files "$mid"
set_mime web   "$bid"
set_mime image "$iid"
set_mime video "$vid"

# Settings the shell reads directly: terminal (for its own update and
# spicetify helpers), the file manager label, and the dock.
CFG="$CONF/nothing/config.json"
mkdir -p "$CONF/nothing"
dock=""
[[ -n "$bid" ]] && dock+="\"$bid\","
[[ -n "$tid" ]] && dock+="\"$tid\","
[[ -n "$mid" ]] && dock+="\"$mid\","
[[ -n "$(desktop_id spotify)" ]] && dock+="\"$(desktop_id spotify)\","
dock="${dock%,}"

python3 - "$CFG" "$CHOSEN_TERMINAL" "$CHOSEN_FILES" "$dock" <<'PY'
import json, os, sys
path, term, fm, dock = sys.argv[1:5]
cfg = {}
if os.path.exists(path):
    try:
        cfg = json.load(open(path))
    except Exception:
        cfg = {}
cfg["terminal"] = term
cfg["fileManager"] = fm
if dock:
    cfg["dockApps"] = json.loads("[" + dock + "]")
json.dump(cfg, open(path, "w"), indent=2)
PY
note "settings written to $CFG"

# ── Session ───────────────────────────────────────────────────────────
note "session entry (needs sudo)"
sudo bash "$ROOT/scripts/install-session.sh"

# ── Purge the file managers you did not pick ──────────────────────────
KNOWN_FM=(thunar nautilus dolphin nemo pcmanfm caja konqueror krusader)
unwanted=()
for p in "${KNOWN_FM[@]}"; do
    [[ "$p" == "$CHOSEN_FILES" ]] && continue
    dpkg -s "$p" >/dev/null 2>&1 && unwanted+=("$p")
done
if ((${#unwanted[@]})); then
    printf '\n  %sOther file managers installed:%s %s\n' "$DIM" "$RST" "${unwanted[*]}"
    do_purge=false
    if [[ "$ASSUME_YES" == true ]]; then
        do_purge=true
    else
        read -r -p "  Purge them? [Y/n] " pr
        [[ "${pr:-y}" =~ ^[Yy] ]] && do_purge=true || note "kept"
    fi
    if [[ "$do_purge" == true ]]; then
        # A metapackage that depends on one of them blocks a plain purge;
        # take the metapackage with it (its own deps are already present).
        rm_pkgs=("${unwanted[@]}")
        out=""
        for _try in 1 2 3; do
            if out="$(sudo apt-get purge -y "${rm_pkgs[@]}" 2>&1)"; then
                note "purged: ${rm_pkgs[*]}"
                break
            fi
            blockers="$(printf '%s\n' "$out" \
                | sed -n 's/^ *\([a-z0-9][a-z0-9.+-]*\) : Depends:.*/\1/p' | sort -u)"
            [[ -z "$blockers" ]] && { note "purge failed; left as is"; break; }
            for b in $blockers; do
                [[ " ${rm_pkgs[*]} " == *" $b "* ]] || rm_pkgs+=("$b")
            done
            note "also removing ${blockers//$'\n'/ } (metapackage depends on it)"
        done
    fi
fi

# ── Done ──────────────────────────────────────────────────────────────
cat <<MSG

  Ready. Start it from a TTY:

      ~/hypr_nothing/scripts/nothing-session.sh

  or log out and pick "Nothing" in the session list.

  Your choices are stored in ~/.config/nothing/install-choices.sh and are
  re-used if you run this again. Change an app later in
  Settings > Dock > Default apps, or the same file.
MSG
