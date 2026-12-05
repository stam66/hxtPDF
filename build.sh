#!/bin/zsh
# Build the PDF library extension into build/com.hyperxtalk.library.pdf:
# module.lcm + manifest.xml from src/pdf.lcb, and PDFium in code/<arch>-mac.
#   HXT=<HyperXTalk checkout> ./build.sh
set -e
cd "$(dirname "$0")"
HXT=${HXT:-$HOME/Developer/HyperXTalk}
LCC="$HXT/_build/mac/Release/lc-compile"
LCI="$HXT/_build/mac/Release/modules/lci"
ARCH=arm64
OUT=build
PKG=$OUT/com.hyperxtalk.library.pdf

mkdir -p "$PKG/code/$ARCH-mac"
"$LCC" --modulepath "$OUT" --modulepath "$LCI" \
  --manifest "$PKG/manifest.xml" --output "$PKG/module.lcm" src/pdf.lcb

# The engine loads code libraries by the name in the binding ("pdfium").
cp -f "third_party/pdfium-mac-$ARCH/lib/libpdfium.dylib" "$PKG/code/$ARCH-mac/pdfium.dylib"

rm -f "$OUT/com.hyperxtalk.library.pdf.lce"
(cd "$PKG" && zip -qr "../com.hyperxtalk.library.pdf.lce" manifest.xml module.lcm code)
ls -la "$PKG" "$PKG/code/$ARCH-mac" "$OUT/com.hyperxtalk.library.pdf.lce"
