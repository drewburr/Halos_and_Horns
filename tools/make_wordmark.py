# Bakes the SHAPE of the game's wordmark (Dec 14 rebuild, Ted's wife: "completely redo the title... make it as similar
# as you can" to her mock-up). Only shape data is baked here; the look (polished gold, lit stone, lava, embers, fire,
# the halo and the chapel's star) is drawn live by title_art.gd's shaders on the GPU, so the same pictures serve the
# boot splash (tools/make_splash.gd renders them into splash.png), the loading screen and the title screen.
#   assets/splash/wordmark.png       RGB the base colour (stone, horns; gold is the shader's), A coverage   1600 x 1400
#   assets/splash/wordmark_nrm.png   RG the surface's slope as a normal (0.5 + 0.5 n, y down), B signed distance to
#                                    the letter's edge (0.5 + d / 32 px: inside > 0.5), A 1
#   assets/splash/wordmark_fx.png    R lava (cracks and the molten rims), G gold, B where the &'s fire burns, A horns
#   assets/splash/wordmark_flow.png  (read unfiltered) HORNS's edges: RG how far round its outline a pixel's nearest
#                                    edge point is (16 bits, repeating about every FLOW_PERIOD px, seamless), B the
#                                    outline's own random number, A 1 where RG means something. The embers run on it.
# Lettering: "Halos" is Windows' Edwardian Script ITC and the "&" Lucida Calligraphy, both thickened with a broad pen nib
# (only these pictures ship, never the fonts); HORNS is the bundled New Rocker (SIL OFL). The gold has a V-cut (chisel)
# profile like the mock-up's, HORNS a carved bevel. The swashes, cracks and the horns on the H are drawn here.
# Run from the project folder:  py tools/make_wordmark.py   then re-run tools/make_splash.gd (the boot splash has
# the logo baked in). Needs numpy and Pillow only. Takes about a minute.
import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "assets", "splash")
SCRIPT_FONT = r"C:\Windows\Fonts\ITCEDSCR.TTF"     # Edwardian Script ITC: "Halos"
AMP_FONT = r"C:\Windows\Fonts\LCALLIG.TTF"         # Lucida Calligraphy: the "&"
STONE_FONT = os.path.join(HERE, "..", "assets", "fonts", "NewRocker-Regular.ttf")
W, H = 1600, 1400          # the output (title_art.gd WORDMARK_ASPECT)
S = 2                      # supersampling
W2, H2 = W * S, H * S
# the live halo (fractions of the picture): its centre and half-width (title_art.gd HALO_C / HALO_RX: keep in step)
HALO_C = (0.5, 0.083)
HALO_RX = 0.135
SD_RANGE = 16.0            # px (output) each side of an edge that wordmark_nrm.png's B channel covers
FLOW_PERIOD = 300.0        # px (output) between one ember slot and the next round an outline

rng = random.Random(1214)


# ------------------------------------------------------------------ helpers (arrays are (H2, W2) float32, 0..1)

def blank():
    return np.zeros((H2, W2), np.float32)


def to_img(a):
    return Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8), "L")


def from_img(im):
    return np.asarray(im, np.float32) / 255.0


def _box(a, r, axis):
    if r < 1:
        return a
    pad = [(0, 0), (0, 0)]
    pad[axis] = (r + 1, r)
    c = np.cumsum(np.pad(a, pad, mode="edge"), axis=axis, dtype=np.float64)
    if axis == 0:
        return ((c[2 * r + 1:] - c[:-2 * r - 1]) / (2 * r + 1)).astype(np.float32)
    return ((c[:, 2 * r + 1:] - c[:, :-2 * r - 1]) / (2 * r + 1)).astype(np.float32)


def blur(a, r):
    r = max(1, int(r / 1.7))
    for _ in range(3):
        a = _box(_box(a, r, 0), r, 1)
    return a


def shift(a, dy, dx, fill=0.0):
    out = np.full_like(a, fill)
    h, w = a.shape[:2]
    ys, yd = slice(max(0, dy), h + min(0, dy)), slice(max(0, -dy), h + min(0, -dy))
    xs, xd = slice(max(0, dx), w + min(0, dx)), slice(max(0, -dx), w + min(0, -dx))
    out[ys, xs] = a[yd, xd]
    return out


