#!/bin/bash
# Build the two extensions into build/: the PDF library
# (com.hyperxtalk.library.pdf, from src/pdf.lcb) and the PDF Viewer widget
# (com.hyperxtalk.widget.pdfviewer, from src/pdfviewer.lcb).  Each gets
# module.lcm + manifest.xml and PDFium for every platform in
# code/<processor>-<platform>.  A module is bytecode, the same file on every
# platform.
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

# The engine loads a code library by the name in the binding ("pdfium") from
# the folder named after its processor and platform.
copy_lib() {
  mkdir -p "$PKG/code/$2"
  cp -f "third_party/$1" "$PKG/code/$2/$3"
}

# build_extension <kind> <source>: the library and the widget are separate
# extensions, each complete with its own copy of PDFium.
build_extension() {
  PKG=$OUT/$1
  mkdir -p "$PKG"
  if [ "$MODE" != libs ]; then
    "$LCC" --modulepath "$OUT" --modulepath "$LCI" \
      --manifest "$PKG/manifest.xml" --output "$PKG/module.lcm" "$2"
  fi
  copy_lib pdfium-mac-arm64/lib/libpdfium.dylib arm64-mac pdfium.dylib
  copy_lib pdfium-linux-x64/lib/libpdfium.so x86_64-linux pdfium.so
  copy_lib pdfium-linux-arm64/lib/libpdfium.so arm64-linux pdfium.so
  copy_lib pdfium-win-x64/bin/pdfium.dll x86_64-win32 pdfium.dll
  if [ -f "$PKG/module.lcm" ] && command -v zip > /dev/null; then
    rm -f "$OUT/$1.lce"
    (cd "$PKG" && zip -qr "../$1.lce" manifest.xml module.lcm code)
    ls -la "$OUT/$1.lce"
  fi
  find "$PKG" -type f | sort
}

MODE=$1
build_extension com.hyperxtalk.library.pdf src/pdf.lcb
build_extension com.hyperxtalk.widget.pdfviewer src/pdfviewer.lcb
