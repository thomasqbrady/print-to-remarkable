#!/bin/bash
# Installs the "Print to reMarkable" entry in the macOS print dialog's PDF menu.
#
#   ./install.sh                 install or reinstall
#   ./install.sh --update-rmapi  also replace rmapi with the latest release
#
# A package manager that already provides a Python with pypdf and an rmapi
# binary can pass them in PRINT_TO_REMARKABLE_PYTHON and
# PRINT_TO_REMARKABLE_RMAPI; this script then sets up neither.

set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
APP="$HOME/Applications/RmapiUpload.app"
SERVICES="$HOME/Library/PDF Services"
SUPPORT="$HOME/Library/Application Support/print-to-remarkable"
RMAPI_CONF="$HOME/Library/Application Support/rmapi/rmapi.conf"
RMAPI_DEST="$HOME/.local/bin/rmapi"
PYTHON="${PRINT_TO_REMARKABLE_PYTHON:-}"
RMAPI="${PRINT_TO_REMARKABLE_RMAPI:-}"

UPDATE_RMAPI=0
for arg in "$@"; do
    case "$arg" in
        --update-rmapi) UPDATE_RMAPI=1 ;;
        *) echo "Unknown option: $arg" >&2; exit 2 ;;
    esac
done

if [ "$(uname)" != "Darwin" ]; then
    echo "This only works on macOS." >&2
    exit 1
fi

if [ "$UPDATE_RMAPI" -eq 1 ] && [ -n "$RMAPI" ]; then
    echo "rmapi at $RMAPI is managed by your package manager; update it there." >&2
    exit 2
fi

find_rmapi() {
    local candidate
    for candidate in \
        "$RMAPI_DEST" \
        /opt/homebrew/bin/rmapi \
        /usr/local/bin/rmapi \
        "$HOME/go/bin/rmapi"; do
        if [ -x "$candidate" ]; then
            echo "$candidate"
            return 0
        fi
    done
    return 1
}

# rmapi is not in Homebrew; the maintained fork publishes macOS binaries.
install_rmapi() {
    local asset tmp binary
    case "$(uname -m)" in
        arm64) asset="rmapi-macos-arm64.zip" ;;
        x86_64) asset="rmapi-macos-intel.zip" ;;
        *) echo "Unsupported architecture: $(uname -m)" >&2; return 1 ;;
    esac
    tmp=$(mktemp -d)
    echo "Downloading rmapi ($asset) from github.com/ddvk/rmapi..."
    curl -fsSL "https://github.com/ddvk/rmapi/releases/latest/download/$asset" -o "$tmp/rmapi.zip"
    unzip -q "$tmp/rmapi.zip" -d "$tmp/unpacked"
    binary=$(find "$tmp/unpacked" -type f -name rmapi | head -n 1)
    if [ -z "$binary" ]; then
        echo "No rmapi binary found in $asset." >&2
        rm -rf "$tmp"
        return 1
    fi
    mkdir -p "$(dirname "$RMAPI_DEST")"
    install -m 755 "$binary" "$RMAPI_DEST"
    rm -rf "$tmp"
    echo "Installed rmapi to $RMAPI_DEST"
}

echo "Installing RmapiUpload.app..."
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
install -m 644 "$REPO/app/Info.plist" "$APP/Contents/Info.plist"
install -m 755 "$REPO/app/rmapi-upload" "$APP/Contents/MacOS/rmapi-upload"
install -m 755 "$REPO/app/resize-pdf.py" "$APP/Contents/MacOS/resize-pdf.py"

echo "Installing the PDF Services script..."
mkdir -p "$SERVICES"
install -m 755 "$REPO/pdf-service/Print to reMarkable.sh" "$SERVICES/Print to reMarkable.sh"

mkdir -p "$SUPPORT"
if [ -z "$PYTHON" ]; then
    echo "Setting up Python environment for PDF resizing..."
    python3 -m venv "$SUPPORT/venv"
    "$SUPPORT/venv/bin/pip" install --quiet --disable-pip-version-check --upgrade pypdf
    PYTHON="$SUPPORT/venv/bin/python3"
else
    rm -rf "$SUPPORT/venv"
fi

if [ -z "$RMAPI" ]; then
    if [ "$UPDATE_RMAPI" -eq 1 ] || ! find_rmapi > /dev/null; then
        install_rmapi
    fi
    RMAPI=$(find_rmapi)
fi
echo "Using rmapi at $RMAPI"

# Read by the app at upload time.
printf 'PYTHON=%q\nRMAPI=%q\n' "$PYTHON" "$RMAPI" > "$SUPPORT/config"

echo
echo "Done. Look for \"Print to reMarkable\" under the PDF menu in any print dialog."
if [ ! -f "$RMAPI_CONF" ]; then
    echo
    echo "This Mac is not paired with your reMarkable account yet. Run:"
    echo
    echo "    $RMAPI"
    echo
    echo "and enter a one-time code from https://my.remarkable.com/device/desktop/connect"
fi