def noise(cell, seed, octaves=3, shape=(H2, W2)):
    """smooth value noise 0..1, cell in px"""
    g = np.random.default_rng(seed)
    hh, ww = shape
    out = np.zeros(shape, np.float32)
    amp, tot = 1.0, 0.0
    for o in range(octaves):
        c = max(2, int(cell / (2 ** o)))
        small = g.random((hh // c + 2, ww // c + 2)).astype(np.float32)
        im = Image.fromarray(small, "F").resize((ww + c * 2, hh + c * 2), Image.BICUBIC)
        out += np.asarray(im, np.float32)[:hh, :ww] * amp
        tot += amp
        amp *= 0.5
    return np.clip(out / tot, 0, 1)


def ramp(t, stops):
    t = np.clip(t, 0, 1)
    xs = [s[0] for s in stops]
    out = np.zeros(t.shape + (3,), np.float32)
    for ch in range(3):
        out[..., ch] = np.interp(t, xs, [s[1][ch] / 255.0 for s in stops])
    return out


def down(a):
    """(H2, W2[, c]) -> (H, W[, c]) by averaging"""
    if a.ndim == 2:
        return a.reshape(H, S, W, S).mean(axis=(1, 3))
    return a.reshape(H, S, W, S, a.shape[2]).mean(axis=(1, 3))


# ------------------------------------------------------------------ a broad pen nib (thickens the thin script faces)

def nib_dilate(m, length, width, ang):
    """grey dilation by an elliptical nib (length x width px at angle ang): thick-thin comes from the pen's angle.
    Done as a line along the nib, then a small octagon for its width."""
    out = m.copy()
    ca, sa = math.cos(ang), math.sin(ang)
    half = (length - width) * 0.5
    seen = set()
    for i in range(int(half * 2) + 1):
        t = -half + i
        o = (int(round(t * sa)), int(round(t * ca)))
        if o in seen:
            continue
        seen.add(o)
        np.maximum(out, shift(m, o[0], o[1]), out)
    r = int(round(width * 0.5))
    for k in range(r):
        base = out.copy()
        offs = [(-1, 0), (1, 0), (0, -1), (0, 1)] + ([(-1, -1), (-1, 1), (1, -1), (1, 1)] if k % 2 == 0 else [])
        for (dy, dx) in offs:
            np.maximum(out, shift(base, dy, dx), out)
    return out


# ------------------------------------------------------------------ pen strokes (the swashes)

def catmull(points, per=24):
    pts = [points[0]] + list(points) + [points[-1]]
    out = []
    for i in range(1, len(pts) - 2):
        p0, p1, p2, p3 = [np.array(p, float) for p in pts[i - 1:i + 3]]
        for k in range(per):
            t = k / per
            out.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t
                              + (-p0 + 3 * p1 - 3 * p2 + p3) * t * t * t))
    out.append(np.array(points[-1], float))
    return out


def spiral_end(path, turns, shrink, sense, radius):
    """carry on from the path's end into a curl (a spiral tightening by `shrink` per turn)"""
    p = path[-1]
    d = path[-1] - path[-3]
    d = d / (np.linalg.norm(d) + 1e-9)
    step = 2 * math.pi * radius / 90.0
    ang = math.atan2(d[1], d[0])
    out = list(path)
    for i in range(int(turns * 90)):
        k = shrink ** (i / 90.0)
        ang += sense * (2 * math.pi / 90)
        p = p + np.array([math.cos(ang), math.sin(ang)]) * step * k
        out.append(p)
    return out


def stroke(draw, path, w0, w1=None, swell=0.35, end=0.2):
    """a tapered stroke along the path: from w0 wide (px, output) swelling in, thinning to a point over the last `end`"""
    w1 = w0 if w1 is None else w1
    n = len(path)
    for i in range(n - 1):
        t = i / max(1, n - 1)
        def wd(t):
            w = w0 + (w1 - w0) * t
            if t < swell:
                w *= 0.35 + 0.65 * (t / swell) ** 0.6
            if t > 1 - end:
                w *= max(0.08, ((1 - t) / end) ** 0.9)
            return w
        a, b = path[i] * S, path[i + 1] * S
        d = b - a
        ln = np.linalg.norm(d) + 1e-9
        nn = np.array([-d[1], d[0]]) / ln
        wa, wb = wd(t) * S * 0.5, wd((i + 1) / max(1, n - 1)) * S * 0.5
        draw.polygon([tuple(a + nn * wa), tuple(b + nn * wb), tuple(b - nn * wb), tuple(a - nn * wa)], fill=255)
        draw.ellipse([b[0] - wb, b[1] - wb, b[0] + wb, b[1] + wb], fill=255)


def scroll(draw, pts, turns, sense, w, radius, shrink=0.3, end=0.18):
    stroke(draw, spiral_end(catmull(pts), turns, shrink, sense, radius), w, w * 0.8, 0.25, end)


def leaf(draw, base, tip, bulge, side):
    """an acanthus-like leaf: two curves from base to tip, one bowed out"""
    base, tip = np.array(base, float), np.array(tip, float)
    d = tip - base
    nn = np.array([-d[1], d[0]]) / (np.linalg.norm(d) + 1e-9) * side
    pts = []
    for i in range(21):
        t = i / 20
        pts.append(base + d * t + nn * bulge * math.sin(math.pi * t) * (1 - 0.35 * t))
    for i in range(21):
        t = 1 - i / 20
        pts.append(base + d * t + nn * bulge * 0.25 * math.sin(math.pi * t))
    draw.polygon([tuple(p * S) for p in pts], fill=255)


# ------------------------------------------------------------------ layout

def text_mask(text, font, x, y):
    im = Image.new("L", (W2, H2), 0)
    ImageDraw.Draw(im).text((x * S, y * S), text, font=font, fill=255)
    return from_img(im)


def bbox_of(m):
    ys, xs = np.nonzero(m > 0.5)
    return xs.min() / S, ys.min() / S, xs.max() / S, ys.max() / S


