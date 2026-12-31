#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/bin"

cat >"$WORK/bin/wl-paste" <<'SH'
#!/usr/bin/env bash
printf '%s\n' "$*" >>"$CLIPTEST_LOG"
SH
cat >"$WORK/bin/cliphist" <<'SH'
#!/usr/bin/env bash
exit 0
SH
cat >"$WORK/bin/pgrep" <<'SH'
#!/usr/bin/env bash
if [[ "${CLIPTEST_EXISTING_TEXT:-false}" == true && "$*" == *"--type text --watch"* ]]; then
    exit 0
fi
exit 1
SH
chmod +x "$WORK/bin/"*
export CLIPTEST_LOG="$WORK/calls"
export PATH="$WORK/bin:$PATH"
wait_for_calls() {
    local want="$1" i
    for i in {1..50}; do
        [[ -f "$CLIPTEST_LOG" && "$(wc -l <"$CLIPTEST_LOG")" -ge "$want" ]] && return 0
        sleep 0.01
    done
    return 1
}

# Nothing running: both data types need a relay.
bash "$ROOT/scripts/ensure-cliphist.sh"
wait_for_calls 2
[[ "$(wc -l <"$CLIPTEST_LOG")" -eq 2 ]]
grep -q -- '--type text --watch' "$CLIPTEST_LOG"
grep -q -- '--type image --watch' "$CLIPTEST_LOG"

# A surviving text watcher must not suppress a missing image watcher.
: >"$CLIPTEST_LOG"
export CLIPTEST_EXISTING_TEXT=true
bash "$ROOT/scripts/ensure-cliphist.sh"
wait_for_calls 1
[[ "$(wc -l <"$CLIPTEST_LOG")" -eq 1 ]]
grep -q -- '--type image --watch' "$CLIPTEST_LOG"

echo 'clipboard watchers: both types start; missing type is restored independently'
