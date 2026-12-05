# hxtPDF

Proof of concept: a PDF library for HyperXTalk, built on
[PDFium](https://pdfium.googlesource.com/pdfium/) through LCB's foreign
function interface. There is no C glue code; `src/pdf.lcb` binds PDFium
directly.

| Platform | PDFium build | Tested |
|---|---|---|
| macOS arm64 | `arm64-mac` | by hand, development engine 0.9.16 |
| Linux x86_64 | `x86_64-linux` | released 0.9.15 engine, headless |
| Windows x64 | `x86_64-win32` | CI, released 0.9.15 engine, headless |

The compiled module is the same file on every platform; only PDFium differs.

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
./build.sh              # build/com.hyperxtalk.library.pdf (+ .lce), all platforms
./test/run.sh           # headless check on test/sample.pdf, output in build/test
./test/run.sh demo      # off-screen snapshot of the demo stack
./test/run.sh build_demo  # rebuild demo/PDFDemo.hyperxtalk
```

`build.sh` uses `lc-compile` from a HyperXTalk checkout (`HXT=...`, default
`~/Developer/HyperXTalk`), or `HXT_LCC` and `HXT_LCI` to name a compiler and
its interface files directly. `test/run.sh` runs the engine named by
`HXT_ENGINE`. `.github/workflows/test.yml` does both on Windows and Linux
with the released HyperXTalk.

To load the built extension from script rather than installing the `.lce`,
map the code library for the machine first:

```
set the revLibraryMapping["pdfium"] to tPkg & "/code/arm64-mac/pdfium"
load extension from file (tPkg & "/module.lcm") with resource path tPkg
```

`demo/PDFDemo.hyperxtalk` opens in the IDE and loads the library from
`build/`. Its stack script is kept in `demo/PDFDemo-stackscript.txt`; the
stack is rebuilt from that file.

## PDFium

The libraries in `third_party` are unmodified, from
[bblanchon/pdfium-binaries](https://github.com/bblanchon/pdfium-binaries)
release `chromium/8193` (PDFium 160.0.8193.0). Each folder has its licences.

| Archive | sha256 |
|---|---|
| `pdfium-mac-arm64.tgz` | `c300f2e27aa33b08d68ca0170491a0d99197eea932f63b817d57745d0ab22ca0` |
| `pdfium-linux-x64.tgz` | `36c4e0662cd8189e43a67632dc39ed895ff80d68d51213058f17cc2d186845d3` |
| `pdfium-win-x64.tgz` | `7af887b8d1644395b5b2f536c67e58c8901e6cd5d3ae78b6d1aa94e6cb92017f` |

## Licence

MIT, see `LICENSE`. PDFium and the libraries it bundles have their own
licences, in `third_party`.
