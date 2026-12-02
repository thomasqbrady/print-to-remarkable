# print-to-remarkable

Adds **Print to reMarkable** to the PDF menu of the macOS print dialog. Print
from any app, pick it, and the document shows up on your reMarkable, scaled to
fit the screen.

## Install

With Homebrew:

```bash
brew install thomasqbrady/remarkable/rmapi thomasqbrady/remarkable/print-to-remarkable
```

Both formulas are named because Homebrew only trusts tap formulas you ask for
explicitly.

```bash
print-to-remarkable install
```

Or from a clone:

```bash
git clone https://github.com/thomasqbrady/print-to-remarkable.git
cd print-to-remarkable
./install.sh
```

The clone route requires `python3` (the Xcode command line tools are enough).

On a Mac that has never talked to your reMarkable account, pair it once:

```bash
rmapi
```

and enter a one-time code from <https://my.remarkable.com/device/desktop/connect>.
The pairing lives in `~/Library/Application Support/rmapi/rmapi.conf`. It holds
your account tokens, so it is deliberately not part of this repo.

## What gets installed

| Path | Purpose |
| --- | --- |
| `~/Library/PDF Services/Print to reMarkable.sh` | The print-menu entry. Stages the PDF and launches the app. |
| `~/Applications/RmapiUpload.app` | Background app that resizes and uploads. PDF Services scripts are sandboxed without network access, so the upload has to happen here. |
| `~/Library/Application Support/print-to-remarkable/venv` | Python environment with `pypdf` for resizing. |
| `~/.local/bin/rmapi` | [rmapi](https://github.com/ddvk/rmapi), downloaded only if no copy is already installed. |

With Homebrew, the last two come from the formula's own Python environment and
the tap's `rmapi` formula instead.

## Troubleshooting

Everything is logged to `/tmp/rmapi-print.log`.

**`failed to build documents tree ... status 400`** (or other sync errors that
appear out of nowhere): reMarkable changed their cloud API and rmapi needs to
catch up. Update it with `brew upgrade rmapi`, or from a clone:

```bash
./install.sh --update-rmapi
```

## Uninstall

```bash
print-to-remarkable uninstall
```

or `./uninstall.sh` from a clone.

This leaves rmapi and its pairing in place.
