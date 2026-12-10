# hxtPDF

A PDF Viewer widget and a PDF library for HyperXTalk, built on
[PDFium](https://pdfium.googlesource.com/pdfium/) through LCB's foreign
function interface. There is no C glue code; the LCB sources bind PDFium
directly. The two are separate extensions and each works without the other.

| Platform | PDFium build | Tested |
|---|---|---|
| macOS arm64 | `arm64-mac` | by hand, development engine 0.9.16 |
| Linux x86_64 | `x86_64-linux` | released 0.9.15 engine, headless |
| Linux arm64 | `arm64-linux` | development engine 0.9.16 (Ubuntu VM), headless and in the IDE |
| Windows x64 | `x86_64-win32` | CI, released 0.9.15 engine, headless |

The compiled module is the same file on every platform; only PDFium differs.

## PDF Viewer widget

`com.hyperxtalk.widget.pdfviewer` (`src/pdfviewer.lcb`). Install
`com.hyperxtalk.widget.pdfviewer.lce` with the Extension Manager; the widget
then appears in the Tools palette and its properties in the inspector.

It shows a PDF as one long scrolling document or a page at a time. The mouse
wheel scrolls, dragging selects text, a double click selects a word, and a
click on a link follows it. A right click offers Copy, the next and previous
search match, zoom and display choices, Save a Copy and Open in PDF App.

Once the viewer has been clicked, and while no field has the keyboard, these
keys act on it:

| Key | |
|---|---|
| Command-C (Control-C on Windows and Linux) | copies the selected text |
| Up, Down | scroll a little; in single-page display, on to the next or previous page at the end of a page |
| Left, Right | scroll sideways when the page is wider than the view; otherwise, in single-page display, the previous or next page |
| Page Up, Page Down | scroll by a screenful; in single-page display, turn the page when the whole page is in view |
| Home, End | the first page, the end of the last |
| Command with + (or =), - (Control on Windows and Linux) | larger, smaller |
| Command-Option-0 (Control-Alt-0 on Windows and Linux) | back to fit width |

A widget gets no key events, so the viewer does this with a small back script
it installs (`revHXTPDFViewerKeys`) that handles the engine's `copyKey`,
`commandKeyDown`, `arrowKey` and `rawKeyDown` messages. A handler of yours for one of these that
does not pass it takes the key from the viewer. An app
whose Edit menu has its own Copy item with that shortcut receives the menu
pick instead: have the item send `dispatch "copyKey" to this card` and
fall back to `copy` when `it` is not `handled`.

| Property | |
|---|---|
| `source` | path of the PDF file; a relative path is taken from the stack's folder |
| `displayMode` | `continuous` or `single` |
| `zoom` | `fitWidth`, `fitPage` or `custom` |
| `scale` | page size, 1 = actual size; setting it makes the zoom `custom` |
| `currentPage` | the page shown (continuous: the page at the middle of the view) |
| `pageCount` | read only |
| `searchText` | text to highlight wherever it occurs |
| `searchResults` | read only: a line `page,count` for each page with a match |
| `matchCount` | read only: how many matches there are in the document |
| `currentMatch` | the match picked out and scrolled into view; add or subtract 1 to step through them, round the ends |
| `pageText` | read only: text of the current page |
| `visibleText` | read only: text of the pages in view |
| `documentText` | read only: text of every page, separated by form feeds |
| `selectionText` | read only: the text the user selected |
| `visiblePages` | read only: `first,last` |
| `scrollTop`, `scrollLeft` | scroll position in pixels |
| `pageLinks` | read only: where the links on the current page go, a page number or a URL on each line |
| `openLinks` | whether a click on a web or mail link opens it (default true) |
| `fileMenu` | whether the right-click menu has Save a Copy and Open in PDF App (default true) |
| `sourcePath` | read only: the full path of the file |
| `backdropColor` | the colour around the pages |
| `password` | for a protected file; not saved |
| `lastError` | read only: why the source could not be opened |

Messages: `pageChanged pPage`, `selectionChanged` and `linkClicked pTarget`
(a page number or a URL).

```
set the source of widget "PDF Viewer" to tPath
set the displayMode of widget "PDF Viewer" to "single"
set the currentPage of widget "PDF Viewer" to 3
put the pageText of widget "PDF Viewer" into field "Text"
```

Search, with buttons of your own:

```
set the searchText of widget "PDF Viewer" to field "Find"
put the matchCount of widget "PDF Viewer" into field "Count"
-- Next
set the currentMatch of widget "PDF Viewer" to the currentMatch of widget "PDF Viewer" + 1
```

A link to another page goes there. A link to a web address (`http`,
`https`) or a mail address opens in the browser or mail application unless
`openLinks` is false; other kinds of link are only reported with
`linkClicked`. Web addresses that are plain text in the page, not made into
links by whoever wrote the PDF, are not links here either.

The viewer does not print. Save a Copy writes the PDF file itself wherever
the user chooses, and Open in PDF App hands it to the system's PDF
application, which can print it. From script:

```
launch document the sourcePath of widget "PDF Viewer"
put URL ("binfile:" & the sourcePath of widget "PDF Viewer") into URL ("binfile:" & tCopy)
```

Not there: printing from the viewer, form filling, annotations, an outline
or thumbnails.

## PDF library

`com.hyperxtalk.library.pdf` (`src/pdf.lcb`): the same engine with no
display, for scripts.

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
./build.sh              # both extensions (+ .lce files) in build/, all platforms
./test/run.sh           # headless check of the library on test/sample.pdf
./test/run.sh viewer    # headless check of the widget, snapshots in build/test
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

`demo/PDFViewerDemo.hyperxtalk` shows the widget with a small toolbar, and
`demo/PDFDemo.hyperxtalk` uses the library alone. Both open in the IDE and
load what they need from `build/` if it is not installed. Each stack's
script is kept in a `-stackscript.txt` file beside it and the stack is
rebuilt from that (`./test/run.sh build_viewer_demo`, `build_demo`).

## PDFium

The libraries in `third_party` are unmodified, from
[bblanchon/pdfium-binaries](https://github.com/bblanchon/pdfium-binaries)
release `chromium/8193` (PDFium 160.0.8193.0). Each folder has its licences.

| Archive | sha256 |
|---|---|
| `pdfium-mac-arm64.tgz` | `c300f2e27aa33b08d68ca0170491a0d99197eea932f63b817d57745d0ab22ca0` |
| `pdfium-linux-x64.tgz` | `36c4e0662cd8189e43a67632dc39ed895ff80d68d51213058f17cc2d186845d3` |
| `pdfium-linux-arm64.tgz` | `b1277515589da87eff56325f56cbd2cf1c7e5a0cf9ab5ef82af46f3690d36792` |
| `pdfium-win-x64.tgz` | `7af887b8d1644395b5b2f536c67e58c8901e6cd5d3ae78b6d1aa94e6cb92017f` |

## Licence

MIT, see `LICENSE`. PDFium and the libraries it bundles have their own
licences, in `third_party`.
