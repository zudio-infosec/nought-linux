#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# A file that predates Nought must survive uninstall.
mkdir -p "$WORK/user/config/fish"
printf '# personal fish config\n' >"$WORK/user/config/fish/config.fish"
HOME="$WORK/user" XDG_CONFIG_HOME="$WORK/user/config" \
    XDG_DATA_HOME="$WORK/user/data" bash "$ROOT/scripts/uninstall.sh" >/dev/null
grep -qx '# personal fish config' "$WORK/user/config/fish/config.fish"

# The exact shipped starter may be removed when it has no backup.
mkdir -p "$WORK/default/config/fish"
cp "$ROOT/config/fish/config.fish" "$WORK/default/config/fish/config.fish"
HOME="$WORK/default" XDG_CONFIG_HOME="$WORK/default/config" \
    XDG_DATA_HOME="$WORK/default/data" bash "$ROOT/scripts/uninstall.sh" >/dev/null
[[ ! -e "$WORK/default/config/fish/config.fish" ]]

# If installation backed up the user's file, restore that exact file.
mkdir -p "$WORK/backup/config/fish"
printf '# shipped starter\n' >"$WORK/backup/config/fish/config.fish"
printf '# original fish config\n' >"$WORK/backup/config/fish/config.fish.bak-1"
HOME="$WORK/backup" XDG_CONFIG_HOME="$WORK/backup/config" \
    XDG_DATA_HOME="$WORK/backup/data" bash "$ROOT/scripts/uninstall.sh" >/dev/null
grep -qx '# original fish config' "$WORK/backup/config/fish/config.fish"

echo 'uninstall: personal fish config preserved; shipped starter removed; backup restored'
