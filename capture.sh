#!/usr/bin/env bash
set -euo pipefail

: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL to capture}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence output directory}"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the worker runtime}"

# Keep browser evidence out of the source tree and use the worker-provided browser.
/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
export CAPTURE_STRICT=1
export CAPTURE_READY_SELECTOR='#app-ready'
export CAPTURE_AUTO_START=true

# default-capture opens CAPTURE_URL verbatim in its own Playwright browser,
# waits for the app marker and loaded fonts, captures both viewports, then closes it.
/usr/bin/time -p node "$RUNTIME_DIR/scripts/default-capture.mjs"

# A missing artifact is a capture-script defect, not a transient browser outage.
/usr/bin/time -p test -s "$CAPTURE_DIR/final-desktop.png"
/usr/bin/time -p test -s "$CAPTURE_DIR/final-mobile.png"
/usr/bin/time -p file "$CAPTURE_DIR/final-desktop.png" "$CAPTURE_DIR/final-mobile.png"
