#!/usr/bin/env python3
"""Test infrastructure (CC-0071): compares the mean brightness of two rectangles of PNG pictures.

Usage: png_region.py A.png x y w h B.png x y w h low high
Exit status 0 when low <= 1000 x mean(A rectangle) / mean(B rectangle) <= high, else 1; the ratio is printed.
Usage: png_region.py bands A.png x y w h B.png x y w h low high
The banding of A against B along the rectangle's width: for every pixel column the ratio mean(A column) / mean(B column) (B a picture of
the same view with even light: the texture's own pattern cancels); the measure is 1000 x (largest - smallest ratio) / mean ratio.
The rectangles are given for a picture 854 pixels wide and are scaled to the picture's width (a window on a display with a scale factor
of 2 gives pictures twice as large). The mean is that of red + green + blue over the rectangle. Standard library only: 8-bit RGB or RGBA, not interlaced.
"""
import struct
import sys
import zlib


def pixels(path):
    data = open(path, "rb").read()
    assert data[:8] == b"\x89PNG\r\n\x1a\n", path
    pos, idat, head = 8, b"", None
    while pos < len(data):
        length, kind = struct.unpack(">I4s", data[pos:pos + 8])
        body = data[pos + 8:pos + 8 + length]
        if kind == b"IHDR":
            head = struct.unpack(">IIBBBBB", body)
        elif kind == b"IDAT":
            idat += body
        pos += 12 + length
    width, height, depth, colour, _, _, interlace = head
    assert depth == 8 and colour in (2, 6) and interlace == 0, head
    bpp = 3 if colour == 2 else 4
    raw = zlib.decompress(idat)
    stride = width * bpp
    rows, prev = [], bytearray(stride)
    for y in range(height):
        f = raw[y * (stride + 1)]
        line = bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
        for i in range(stride):
            a = line[i - bpp] if i >= bpp else 0
            b = prev[i]
            c = prev[i - bpp] if i >= bpp else 0
            if f == 1:
                line[i] = (line[i] + a) & 255
            elif f == 2:
                line[i] = (line[i] + b) & 255
            elif f == 3:
                line[i] = (line[i] + (a + b) // 2) & 255
            elif f == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                line[i] = (line[i] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        rows.append(line)
        prev = line
    return rows, bpp


def mean(path, x, y, w, h):
    rows, bpp = pixels(path)
    scale = len(rows[0]) // bpp / 854
    x, y, w, h = (round(v * scale) for v in (x, y, w, h))
    total = 0
    for row in rows[y:y + h]:
        for px in range(x, x + w):
            total += row[px * bpp] + row[px * bpp + 1] + row[px * bpp + 2]
    return total / (w * h)


def columns(path, x, y, w, h):
    rows, bpp = pixels(path)
    scale = len(rows[0]) // bpp / 854
    x, y, w, h = (round(v * scale) for v in (x, y, w, h))
    return [sum(row[px * bpp] + row[px * bpp + 1] + row[px * bpp + 2] for row in rows[y:y + h]) / h for px in range(x, x + w)]


def bands(argv):
    a = columns(argv[1], *map(int, argv[2:6]))
    b = columns(argv[6], *map(int, argv[7:11]))
    ratios = [p / max(q, 1e-9) for p, q in zip(a, b)]
    measure = 1000 * (max(ratios) - min(ratios)) / max(sum(ratios) / len(ratios), 1e-9)
    print("bands %.0f (ratios %.3f to %.3f)" % (measure, min(ratios), max(ratios)))
    return 0 if int(argv[11]) <= measure <= int(argv[12]) else 1


def main(argv):
    if argv[1] == "bands":
        return bands(argv[1:])
    a = mean(argv[1], *map(int, argv[2:6]))
    b = mean(argv[6], *map(int, argv[7:11]))
    ratio = 1000 * a / max(b, 1e-9)
    print("ratio %.0f (means %.1f %.1f)" % (ratio, a, b))
    return 0 if int(argv[11]) <= ratio <= int(argv[12]) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
