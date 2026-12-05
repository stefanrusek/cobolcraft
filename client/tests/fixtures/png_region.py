#!/usr/bin/env python3
"""Test infrastructure (CC-0071): compares the mean brightness of two rectangles of PNG pictures.

Usage: png_region.py A.png x y w h B.png x y w h low high
Exit status 0 when low <= 1000 x mean(A rectangle) / mean(B rectangle) <= high, else 1; the ratio is printed.
Usage: png_region.py bands A.png x y w h B.png x y w h low high
The banding of A against B along the rectangle's width: for every pixel column the ratio mean(A column) / mean(B column) (B a picture of
the same view with even light: the texture's own pattern cancels); the measure is 1000 x (largest - smallest ratio) / mean ratio.
Usage: png_region.py still DIR x y w h back total NAME NAME ...
The place of a shadow's edge that crosses the rectangle from top to bottom (lit on one side, shadowed on the other), in each of the
runs DIR/NAME (pictures vibrant.png and vanilla.png): the column ratios vibrant / vanilla, scaled so that the median of the rectangle's
first eighth is 0 and that of its last eighth 1, clipped to 0 to 1 and summed, give the edge's distance from the rectangle's right
side in pixels (of a picture 854 wide). Exit status 0 when the edge never moves against its overall direction by more than `back` and
moves by at most `total` between the first and the last run (both in hundredths of a pixel); the places are printed.
Usage: png_region.py shift DIR x y w h low high NAME-A NAME-B
Exit status 0 when low <= the edge's place in B minus that in A <= high (hundredths of a pixel).
Usage: png_region.py area DIR NAME x y w h rx ry rw rh blockpx low high
The area of the shadow inside the rectangle (x, y, w, h) of the run DIR/NAME, in thousandths of a block's face: a pixel counts as
shadowed when its vibrant / vanilla ratio is under 0.8 of the ratio of the means of the lit rectangle (rx, ry, rw, rh); `blockpx` is
the length of a block in hundredths of a pixel (of a picture 854 wide). Exit status 0 when low <= area <= high.
Usage: png_region.py mirror DIR NAME MODE ax ay aw ah bx by bw bh low high
The redness (the mean of red - (green + blue) / 2, in tenths of a level of 255) of rectangle A minus that of rectangle B in the picture
DIR/NAME/MODE.png. Exit status 0 when low <= the difference <= high.
Usage: png_region.py nearer DIR NAME x y w h sx sy sw sh percent
The distance of a rectangle's mean colour from that of the rectangle (sx, sy, sw, sh) (the sum over red, green and blue of the
difference of the means), in the run's vibrant.png and vanilla.png. Exit status 0 when vibrant x 100 <= percent x vanilla.
Usage: png_region.py steps DIR PREFIX x y w h bound NAME NAME ...
The mean colour of the rectangle in the pictures DIR/PREFIXNAME.png, in the order given; the step between two neighbouring pictures is
the sum over red, green and blue of the difference of the means, in tenths of a level of 255. Exit status 0 when no step is above
`bound`; the colours and the steps are printed.
Usage: png_region.py fogshare A.png x y w h bx by bw bh R G B low high
The share of the fog colour (R, G, B, levels of 255) in rectangle A measured against rectangle B of the same picture (a surface of
the same material nearer to the eye): the projection of (mean A - mean B) on (fog - mean B), in thousandths of the length of
(fog - mean B). For fog values a (rectangle A) and b (rectangle B) of one material it is (a - b) / (1 - b). Exit status 0 when
low <= share <= high.
Usage: png_region.py tint A.png B.png x y w h low high
The blue tint an overlay of alpha 0.053 lays over rectangle (x, y, w, h): (blue - red of A) - 0.947 x (blue - red of B), in tenths
of a level of 255 (A the picture with the overlay, B the same frame without it). Exit status 0 when low <= tint <= high.
Usage: png_region.py differs A.png B.png x y w h low
The difference of two pictures of one view over the rectangle: the sum over red, green and blue of the difference of the means, in
tenths of a level of 255. Exit status 0 when low <= the difference.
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


def channels(path, x, y, w, h):
    rows, bpp = pixels(path)
    scale = len(rows[0]) // bpp / 854
    x, y, w, h = (round(v * scale) for v in (x, y, w, h))
    total = [0, 0, 0]
    for row in rows[y:y + h]:
        for px in range(x, x + w):
            for c in range(3):
                total[c] += row[px * bpp + c]
    return [t / (w * h) for t in total]


def redness(path, rect):
    r, g, b = channels(path, *rect)
    return r - (g + b) / 2


def mirror(argv):
    path = "%s/%s/%s.png" % (argv[1], argv[2], argv[3])
    v = list(map(int, argv[4:14]))
    measure = 10 * (redness(path, v[0:4]) - redness(path, v[4:8]))
    print("mirror %s %s %.0f (bounds %d to %d)" % (argv[2], argv[3], measure, v[8], v[9]))
    return 0 if v[8] <= measure <= v[9] else 1


def nearer(argv):
    v = list(map(int, argv[3:12]))
    d = []
    for mode in ("vibrant", "vanilla"):
        path = "%s/%s/%s.png" % (argv[1], argv[2], mode)
        d.append(sum(abs(a - b) for a, b in zip(channels(path, *v[0:4]), channels(path, *v[4:8]))))
    print("nearer %s vibrant %.1f vanilla %.1f (at most %d percent)" % (argv[2], d[0], d[1], v[8]))
    return 0 if d[0] * 100 <= v[8] * d[1] else 1


def steps(argv):
    rect = list(map(int, argv[3:7]))
    colours = [channels("%s/%s%s.png" % (argv[1], argv[2], name), *rect) for name in argv[8:]]
    moved = [10 * sum(abs(a - b) for a, b in zip(p, q)) for p, q in zip(colours, colours[1:])]
    for name, colour, step in zip(argv[8:], colours, [0.0] + moved):
        print("steps %s%s rect %s colour %.1f %.1f %.1f step %.0f" % (argv[2], name, "-".join(argv[3:7]), colour[0], colour[1], colour[2], step))
    print("steps %s rect %s largest %.0f (at most %d)" % (argv[2], "-".join(argv[3:7]), max(moved), int(argv[7])))
    return 0 if max(moved) <= int(argv[7]) else 1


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


def edge(folder, name, rect):
    a = columns("%s/%s/vibrant.png" % (folder, name), *rect)
    b = columns("%s/%s/vanilla.png" % (folder, name), *rect)
    ratios = [p / max(q, 1e-9) for p, q in zip(a, b)]
    part = max(len(ratios) // 8, 1)
    low = sorted(ratios[:part])[part // 2]
    high = sorted(ratios[-part:])[part // 2]
    span = high - low if abs(high - low) > 1e-9 else 1e-9
    return sum(min(max((r - low) / span, 0.0), 1.0) for r in ratios) * rect[2] / len(ratios)


def still(argv):
    rect = list(map(int, argv[2:6]))
    places = [edge(argv[1], name, rect) for name in argv[8:]]
    steps = [q - p for p, q in zip(places, places[1:])]
    total = places[-1] - places[0]
    back = max([-s if total >= 0 else s for s in steps] + [0.0])
    print("still places %s back %.2f total %.2f" % (" ".join("%.2f" % p for p in places), back, total))
    return 0 if back * 100 <= int(argv[6]) and abs(total) * 100 <= int(argv[7]) else 1


def shift(argv):
    rect = list(map(int, argv[2:6]))
    moved = edge(argv[1], argv[9], rect) - edge(argv[1], argv[8], rect)
    print("shift %.2f" % moved)
    return 0 if int(argv[6]) <= moved * 100 <= int(argv[7]) else 1


def area(argv):
    folder, name = argv[1], argv[2]
    x, y, w, h, rx, ry, rw, rh, blockpx, low, high = map(int, argv[3:14])
    lit = mean("%s/%s/vibrant.png" % (folder, name), rx, ry, rw, rh) / max(mean("%s/%s/vanilla.png" % (folder, name), rx, ry, rw, rh), 1e-9)
    a, bpp = pixels("%s/%s/vibrant.png" % (folder, name))
    b, _ = pixels("%s/%s/vanilla.png" % (folder, name))
    scale = len(a[0]) // bpp / 854
    x, y, w, h = (round(v * scale) for v in (x, y, w, h))
    count = 0
    for ra, rb in zip(a[y:y + h], b[y:y + h]):
        for px in range(x * bpp, (x + w) * bpp, bpp):
            count += ra[px] + ra[px + 1] + ra[px + 2] < 0.8 * lit * (rb[px] + rb[px + 1] + rb[px + 2])
    measure = 1000 * count / (blockpx / 100 * scale) ** 2
    print("area %s %.0f (lit ratio %.3f, pixels %d, bounds %d to %d)" % (name, measure, lit, count, low, high))
    return 0 if low <= measure <= high else 1


def fogshare(argv):
    a = channels(argv[1], *map(int, argv[2:6]))
    b = channels(argv[1], *map(int, argv[6:10]))
    fog = list(map(int, argv[10:13]))
    span = [f - q for f, q in zip(fog, b)]
    measure = 1000 * sum((p - q) * d for p, q, d in zip(a, b, span)) / max(sum(d * d for d in span), 1e-9)
    print("fogshare %s far %.1f %.1f %.1f near %.1f %.1f %.1f share %.0f (bounds %s to %s)" % (argv[1], a[0], a[1], a[2], b[0], b[1], b[2], measure, argv[13], argv[14]))
    return 0 if int(argv[13]) <= measure <= int(argv[14]) else 1


def tint(argv):
    rect = list(map(int, argv[3:7]))
    a = channels(argv[1], *rect)
    b = channels(argv[2], *rect)
    measure = 10 * ((a[2] - a[0]) - 0.947 * (b[2] - b[0]))
    print("tint %s with %.1f %.1f %.1f without %.1f %.1f %.1f tint %.0f (bounds %s to %s)" % (argv[1], a[0], a[1], a[2], b[0], b[1], b[2], measure, argv[7], argv[8]))
    return 0 if int(argv[7]) <= measure <= int(argv[8]) else 1


def differs(argv):
    rect = [int(v) for v in argv[4:8]]
    a, b = channels(argv[2], *rect), channels(argv[3], *rect)
    value = round(10 * sum(abs(p - q) for p, q in zip(a, b)))
    print("differs %s %s %d" % (argv[2], argv[3], value))
    return 0 if int(argv[8]) <= value else 1


def main(argv):
    if argv[1] == "differs":
        return differs(argv)
    if argv[1] == "tint":
        return tint(argv[1:])
    if argv[1] == "fogshare":
        return fogshare(argv[1:])
    if argv[1] == "area":
        return area(argv[1:])
    if argv[1] == "mirror":
        return mirror(argv[1:])
    if argv[1] == "nearer":
        return nearer(argv[1:])
    if argv[1] == "steps":
        return steps(argv[1:])
    if argv[1] == "bands":
        return bands(argv[1:])
    if argv[1] == "still":
        return still(argv[1:])
    if argv[1] == "shift":
        return shift(argv[1:])
    a = mean(argv[1], *map(int, argv[2:6]))
    b = mean(argv[6], *map(int, argv[7:11]))
    ratio = 1000 * a / max(b, 1e-9)
    print("ratio %.0f (means %.1f %.1f)" % (ratio, a, b))
    return 0 if int(argv[11]) <= ratio <= int(argv[12]) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
