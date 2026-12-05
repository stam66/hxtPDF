#!/bin/bash
# Build the PDF library extension into build/com.hyperxtalk.library.pdf:
# module.lcm + manifest.xml from src/pdf.lcb, and PDFium for every platform
# in code/<processor>-<platform>.  The module is bytecode, the same file on
# every platform.
#
#   ./build.sh            compile and assemble (and zip the .lce if zip exists)
#   ./build.sh libs       only copy the PDFium libraries (module built elsewhere)
#
# The compiler comes from a HyperXTalk checkout (HXT=..., default
# ~/Developer/HyperXTalk) or from HXT_LCC (lc-compile) and HXT_LCI (the
# folder of .lci interface files), e.g. those of an installed HyperXTalk.
set -e
cd "$(dirname "$0")"
HXT=${HXT:-$HOME/Developer/HyperXTalk}
LCC=${HXT_LCC:-$HXT/_build/mac/Release/lc-compile}
LCI=${HXT_LCI:-$HXT/_build/mac/Release/modules/lci}
OUT=build
PKG=$OUT/com.hyperxtalk.library.pdf

mkdir -p "$PKG"
if [ "$1" != libs ]; then
  "$LCC" --modulepath "$OUT" --modulepath "$LCI" \
    --manifest "$PKG/manifest.xml" --output "$PKG/module.lcm" src/pdf.lcb
fi

# The engine loads a code library by the name in the binding ("pdfium") from
# the folder named after its processor and platform.
copy_lib() {
  mkdir -p "$PKG/code/$2"
  cp -f "third_party/$1" "$PKG/code/$2/$3"
}
copy_lib pdfium-mac-arm64/lib/libpdfium.dylib arm64-mac pdfium.dylib
copy_lib pdfium-linux-x64/lib/libpdfium.so x86_64-linux pdfium.so
copy_lib pdfium-win-x64/bin/pdfium.dll x86_64-win32 pdfium.dll

if [ -f "$PKG/module.lcm" ] && command -v zip > /dev/null; then
  rm -f "$OUT/com.hyperxtalk.library.pdf.lce"
  (cd "$PKG" && zip -qr "../com.hyperxtalk.library.pdf.lce" manifest.xml module.lcm code)
  ls -la "$OUT/com.hyperxtalk.library.pdf.lce"
fi
find "$PKG" -type f | sort
