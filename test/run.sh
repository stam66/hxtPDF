#!/bin/bash
# Run the headless checks.  Exits non-zero if a check fails.
#   ./test/run.sh [file.pdf]        library check: build/test/headless.log, page1.png
#   ./test/run.sh viewer [file.pdf] the PDF Viewer widget: build/test/viewer.log, viewer-*.png
#   ./test/run.sh demo [file.pdf]   demo stack off screen: build/test/demo.log, demo.png
#   ./test/run.sh build_viewer_demo rebuild demo/PDFViewerDemo.hyperxtalk from its script file
#   ./test/run.sh build_demo        rebuild demo/PDFDemo.hyperxtalk from its script file
#
# The engine is HXT_ENGINE, or the development engine of a HyperXTalk
# checkout on a Mac (HXT=..., default ~/Developer/HyperXTalk).
cd "$(dirname "$0")/.."
HXT=${HXT:-$HOME/Developer/HyperXTalk}
ENGINE=${HXT_ENGINE:-$HXT/_build/mac/Release/HyperXTalk.app/Contents/MacOS/HyperXTalk}
SCRIPT=headless
if [ "$1" = demo ]; then SCRIPT=demo_snapshot; shift; fi
if [ "$1" = viewer ]; then SCRIPT=viewer; shift; rm -f build/test/viewer-*.png; fi
if [ "$1" = build_viewer_demo ]; then SCRIPT=build_viewer_demo; shift; rm -f demo/PDFViewerDemo.hyperxtalk; fi
if [ "$1" = build_demo ]; then SCRIPT=build_demo; shift; rm -f demo/PDFDemo.hyperxtalk; fi
LOG=${SCRIPT/_snapshot/}
# Under Git Bash on Windows the engine needs C:/... paths, which pwd -W gives.
ROOT=$(pwd -W 2> /dev/null || pwd)
DEFAULT_FILE="$ROOT/test/sample.pdf"
if [ "$SCRIPT" != headless ] && [ -f "$HXT/ide/Android Release Notes.pdf" ]; then
  DEFAULT_FILE="$HXT/ide/Android Release Notes.pdf"
fi
export HXTPDF_ROOT="$ROOT"
export HXTPDF_PKG="$ROOT/build/com.hyperxtalk.library.pdf"
export HXTPDF_FILE="${1:-$DEFAULT_FILE}"
export HXTPDF_OUT="$ROOT/build/test"
mkdir -p build/test
rm -f "build/test/$LOG.log"

# A script error leaves a -ui engine hanging, so give it a time limit.
"$ENGINE" -ui "$ROOT/test/$SCRIPT.hyperxtalkscript" &
pid=$!
( sleep 60; kill -9 $pid 2> /dev/null ) &
guard=$!
wait $pid 2> /dev/null
echo "engine exit: $?"
{ kill $guard; wait $guard; } 2> /dev/null
cat "build/test/$LOG.log" 2> /dev/null
if ! grep -q "^END" "build/test/$LOG.log" 2> /dev/null; then echo "FAILED: the run did not finish"; exit 1; fi
if grep -q "^FAIL\|^ERROR\|COMPILE ERROR" "build/test/$LOG.log"; then echo "FAILED"; exit 1; fi