def layout():
    L = {}
    # Halos: a little left of the middle (her swashes run further out on the right), cap height ~420
    f_script = ImageFont.truetype(SCRIPT_FONT, 590 * S)
    bb = f_script.getbbox("Halos")
    wd = (bb[2] - bb[0]) / S
    cx, top = W * 0.475, 196
    L["halos"] = text_mask("Halos", f_script, cx - wd * 0.5 - bb[0] / S, top - bb[1] / S)
    # the &: between the words, a touch right of the middle, about half as tall as Halos
    f_amp = ImageFont.truetype(AMP_FONT, 300 * S)
    bb = f_amp.getbbox("&")
    k = 228.0 / ((bb[3] - bb[1]) / S)
    f_amp = ImageFont.truetype(AMP_FONT, int(300 * S * k))
    bb = f_amp.getbbox("&")
    aw, ah = (bb[2] - bb[0]) / S, (bb[3] - bb[1]) / S
    acx, acy = W * 0.515, 768
    L["amp"] = text_mask("&", f_amp, acx - aw * 0.5 - bb[0] / S, acy - ah * 0.5 - bb[1] / S)
    # HORNS: letter by letter (tighter than the font sets them), then drawn a little narrower, as hers are
    f_stone = ImageFont.truetype(STONE_FONT, 468 * S)
    word = "HORNS"
    track = [0, -12, -9, -11, 0]
    adv = [f_stone.getlength(ch) / S for ch in word]
    total = sum(adv) + sum(track[1:])
    top = 912
    hb = f_stone.getbbox("H")
    im = Image.new("L", (W2, H2), 0)
    d = ImageDraw.Draw(im)
    x = W * 0.5 - total * 0.5
    letters = []
    for i, ch in enumerate(word):
        if i:
            x += track[i]
        d.text((x * S, (top - hb[1] / S) * S), ch, font=f_stone, fill=255)
        letters.append(x)
        x += adv[i]
    m = from_img(im)
    sq = 0.88   # (narrower about the middle)
    col = (np.arange(W2, dtype=np.float32) - W2 * 0.5) / sq + W2 * 0.5
    src = np.clip(col.round().astype(np.int32), 0, W2 - 1)
    inside = (col >= 0) & (col < W2)
    m = np.where(inside[None, :], m[:, src], 0.0)
    L["horns"] = m
    hx0 = (letters[0] + hb[0] / S - W * 0.5) * sq + W * 0.5
    hx1 = (letters[0] + hb[2] / S - W * 0.5) * sq + W * 0.5
    L["h_box"] = (hx0, top, hx1, top + (hb[3] - hb[1]) / S)
    L["horns_box"] = bbox_of(m)
    L["halos_box"] = bbox_of(L["halos"])
    L["amp_box"] = bbox_of(L["amp"])
    return L


def pen(draw, path, nib, nib_ang=math.radians(-42), taper=(0.15, 0.25), hair=1.6):
    """a broad-nib stroke (as the lettering's own nib): the nib (`nib` px long, at nib_ang) dragged along the path,
    so thick and thin come from the stroke's direction; it swells in over `taper[0]` and thins to a point over
    `taper[1]` of its length. `hair`: the narrowest a stroke running along the nib gets (px)."""
    n = len(path)
    nd = np.array([math.cos(nib_ang), math.sin(nib_ang)])
    for i in range(n - 1):
        def half(j):
            t = j / max(1, n - 1)
            w = 1.0
            if t < taper[0]:
                w = 0.3 + 0.7 * (t / taper[0]) ** 0.7
            elif t > 1 - taper[1]:
                w = 0.05 + 0.95 * ((1 - t) / taper[1]) ** 0.8
            return nd * nib * 0.5 * w, w
        a, b = np.array(path[i], float) * S, np.array(path[i + 1], float) * S
        (ha, wa), (hb, wb) = half(i), half(i + 1)
        ha, hb = ha * S, hb * S
        dd = b - a
        ln = np.linalg.norm(dd) + 1e-9
        perp = np.array([-dd[1], dd[0]]) / ln * hair * 0.5 * S
        pa, pb = perp * max(0.35, wa), perp * max(0.35, wb)
        draw.polygon([tuple(a + ha + pa), tuple(b + hb + pb), tuple(b - hb - pb), tuple(a - ha - pa)], fill=255)


def spiral(c, r0, a0, turns, sense, shrink):
    c = np.array(c, float)
    out = []
    n = int(turns * 90)
    for i in range(n + 1):
        th = i / 90 * 2 * math.pi
        a = a0 + sense * th
        r = r0 * shrink ** (th / (2 * math.pi))
        out.append(c + r * np.array([math.cos(a), math.sin(a)]))
    return out


def volute(d, lead, c, r0, a0, turns, sense, nib, shrink=0.42, taper=(0.12, 0.3)):
    """a pen stroke through the lead-in points that winds into a scroll round c (starting r0 out at angle a0,
    `turns` round; sense 1 is clockwise on screen) and thins to a point at its eye"""
    sp = spiral(c, r0, a0, turns, sense, shrink)
    tang = sp[1] - sp[0]
    tang = tang / (np.linalg.norm(tang) + 1e-9)
    pts = [np.array(p, float) for p in lead]
    path = catmull(pts + [sp[0] - tang * r0 * 0.45, sp[0]], 22) + sp[1:]
    pen(d, path, nib, taper=taper)


