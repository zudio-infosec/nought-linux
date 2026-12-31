#!/usr/bin/env bash
# Start cliphist relays if they are not already running.
set -uo pipefail
ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
WATCH="$ROOT/scripts/cliphist-watch.sh"
[[ -x "$WATCH" ]] || exit 0

# Both relays are needed: a text watcher does not store images and vice
# versa. The old process-wide check saw either wl-paste process and skipped
# starting both, leaving clipboard history dependent on which watcher won
# the race at session startup.
command -v wl-paste >/dev/null 2>&1 || exit 0
command -v cliphist >/dev/null 2>&1 || exit 0

watcher_running() {
    pgrep -u "${UID:-$(id -u)}" -f "wl-paste --type $1 --watch" >/dev/null 2>&1
}

if ! watcher_running text; then
    wl-paste --type text --watch "$WATCH" text >/dev/null 2>&1 &
fi
if ! watcher_running image; then
    wl-paste --type image --watch "$WATCH" image >/dev/null 2>&1 &
fi
