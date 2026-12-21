# Bakes the SHAPE of the game's wordmark (Dec 15 rebuild, Ted's wife's note 4 that day: the title is "still not what we're
# looking for... get as close to this as you possibly can" to her mock-up, and "do the horns magma effect the same way"
# as the Dec 11-13 version: lava cracks that glow and run hot toward the letters' feet, with sparks running down them).
# Only shape data is baked here; the look (polished gold, lit stone, lava, sparks, fire, the halo and the chapel's star)
# is drawn live by title_art.gd's shaders on the GPU, so the same pictures serve the boot splash (tools/make_splash.gd
# renders them into splash.png), the loading screen and the title screen.
#   assets/splash/wordmark.png       RGB the base colour (stone, horns; gold is the shader's), A coverage   1600 x 1400
#   assets/splash/wordmark_nrm.png   RG the surface's slope as a normal (0.5 + 0.5 n, y down), B signed distance to
#                                    the letter's edge (0.5 + d / 32 px: inside > 0.5), A 1
#   assets/splash/wordmark_fx.png    R lava (the cracks' molten cores and the letters' hot feet and rims), G gold,
#                                    B where the &'s fire burns, A horns
#   assets/splash/wordmark_flow.png  (read unfiltered) the lava cracks: RG how far along its crack a pixel is (16 bits,
#                                    repeating every FLOW_PERIOD px, each crack starting at its own random place, a
#                                    branch carrying on from where it leaves), B the crack's own random number, A 1 on a
#                                    crack. The sparks run down it (the Dec 11 way: Ted's "little sparks of fire going
#                                    through" the streaks). A 100/255: on or beside a horn, for the light climbing
#                                    its rings: RG rings up from the root / HORN_RINGS, B across (0.5 = its middle).
# HORNS is written in her mock-up's own pixels (2048 x 1152; `G()` maps them onto the 1600 x 1400 picture), the gold
# (GOLD) in the output's own pixels, so either can be checked straight against hers: `py tools/make_wordmark.py --check=<folder>` also writes the shapes
# laid over a picture given with --ref=<png> (the mock-up itself is never shipped or copied: only measured).
# Lettering: "Halos" and the "&" start from two fonts that come with Windows (Edwardian Script ITC and Lucida
# Calligraphy; see SCRIPT below), set upright, fitted letter by letter into her letters' places and given her weight
# (the downstrokes' shades widened, the hairlines thickened a little): only the baked picture uses them, no font
# ships. The flourishes are drawn here with a pointed pen along smoothed spines traced on her mock-up, ending in
# round scrolls; HORNS letter by letter (stems, bowls and thorns as polygons: no font has her thorned capitals), as
# are the cracks and horns.
# Run from the project folder:  py tools/make_wordmark.py   then re-run tools/make_splash.gd (the boot splash has
# the logo baked in). Needs numpy and Pillow only. Takes about a minute.
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "assets", "splash")
W, H = 1600, 1400          # the output (title_art.gd WORDMARK_ASPECT)
S = 2                      # supersampling
W2, H2 = W * S, H * S
# her mock-up's pixels -> ours (the whole design, halo to thorn tips, fills the picture with a small margin)
G_ORIGIN = (448.6, 70.0)
G_SCALE = 1.4
# the live halo (fractions of the picture): its centre and half-width (title_art.gd HALO_C / HALO_RX: keep in step)
HALO_C = (0.502, 0.082)
HALO_RX = 0.129
SD_RANGE = 16.0            # px (output) each side of an edge that wordmark_nrm.png's B channel covers
HORN_RINGS = 32.0          # wordmark_flow counts a horn's rings up to this (title_art.gd HORN_RINGS: keep in step)
FLOW_PERIOD = 260.0        # px (output) a spark travels between one start of the flow values and the next

rng = random.Random(1215)


def G(x, y):
    """a place in her mock-up's pixels -> output px"""
    return ((x - G_ORIGIN[0]) * G_SCALE, (y - G_ORIGIN[1]) * G_SCALE)


def GP(pts):
    return [np.array(G(*p), float) for p in pts]


# ------------------------------------------------------------------ helpers (arrays are (H2, W2) float32, 0..1)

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


def erode(a, px):
    return np.clip((blur(a, px) - 0.5) * 2.5 + 0.5, 0, 1) * (a > 0.5)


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


def canvas():
    im = Image.new("L", (W2, H2), 0)
    return im, ImageDraw.Draw(im)


# ------------------------------------------------------------------ a broad pen nib (thickens the thin script faces)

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


def outline(items, per=18):
    """a closed outline in her pixels: plain (x, y) are corners, ("q", x, y) a quadratic control between the corners
    either side of it. Returns output-px points (supersampled) for a polygon."""
    pts = []
    n = len(items)
    i = 0
    corners = [k for k in range(n) if items[k][0] != "q"]
    for ci, k in enumerate(corners):
        a = np.array(G(*items[k]), float)
        nxt = corners[(ci + 1) % len(corners)]
        ctrl = [items[j] for j in range(k + 1, nxt if nxt > k else n) if items[j][0] == "q"]
        if nxt < k:
            ctrl += [items[j] for j in range(0, nxt) if items[j][0] == "q"]
        b = np.array(G(*items[nxt]), float)
        pts.append(a)
        if ctrl:
            c = np.array(G(ctrl[0][1], ctrl[0][2]), float)
            for s in range(1, per):
                t = s / per
                pts.append((1 - t) * (1 - t) * a + 2 * (1 - t) * t * c + t * t * b)
    return [tuple(p * S) for p in pts]


