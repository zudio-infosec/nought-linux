#!/usr/bin/env bash
# Run the installer from a temporary GitHub source archive; no git clone.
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

if [[ "$MODE" == apps ]] || { [[ "$MODE" == auto ]] && command -v apt-get >/dev/null 2>&1; }; then
    if [[ "$MODE" == apps ]] && ! command -v apt-get >/dev/null 2>&1; then
        echo "bootstrap: --apps is for Kali/Debian systems with apt-get" >&2
        exit 1
    fi
    bash "$SRC/install-kali.sh" "$@"
else
    bash "$SRC/install" "$@"
fi
