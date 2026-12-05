#!/bin/zsh
# Run the headless checks.
#   ./test/run.sh [file.pdf]        library check: build/test/headless.log, page<N>.png
#   ./test/run.sh demo [file.pdf]   demo stack off screen: build/test/demo.log, demo.png
#   ./test/run.sh build_demo        rebuild demo/PDFDemo.hyperxtalk from its script file
cd "$(dirname "$0")/.."
HXT=${HXT:-$HOME/Developer/HyperXTalk}
ENGINE="$HXT/_build/mac/Release/HyperXTalk.app/Contents/MacOS/HyperXTalk"
SCRIPT=headless
if [ "$1" = demo ]; then SCRIPT=demo_snapshot; shift; fi
if [ "$1" = build_demo ]; then SCRIPT=build_demo; shift; rm -f demo/PDFDemo.hyperxtalk; fi
LOG=${SCRIPT/_snapshot/}
export HXTPDF_ROOT="$PWD"
export HXTPDF_PKG="$PWD/build/com.hyperxtalk.library.pdf"
export HXTPDF_FILE="${1:-$HXT/ide/Android Release Notes.pdf}"
export HXTPDF_OUT="$PWD/build/test"
mkdir -p "$HXTPDF_OUT"
rm -f "$HXTPDF_OUT/$LOG.log"

# A script error leaves a -ui engine hanging, so give it a time limit.
"$ENGINE" -ui "$PWD/test/$SCRIPT.hyperxtalkscript" &
pid=$!
( sleep 40; kill -9 $pid 2>/dev/null ) &
guard=$!
wait $pid 2>/dev/null
echo "engine exit: $?"
kill $guard 2>/dev/null
cat "$HXTPDF_OUT/$LOG.log"
