#!/bin/bash
# macOS PDF Services script: appears in Print > PDF > "Print to reMarkable".
# PDF Services scripts run inside the printtool sandbox, which has no network
# access, so this only stages the PDF and hands it to RmapiUpload.app.

LOG="/tmp/rmapi-print.log"

# The print system passes the document title first, then the PDF path.
DOC_TITLE="$1"

PDF_FILE=""
for arg in "$@"; do
    if [ -f "$arg" ]; then
        PDF_FILE="$arg"
        break
    fi
done

if [ -z "$PDF_FILE" ]; then
    osascript -e 'display dialog "No PDF file received." buttons {"OK"} default button "OK" with icon stop with title "Print to reMarkable"'
    exit 1
fi

# The spooled PDF is removed when this script exits, so copy it somewhere the
# app can still read it. The title doubles as the document name on the tablet.
SAFE_TITLE=$(echo "$DOC_TITLE" | sed 's/[^a-zA-Z0-9 _.-]//g' | head -c 200)
if [ -z "$SAFE_TITLE" ]; then
    SAFE_TITLE="document"
fi
TMP_PDF="/tmp/rmapi-upload-${SAFE_TITLE}.pdf"
cp "$PDF_FILE" "$TMP_PDF"

# Handoff file: title on the first line, PDF path on the second.
echo "$SAFE_TITLE" > /tmp/rmapi-upload-path.txt
echo "$TMP_PDF" >> /tmp/rmapi-upload-path.txt

echo "$(date): delegating '$SAFE_TITLE' ($TMP_PDF) to RmapiUpload.app" >> "$LOG"

open -a "$HOME/Applications/RmapiUpload.app"