def fill(d, items, v=255):
    d.polygon(outline(items), fill=v)


def thorn(d, base0, base1, tip, bend=0.0):
    """a thorn: from the base edge (two points in her pixels) out to the tip, its sides bowed by `bend` (a fraction
    of its length, + bows toward base0's side's outside)"""
    b0, b1, tp = np.array(base0, float), np.array(base1, float), np.array(tip, float)
    mid = (b0 + b1) * 0.5
    ax = tp - mid
    nn = np.array([-ax[1], ax[0]])
    c0 = (b0 + tp) * 0.5 + nn * bend * 0.5
    c1 = (b1 + tp) * 0.5 + nn * bend * 0.5
    fill(d, [tuple(b0), ("q", c0[0], c0[1]), tuple(tp), ("q", c1[0], c1[1]), tuple(b1)])


def band(d, pts, w0, w1=None, per=20, closed=False):
    """a stroke of round-ended width w0 -> w1 (her px) along a catmull path through pts (her px)"""
    w1 = w0 if w1 is None else w1
    path = catmull(pts + ([pts[0], pts[1]] if closed else []), per)
    n = len(path)
    for i in range(n - 1):
        t = i / max(1, n - 1)
        wa = (w0 + (w1 - w0) * t) * 0.5 * G_SCALE * S
        a = np.array(G(*path[i])) * S
        b = np.array(G(*path[i + 1])) * S
        dd = b - a
        ln = np.linalg.norm(dd) + 1e-9
        nn = np.array([-dd[1], dd[0]]) / ln * wa
        d.polygon([tuple(a + nn), tuple(b + nn), tuple(b - nn), tuple(a - nn)], fill=255)
        d.ellipse([b[0] - wa, b[1] - wa, b[0] + wa, b[1] + wa], fill=255)


# ------------------------------------------------------------------ the gold pen (swashes)

def smooth(pts, rounds=3):
    """Chaikin corner cutting (ends kept): a traced spine's kinks rounded into an even curve"""
    p = [np.array(q, float) for q in pts]
    for _ in range(rounds):
        if len(p) < 3:
            break
        q = [p[0]]
        for i in range(len(p) - 1):
            q += [p[i] * 0.75 + p[i + 1] * 0.25, p[i] * 0.25 + p[i + 1] * 0.75]
        q.append(p[-1])
        p = q
    return p


def curl_end(path, r0, turns=1.15):
    """carries a path on into a round scroll: a spiral of first radius r0 turning the way the path already bends"""
    p = [np.array(q, float) for q in path]
    a, b, c = p[-3], p[-2], p[-1]
    t = c - b
    t = t / (np.linalg.norm(t) + 1e-9)
    bend = (b[0] - a[0]) * (c[1] - b[1]) - (b[1] - a[1]) * (c[0] - b[0])
    sense = 1.0 if bend >= 0 else -1.0
    nrm = np.array([-t[1], t[0]]) * sense
    centre = c + nrm * r0
    ang0 = math.atan2(c[1] - centre[1], c[0] - centre[0])
    n = int(40 * turns)
    for i in range(1, n + 1):
        u = i / n
        ang = ang0 + sense * u * turns * math.tau
        r = r0 * (1.0 - 0.55 * u)
        p.append(centre + np.array([math.cos(ang), math.sin(ang)]) * r)
    return p


