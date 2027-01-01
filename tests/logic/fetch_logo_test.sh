#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/config/fastfetch"
cat >"$WORK/config/fastfetch/config.jsonc" <<'JSONC'
{
  "logo": {
    "type": "file",
    "source": "~/.config/fastfetch/logos/arch.txt",
    "color": { "1": "#ffffff", "2": "#262626" },
    "padding": { "left": 2, "right": 4, "top": 1 }
  },
  "modules": []
}
JSONC

export XDG_CONFIG_HOME="$WORK/config"
export XDG_STATE_HOME="$WORK/state"
bash "$ROOT/scripts/fetch-logo.sh" kali >/dev/null
grep -q '"type": "builtin"' "$WORK/config/fastfetch/config.jsonc"
grep -q '"source": "Kali_small"' "$WORK/config/fastfetch/config.jsonc"
[[ "$(cat "$WORK/config/fastfetch/logo")" == kali ]]

bash "$ROOT/scripts/fetch-logo.sh" alternate kali arch >/dev/null
[[ "$(cat "$WORK/config/fastfetch/logo")" == 'kali arch' ]]
grep -q '"source": "Kali_small"' "$WORK/config/fastfetch/config.jsonc"

printf 'ID=kali\n' >"$WORK/os-release"
export NOTHING_OS_RELEASE="$WORK/os-release"
bash "$ROOT/scripts/fetch-logo.sh" auto >/dev/null
[[ "$(cat "$WORK/config/fastfetch/logo")" == kali ]]
grep -q '"source": "Kali_small"' "$WORK/config/fastfetch/config.jsonc"

printf 'ID=arch\n' >"$WORK/os-release"
bash "$ROOT/scripts/fetch-logo.sh" auto >/dev/null
[[ "$(cat "$WORK/config/fastfetch/logo")" == arch ]]
grep -q '"type": "builtin"' "$WORK/config/fastfetch/config.jsonc"
grep -q '"source": "Arch"' "$WORK/config/fastfetch/config.jsonc"

printf 'ID=debian\n' >"$WORK/os-release"
bash "$ROOT/scripts/fetch-logo.sh" auto >/dev/null
[[ "$(cat "$WORK/config/fastfetch/logo")" == debian ]]
grep -q '"source": "Debian"' "$WORK/config/fastfetch/config.jsonc"

printf 'ID=ubuntu\n' >"$WORK/os-release"
bash "$ROOT/scripts/fetch-logo.sh" auto >/dev/null
[[ "$(cat "$WORK/config/fastfetch/logo")" == nothing ]]
grep -Fq "\"source\": \"$WORK/config/fastfetch/logos/nothing.txt\"" "$WORK/config/fastfetch/config.jsonc"

echo 'fastfetch logo: distro detection, Kali sizing, pinning and rotation work'
