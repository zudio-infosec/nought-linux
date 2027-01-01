#!/usr/bin/env bash
# Restore files installed by scripts/install-config.sh.
set -euo pipefail

restore() {
    local target="$1"
    if [[ -e "$target" || -L "$target" ]]; then
        rm -rf "$target"
        echo "  removed $target"
    fi
    local last
    last="$(ls -1d "$target".bak-* 2>/dev/null | sort | tail -1 || true)"
    if [[ -n "$last" ]]; then
        mv "$last" "$target"
        echo "  restored <- $last"
    fi
}

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"

echo "-> Restore ~/.config copies"
restore "$CONF/kitty"
restore "$CONF/mpv"
restore "$CONF/fontconfig"
restore "$CONF/fastfetch"
restore "$CONF/starship.toml"
restore "$CONF/fish/conf.d/nothing.fish"
# The installer only creates config.fish when there was no user file, so
# there is normally no backup to restore. Remove it only while it still
# exactly matches the shipped default; keep anything the user has changed.
fish_config="$CONF/fish/config.fish"
fish_backup="$(ls -1d "$fish_config".bak-* 2>/dev/null | sort | tail -1 || true)"
if [[ -n "$fish_backup" ]]; then
    rm -f "$fish_config"
    mv "$fish_backup" "$fish_config"
    echo "  restored <- $fish_backup"
elif [[ -f "$fish_config" ]] && cmp -s "$ROOT/config/fish/config.fish" "$fish_config"; then
    rm -f "$fish_config"
    echo "  removed $fish_config (shipped default)"
elif [[ -e "$fish_config" ]]; then
    echo "  kept user file $fish_config"
fi
restore "$CONF/quickshell/nothing"
restore "$CONF/scripts"
restore "$CONF/theme"
restore "$CONF/hypr/hypridle.conf"
restore "$CONF/hypr/lockstatus.sh"
restore "$CONF/hypr/passthrough.lua"
restore "$CONF/hypr/wallpaper.png"
restore "$CONF/hypr/hyprland.lua"
restore "$CONF/hypr/hyprland"
restore "$CONF/hypr/hyprland.conf"
restore "$DATA/applications/nothing-x.desktop"
restore "$DATA/icons/hicolor/scalable/apps/nothing-x.svg"

# Spotify is patched in place rather than configured, so removing the
# theme file would leave a themed client with nothing to read. Ask
# spicetify to put the original app back instead.
if command -v spicetify >/dev/null 2>&1; then
    echo "-> Restore Spotify"
    spicetify restore >/dev/null 2>&1 && echo "  spotify unpatched" \
        || echo "  spotify was not patched"
fi

if [[ -d "$CONF/vesktop" ]]; then
    echo "-> Remove the Vesktop theme"
    bash "$ROOT/scripts/apply-vesktop-theme.sh" --revert >/dev/null 2>&1 \
        && echo "  nothing.theme.css removed" \
        || echo "  vesktop theme was not installed"
fi

echo "Left in place: $CONF/hypr/custom.lua"
echo "Done."
