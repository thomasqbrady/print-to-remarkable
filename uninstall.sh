#!/bin/bash
# Removes everything install.sh put in place except rmapi and its pairing,
# which other tools may be using.

set -euo pipefail

rm -rf "$HOME/Applications/RmapiUpload.app"
rm -f "$HOME/Library/PDF Services/Print to reMarkable.sh"
rm -rf "$HOME/Library/Application Support/print-to-remarkable"

echo "Removed Print to reMarkable."
echo "rmapi and its pairing (~/Library/Application Support/rmapi) were left in place."