def leafy(d, pts, wmax, side=1):
    """an acanthus leaf: a curved crescent along the spine points, swelling to wmax px and pointed at both ends,
    its belly to one side (side 1 = the spine's left on screen)"""
    sp = catmull(pts, 26)
    n = len(sp)
    left, right = [], []
    for i in range(n):
        t = i / (n - 1)
        a, b = sp[max(0, i - 1)], sp[min(n - 1, i + 1)]
        v = b - a
        v = v / (np.linalg.norm(v) + 1e-9)
        nn = np.array([v[1], -v[0]]) * side
        w = wmax * math.sin(math.pi * t) ** 0.75 * (1.0 - 0.35 * t)
        left.append((sp[i] + nn * w * 0.8) * S)
        right.append((sp[i] - nn * w * 0.2) * S)
    d.polygon([tuple(p) for p in left + right[::-1]], fill=255)


def swashes(L):
    """the gold flourishes, drawn with a pen like the lettering's, as one mask"""
    im = Image.new("L", (W2, H2), 0)
    d = ImageDraw.Draw(im)
    x0, y0, x1, y1 = L["halos_box"]
    hg = y1 - y0
    # left (hers: a big scroll rolling off the H's foot, a lesser one over it curling the other way, leaves)
    volute(d, [(x0 + 130, y0 + hg * 0.97), (x0 + 60, y0 + hg * 1.0), (x0 - 10, y0 + hg * 0.93)],
           (x0 - 30, y0 + hg * 0.74), 62, math.pi * 0.62, 1.25, 1, 30)
    volute(d, [(x0 - 72, y0 + hg * 0.72), (x0 - 95, y0 + hg * 0.55), (x0 - 75, y0 + hg * 0.4)],
           (x0 - 30, y0 + hg * 0.38), 40, math.pi * 1.0, 1.2, 1, 20)
    leafy(d, [(x0 - 40, y0 + hg * 0.98), (x0 - 100, y0 + hg * 0.99), (x0 - 140, y0 + hg * 0.9)], 27, -1)
    leafy(d, [(x0 - 95, y0 + hg * 0.66), (x0 - 135, y0 + hg * 0.6), (x0 - 150, y0 + hg * 0.48)], 21, -1)
    # right: out of the s, up into a big scroll over the s, a branch out and down into a second scroll, leaves
    volute(d, [(x1 - 30, y0 + hg * 0.88), (x1 + 20, y0 + hg * 0.66), (x1 + 45, y0 + hg * 0.42), (x1 + 85, y0 + hg * 0.2)],
           (x1 + 150, y0 + hg * 0.22), 64, math.pi * 1.0, 1.3, 1, 30)
    volute(d, [(x1 + 42, y0 + hg * 0.52), (x1 + 100, y0 + hg * 0.56), (x1 + 150, y0 + hg * 0.66)],
           (x1 + 150, y0 + hg * 0.86), 46, -math.pi * 0.5, 1.25, 1, 22)
    leafy(d, [(x1 + 70, y0 + hg * 0.42), (x1 + 130, y0 + hg * 0.46), (x1 + 190, y0 + hg * 0.42), (x1 + 225, y0 + hg * 0.32)], 25, 1)
    leafy(d, [(x1 + 30, y0 + hg * 0.68), (x1 + 50, y0 + hg * 0.86), (x1 + 85, y0 + hg * 0.98)], 20, 1)
    # from the &'s bar: a long wave out to the right that winds up into a scroll, a little curl hanging off it, leaves
    ax0, ay0, ax1, ay1 = L["amp_box"]
    ah = ay1 - ay0
    volute(d, [(ax1 - 45, ay0 + ah * 0.52), (ax1 + 40, ay0 + ah * 0.38), (ax1 + 140, ay0 + ah * 0.44), (ax1 + 240, ay0 + ah * 0.34),
               (ax1 + 300, ay0 + ah * 0.16)], (ax1 + 280, ay0 - ah * 0.06), 40, math.pi * 0.1, 1.25, -1, 24)
    volute(d, [(ax1 + 100, ay0 + ah * 0.43), (ax1 + 140, ay0 + ah * 0.58)], (ax1 + 115, ay0 + ah * 0.72), 26, -math.pi * 0.05, 1.2, 1, 16)
    leafy(d, [(ax1 + 170, ay0 + ah * 0.42), (ax1 + 215, ay0 + ah * 0.56), (ax1 + 265, ay0 + ah * 0.56)], 19, -1)
    leafy(d, [(ax1 + 50, ay0 + ah * 0.42), (ax1 + 85, ay0 + ah * 0.22), (ax1 + 135, ay0 + ah * 0.14)], 19, 1)
    return from_img(im)


# ------------------------------------------------------------------ distances (jump flooding, numpy)

