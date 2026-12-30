#!/usr/bin/env bash
# Kali / Debian dependencies for the Nothing session.
#
# Debian port of scripts/install-deps.sh. Called by ./install when the
# host is apt-based. Every name below is the Debian equivalent of the
# Arch package of the same job; names the sync DB does not know are
# skipped instead of aborting the install.
#
#   ./scripts/install-deps-kali.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC2034  # read by lib.sh when it is sourced
NOTHING_ROOT="$ROOT"
# shellcheck source=lib.sh
source "$ROOT/scripts/lib.sh"

step "${NOTHING_STEP:-1}" "packages"

DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
BIN="${XDG_BIN_HOME:-$HOME/.local/bin}"

need_root_denied

if ! have apt-get; then
    die "apt-get not found. This script targets Kali / Debian."
fi

# ── Sanity: the repo needs Hyprland >= 0.56 (Lua config) and Quickshell
#    >= 0.3. Both are packaged in Kali; say so rather than letting the
#    install fall over after the copies are already in place.
hypr_ver="$(dpkg-query -W -f='${Version}' hyprland 2>/dev/null | sed 's/[^0-9.].*//' || true)"
qs_ver="$(dpkg-query -W -f='${Version}' quickshell 2>/dev/null | sed 's/[^0-9.].*//' || true)"
ver_ge() { [[ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -1)" == "$2" ]]; }

if [[ -n "$hypr_ver" ]] && ! ver_ge "$hypr_ver" "0.56"; then
    warn "Hyprland $hypr_ver is older than 0.56 (no Lua config). Expected on Kali."
    warn "Check: apt-cache policy hyprland"
fi
if [[ -n "$qs_ver" ]] && ! ver_ge "$qs_ver" "0.3"; then
    warn "Quickshell $qs_ver is older than 0.3; the shell may not load."
fi

# ── apt ───────────────────────────────────────────────────────────────
APT_PKGS=(
    # compositor + shell
    hyprland hyprland-guiutils hypridle hyprlock hyprpicker hyprsunset
    quickshell
    xdg-desktop-portal xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk xdg-desktop-portal-kde
    # qt6 runtime pieces the shell and the greeter need. The -dev
    # packages are how Debian ships qml runtime plugins (qt6-qpa-plugins
    # is pulled in by qt6-wayland) and qsb (qt6-shadertools-dev).
    qtvirtualkeyboard-plugin qt6-virtualkeyboard-plugin
    qt6-base-dev qt6-declarative-dev qt6-wayland qt6-svg-dev
    qt6-multimedia-dev qt6-5compat-dev qt6-shadertools-dev
    gstreamer1.0-libav
    # session
    polkit-kde-agent-1 gnome-keyring
    network-manager bluez bluez-tools
    # look
    kitty dolphin
    fish starship fastfetch mpv eza
    fonts-jetbrains-mono fonts-inter fontconfig
    breeze breeze-icon-theme
    librsvg2-bin
    # audio / backlight / media
    pipewire pipewire-pulse wireplumber pavucontrol-qt
    playerctl upower brightnessctl cava
    # tools the shell actually calls. hyprshot is not packaged: it is
    # fetched from GitHub further down. songrec has no Debian package
    # either and is offered as a source build.
    wl-clipboard cliphist grim slurp swappy tesseract-ocr
    tesseract-ocr-eng tesseract-ocr-fra wf-recorder whisper.cpp
    jq imagemagick qalc libqalculate23 rsync libnotify-bin wtype
    python3 python3-pil python3-numpy python3-opencv
    git curl unzip
    # display, power, drives, file search, file dialogs
    ddcutil fd-find udisks2 power-profiles-daemon zenity
    # kwriteconfig6, used by apply-app-theme.sh for Dolphin
    libkf6config-bin
)

filter_apt() {
    local p out=()
    for p in "$@"; do
        # NOTHING_SKIP: names the caller installs (or does not want) itself,
        # e.g. dolphin when another file manager was chosen.
        [[ " ${NOTHING_SKIP:-} " == *" $p "* ]] && { ok "$p skipped (chosen elsewhere)" >&2; continue; }
        if apt-cache policy "$p" 2>/dev/null | grep -q 'Candidate: [0-9]'; then
            out+=("$p")
        else
            warn "no apt candidate, skipping: $p"
        fi
    done
    ((${#out[@]})) && printf '%s\n' "${out[@]}"
}

log "apt index"
run sudo apt-get update -qq || warn "apt-get update failed; continuing on the existing index"

log "Official packages"
mapfile -t APT_OK < <(filter_apt "${APT_PKGS[@]}" ${NOTHING_EXTRA:-})
if ((${#APT_OK[@]})); then
    run sudo apt-get install -y --no-install-recommends "${APT_OK[@]}"
fi

# ── Assets with no Debian package (the AUR set) ───────────────────────
# Per-user, under ~/.local, exactly like the theme script expects.

mkdir -p "$BIN" "$DATA/fonts"

# Nothing typefaces: Ndot55/57/77 and Inter, the same files the AUR
# package ttf-nothing-font-git installs.
install_fonts() {
    if [[ -f "$DATA/fonts/Ndot77JPExtended.ttf" ]]; then
        ok "Nothing typefaces already installed"
        return
    fi
    local tmp f
    tmp="$(mktemp -d)"
    log "Nothing typefaces (Ndot, Inter)"
    local files=(
        Ndot55-Regular.otf Ndot55Caps-Regular.otf Ndot57-Regular.otf
        Ndot57Caps-Regular.otf Ndot77JPExtended.ttf
        Inter-Light.otf Inter-Medium.otf Inter-Regular.ttf InterVariable-Italic.ttf
        NType82-Headline.otf NType82-Regular.otf NType82Mono-Regular.otf
        LetteraMonoLL-Regular.otf LetteraMonoLL-Light.otf
    )
    for f in "${files[@]}"; do
        curl -fsSL --max-time 60 -o "$tmp/$f" \
            "https://raw.githubusercontent.com/xeji01/nothingfont/main/fonts/$f" \
            || warn "font not fetched: $f"
    done
    mkdir -p "$DATA/fonts/Nothing"
    mv "$tmp"/* "$DATA/fonts/Nothing/" 2>/dev/null || true
    rmdir "$tmp" 2>/dev/null || rm -rf "$tmp"
    fc-cache -f "$DATA/fonts" >/dev/null 2>&1 || true
    ok "fonts under $DATA/fonts/Nothing"
}

# JetBrains Mono Nerd Font: Debian's fonts-jetbrains-mono has no glyph
# patch, and the bar renders icons through it.
install_nerd_font() {
    if compgen -G "$DATA/fonts/JetBrainsMono/*.ttf" >/dev/null 2>&1; then
        ok "JetBrains Nerd Font already installed"
        return
    fi
    local tmp
    tmp="$(mktemp -d)"
    log "JetBrains Mono Nerd Font"
    if curl -fsSL --max-time 120 \
        -o "$tmp/nerd.tar.xz" \
        "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz"; then
        mkdir -p "$DATA/fonts/JetBrainsMono"
        tar -C "$DATA/fonts/JetBrainsMono" -xf "$tmp/nerd.tar.xz" 2>/dev/null \
            || warn "nerd font archive did not extract"
        fc-cache -f "$DATA/fonts" >/dev/null 2>&1 || true
    else
        warn "nerd font download failed"
    fi
    rm -rf "$tmp"
}

# Bibata cursor, the theme Hyprland's env.lua names.
install_bibata() {
    if [[ -d "$DATA/icons/Bibata-Modern-Classic" ]]; then
        ok "Bibata cursor already installed"
        return
    fi
    local tmp url
    tmp="$(mktemp -d)"
    log "Bibata cursor"
    url="$(curl -fsSL --max-time 30 \
        https://api.github.com/repos/ful1e5/Bibata_Cursor/releases/latest 2>/dev/null \
        | python3 -c 'import json,sys
try:
    d=json.load(sys.stdin)
    print(next(a["browser_download_url"] for a in d["assets"]
               if "Modern-Classic.tar" in a["name"]))
except Exception: print("")')"
    if [[ -n "$url" ]] && curl -fsSL --max-time 120 -o "$tmp/bibata.tar.xz" "$url"; then
        mkdir -p "$DATA/icons"
        tar -C "$DATA/icons" -xf "$tmp/bibata.tar.xz" 2>/dev/null \
            || warn "bibata archive did not extract"
    else
        warn "bibata download failed"
    fi
    rm -rf "$tmp"
}

# Qogir supplies the application icons the Nothing theme inherits. Not
# packaged; installed per-user from source, dark variant only.
install_qogir() {
    if [[ -d "$DATA/icons/Qogir-Dark" ]]; then
        ok "Qogir icons already installed"
        return
    fi
    local tmp
    tmp="$(mktemp -d)"
    log "Qogir icon theme (inherited by Nothing)"
    if git clone -q --depth 1 https://github.com/vinceliuice/Qogir-icon-theme "$tmp/qogir" 2>/dev/null; then
        ( cd "$tmp/qogir" && bash install.sh -d "$DATA/icons" -t all >/dev/null 2>&1 ) \
            || ( cd "$tmp/qogir" && bash install.sh -d "$DATA/icons" >/dev/null 2>&1 ) \
            || warn "qogir installer failed"
    else
        warn "qogir clone failed"
    fi
    rm -rf "$tmp"
}

# hyprshot: a script, not a package. The screenshot page uses its own
# grim/slurp pipeline, but the keybind and the session expect it.
install_hyprshot() {
    if have hyprshot || [[ -x "$BIN/hyprshot" ]]; then
        ok "hyprshot already available"
        return
    fi
    log "hyprshot"
    curl -fsSL --max-time 30 -o "$BIN/hyprshot" \
        https://raw.githubusercontent.com/Gustash/hyprshot/main/hyprshot \
        && chmod 755 "$BIN/hyprshot" && ok "$BIN/hyprshot" \
        || { rm -f "$BIN/hyprshot"; warn "hyprshot not installed"; }
}

# Debian ships fd as fdfind; the shell calls `fd` throughout.
link_fd() {
    if have fd; then return; fi
    if have fdfind; then
        ln -sf "$(command -v fdfind)" "$BIN/fd"
        ok "fd -> fdfind ($BIN/fd)"
    fi
}

install_fonts
install_nerd_font
install_bibata
install_qogir
install_hyprshot
link_fd

case ":$PATH:" in
    *":$BIN:"*) ;;
    *) warn "$BIN is not on PATH; the shell expects fd and hyprshot from there" ;;
esac

# ── Offers ────────────────────────────────────────────────────────────

# songrec: Ubuntu-only package, needs a Rust build here.
offer_songrec() {
    if have songrec; then
        ok "songrec already present (Song recognition works)"
        return
    fi
    log "Song recognition (songrec)"
    printf '%s\n' \
        "  Essential Space's song recognition calls songrec, which Debian" \
        "  does not package. It is a Rust build, roughly five minutes."
    if ! ask_yn "Build songrec from source?" n; then
        warn "Skipped. Later: cargo install songrec"
        return
    fi
    have cargo || { run sudo apt-get install -y --no-install-recommends cargo; }
    run cargo install --locked songrec || warn "songrec build failed"
}

# SDDM is optional: the session entry works from GDM too.
offer_sddm() {
    if have sddm; then
        ok "SDDM already installed ($(systemctl is-enabled sddm 2>/dev/null || echo not enabled))"
        return
    fi
    log "Display manager"
    printf '%s\n' \
        "  The installer registers a wayland-sessions entry that GDM also" \
        "  lists. SDDM is only needed for the Nothing greeter theme, and" \
        "  switching display manager on a running setup can lock the box" \
        "  out of a graphical login until it is re-enabled."
    if ! ask_yn "Install SDDM anyway?" n; then
        warn "Skipped. Later: sudo apt-get install sddm && sudo systemctl enable sddm"
        return
    fi
    run sudo apt-get install -y --no-install-recommends sddm \
        || { warn "could not install sddm"; return; }
    warn "Enable it yourself: sudo systemctl enable --now sddm (and disable gdm)"
}

offer_kdeconnect() {
    if have kdeconnect-cli; then
        ok "kdeconnect-cli already present (Phone section works)"
        return
    fi
    log "KDE Connect"
    printf '%s\n' \
        "  Settings > Network and the control centre have a Phone section" \
        "  (battery, Send clipboard, Ring, Ping). Hidden until installed; its" \
        "  daemon then announces itself on the LAN to pair with a phone."
    if ! ask_yn "Install KDE Connect?" n; then
        warn "Skipped. Later: sudo apt-get install kdeconnect"
        return
    fi
    run sudo apt-get install -y --no-install-recommends kdeconnect \
        || { warn "could not install kdeconnect"; return; }
    ok "KDE Connect is ready. Pair your phone from its own app."
}

offer_warp() {
    if have warp-cli; then
        ok "warp-cli already present (WARP tile in the control centre)"
        return
    fi
    log "Cloudflare WARP"
    printf '%s\n' \
        "  The control centre has a WARP (1.1.1.1) toggle, hidden until" \
        "  warp-cli exists. cloudflare-warp is not in Debian; this adds" \
        "  Cloudflare's own apt repository."
    if ! ask_yn "Install Cloudflare WARP?" n; then
        warn "Skipped. Later: see pkg.cloudflareclient.com"
        return
    fi
    run bash -c 'curl -fsSL https://pkg.cloudflareclient.com/pubkey.gpg \
        | sudo gpg --yes --dearmor -o /usr/share/keyrings/cloudflare-warp-archive-keyring.gpg' \
        && run bash -c 'echo "deb [signed-by=/usr/share/keyrings/cloudflare-warp-archive-keyring.gpg] https://pkg.cloudflareclient.com/ $(. /etc/os-release; echo $VERSION_CODENAME) main" | sudo tee /etc/apt/sources.list.d/cloudflare-client.list' \
        && run sudo apt-get update -qq \
        && run sudo apt-get install -y --no-install-recommends cloudflare-warp \
        && ok "WARP is ready. Toggle it from the control centre (SUPER+N)." \
        || warn "could not install cloudflare-warp"
}

offer_bluetooth() {
    if systemctl is-enabled --quiet bluetooth.service 2>/dev/null; then
        ok "bluetooth.service already enabled"
        return
    fi
    if ! systemctl list-unit-files bluetooth.service >/dev/null 2>&1; then
        warn "bluetooth.service not found; enable it by hand if you need it"
        return
    fi
    log "Bluetooth"
    if ! ask_yn "Enable Bluetooth at startup?" y; then
        warn "Skipped. Later: sudo systemctl enable --now bluetooth.service"
        return
    fi
    run sudo systemctl enable --now bluetooth.service \
        || warn "could not enable bluetooth.service"
}

offer_songrec
offer_sddm
offer_kdeconnect
offer_warp
offer_bluetooth

ok "Dependencies are in place."
