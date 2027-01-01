#!/usr/bin/env bash
# Run the installer from a GitHub source archive; no git clone.
#
#   curl -fsSL https://raw.githubusercontent.com/zudio-infosec/nought-linux/main/bootstrap.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/zudio-infosec/nought-linux/main/bootstrap.sh | bash -s -- --standard
set -euo pipefail

REPO="https://github.com/zudio-infosec/nought-linux"
ARCHIVE_URL="$REPO/archive/refs/heads/main.tar.gz"
MODE=auto

usage() {
    cat <<'EOF'
Nought bootstrap (downloads a temporary source archive; does not git clone)

  --apps       run the interactive Debian/Kali app-choice installer
  --standard   run the standard distro-aware installer
  --help       show this help

With no mode, apt-based systems use the app-choice installer and other
systems use the standard installer. Remaining options pass through, such
as --yes for the app-choice installer or --noconfirm for the standard one.
EOF
}

case "${1:-}" in
    --help|-h) usage; exit 0 ;;
    --apps) MODE=apps; shift ;;
    --standard) MODE=standard; shift ;;
esac

# With `curl ... | bash`, bash reads this script from stdin. Installer
# prompts must read from the user's terminal instead of the exhausted pipe.
if [[ ! -t 0 && -r /dev/tty ]]; then
    exec </dev/tty
fi

command -v curl >/dev/null 2>&1 || { echo "bootstrap: curl is required" >&2; exit 1; }
command -v tar >/dev/null 2>&1 || { echo "bootstrap: tar is required" >&2; exit 1; }

WORK="$(mktemp -d "${TMPDIR:-/tmp}/nought-bootstrap.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
SRC="$WORK/source"
mkdir -p "$SRC"

echo "Downloading Nought source archive (no git clone)"
curl --fail --location --silent --show-error \
    --connect-timeout 15 --max-time 180 --retry 2 \
    --proto '=https' --proto-redir '=https' --tlsv1.2 \
    "$ARCHIVE_URL" -o "$WORK/source.tar.gz"
tar --extract --gzip --file "$WORK/source.tar.gz" \
    --directory "$SRC" --strip-components=1 --no-same-owner
[[ -x "$SRC/install" && -x "$SRC/install-kali.sh" ]] || {
    echo "bootstrap: downloaded archive does not contain the Nought installers" >&2
    exit 1
}

# The installer registers a session launcher that points back into the
# source tree. Keep that tree after bootstrap exits so the session remains
# runnable; only the downloaded archive and staging directory are temporary.
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
PERSISTENT_SRC="$DATA_HOME/nought-linux"
mkdir -p "$DATA_HOME"
if [[ -e "$PERSISTENT_SRC" && ! -f "$PERSISTENT_SRC/.nought-bootstrap-managed" ]]; then
    echo "bootstrap: refusing to replace existing unmarked path: $PERSISTENT_SRC" >&2
    echo "Move it aside, then run bootstrap again." >&2
    exit 1
fi
rm -rf "$PERSISTENT_SRC"
mkdir -p "$PERSISTENT_SRC"
cp -a "$SRC"/. "$PERSISTENT_SRC"/
touch "$PERSISTENT_SRC/.nought-bootstrap-managed"
SRC="$PERSISTENT_SRC"

if [[ "$MODE" == apps ]] || { [[ "$MODE" == auto ]] && command -v apt-get >/dev/null 2>&1; }; then
    if [[ "$MODE" == apps ]] && ! command -v apt-get >/dev/null 2>&1; then
        echo "bootstrap: --apps is for Kali/Debian systems with apt-get" >&2
        exit 1
    fi
    bash "$SRC/install-kali.sh" "$@"
else
    bash "$SRC/install" "$@"
fi