def ppen(d, pts, thick, thin, taper=(0.12, 0.2), per=14, slant=(-0.36, 1.0), end_w=0.15, curl=0.0, swell=0.0):
    """a pointed-pen stroke along pts (OUTPUT px, smoothed): thick where the pen runs down the slant, a hairline
    where it runs up or across (copperplate), swelling smoothly between, tapering at both ends; with `curl` it rolls
    up at its end into a round scroll of that first radius, finished with a small ball"""
    path = catmull(smooth(pts), max(2, per // 4))
    if curl > 0:
        path = curl_end(path, curl)
    n = len(path)
    sl = np.array(slant, float)
    sl = sl / np.linalg.norm(sl)
    f = []
    for i in range(n):
        a, b = path[max(0, i - 1)], path[min(n - 1, i + 1)]
        v = b - a
        v = v / (np.linalg.norm(v) + 1e-9)
        f.append(max(0.0, float(np.dot(v, sl))) ** 1.0)
    k = max(1, per // 3)
    f = [sum(f[max(0, i - k):i + k + 1]) / len(f[max(0, i - k):i + k + 1]) for i in range(n)]
    for i in range(n - 1):
        def wd(j):
            t = j / max(1, n - 1)
            w = thin + (thick - thin) * max(f[j], swell * math.sin(math.pi * min(1.0, t * 1.15)))
            if taper[0] > 0 and t < taper[0]:
                w *= end_w + (1 - end_w) * (t / taper[0]) ** 0.7
            if taper[1] > 0 and t > 1 - taper[1]:
                w *= end_w + (1 - end_w) * ((1 - t) / taper[1]) ** 0.8
            return w * 0.5 * S
        a, b = path[i] * S, path[i + 1] * S
        wa, wb = wd(i), wd(i + 1)
        dd = b - a
        ln = np.linalg.norm(dd) + 1e-9
        nn = np.array([-dd[1], dd[0]]) / ln
        d.polygon([tuple(a + nn * wa), tuple(b + nn * wb), tuple(b - nn * wb), tuple(a - nn * wa)], fill=255)
        d.ellipse([b[0] - wb, b[1] - wb, b[0] + wb, b[1] + wb], fill=255)
    if curl > 0:
        e = path[-1] * S
        rb = thin * 0.6 * S
        d.ellipse([e[0] - rb, e[1] - rb, e[0] + rb, e[1] + rb], fill=255)


# The flourishes, stroke by stroke (OUTPUT px; spines traced on her mock-up): ("pen", group, points, thick, thin,
# taper, slant, curl) is a pointed-pen stroke (ppen) swelling through its middle and rolling up at its end into a
# round scroll of first radius `curl`. Few and clean: smooth swells and round scrolls read better than many leaves.
# GOLD-STROKES-BEGIN
GOLD = [
    # left: a stem rising off the H's foot, out and up, rolling into a round scroll
    ("pen", "swash", [(186, 652), (160, 604), (148, 548), (156, 492), (178, 450), (196, 420)], 24, 6, (0.15, 0.35), (0.0, 1.0), 22),
    # left: a lower stroke sweeping out to the left into a scroll that turns down
    ("pen", "swash", [(190, 646), (146, 616), (104, 600), (70, 604)], 22, 6, (0.15, 0.4), (0.3, 1.0), 18),
    # right: off the s's back, out and up round its top and back along over it into a scroll (hers frames the s so)
    ("pen", "swash", [(1346, 470), (1388, 430), (1410, 378), (1402, 330), (1368, 300), (1312, 288), (1246, 292), (1180, 302), (1136, 300)], 26, 6, (0.08, 0.3), (0.3, 1.0), 24),
    # the long wave from the &'s right arm out to the lower right, rolling up into a scroll
    ("pen", "swash", [(884, 758), (930, 730), (985, 708), (1050, 698), (1120, 702), (1200, 712), (1280, 714), (1350, 704), (1408, 678), (1440, 640), (1448, 600)], 30, 6, (0.0, 0.3), (0.3, 1.0), 24),
    # under the wave: a counter-scroll curling back the other way
    ("pen", "swash", [(1180, 712), (1222, 742), (1270, 752), (1316, 744)], 18, 5, (0.15, 0.4), (0.3, 1.0), 14),
    # over the wave, at its start: a small scroll rising off it
    ("pen", "swash", [(1010, 704), (998, 676), (1004, 650)], 16, 5, (0.2, 0.4), (0.0, 1.0), 12),
]
# GOLD-STROKES-END


PEN_THICK = 1.2   # her shades are fuller than the traced numbers (measured on her picture: 45-57 px)
PEN_THIN = 1.0
CURL = 1.5        # the scrolls a size up: round, confident ends


def gold_mask(group):
    if group in SCRIPT:
        return np.maximum.reduce([script_piece(*pc) for pc in SCRIPT[group]])
    im, d = canvas()
    for g in GOLD:
        if g[1] != group:
            continue
        if g[0] == "pen":
            ppen(d, g[2], g[3] * PEN_THICK, g[4] * PEN_THIN, taper=g[5], slant=g[6], curl=(g[7] if len(g) > 7 else 0.0) * CURL, swell=0.75)
    return from_img(im)


# The letters: (font file in C:/Windows/Fonts, text, box x0 y0 x1 y1 in OUTPUT px (her letters' places), how far it
# is set upright (shear), how much wider the shades get (px, a flat nib across the downstrokes), how much every
# stroke thickens (px, round)). Her script is upright, heavy and tall, so the H and "alos" are fitted apart.
SCRIPT = {
    "halos": [("ITCEDSCR.TTF", "H", (172, 222, 765, 700), 0.2, 11, 3),
              ("ITCEDSCR.TTF", "alos", (660, 215, 1345, 640), 0.2, 10, 3)],
    "amp": [("LCALLIG.TTF", "&", (738, 650, 988, 885), 0.0, 6, 2)],
}


def script_piece(font, text, box, shear, shade, grow):
    """one SCRIPT piece as a coverage mask (supersampled)"""
    path = os.path.join(os.environ.get("WINDIR", "C:/Windows"), "Fonts", font)
    if not os.path.exists(path):
        sys.exit("make_wordmark: needs the Windows font %s (comes with Windows / Office)" % font)
    ft = ImageFont.truetype(path, 600)
    im = Image.new("L", (5000, 1800), 0)
    ImageDraw.Draw(im).text((900, 400), text, font=ft, fill=255)
    im = im.transform(im.size, Image.AFFINE, (1, -shear, shear * 1000, 0, 1, 0), Image.BICUBIC)
    x0, y0, x1, y1 = box
    im = im.crop(im.getbbox()).resize((int((x1 - x0) * S), int((y1 - y0) * S)), Image.LANCZOS)
    pad = int(30 * S)
    a = np.pad(np.asarray(im, np.float32) / 255.0, pad)
    b = a.copy()
    for dx in range(-int(shade * S / 2), int(shade * S / 2) + 1):
        b = np.maximum(b, shift(a, 0, dx))
    r = int(grow * S)
    c = b.copy()
    for dy in range(-r, r + 1):
        for dx in range(-r, r + 1):
            if dx * dx + dy * dy <= r * r:
                c = np.maximum(c, shift(b, dy, dx))
    out = np.zeros((H2, W2), np.float32)
    oy, ox = int(y0 * S) - pad, int(x0 * S) - pad
    out[oy:oy + c.shape[0], ox:ox + c.shape[1]] = c
    return out


def horns_letters():
    """HORNS in her thorned stone capitals, letter by letter (her px). Returns the mask and the H's box and stems."""
    im, d = canvas()
    # H: two stems flaring at the ends, a bar, thorns: one off each stem's top inner corner, one out of each side at
    # the bar, the outer feet swept into long curved thorns, the inner feet short spurs
    for (xl, xr) in [(575, 632), (688, 748)]:
        fill(d, [(xl - 4, 700), (xr + 4, 694), ("q", xr - 3, 760), (xr - 4, 830), ("q", xr - 3, 900), (xr + 3, 958),
                 (xl - 3, 958), ("q", xl + 4, 900), (xl + 5, 830), ("q", xl + 4, 760)])
    fill(d, [(625, 812), ("q", 660, 802), (695, 810), (695, 846), ("q", 660, 852), (625, 848)])
    thorn(d, (624, 700), (636, 724), (652, 679), 0.0)
    thorn(d, (697, 724), (708, 700), (681, 679), 0.0)
    thorn(d, (580, 818), (582, 862), (514, 888), -0.18)
    thorn(d, (744, 802), (744, 842), (780, 808), 0.12)
    thorn(d, (573, 935), (614, 962), (528, 1030), 0.22)
    thorn(d, (620, 940), (630, 962), (655, 970), 0.0)
    thorn(d, (690, 962), (700, 940), (680, 970), 0.0)
    thorn(d, (720, 962), (750, 932), (808, 1030), -0.22)
    # O: a pointed lens, a spike top and bottom, sharp at the sides, the counter pointed too
    fill(d, [(876, 704), ("q", 905, 722), (940, 733), ("q", 972, 772), (981, 846), ("q", 975, 905), (948, 946),
             ("q", 910, 962), (882, 992), ("q", 856, 962), (816, 946), ("q", 784, 905), (773, 846), ("q", 780, 772),
             (812, 733), ("q", 846, 722)])
    fill(d, [(878, 758), ("q", 915, 790), (912, 850), ("q", 908, 905), (880, 936), ("q", 848, 905), (844, 850),
             ("q", 842, 790)], 0)
    # R: stem with a thorned head serif and spurred foot, a bowl pointed at its right, the leg a long sweeping thorn
    fill(d, [(992, 742), (1046, 742), ("q", 1042, 850), (1046, 952), (990, 952), ("q", 996, 850)])
    fill(d, [(964, 738), ("q", 1010, 726), (1060, 728), ("q", 1132, 722), (1148, 790), ("q", 1138, 845), (1068, 862),
             (1040, 862), (1040, 834), ("q", 1100, 832), (1104, 800), ("q", 1100, 760), (1046, 762), (1000, 760)])
    fill(d, [(1046, 840), (1092, 846), ("q", 1110, 930), (1210, 1010), ("q", 1110, 985), (1078, 930), ("q", 1062, 880),
             (1046, 880)])
    fill(d, [(966, 966), ("q", 1010, 950), (1066, 966), (1042, 946), (992, 946)])
    # N: thin-topped stems with spiked serifs, the heavy diagonal running down into the right stem's point
    fill(d, [(1162, 740), (1200, 740), ("q", 1196, 850), (1201, 952), (1163, 952), ("q", 1167, 850)])
    fill(d, [(1146, 732), ("q", 1182, 742), (1224, 732), (1204, 754), (1160, 754)])
    fill(d, [(1150, 966), ("q", 1186, 952), (1232, 966), (1204, 944), (1162, 944)])
    fill(d, [(1166, 736), (1214, 736), (1328, 1014), (1288, 950)])
    fill(d, [(1284, 744), (1318, 744), ("q", 1318, 880), (1332, 1014), ("q", 1298, 930), (1286, 860)])
    fill(d, [(1264, 732), ("q", 1300, 742), (1352, 732), (1322, 754), (1282, 754)])
    # S: one heavy stroke, a hooked spur off its top right, spikes off the top, the right side, the foot and the tail
    band(d, [(1500, 800), (1506, 748), (1478, 716), (1430, 712), (1384, 734), (1366, 784), (1398, 830), (1462, 866),
             (1508, 900), (1514, 946), (1482, 982), (1428, 990), (1386, 966), (1370, 926)], 50, 42)
    thorn(d, (1488, 728), (1510, 760), (1524, 662), 0.1)
    thorn(d, (1420, 702), (1456, 704), (1440, 670), 0.0)
    thorn(d, (1520, 860), (1526, 900), (1534, 872), 0.0)
    thorn(d, (1416, 1000), (1458, 1000), (1436, 1024), 0.0)
    thorn(d, (1348, 930), (1386, 920), (1364, 866), 0.05)
    thorn(d, (1480, 790), (1518, 798), (1488, 808), 0.0)
    m = from_img(im)
    h_box = (G(573, 694)[0], G(573, 694)[1], G(750, 958)[0], G(750, 958)[1])
    return m, h_box


# ------------------------------------------------------------------ distances (jump flooding, numpy)

def nearest_edge(mask):
    """mask (H2, W2) bool. For every pixel within ~120 px (supersampled) of the mask's edge: the nearest edge pixel."""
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
    return sd.astype(np.float32), dx_.astype(np.float32), dy_.astype(np.float32)


# ------------------------------------------------------------------ lava cracks in the stone (the Dec 11 way)

def cracks(mask, box, seed):
    """lava cracks: jittered walks from inside the letters, branching; more of them, and wider, toward the letters'
    feet (as hers: the lower half is broken up and molten). Returns (core 0..1, flow u, flow id, on-crack) where the
    flow says how far along its crack each pixel is (a branch carries on from where it leaves)."""
    r = random.Random(seed)
    fr = random.Random(seed + 991)
    im, d = canvas()
    fu = Image.new("F", (W, H), 0.0)
    fi = Image.new("F", (W, H), 0.0)
    fon = Image.new("L", (W, H), 0)
    du, di, don = ImageDraw.Draw(fu), ImageDraw.Draw(fi), ImageDraw.Draw(fon)
    x0, y0, x1, y1 = box
    m8 = mask > 0.5
    made, tries = 0, 0
    while made < 95 and tries < 12000:
        tries += 1
        x = r.uniform(x0, x1)
        yr = r.random() ** 0.7          # (more starts low down)
        y = y0 + (y1 - y0) * (0.08 + 0.92 * yr)
        if not m8[int(y * S), int(x * S)]:
            continue
        made += 1
        low = (y - y0) / (y1 - y0)
        ang = r.uniform(0, math.tau)
        w = r.uniform(2.6, 4.2) + 4.0 * low * r.uniform(0.6, 1.0)
        cid = fr.random()
        stack = [(x, y, ang, w, r.randint(6, 16), fr.uniform(0.0, FLOW_PERIOD))]
        while stack:
            x, y, ang, w, steps, run = stack.pop()
            for _ in range(steps):
                ang += r.uniform(-0.5, 0.5)
                nx, ny = x + math.cos(ang) * 9, y + math.sin(ang) * 9
                d.line([(x * S, y * S), (nx * S, ny * S)], fill=255, width=max(1, int(w * S)))
                for k in range(3):
                    ax, ay = x + (nx - x) * k / 3.0, y + (ny - y) * k / 3.0
                    bx, by = x + (nx - x) * (k + 1) / 3.0, y + (ny - y) * (k + 1) / 3.0
                    u = ((run + 3.0 * k) % FLOW_PERIOD) / FLOW_PERIOD
                    lw = max(2, int(round(w + 1)))
                    du.line([(ax, ay), (bx, by)], fill=u, width=lw)
                    di.line([(ax, ay), (bx, by)], fill=cid, width=lw)
                    don.line([(ax, ay), (bx, by)], fill=255, width=lw)
                run += 9.0
                x, y = nx, ny
                w *= 0.93
                if w < 0.8:
                    break
                if r.random() < 0.13:
                    stack.append((x, y, ang + r.choice([-1, 1]) * r.uniform(0.6, 1.2), w * 0.75, r.randint(3, 9), run))
    core = from_img(im.filter(ImageFilter.GaussianBlur(0.8 * S))) * erode(mask, 2 * S)
    inside = down(erode(mask, 2 * S)) > 0.5
    on = (np.asarray(fon) > 127) & inside
    return core, np.asarray(fu, np.float32), np.asarray(fi, np.float32), on


# ------------------------------------------------------------------ horns (ridged, rising from the H)

HORN_LINES = []       # each horn's middle line, for horn_map
HORN_REACH = 3.0      # horn_map covers this many half widths either side of a horn's middle (its glow spills out there)


def horn_map():
    """Where every pixel on or beside a horn is, for the light that climbs the rings (title_art.gd HORN_FIRE): how far
    up in rings, as a fraction of HORN_RINGS (the rings bow, as horn() draws them), and how far across (-1..1 = edge
    to edge, up to HORN_REACH). At output size. Returns (up, across, inside the map)."""
    up, across, on = np.zeros((H, W)), np.zeros((H, W)), np.zeros((H, W), bool)
    best = np.full((H, W), 1e9)
    for (sp, seg, total, period, w0) in HORN_LINES:
        half = w0 * (1 - seg / total) ** 0.8 + 1.4
        pad = w0 * HORN_REACH
        x0, x1 = int(max(0, sp[:, 0].min() - pad)), int(min(W, sp[:, 0].max() + pad))
        y0, y1 = int(max(0, sp[:, 1].min() - pad)), int(min(H, sp[:, 1].max() + pad))
        yy, xx = np.mgrid[y0:y1, x0:x1]
        dx, dy = xx[..., None] + 0.5 - sp[:, 0], yy[..., None] + 0.5 - sp[:, 1]
        d2 = dx * dx + dy * dy
        i = d2.argmin(axis=2)
        d = np.sqrt(np.take_along_axis(d2, i[..., None], 2)[..., 0])
        a, b = sp[np.maximum(i - 1, 0)], sp[np.minimum(i + 1, len(sp) - 1)]
        v = b - a
        cx, cy = xx + 0.5 - sp[i][..., 0], yy + 0.5 - sp[i][..., 1]
        side = np.sign(v[..., 0] * cy - v[..., 1] * cx)
        # (half widths: the tip is so thin that its glow is measured against a little more than itself)
        uc = side * d / np.maximum(half[i], w0 * 0.25)
        rings = seg[i] / period + 0.25 * np.minimum(uc * uc, 1.0)
        ok = (np.abs(uc) < HORN_REACH) & (d < best[y0:y1, x0:x1])
        for (dst, src) in [(up, rings / HORN_RINGS), (across, uc), (best, d)]:
            dst[y0:y1, x0:x1] = np.where(ok, src, dst[y0:y1, x0:x1])
        on[y0:y1, x0:x1] |= ok
        print("horn: %.2f rings" % (total / period))
    return np.clip(up, 0, 1), across, on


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
    period = w0 * 0.42
    da, dn = ImageDraw.Draw(alb), ImageDraw.Draw(nrm)
    M = 16
    HORN_LINES.append((np.array(sp), np.array(seg), total, period, w0))

    def width(i):
        t = seg[i] / total
        return w0 * (1 - t) ** 0.8 + 1.4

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
            s = seg[i] / period + 0.25 * uc * uc
            ph = s - math.floor(s)
            along = (0.5 - ph) * 1.3
            groove = math.sin(math.pi * ph) ** 0.5
            nz = math.sqrt(max(0.0, 1 - uc * uc))
            nv = na * uc * 1.0 + ta * along * nz * 0.9
            nn = np.array([nv[0], nv[1], nz * (0.7 + 0.3 * groove)])
            nn = nn / np.linalg.norm(nn)
            # colour (hers): near-black horn, oxblood brown on each ring's crown, darker grooves, a dull tip
            k = max(0.0, 1 - t / 0.3)
            base = np.array([70, 40, 34], float) * (0.4 + 0.6 * groove)
            base = base * (1 - k * 0.35) + np.array([110, 34, 16], float) * k * 0.4 * (0.6 + 0.4 * groove)
            tipk = max(0.0, (t - 0.8) / 0.2)
            base = base * (1 - tipk * 0.5) + np.array([40, 30, 28], float) * tipk * 0.5
            a0, b0 = sp[i], sp[i + 1]
            poly = [tuple((a0 + na * wa * u0) * S), tuple((b0 + nb * wb * u0) * S),
                    tuple((b0 + nb * wb * u1) * S), tuple((a0 + na * wa * u1) * S)]
            da.polygon(poly, fill=tuple(int(np.clip(v, 0, 255)) for v in base) + (255,))
            dn.polygon(poly, fill=tuple(int(np.clip((0.5 + 0.5 * v) * 255, 0, 255)) for v in nn) + (255,))


# ------------------------------------------------------------------ the whole thing

def shapes():
    stone, h_box = horns_letters()
    return gold_mask("halos"), gold_mask("amp"), gold_mask("swash"), stone, h_box


def check(folder, ref):
    """the shapes laid over a picture (her pixels), for comparing outlines by eye"""
    halos, amp, sw, stone, h_box = shapes()
    m = down(np.maximum.reduce([halos, amp, sw, stone]))
    os.makedirs(folder, exist_ok=True)
    out = np.zeros((H, W, 3), np.float32)
    if ref:
        im = Image.open(ref).convert("RGB")
        x0, y0 = G_ORIGIN
        im = im.crop((int(x0), int(y0), int(x0 + W / G_SCALE), int(y0 + H / G_SCALE))).resize((W, H), Image.LANCZOS)
        out = np.asarray(im, np.float32) / 255.0 * 0.7
    edge = np.clip(np.abs(np.gradient(m)[0]) + np.abs(np.gradient(m)[1]), 0, 1) * 3
    out = out * (1 - np.clip(edge, 0, 1)[..., None]) + np.array([0.2, 1.0, 0.4]) * np.clip(edge, 0, 1)[..., None]
    Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8)).save(os.path.join(folder, "check_overlay.png"))
    Image.fromarray((np.clip(m, 0, 1) * 255).astype(np.uint8)).save(os.path.join(folder, "check_mask.png"))
    print("check written", folder)


def main(out_dir):
    halos, amp, sw, stone_m, h_box = shapes()
    gold = np.maximum.reduce([halos, amp, sw])
    gold = np.clip((blur(gold, 1.2 * S) - 0.5) * 3 + 0.5, 0, 1)   # (rounds the pen's corners a hair)
    # a few chips bitten out of the stone's edges
    b = blur(stone_m, 4 * S)
    n = noise(20 * S, 5, 3)
    stone_m = stone_m * (b > 0.5 + (n - 0.5) * 0.45)
    stone_m = np.clip((blur(stone_m, 1.0 * S) - 0.5) * 3 + 0.5, 0, 1)

    # distances and directions: gold and stone never touch, so one pass serves both
    both = np.maximum(gold, stone_m)
    sd, dx, dy = distances(both)
    is_gold = gold > 0.5
    is_stone = (stone_m > 0.5) & ~is_gold
    x0, y0, x1, y1 = (lambda ys, xs: (xs.min() / S, ys.min() / S, xs.max() / S, ys.max() / S))(*np.nonzero(stone_m > 0.5))
    hbox = (x0, G(0, 730)[1], x1, G(0, 965)[1])     # (cap height: the thorns run past it)

    # ---- slopes -> normals. Gold: a rounded lip, then a gentle V down each stroke's middle (hers is polished and
    # bevelled with a fine ridge). Stone: a steep chiselled bevel to a ridge (hers are carved to a sharp spine).
    dpos = np.maximum(sd, 0.0)
    # (gold: a rounded tube, as her polished strokes: each place's height follows a circle across its stroke, the
    # stroke's half-width taken as the largest distance-to-edge nearby)
    hw = np.maximum(dpos * is_gold, 0.0)
    for _ in range(int(30 * S)):
        hw = np.maximum.reduce([hw, shift(hw, 1, 0), shift(hw, -1, 0), shift(hw, 0, 1), shift(hw, 0, -1)])
    hw = blur(hw, 6 * S)
    xg = np.clip(dpos / np.maximum(hw, 1.0), 0.0, 1.0)
    tube = np.minimum(2.0, (1.0 - xg) / np.sqrt(np.maximum(1.0 - (1.0 - xg) ** 2, 1e-2)))
    # a polished face rounding over at its edges (a bevel), and a fine V cut down the middle of the broad strokes
    groove = np.exp(-np.maximum(hw - dpos, 0.0) / 1.6) * np.clip((hw - 7.0) / 6.0, 0, 1)
    slope_g = 0.15 * tube + 1.3 * np.exp(-dpos / 2.8) - 0.4 * groove
    slope_s = 0.95 + 1.2 * np.exp(-dpos / 2.0)
    slope = np.where(is_gold, slope_g, slope_s)
    yy = (np.arange(H2, dtype=np.float32)[:, None] / S)
    rough = noise(30 * S, 11, 3) * 0.75 + noise(5 * S, 12, 2) * 0.25
    ry_, rx_ = np.gradient(rough)
    cr, fu, fid, fon = cracks(stone_m, hbox, 7)
    cry, crx = np.gradient(blur(cr, 2 * S))
    # (directions off the smoothed distance's own gradient: the nearest-edge directions are ragged along a drawn
    # edge and streaked the gold)
    gy_, gx_ = np.gradient(blur(sd, 1.5 * S))
    gl = np.sqrt(gx_ * gx_ + gy_ * gy_) + 1e-6
    sdx = np.where(gl > 0.05, gx_ / gl, dx)
    sdy = np.where(gl > 0.05, gy_ / gl, dy)
    nx = -slope * sdx
    ny = -slope * sdy
    sk = is_stone.astype(np.float32)
    nx = nx + sk * (-rx_ * 14.0 * S + crx * 6.0 * S)
    ny = ny + sk * (-ry_ * 14.0 * S + cry * 6.0 * S)
    nz = np.ones_like(nx)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    nx, ny, nz = nx / ln, ny / ln, nz / ln

    # ---- horns on the H (Ted, Dec 13: half the length and girth they had; keep that size), rooted on each stem's top
    hx0, hy0, hx1, hy1 = h_box
    hw = hx1 - hx0
    hl = (hy1 - hy0) * 0.4
    h_alb = Image.new("RGBA", (W2, H2), (0, 0, 0, 0))
    h_nrm = Image.new("RGBA", (W2, H2), (128, 128, 255, 0))
    horn(h_alb, h_nrm, (hx0 + hw * 0.17, hy0 + 14), -1, hl, hw * 0.15)
    horn(h_alb, h_nrm, (hx0 + hw * 0.83, hy0 + 14), 1, hl, hw * 0.15)
    h_alb = np.asarray(h_alb.filter(ImageFilter.GaussianBlur(0.45 * S)), np.float32) / 255.0
    h_nrm = np.asarray(h_nrm, np.float32) / 255.0
    m_horn = h_alb[..., 3]
    hn = h_nrm[..., :3] * 2 - 1
    nx = nx * (1 - m_horn) + hn[..., 0] * m_horn
    ny = ny * (1 - m_horn) + hn[..., 1] * m_horn
    nz = nz * (1 - m_horn) + hn[..., 2] * m_horn

    # ---- base colour: dark charcoal stone with paler worn faces, scorched round the lava; horns; gold is the shader's
    n1 = noise(40 * S, 21, 4)
    n2 = noise(9 * S, 22, 2)
    stone_c = ramp(0.22 + 0.5 * n1 + 0.3 * (n2 - 0.5), [(0.0, (44, 41, 42)), (0.45, (88, 84, 84)), (0.75, (122, 117, 114)),
                                                       (1.0, (150, 145, 140))])
    yrel = np.clip((yy - hbox[1]) / (hbox[3] - hbox[1]), -0.3, 1.3)
    near_lava = np.clip(blur(cr, 5 * S) * 2.4, 0, 1)
    scorch = np.clip(near_lava * 0.75 + np.clip(yrel - 0.45, 0, 1) * 1.0 * (sd < 7), 0, 1)
    stone_c = stone_c * (1 - scorch[..., None] * 0.6) + np.array([0.3, 0.07, 0.03]) * scorch[..., None] * 0.6
    gold_c = np.broadcast_to(np.array([0.86, 0.64, 0.22], np.float32), stone_c.shape)
    rgb = np.where(is_gold[..., None], gold_c, stone_c)
    rgb = rgb * (1 - m_horn[..., None]) + h_alb[..., :3] * m_horn[..., None]
    cover = np.clip(np.maximum(both, m_horn), 0, 1)

    # ---- lava (Dec 11's treatment): the cracks' cores, and the molten rims: every letter's lower part and its edges
    # glow from inside, hottest at the feet (as hers), a few molten pools breaking through low down
    rim = np.clip(1 - dpos / 11.0, 0, 1) ** 1.5 * is_stone
    heat = rim * (0.18 + 1.4 * np.clip(yrel - 0.3, 0, 1) ** 1.1) * (0.6 + 0.8 * n1)
    heat = heat + is_stone * 0.4 * np.clip((yrel - 0.5) * 1.8, 0, 1) * (0.4 + 0.9 * n1) * near_lava
    pool = 0.3 * np.clip(yrel - 0.7, 0, 1) * 2.2 * blur((n2 > 0.6).astype(np.float32), 3 * S) * erode(stone_m, 4 * S) * is_stone
    lava = np.clip(np.maximum(cr * (0.75 + 0.35 * np.clip(yrel, 0, 1)), np.clip(heat + pool, 0, 1)), 0, 1) * (1 - m_horn)

    # ---- where the &'s fire burns: wispy tongues licking up and outward off the &'s left and right sides (as hers),
    # none over its middle
    ax0, ay0, ax1, ay1 = 738.0, 650.0, 988.0, 885.0
    aw, ah = ax1 - ax0, ay1 - ay0
    band_ = np.clip(blur(amp, 5 * S) * 2.4, 0, 1) * np.clip(1.4 - blur(amp, 2 * S) * 1.4, 0, 1)
    xx = np.arange(W2, dtype=np.float32)[None, :] / S
    xrel = (xx - ax0) / aw
    yrel_a = np.clip((yy - ay0) / ah, -1, 2)
    left = np.clip((0.5 - xrel) * 2.5, 0, 1) * np.clip((yrel_a - 0.15) * 2.5, 0, 1)
    right = np.clip((xrel - 0.55) * 2.5, 0, 1) * np.clip((yrel_a - 0.3) * 2.5, 0, 1)
    patch = np.clip((noise(22 * S, 41, 2) - 0.1) * 2.2, 0, 1)
    near = np.clip((aw * 0.95 - np.abs(xx - (ax0 + aw * 0.5))) / 40.0, 0, 1)
    bl = band_ * left * patch * near
    br = band_ * right * patch * near
    rise = 70 * S
    fire = np.maximum(bl, br)
    for k in range(2 * S, rise, 2 * S):
        fall = (1 - k / rise) ** 1.4
        lean = int(k * 0.3)
        fire = np.maximum(fire, np.maximum(shift(bl, -k, -lean), shift(br, -k, lean)) * fall)
    fire = blur(fire, 5 * S)
    fire = np.clip(fire * 1.1, 0, 1)

    # ---- write (output size)
    os.makedirs(out_dir, exist_ok=True)
    a1 = down(cover)
    rgb1 = down(rgb * cover[..., None]) / np.maximum(a1[..., None], 1e-4)
    Image.fromarray((np.dstack([np.clip(rgb1, 0, 1), np.clip(a1, 0, 1)]) * 255 + 0.5).astype(np.uint8), "RGBA") \
        .save(os.path.join(out_dir, "wordmark.png"))
    n3 = down(np.dstack([nx, ny, nz]))
    n3 = n3 / np.linalg.norm(n3, axis=2, keepdims=True)
    sd1 = down(sd)
    mh1 = down(m_horn)
    sd1 = np.where(mh1 > 0.02, np.maximum(sd1, mh1 * 3.0 - 0.5), sd1)   # (the horns count as inside; nothing else moves)
    nrm = np.dstack([0.5 + 0.5 * n3[..., 0], 0.5 + 0.5 * n3[..., 1], np.clip(0.5 + sd1 / (2 * SD_RANGE), 0, 1), np.ones((H, W))])
    Image.fromarray((nrm * 255 + 0.5).astype(np.uint8), "RGBA").save(os.path.join(out_dir, "wordmark_nrm.png"))
    fx = np.dstack([down(lava), down(gold), down(fire), down(m_horn)])
    Image.fromarray((np.clip(fx, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA").save(os.path.join(out_dir, "wordmark_fx.png"))
    # (unfiltered data: one value per pixel, never an average of two places along a crack)
    on = fon & (down(m_horn) < 0.5)
    q = np.where(on, np.clip((fu * 65535).round(), 0, 65535), 0).astype(np.int64)
    # the horns, in the same picture (A = 100: the sparks skip anything under half): RG how far up, B how far across
    h_up, h_across, h_on = horn_map()
    h_on &= ~on
    q = np.where(h_on, np.clip((h_up * 65535).round(), 0, 65535), q).astype(np.int64)
    blue = np.where(on, (fid * 255).round(), np.where(h_on, ((h_across / HORN_REACH * 0.5 + 0.5) * 255).round(), 0))
    flow = np.dstack([(q >> 8) & 255, q & 255, blue, np.where(on, 255, np.where(h_on, 100, 0))]).astype(np.uint8)
    Image.fromarray(flow, "RGBA").save(os.path.join(out_dir, "wordmark_flow.png"))
    print("wordmark written", out_dir)


if __name__ == "__main__":
    opts = dict(a[2:].split("=", 1) if "=" in a else (a[2:], "1") for a in sys.argv[1:] if a.startswith("--"))
    if "check" in opts:
        check(opts["check"], opts.get("ref", ""))
    else:
        main(opts.get("out", OUT))
