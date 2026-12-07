#!/usr/bin/env python3
"""Writes test/sample.pdf, the two-page file the headless test checks exactly.

Page 1 (300 x 200 pt): red, green and blue squares across the top and the
text "Hello PDF" at 20,50; the red square is a link to page 2 and the blue
square a link to https://example.com/.  Page 2: the text "Second page".
"""
import os

def stream(content):
    return b"<< /Length %d >>\nstream\n" % len(content) + content + b"\nendstream"

page1 = (b"1 0 0 rg 0 100 100 100 re f 0 1 0 rg 100 100 100 100 re f 0 0 1 rg 200 100 100 100 re f "
         b"0 0 0 rg BT /F1 24 Tf 20 50 Td (Hello PDF) Tj ET")
page2 = b"BT /F1 24 Tf 20 50 Td (Second page) Tj ET"
objs = [
    b"<< /Type /Catalog /Pages 2 0 R >>",
    b"<< /Type /Pages /Kids [3 0 R 5 0 R] /Count 2 >>",
    b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 200] /Contents 4 0 R /Resources << /Font << /F1 7 0 R >> >> /Annots [8 0 R 9 0 R] >>",
    stream(page1),
    b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 200] /Contents 6 0 R /Resources << /Font << /F1 7 0 R >> >> >>",
    stream(page2),
    b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>",
    # two links with no border, so the page looks the same: the red square
    # goes to page 2 and the blue square to a web address
    b"<< /Type /Annot /Subtype /Link /Rect [0 100 100 200] /Border [0 0 0] /Dest [5 0 R /Fit] >>",
    b"<< /Type /Annot /Subtype /Link /Rect [200 100 300 200] /Border [0 0 0] /A << /S /URI /URI (https://example.com/) >> >>",
]
out = b"%PDF-1.4\n"
offsets = []
for number, obj in enumerate(objs, 1):
    offsets.append(len(out))
    out += b"%d 0 obj\n" % number + obj + b"\nendobj\n"
xref = len(out)
out += b"xref\n0 %d\n0000000000 65535 f \n" % (len(objs) + 1)
out += b"".join(b"%010d 00000 n \n" % offset for offset in offsets)
out += b"trailer\n<< /Size %d /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n" % (len(objs) + 1, xref)
with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "sample.pdf"), "wb") as f:
    f.write(out)