def nearest_edge(mask):
    """mask (H2, W2) bool. For every pixel within ~120 px (supersampled) of the mask's edge: the nearest edge pixel
    (an inside pixel with an outside 4-neighbour). Returns (sy, sx), -1 where none was found."""
    pad = np.pad(mask, 1)
    edge = mask & ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
    yy = np.arange(H2, dtype=np.int32)[:, None]
    xx = np.arange(W2, dtype=np.int32)[None, :]
    sy = np.where(edge, yy, -1).astype(np.int32)
    sx = np.where(edge, xx, -1).astype(np.int32)
    big = np.int32(1 << 30)

    def d2(a, b):
        return np.where(a >= 0, (a - yy) ** 2 + (b - xx) ** 2, big)

    best = d2(sy, sx)
    for k in [64, 32, 16, 8, 4, 2, 1, 2, 1]:
        for dy in (-k, 0, k):
            for dx in (-k, 0, k):
                if dy == 0 and dx == 0:
                    continue
                cy, cx = shift(sy, dy, dx, -1), shift(sx, dy, dx, -1)
                dd = d2(cy, cx)
                b = dd < best
                sy = np.where(b, cy, sy)
                sx = np.where(b, cx, sx)
                best = np.where(b, dd, best)
    return sy, sx, edge


def distances(mask_f):
    """signed distance (output px, inside > 0) and the direction away from the nearest edge (inward), supersampled"""
    mask = mask_f > 0.5
    sy, sx, edge = nearest_edge(mask)
    yy = np.arange(H2, dtype=np.float32)[:, None]
    xx = np.arange(W2, dtype=np.float32)[None, :]
    found = sy >= 0
    # the edge itself lies half a pixel out from an edge pixel's middle, across the mask's own gradient
    g = blur(mask_f, 3)
    gy, gx = np.gradient(g)
    gl = np.sqrt(gx * gx + gy * gy) + 1e-6
    ny_in, nx_in = gy / gl, gx / gl
    syc, sxc = np.clip(sy, 0, H2 - 1), np.clip(sx, 0, W2 - 1)
    ey = syc - 0.5 * ny_in[syc, sxc]
    ex = sxc - 0.5 * nx_in[syc, sxc]
    vy, vx = yy - ey, xx - ex
    dist = np.sqrt(vx * vx + vy * vy) + 1e-6
    sd = np.where(mask, dist, -dist) / S
    sd = np.where(found, sd, np.where(mask, 60.0, -60.0))
    dy_, dx_ = vy / dist, vx / dist
    dy_ = np.where(mask, dy_, -dy_)
    dx_ = np.where(mask, dx_, -dx_)
    return sd.astype(np.float32), dx_.astype(np.float32), dy_.astype(np.float32), sy, sx, edge


# ------------------------------------------------------------------ outlines traced in order (for the embers)

NB = [(0, -1), (-1, -1), (-1, 0), (-1, 1), (0, 1), (1, 1), (1, 0), (1, -1)]   # clockwise from west


def trace(mask, edge):
    """Moore-neighbour tracing: every outline of the mask, in order, as lists of (y, x)"""
    hh, ww = mask.shape
    visited = np.zeros_like(edge)
    out = []
    ys, xs = np.nonzero(edge)
    for y0, x0 in zip(ys.tolist(), xs.tolist()):
        if visited[y0, x0]:
            continue
        # backtrack: an outside 4-neighbour
        bk = None
        for k in (0, 2, 4, 6):
            yy, xx = y0 + NB[k][0], x0 + NB[k][1]
            if not (0 <= yy < hh and 0 <= xx < ww) or not mask[yy, xx]:
                bk = k
                break
        if bk is None:
            continue
        pts = [(y0, x0)]
        visited[y0, x0] = True
        py, px, b = y0, x0, bk
        start = (y0, x0, bk)
        for _ in range(200000):
            found = False
            for j in range(1, 9):
                k = (b + j) % 8
                yy, xx = py + NB[k][0], px + NB[k][1]
                if 0 <= yy < hh and 0 <= xx < ww and mask[yy, xx]:
                    # the new backtrack: the neighbour checked just before, seen from the new pixel
                    pk = (b + j - 1) % 8
                    by, bx = py + NB[pk][0], px + NB[pk][1]
                    py, px = yy, xx
                    b = NB.index((by - py, bx - px)) if (by - py, bx - px) in NB else 0
                    found = True
                    break
            if not found:
                break
            if (py, px, b) == start or (len(pts) > 2 and (py, px) == (y0, x0)):
                break
            pts.append((py, px))
            visited[py, px] = True
        out.append(pts)
    return out


def flow_field(mask, edge, sy, sx, seed):
    """per pixel near HORNS's edges: (u in 0..1 round its outline, repeating ~every FLOW_PERIOD px; outline id)"""
    r = random.Random(seed)
    param = np.full(mask.shape, -1.0, np.float32)
    ids = np.zeros(mask.shape, np.float32)
    for pts in trace(mask, edge):
        if len(pts) < 40:
            continue
        p = np.array(pts, np.float32)
        # smooth the staircase so the length round is true
        k = 9
        pp = np.concatenate([p[-k:], p, p[:k]])
        cs = np.cumsum(pp, axis=0)
        sm = (cs[2 * k:] - cs[:-2 * k]) / (2 * k)
        sm = sm[:len(p)]
        seg = np.linalg.norm(np.diff(np.concatenate([sm, sm[:1]]), axis=0), axis=1)
        s = np.concatenate([[0.0], np.cumsum(seg)[:-1]]) / S
        total = float(np.sum(seg)) / S
        reps = max(1, int(round(total / FLOW_PERIOD)))
        u = (s / total * reps + r.random()) % 1.0
        param[p[:, 0].astype(int), p[:, 1].astype(int)] = u
        ids[p[:, 0].astype(int), p[:, 1].astype(int)] = r.random()
    # edge pixels the tracing missed take a traced neighbour's place
    for _ in range(3):
        miss = edge & (param < 0)
        if not miss.any():
            break
        for (dy, dx) in NB:
            nb = shift(param, dy, dx, -1.0)
            nbi = shift(ids, dy, dx, 0.0)
            take = miss & (nb >= 0) & (param < 0)
            param = np.where(take, nb, param)
            ids = np.where(take, nbi, ids)
    syc, sxc = np.clip(sy, 0, H2 - 1), np.clip(sx, 0, W2 - 1)
    u = np.where(sy >= 0, param[syc, sxc], -1.0)
    i = np.where(sy >= 0, ids[syc, sxc], 0.0)
    return u, i


