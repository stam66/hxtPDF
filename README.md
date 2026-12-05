# hxtPDF

Proof of concept: a PDF library for HyperXTalk, built on
[PDFium](https://pdfium.googlesource.com/pdfium/) through LCB's foreign
function interface. There is no C glue code; `src/pdf.lcb` binds PDFium
directly.

macOS arm64 only so far.

## Handlers

| Handler | Result |
|---|---|
| `pdfOpen(path, password)` | a document number (password may be empty) |
| `pdfClose document` | |
| `pdfPageCount(document)` | number of pages |
| `pdfPageSize(document, page)` | `width,height` in points |
| `pdfPageText(document, page)` | the page's text |
| `pdfFindText(document, page, text, caseSensitive)` | lines of `match,left,top,right,bottom` in points from the page's top left |
| `pdfRenderPage(document, page, scale)` | array: `width`, `height`, `imageData` |

Pages are numbered from 1. `scale` is pixels per point (1 = 72 dpi). Errors
are thrown.

```
put pdfOpen(tPath, "") into tDoc
put pdfRenderPage(tDoc, 1, 2) into tRender
set the width of image "page" to tRender["width"]
set the height of image "page" to tRender["height"]
set the imageData of image "page" to tRender["imageData"]
pdfClose tDoc
```

## Build and test

```
./build.sh              # build/com.hyperxtalk.library.pdf (+ .lce)
./test/run.sh           # headless check, output in build/test
./test/run.sh demo      # off-screen snapshot of the demo stack
./test/run.sh build_demo  # rebuild demo/PDFDemo.hyperxtalk
```

`build.sh` uses `lc-compile` from a HyperXTalk checkout (`HXT=...`, default
`~/Developer/HyperXTalk`).

`demo/PDFDemo.hyperxtalk` opens in the IDE and loads the library from
`build/`. Its stack script is kept in `demo/PDFDemo-stackscript.txt`; the
stack is rebuilt from that file.

## PDFium

`third_party/pdfium-mac-arm64` is the unmodified `pdfium-mac-arm64.tgz` from
[bblanchon/pdfium-binaries](https://github.com/bblanchon/pdfium-binaries)
release `chromium/8193` (PDFium 160.0.8193.0), sha256
`c300f2e27aa33b08d68ca0170491a0d99197eea932f63b817d57745d0ab22ca0`.
Its licences are in that folder.

## Licence

MIT, see `LICENSE`. PDFium and the libraries it bundles have their own
licences, in `third_party/pdfium-mac-arm64`.