# ------------------------------------------------------------------ lava cracks in the stone

def cracks(mask, box, seed):
    """jittered walks from inside the letters, branching; thick ones run hot, hairlines off them"""
    r = random.Random(seed)
    im = Image.new("L", (W2, H2), 0)
    d = ImageDraw.Draw(im)
    x0, y0, x1, y1 = box
    m8 = mask > 0.5
    made, tries = 0, 0
    while made < 70 and tries < 8000:
        tries += 1
        x, y = r.uniform(x0, x1), r.uniform(y0 + (y1 - y0) * 0.1, y1)
        if not m8[int(y * S), int(x * S)]:
            continue
        made += 1
        ang = r.uniform(0, math.tau)
        w = r.uniform(3.0, 6.5)
        stack = [(x, y, ang, w, r.randint(8, 20))]
        while stack:
            x, y, ang, w, steps = stack.pop()
            for _ in range(steps):
                ang += r.uniform(-0.6, 0.6)
                nx, ny = x + math.cos(ang) * 11, y + math.sin(ang) * 11
                d.line([(x * S, y * S), (nx * S, ny * S)], fill=255, width=max(1, int(w * S)))
                x, y = nx, ny
                w *= 0.9
                if w < 0.9:
                    break
                if r.random() < 0.14:
                    stack.append((x, y, ang + r.choice([-1, 1]) * r.uniform(0.6, 1.3), w * 0.7, r.randint(3, 9)))
    c = from_img(im.filter(ImageFilter.GaussianBlur(0.7 * S)))
    return c


# ------------------------------------------------------------------ horns (ridged, rising from the H)

def horn(alb, nrm, root, side, length, w0):
    """side -1: the left horn. An S (her mock-up, Dec 13): up off the H's stem, out in a low bend, up, back in, the
    tip flicked out. Strips across, rings along: writes base colour and the surface normal (rings wrap round it)."""
    rx, ry = root
    shape = [(0.0, -0.08), (0.11, 0.05), (0.27, 0.18), (0.41, 0.34), (0.46, 0.51), (0.41, 0.66), (0.34, 0.8), (0.33, 0.94),
             (0.4, 1.07)]
    pts = [(rx + side * length * ox, ry - length * oy) for (ox, oy) in shape]
    sp = catmull(pts, 40)
    n = len(sp)
    seg = [0.0]
    for i in range(1, n):
        seg.append(seg[-1] + np.linalg.norm(sp[i] - sp[i - 1]))
    total = seg[-1]
    period = w0 * 0.38
    da, dn = ImageDraw.Draw(alb), ImageDraw.Draw(nrm)
    M = 16

    def width(i):
        t = seg[i] / total
        return w0 * (1 - t) ** 0.85 + 1.4

    def frame(i):
        a, b = sp[max(0, i - 1)], sp[min(n - 1, i + 1)]
        v = b - a
        v = v / (np.linalg.norm(v) + 1e-9)
        return v, np.array([-v[1], v[0]])

    for i in range(n - 1):
        t = seg[i] / total
        (ta, na), (tb, nb) = frame(i), frame(i + 1)
        wa, wb = width(i), width(i + 1)
        for j in range(M):
            u0, u1 = -1 + 2 * j / M, -1 + 2 * (j + 1) / M
            uc = (u0 + u1) * 0.5
            # rings wrap round the horn: each ring bulges, the groove between them tilts the surface along the horn
            s = seg[i] / period + 0.22 * uc * uc
            ph = s - math.floor(s)
            along = math.cos(math.pi * 2 * ph) * 0.0 + (0.5 - ph) * 1.1   # the ring's front faces back, its back up
            groove = math.sin(math.pi * ph) ** 0.5
            nz = math.sqrt(max(0.0, 1 - uc * uc))
            nv = na * uc * 1.0 + ta * along * nz * 0.9
            nn = np.array([nv[0], nv[1], nz * (0.75 + 0.25 * groove)])
            nn = nn / np.linalg.norm(nn)
            # colour: dark horn, warmer and redder at the root, darker in the grooves
            k = max(0.0, 1 - t / 0.35)
            base = np.array([62, 46, 40], float) * (0.55 + 0.45 * groove)
            base = base * (1 - k * 0.45) + np.array([120, 36, 14], float) * k * 0.55 * (0.6 + 0.4 * groove)
            tipk = max(0.0, (t - 0.75) / 0.25)
            base = base * (1 - tipk * 0.4) + np.array([150, 132, 112], float) * tipk * 0.4
            a0, b0 = sp[i], sp[i + 1]
            poly = [tuple((a0 + na * wa * u0) * S), tuple((b0 + nb * wb * u0) * S),
                    tuple((b0 + nb * wb * u1) * S), tuple((a0 + na * wa * u1) * S)]
            da.polygon(poly, fill=tuple(int(np.clip(v, 0, 255)) for v in base) + (255,))
            dn.polygon(poly, fill=tuple(int(np.clip((0.5 + 0.5 * v) * 255, 0, 255)) for v in nn) + (255,))


# ------------------------------------------------------------------ the whole thing

def main():
    L = layout()
    print("layout: Halos", L["halos_box"], "& ", L["amp_box"], "HORNS", L["horns_box"])
    # gold: the script and swashes, thickened by one pen nib so they share a hand
    gold = np.maximum.reduce([nib_dilate(L["halos"], 26 * S, 8 * S, math.radians(-42)),
                              nib_dilate(L["amp"], 7 * S, 3 * S, math.radians(-42)), swashes(L)])
    gold = np.clip((blur(gold, 1.2 * S) - 0.5) * 3 + 0.5, 0, 1)   # (rounds the pen's corners a hair)
    stone_m = L["horns"]
    # a few chips bitten out of the stone's edges
    b = blur(stone_m, 5 * S)
    n = noise(22 * S, 5, 3)
    stone_m = stone_m * (b > 0.5 + (n - 0.5) * 0.55)
    stone_m = np.clip(blur(stone_m, 1) * 1.0, 0, 1)

    # distances and directions: gold and stone never touch, so one pass serves both
    both = np.maximum(gold, stone_m)
    sd, dx, dy, sy, sx, edge = distances(both)
    is_gold = gold > 0.5
    is_stone = (stone_m > 0.5) & ~is_gold

    # ---- slopes -> normals (n tilts out toward the nearest edge: a V-cut ridge down every stroke's middle)
    dpos = np.maximum(sd, 0.0)
    slope_g = 0.78 + 1.6 * np.exp(-dpos / 1.4)            # a rounded lip, then the chisel's straight face
    slope_s = 0.75 + 1.3 * np.exp(-dpos / 1.8)
    slope = np.where(is_gold, slope_g, slope_s)
    # stone: rough, chipped faces (noise bumps), grooves where it cracked
    yy = (np.arange(H2, dtype=np.float32)[:, None] / S)
    rough = noise(34 * S, 11, 3) * 0.8 + noise(6 * S, 12, 2) * 0.2
    ry_, rx_ = np.gradient(rough)
    cr = cracks(stone_m, L["horns_box"], 7) * (sd > 2.5) * is_stone
    cry, crx = np.gradient(blur(cr, 2 * S))
    nx = -slope * dx
    ny = -slope * dy
    sk = is_stone.astype(np.float32)
    nx = nx + sk * (-rx_ * 22.0 * S + crx * 5.0 * S)
    ny = ny + sk * (-ry_ * 22.0 * S + cry * 5.0 * S)
    nz = np.ones_like(nx)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    nx, ny, nz = nx / ln, ny / ln, nz / ln

    # ---- horns on the H (Ted, Dec 13: half the length and girth they had; keep that size)
    hx0, hy0, hx1, hy1 = L["h_box"]
    hw = hx1 - hx0
    hl = (hy1 - hy0) * 0.38
    h_alb = Image.new("RGBA", (W2, H2), (0, 0, 0, 0))
    h_nrm = Image.new("RGBA", (W2, H2), (128, 128, 255, 0))
    horn(h_alb, h_nrm, (hx0 + hw * 0.21, hy0 + 16), -1, hl, hw * 0.13)
    horn(h_alb, h_nrm, (hx0 + hw * 0.79, hy0 + 16), 1, hl, hw * 0.13)
    h_alb = np.asarray(h_alb.filter(ImageFilter.GaussianBlur(0.45 * S)), np.float32) / 255.0
    h_nrm = np.asarray(h_nrm, np.float32) / 255.0
    m_horn = h_alb[..., 3]
    hn = h_nrm[..., :3] * 2 - 1
    nx = nx * (1 - m_horn) + hn[..., 0] * m_horn
    ny = ny * (1 - m_horn) + hn[..., 1] * m_horn
    nz = nz * (1 - m_horn) + hn[..., 2] * m_horn

    # ---- base colour: stone (grey, scorched near the lava), horns; gold left to the shader (a mid gold here)
    n1 = noise(46 * S, 21, 4)
    n2 = noise(10 * S, 22, 2)
    stone_c = ramp(0.2 + 0.55 * n1 + 0.3 * (n2 - 0.5), [(0.0, (46, 40, 40)), (0.45, (92, 86, 84)), (0.75, (124, 117, 112)),
                                                       (1.0, (150, 142, 136))])
    x0, y0, x1, y1 = L["horns_box"]
    yrel = np.clip((yy - y0) / (y1 - y0), 0, 1)
    near_lava = np.clip(blur(cr, 6 * S) * 2.2, 0, 1)
    scorch = np.clip(near_lava * 0.7 + np.clip(yrel - 0.55, 0, 1) * 1.2 * (sd < 6), 0, 1)
    stone_c = stone_c * (1 - scorch[..., None] * 0.55) + np.array([0.32, 0.1, 0.06]) * scorch[..., None] * 0.55
    gold_c = np.broadcast_to(np.array([0.86, 0.64, 0.22], np.float32), stone_c.shape)
    rgb = np.where(is_gold[..., None], gold_c, stone_c)
    rgb = rgb * (1 - m_horn[..., None]) + h_alb[..., :3] * m_horn[..., None]
    cover = np.clip(np.maximum(both, m_horn), 0, 1)

    # ---- lava: the cracks, and the molten rims (the lower part of each letter and every edge glow from inside)
    rim = np.clip(1 - dpos / 7.0, 0, 1) * is_stone
    heat = rim * (0.25 + 1.1 * np.clip(yrel - 0.35, 0, 1) ** 1.2) * (0.55 + 0.9 * n1)
    pool = np.clip(yrel - 0.7, 0, 1) * 2.2 * (n2 > 0.5) * np.clip(1 - dpos / 16.0, 0, 1) * is_stone
    lava = np.clip(np.maximum(cr, np.clip(heat + pool, 0, 1)), 0, 1) * (1 - m_horn)

    # ---- where the &'s fire burns: it licks up off the &'s own edges (as in the mock-up), more on its left and lower
    # right. B = how much fire starts at a place (a band hugging the glyph, patchy); then every place takes the most
    # fire under it, fading with the height above it, so the shader's tongues rise off the strokes.
    ax0, ay0, ax1, ay1 = L["amp_box"]
    aw, ah = ax1 - ax0, ay1 - ay0
    amp_g = nib_dilate(L["amp"], 7 * S, 3 * S, math.radians(-42))
    band = np.clip(blur(amp_g, 5 * S) * 2.4, 0, 1) * np.clip(1.4 - blur(amp_g, 2 * S) * 1.4, 0, 1)
    xx = np.arange(W2, dtype=np.float32)[None, :] / S
    xrel = (xx - ax0) / aw
    yrel_a = np.clip((yy - ay0) / ah, -1, 2)
    side = np.clip(np.maximum(0.55 - xrel, xrel - 0.55) * 2.2, 0, 1)         # the left and right flanks
    lowk = np.clip((yrel_a - 0.25) * 1.6, 0, 1)                               # the lower part burns more
    patch = noise(26 * S, 41, 2)
    base = band * np.clip(0.25 + 0.55 * side + 0.45 * lowk, 0, 1) * np.clip((patch - 0.25) * 2.0, 0, 1)
    rise = 64 * S
    fire = base.copy()
    for k in range(2 * S, rise, 2 * S):
        fire = np.maximum(fire, shift(base, -k, 0) * (1 - k / rise) ** 1.3)
    fire = blur(fire, 2.5 * S)
    fire = np.clip(fire * 1.5, 0, 1)

    # ---- the embers' flow round HORNS's outlines
    u, ids = flow_field(stone_m > 0.5, edge & (stone_m > 0.5), sy, sx, 33)
    valid = (u >= 0) & (np.abs(sd) < SD_RANGE) & ~is_gold & (m_horn < 0.5)

    # ---- write (output size)
    a1 = down(cover)
    rgb1 = down(rgb * cover[..., None]) / np.maximum(a1[..., None], 1e-4)
    Image.fromarray((np.dstack([np.clip(rgb1, 0, 1), np.clip(a1, 0, 1)]) * 255 + 0.5).astype(np.uint8), "RGBA") \
        .save(os.path.join(OUT, "wordmark.png"))
    n3 = down(np.dstack([nx, ny, nz]))
    n3 = n3 / np.linalg.norm(n3, axis=2, keepdims=True)
    sd1 = down(sd)
    mh1 = down(m_horn)
    sd1 = np.where(mh1 > 0.02, np.maximum(sd1, mh1 * 3.0 - 0.5), sd1)   # (the horns count as inside; nothing else moves)
    nrm = np.dstack([0.5 + 0.5 * n3[..., 0], 0.5 + 0.5 * n3[..., 1], np.clip(0.5 + sd1 / (2 * SD_RANGE), 0, 1), np.ones((H, W))])
    Image.fromarray((nrm * 255 + 0.5).astype(np.uint8), "RGBA").save(os.path.join(OUT, "wordmark_nrm.png"))
    fx = np.dstack([down(lava), down(gold), down(fire), down(m_horn)])
    Image.fromarray((np.clip(fx, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA").save(os.path.join(OUT, "wordmark_fx.png"))
    # (unfiltered data: take one supersample per pixel, never an average of two places round an outline)
    us, vs, idd = u[1::S, 1::S], valid[1::S, 1::S], ids[1::S, 1::S]
    q = np.where(vs, np.clip((us * 65535).round(), 0, 65535), 0).astype(np.int64)
    flow = np.dstack([(q >> 8) & 255, q & 255, np.where(vs, (idd * 255).round(), 0), np.where(vs, 255, 0)]).astype(np.uint8)
    Image.fromarray(flow, "RGBA").save(os.path.join(OUT, "wordmark_flow.png"))
    print("wordmark written")


if __name__ == "__main__":
    main()
