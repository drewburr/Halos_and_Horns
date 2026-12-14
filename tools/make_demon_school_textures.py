# Bakes the demon school's hand-made pictures (scripts/demon_school.gd) into assets/textures/demon_school/:
#   board_down.png, board_up.png   chalk on the two blackboards (RGBA: chalk colour, how much chalk)
#   atlas.png                      the posters, the children's drawings, the clock face, the alphabet cards...
#   sign.png                       the board over the door
#   notes.png                      papers to read close up (Ted, Dec 14): the lesson plan, the detention list, lines,
#                                  marked homework, a field-trip slip, a passed note; and the bookcase's spine titles
# Run from the project folder:  python tools/make_demon_school_textures.py  (--only=notes|atlas|boards|sign: just those)
# Writing is set letter by letter from handwriting faces, every letter turned, sized and dropped a little on its
# own, then broken up the way chalk, crayon or marker breaks up, so nothing reads as typed (Ted, Dec 6, note 20).
# The faces only shape the letters here; nothing of them ships but these pictures.
import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "textures", "demon_school")
FONTS = r"C:\Windows\Fonts"
HANDS = {
    "teacher": "segoepr.ttf",   # neat, joined-ish
    "scrawl": "Inkfree.ttf",    # quick and messy
    "kid": "ITCKRIST.TTF",      # a child's print
    "bradley": "BRADHITC.TTF",  # loopy
}
_font_cache = {}


def font(hand, px):
    key = (hand, int(px))
    if key not in _font_cache:
        _font_cache[key] = ImageFont.truetype(os.path.join(FONTS, HANDS.get(hand, hand)), int(px))
    return _font_cache[key]


def noise(w, h, scale, seed, octaves=3):
    """smooth value noise 0..1, w x h"""
    rng = np.random.default_rng(seed)
    out = np.zeros((h, w), np.float32)
    amp, tot = 1.0, 0.0
    for o in range(octaves):
        gw, gh = max(2, int(w / scale) + 2), max(2, int(h / scale) + 2)
        g = rng.random((gh, gw)).astype(np.float32)
        img = Image.fromarray((g * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
        out += np.asarray(img, np.float32) / 255.0 * amp
        tot += amp
        amp *= 0.5
        scale /= 2.0
    return out / tot


# ---------------------------------------------------------------- handwriting

def write(layer, text, x, y, px, hand="scrawl", fill=(255, 255, 255, 255), seed=1, slant=0.0, wobble=1.0, spacing=1.0):
    """Sets text on `layer` (RGBA) from (x, baseline y), one letter at a time. Returns the end x."""
    rng = random.Random(seed)
    base = y
    drift = 0.0
    for ch in text:
        if ch == " ":
            x += px * (0.32 + 0.08 * rng.random()) * spacing
            continue
        k = 1.0 + (rng.random() - 0.5) * 0.14 * wobble
        f = font(hand, px * k)
        adv = f.getlength(ch)
        asc, desc = f.getmetrics()
        pad = int(px * 0.6)
        g = Image.new("RGBA", (int(adv) + pad * 2, asc + desc + pad * 2), (0, 0, 0, 0))
        ImageDraw.Draw(g).text((pad, pad), ch, font=f, fill=fill)
        ang = (rng.random() - 0.5) * 9.0 * wobble - slant
        g = g.rotate(ang, resample=Image.BICUBIC, expand=False)
        drift += (rng.random() - 0.5) * px * 0.035 * wobble
        drift *= 0.85
        layer.alpha_composite(g, (int(x - pad), int(base + drift - asc - pad)))
        x += adv * (0.96 + 0.08 * rng.random()) * spacing
    return x


def text_width(text, px, hand="scrawl", spacing=1.0):
    f = font(hand, px)
    w = 0.0
    for ch in text:
        w += px * 0.36 * spacing if ch == " " else f.getlength(ch) * spacing
    return w


def stroke(layer, pts, width, fill, seed=1, wob=1.5, steps=6):
    """A hand-drawn line through pts (wobbled, round ends)."""
    rng = random.Random(seed)
    d = ImageDraw.Draw(layer)
    path = []
    for i in range(len(pts) - 1):
        (x0, y0), (x1, y1) = pts[i], pts[i + 1]
        for s in range(steps):
            t = s / steps
            path.append((x0 + (x1 - x0) * t + (rng.random() - 0.5) * wob, y0 + (y1 - y0) * t + (rng.random() - 0.5) * wob))
    path.append(pts[-1])
    for i in range(len(path) - 1):
        d.line([path[i], path[i + 1]], fill=fill, width=int(width))
        r = width * 0.5
        d.ellipse([path[i][0] - r, path[i][1] - r, path[i][0] + r, path[i][1] + r], fill=fill)
    r = width * 0.5
    d.ellipse([path[-1][0] - r, path[-1][1] - r, path[-1][0] + r, path[-1][1] + r], fill=fill)


def circle_pts(cx, cy, rx, ry, a0=0.0, a1=360.0, n=24):
    return [(cx + math.cos(math.radians(a0 + (a1 - a0) * i / n)) * rx, cy + math.sin(math.radians(a0 + (a1 - a0) * i / n)) * ry) for i in range(n + 1)]


def chalky(layer, seed, keep=0.62):
    """Breaks writing up the way chalk does on slate: grainy, the slate's tooth showing through."""
    a = np.asarray(layer, np.float32)
    h, w = a.shape[:2]
    rng = np.random.default_rng(seed)
    grain = rng.random((h, w)).astype(np.float32)
    streak = noise(w, h, 6, seed + 1, 2)
    m = np.clip((grain * 0.55 + streak * 0.45 - (1.0 - keep)) * 3.0, 0, 1)
    a[..., 3] *= 0.35 + 0.65 * m
    return Image.fromarray(a.clip(0, 255).astype(np.uint8))


def crayon(layer, seed):
    """Wax crayon / marker on paper: strokes with the paper's grain showing."""
    a = np.asarray(layer, np.float32)
    h, w = a.shape[:2]
    rng = np.random.default_rng(seed)
    grain = rng.random((h, w)).astype(np.float32)
    yy, xx = np.mgrid[0:h, 0:w]
    hatch = 0.5 + 0.5 * np.sin((xx + yy) * 0.9 + noise(w, h, 20, seed, 1) * 6)
    m = np.clip(grain * 0.5 + hatch * 0.5 + 0.25, 0, 1)
    a[..., 3] *= m
    return Image.fromarray(a.clip(0, 255).astype(np.uint8))


# ---------------------------------------------------------------- paper

def paper(w, h, col, seed, burnt=0.0, stains=2, holes=True):
    rng = random.Random(seed)
    base = np.ones((h, w, 3), np.float32) * np.array(col, np.float32)
    fib = noise(w, h, 3, seed, 2)
    mot = noise(w, h, 60, seed + 3, 3)
    base *= (0.9 + 0.1 * fib)[..., None] * (0.92 + 0.1 * mot)[..., None]
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    for s in range(stains):   # coffee (or worse) rings
        cx, cy, r = rng.random() * w, rng.random() * h, (0.1 + 0.15 * rng.random()) * min(w, h)
        d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)
        ring = np.exp(-((d - r) / (r * 0.05)) ** 2) * 0.25 + (d < r) * 0.06
        base *= (1.0 - ring[..., None] * np.array([0.2, 0.45, 0.7]))
    edge = np.minimum(np.minimum(xx, w - 1 - xx), np.minimum(yy, h - 1 - yy))
    if burnt > 0.0:   # scorched round the edges
        wob = noise(w, h, 25, seed + 7, 3) * burnt * min(w, h) * 0.18
        k = np.clip(1.0 - (edge - wob * 0.4) / (burnt * min(w, h) * 0.12 + 1), 0, 1)
        base *= (1.0 - 0.75 * k[..., None]) * np.array([1.0, 0.92, 0.82]) ** k[..., None]
    else:
        base *= (0.85 + 0.15 * np.clip(edge / (min(w, h) * 0.06), 0, 1))[..., None]
    img = Image.fromarray(np.clip(base, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    if burnt > 0.0:   # the burnt edge has bitten in: those pixels are char
        a = np.asarray(img).copy()
        wob = noise(w, h, 18, seed + 9, 3)
        bite = edge < wob * burnt * min(w, h) * 0.09
        a[bite] = (24, 14, 10, 255)
        img = Image.fromarray(a)
    if holes:
        d = ImageDraw.Draw(img)
        for (px, py) in [(w * 0.5, h * 0.035)]:
            d.ellipse([px - 3, py - 3, px + 3, py + 3], fill=(60, 50, 40, 255))
    return img


# ---------------------------------------------------------------- the blackboards

def board(name, w, h, seed, draw_fn):
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    # ghosts of old lessons wiped half off (a demon's board is never properly cleaned)
    ghost = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    rng = random.Random(seed)
    for i in range(14):
        write(ghost, rng.choice(["x = 13", "burn", "666", "AAAA", "soot", "fire!!", "zzz", "nope", "7 x 6", "hiss"]),
              rng.random() * w * 0.9, rng.random() * h * 0.9 + 40, 40 + rng.random() * 40, "scrawl", (235, 235, 230, 70), seed + i)
    ghost = ghost.filter(ImageFilter.GaussianBlur(3))
    swipe = Image.new("L", (w, h), 0)
    sd = ImageDraw.Draw(swipe)
    for i in range(9):   # eraser arcs
        cx, cy = rng.random() * w, rng.random() * h
        sd.arc([cx - 260, cy - 120, cx + 260, cy + 120], 190 + rng.random() * 40, 330 + rng.random() * 30, fill=38, width=70)
    swipe = swipe.filter(ImageFilter.GaussianBlur(18))
    haze = Image.new("RGBA", (w, h), (225, 228, 222, 0))
    haze.putalpha(swipe)
    layer.alpha_composite(haze)
    layer.alpha_composite(ghost)
    ink = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_fn(ink)
    ink = chalky(ink, seed)
    layer.alpha_composite(ink)
    layer.save(os.path.join(OUT, name))


CHALK = (244, 244, 238, 255)
YELLOW = (250, 228, 120, 255)
PINK = (250, 150, 170, 255)
BLUE = (150, 200, 250, 255)
ORANGE = (255, 165, 90, 255)


def down_board(L):
    # the downstairs board: 4.4 x 1.1 m, 2048 x 512 (465 px a metre). Ordinary lessons, the way imps learn them.
    write(L, "Arithmetic", 70, 92, 74, "teacher", YELLOW, 11)
    stroke(L, [(66, 110), (420, 104)], 5, YELLOW, 3)
    sums = ["6 + 6 + 6 = 18", "13 - 6 = 7", "666 \u00f7 6 = 111", "3 souls x 4 = 12 souls", "7 sins - 7 sins = 0 fun"]
    for i, s in enumerate(sums):
        write(L, s, 80, 172 + i * 62, 50, "teacher", CHALK, 20 + i)
    stroke(L, [(668, 404), (694, 426), (748, 376)], 6, PINK, 4)   # (a tick by the 0 fun one, in pink)
    write(L, "History", 760, 92, 70, "teacher", BLUE, 31)
    stroke(L, [(756, 110), (1010, 106)], 5, BLUE, 5)
    write(L, "The Great Fire", 770, 168, 50, "teacher", CHALK, 32)
    write(L, "(we started it)", 800, 222, 42, "scrawl", CHALK, 33)
    write(L, "Science", 770, 310, 66, "teacher", ORANGE, 34)
    write(L, "sulfur + spark = FUN", 780, 372, 46, "teacher", CHALK, 35)
    write(L, "Spelling", 1310, 92, 74, "teacher", YELLOW, 41)
    stroke(L, [(1306, 110), (1580, 104)], 5, YELLOW, 6)
    words = ["brimstone", "cauldron", "mischief", "pitchfork", "smoulder"]
    for i, s in enumerate(words):
        write(L, s, 1330 + (i % 2) * 300, 176 + (i // 2) * 66, 50, "teacher", CHALK, 42 + i)
    write(L, "Homework: page 666, all of it", 1300, 400, 44, "scrawl", CHALK, 50)
    write(L, "DETENTION:", 1300, 470, 42, "scrawl", PINK, 51)
    write(L, "Gnash, Snivel, Grizzle", 1600, 470, 40, "scrawl", CHALK, 52)
    for t in range(7):   # tally marks
        x = 1890 + t * 16 if t < 5 else 1890 + (t - 5) * 16 + 100
        stroke(L, [(x, 380), (x + 4, 430)], 5, CHALK, 60 + t, 1.2)
    stroke(L, [(1882, 418), (1970, 392)], 5, CHALK, 70, 1.2)
    # a doodle: a grinning little devil in the corner
    for p in [circle_pts(1965, 236, 46, 42)]:
        stroke(L, p, 5, CHALK, 80)
    stroke(L, [(1933, 204), (1924, 160), (1946, 194)], 5, CHALK, 81)
    stroke(L, [(1997, 204), (2008, 160), (1984, 194)], 5, CHALK, 82)
    stroke(L, circle_pts(1965, 242, 26, 15, 20, 160, 10), 5, CHALK, 83)
    stroke(L, [(1947, 224), (1951, 228)], 7, CHALK, 84)
    stroke(L, [(1981, 224), (1985, 228)], 7, CHALK, 85)
    stroke(L, [(2004, 262), (2026, 300), (2036, 286), (2020, 304)], 5, CHALK, 86)


def up_board(L):
    # upstairs: Mischief 101
    write(L, "MISCHIEF 101", 70, 104, 96, "bradley", ORANGE, 101)
    stroke(L, [(64, 124), (620, 118)], 6, ORANGE, 7)
    stroke(L, [(70, 138), (600, 134)], 4, ORANGE, 8)
    write(L, "Rule #1: never get caught", 90, 206, 50, "teacher", CHALK, 102)
    write(L, "Rule #2: see Rule #1", 90, 268, 50, "teacher", CHALK, 103)
    write(L, "Hellfire: aim LOW, laugh HIGH", 90, 352, 48, "teacher", YELLOW, 104)
    write(L, "Taunts:", 90, 430, 50, "teacher", PINK, 105)
    write(L, "\"Too slow, Halo!\"   \"Nyah nyah!\"", 280, 430, 44, "scrawl", CHALK, 106)
    # the possession diagram: a little imp, an arrow, a barrel
    cx, cy = 1000, 300
    stroke(L, circle_pts(cx, cy - 90, 34, 34), 6, CHALK, 110)   # head
    stroke(L, [(cx - 24, cy - 118), (cx - 36, cy - 160)], 6, CHALK, 111)   # horns
    stroke(L, [(cx + 24, cy - 118), (cx + 36, cy - 160)], 6, CHALK, 112)
    stroke(L, [(cx, cy - 56), (cx, cy + 30)], 6, CHALK, 113)       # body
    stroke(L, [(cx - 50, cy - 30), (cx, cy - 20), (cx + 50, cy - 40)], 6, CHALK, 114)
    stroke(L, [(cx, cy + 30), (cx - 34, cy + 100)], 6, CHALK, 115)
    stroke(L, [(cx, cy + 30), (cx + 34, cy + 100)], 6, CHALK, 116)
    stroke(L, [(cx, cy + 30), (cx - 30, cy + 50), (cx - 52, cy + 38), (cx - 58, cy + 52)], 5, CHALK, 117)   # tail
    stroke(L, [(cx + 90, cy), (cx + 260, cy - 10)], 7, YELLOW, 118)
    stroke(L, [(cx + 230, cy - 34), (cx + 262, cy - 10), (cx + 228, cy + 18)], 7, YELLOW, 119)
    bx, by = 1420, 300   # the barrel
    stroke(L, [(bx - 70, by - 110), (bx - 82, by), (bx - 70, by + 110)], 6, CHALK, 120)
    stroke(L, [(bx + 70, by - 110), (bx + 82, by), (bx + 70, by + 110)], 6, CHALK, 121)
    stroke(L, circle_pts(bx, by - 110, 70, 20), 6, CHALK, 122)
    stroke(L, circle_pts(bx, by + 110, 70, 20, 0, 180, 12), 6, CHALK, 123)
    for yy in (-50, 50):
        stroke(L, circle_pts(bx, by + yy, 80, 18, 0, 180, 12), 5, CHALK, 124 + yy)
    stroke(L, [(bx - 24, by - 10), (bx - 18, by - 4)], 8, CHALK, 130)   # it has eyes now
    stroke(L, [(bx + 18, by - 10), (bx + 24, by - 4)], 8, CHALK, 131)
    write(L, "POSSESSION", 900, 470, 54, "bradley", BLUE, 132)
    write(L, "be the barrel", 1260, 470, 46, "scrawl", CHALK, 133)
    # right: noughts and crosses, horns against halos
    gx, gy = 1700, 90
    for i in (1, 2):
        stroke(L, [(gx + i * 90, gy), (gx + i * 90 + 6, gy + 270)], 5, CHALK, 140 + i)
        stroke(L, [(gx - 10, gy + i * 90), (gx + 270, gy + i * 90 + 4)], 5, CHALK, 150 + i)
    marks = {(0, 0): "h", (1, 1): "h", (2, 2): "h", (0, 2): "o", (2, 0): "o"}
    for (i, j), m in marks.items():
        x, y = gx + 45 + i * 90, gy + 45 + j * 90
        if m == "o":   # a halo
            stroke(L, circle_pts(x, y, 30, 12), 5, YELLOW, 160 + i * 3 + j)
        else:          # a pair of horns
            stroke(L, [(x - 20, y + 20), (x - 30, y - 20), (x - 8, y + 6)], 5, PINK, 170 + i * 3 + j)
            stroke(L, [(x + 20, y + 20), (x + 30, y - 20), (x + 8, y + 6)], 5, PINK, 180 + i * 3 + j)
    stroke(L, [(gx + 20, gy + 20), (gx + 250, gy + 250)], 6, PINK, 190)
    write(L, "HORNS WIN", 1730, 420, 52, "scrawl", PINK, 191)
    write(L, "Homework: hide in plain sight", 1500, 494, 34, "teacher", CHALK, 192)


# ---------------------------------------------------------------- the atlas

ATLAS = 1024
# name: (x, y, w, h) in pixels: scripts/demon_school_room.gd has the same table (ATLAS) for the UVs
RECTS = {
    "elements": (0, 0, 384, 256),
    "map": (384, 0, 384, 256),
    "taunt": (768, 0, 256, 384),
    "report": (0, 256, 256, 384),
    "hound": (256, 256, 256, 192),
    "school": (512, 256, 256, 192),
    "scare": (256, 448, 256, 192),
    "family": (512, 448, 256, 192),
    "wanted": (768, 384, 256, 384),
    "clock": (0, 640, 256, 256),
    "stars": (256, 640, 384, 256),
    "fire": (640, 640, 128, 256),
    "lines": (768, 768, 256, 128),
}


def p_elements(w, h):
    img = paper(w, h, (232, 222, 196), 201, burnt=0.35)
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    write(L, "Elements of EVIL", 22, 40, 30, "teacher", (120, 20, 20, 255), 202)
    els = [("Bs", "brimstone", (200, 120, 40)), ("S", "sulfur", (220, 200, 60)), ("Fe", "iron", (110, 110, 120)),
           ("As", "ash", (150, 150, 150)), ("Ch", "char", (60, 50, 50)), ("Hf", "hellfire", (230, 90, 30)),
           ("Pb", "lead", (100, 110, 130)), ("Ss", "soot", (80, 70, 70)), ("Mg", "magma", (230, 60, 30)),
           ("Gr", "grudge", (120, 60, 120)), ("Sp", "spite", (60, 120, 60)), ("Bo", "bone", (220, 210, 180))]
    d = ImageDraw.Draw(img)
    for i, (sym, nm, col) in enumerate(els):
        cx, cy = 22 + (i % 6) * 58, 66 + (i // 6) * 86
        d.rectangle([cx, cy, cx + 52, cy + 78], fill=tuple(int(c * 0.6 + 230 * 0.4) for c in col) + (255,), outline=(70, 40, 30, 255), width=2)
        write(L, str(i + 1), cx + 4, cy + 16, 13, "kid", (40, 30, 30, 255), 210 + i)
        write(L, sym, cx + 9, cy + 50, 28, "teacher", (30, 20, 20, 255), 230 + i)
        write(L, nm, cx + 3, cy + 72, 12, "scrawl", (40, 30, 30, 255), 250 + i)
    write(L, "(all of them burn)", 150, 246, 18, "scrawl", (120, 20, 20, 255), 270)
    img.alpha_composite(crayon(L, 271))
    return img


def p_map(w, h):
    img = paper(w, h, (214, 196, 150), 301, burnt=0.25)
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    write(L, "Geography: the Nine Rings", 20, 36, 26, "teacher", (90, 30, 20, 255), 302)
    cx, cy = w * 0.55, h * 0.6
    cols = [(120, 30, 20), (150, 50, 20), (180, 70, 20), (200, 100, 30), (220, 130, 40), (230, 160, 60), (240, 190, 80), (250, 210, 120), (255, 230, 150)]
    d = ImageDraw.Draw(L)
    for i in range(9):
        r = 100 - i * 10.5
        d.ellipse([cx - r * 1.5, cy - r * 0.8, cx + r * 1.5, cy + r * 0.8], fill=cols[i] + (255,))
    stroke(L, [(40, 230), (90, 200), (120, 216), (170, 180), (230, 196)], 5, (40, 70, 140, 255), 303, 2)   # the river
    write(L, "Styx", 60, 214, 18, "kid", (30, 50, 120, 255), 304)
    write(L, "YOU ARE HERE", cx - 120, cy + 70, 14, "scrawl", (20, 10, 10, 255), 305)
    stroke(L, [(cx - 70, cy + 58), (cx - 8, cy + 2)], 2, (20, 10, 10, 255), 306)
    write(L, "N", 340, 76, 20, "teacher", (40, 30, 30, 255), 307)
    stroke(L, [(348, 82), (348, 110)], 3, (40, 30, 30, 255), 308)
    img.alpha_composite(crayon(L, 309))
    return img


def p_taunt(w, h):
    img = paper(w, h, (250, 214, 60), 401, burnt=0.1)
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    write(L, "TAUNT", 30, 70, 54, "bradley", (170, 20, 20, 255), 402)
    write(L, "of the WEEK", 40, 118, 34, "bradley", (170, 20, 20, 255), 403)
    stroke(L, [(30, 132), (226, 126)], 4, (30, 20, 20, 255), 404)
    write(L, "\"Is that a halo", 22, 190, 28, "scrawl", (30, 20, 20, 255), 405)
    write(L, "or a donut?\"", 40, 230, 28, "scrawl", (30, 20, 20, 255), 406)
    # a little halo with sprinkles
    stroke(L, circle_pts(128, 300, 46, 16), 9, (200, 150, 40, 255), 407)
    for i in range(8):
        a = i * 0.8
        x, y = 128 + math.cos(a) * 46, 300 + math.sin(a) * 16
        stroke(L, [(x - 4, y - 2), (x + 4, y + 2)], 4, [(220, 40, 120, 255), (40, 120, 220, 255), (40, 180, 60, 255)][i % 3], 408 + i)
    write(L, "say it LOUD", 64, 366, 24, "scrawl", (170, 20, 20, 255), 420)
    img.alpha_composite(crayon(L, 421))
    return img


def p_report(w, h):
    img = paper(w, h, (246, 242, 232), 501, burnt=0.0)
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    write(L, "REPORT CARD", 24, 48, 26, "teacher", (40, 40, 80, 255), 502)
    rows = [("Arson", "A+"), ("Lying", "A"), ("Sharing", "F"), ("Being nice", "F-"), ("Taunting", "A"), ("Napping", "B")]
    for i, (s, g) in enumerate(rows):
        y = 100 + i * 40
        d.line([(20, y + 10), (236, y + 10)], fill=(150, 170, 210, 255), width=1)
        write(L, s, 26, y, 22, "kid", (40, 40, 40, 255), 510 + i)
        write(L, g, 186, y, 28, "scrawl", (200, 20, 20, 255), 520 + i)
    write(L, "F = FANTASTIC!", 26, 356, 26, "scrawl", (200, 20, 20, 255), 530)
    stroke(L, circle_pts(200, 212, 30, 22), 3, (200, 20, 20, 255), 531)
    img.alpha_composite(L)
    return img


def kid_drawing(w, h, seed, kind):
    img = paper(w, h, (250, 250, 244), seed, burnt=0.0)
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(L)
    red, black, orange, yellow, green, blue = (210, 30, 30, 255), (30, 25, 25, 255), (240, 120, 30, 255), (250, 210, 40, 255), (60, 150, 60, 255), (60, 100, 210, 255)
    if kind == "hound":
        d.ellipse([60, 80, 190, 140], fill=black)          # body
        d.ellipse([160, 56, 214, 104], fill=black)         # head
        for x in (76, 104, 146, 172):
            stroke(L, [(x, 130), (x - 4, 168)], 9, black, seed + x)
        stroke(L, [(62, 100), (30, 70), (20, 80)], 8, black, seed + 1)   # tail
        d.ellipse([186, 70, 198, 82], fill=red)
        for i in range(4):   # fire breath
            stroke(L, [(212, 86), (246, 70 + i * 10)], 6, [orange, yellow][i % 2], seed + 10 + i)
        write(L, "my pet hellhound", 20, 40, 22, "kid", red, seed + 2)
        write(L, "SPOT", 90, 184, 20, "kid", black, seed + 3)
    elif kind == "school":
        d.rectangle([60, 80, 200, 170], fill=(170, 60, 40, 255))
        d.polygon([(50, 82), (130, 36), (210, 82)], fill=(70, 50, 60, 255))
        for x in (78, 120, 162):
            d.rectangle([x, 100, x + 22, 124], fill=yellow)
        d.rectangle([118, 136, 142, 170], fill=black)
        for i in range(7):
            x = 60 + i * 22
            stroke(L, [(x, 82), (x + 6, 50), (x + 2, 30)], 8, [orange, red, yellow][i % 3], seed + 20 + i)
        write(L, "SCHOOL'S OUT!", 30, 30, 24, "kid", red, seed + 4)
        d.rectangle([0, 170, w, h], fill=green)
    elif kind == "scare":
        # an imp shouting at a startled angel (whose halo has fallen off)
        d.ellipse([40, 70, 90, 120], fill=red)
        stroke(L, [(46, 78), (36, 50)], 6, red, seed + 1)
        stroke(L, [(84, 78), (94, 50)], 6, red, seed + 2)
        stroke(L, [(65, 120), (65, 170)], 8, red, seed + 3)
        d.ellipse([160, 80, 205, 125], fill=(250, 220, 190, 255))
        stroke(L, [(182, 125), (182, 172)], 8, (240, 240, 250, 255), seed + 4)
        stroke(L, [(150, 110), (120, 96)], 5, (220, 220, 240, 255), seed + 5)
        stroke(L, circle_pts(212, 168, 20, 6), 4, yellow, seed + 6)
        write(L, "BOO!", 92, 70, 30, "kid", black, seed + 7)
        for i in range(3):
            stroke(L, [(210 + i * 8, 70), (216 + i * 8, 56)], 3, black, seed + 8 + i)
        write(L, "me scaring an angel", 16, 36, 20, "kid", blue, seed + 9)
    else:   # family
        for i, (x, hgt, col) in enumerate([(40, 110, red), (95, 120, (140, 40, 120, 255)), (150, 70, orange), (195, 60, green)]):
            top = 180 - hgt
            d.ellipse([x, top, x + 36, top + 36], fill=col)
            stroke(L, [(x + 6, top + 6), (x - 2, top - 16)], 5, black, seed + i)
            stroke(L, [(x + 30, top + 6), (x + 38, top - 16)], 5, black, seed + 10 + i)
            stroke(L, [(x + 18, top + 36), (x + 18, 180)], 7, col, seed + 20 + i)
            stroke(L, [(x + 4, top + 56), (x + 32, top + 56)], 5, col, seed + 30 + i)
            d.ellipse([x + 10, top + 12, x + 14, top + 16], fill=yellow)
            d.ellipse([x + 22, top + 12, x + 26, top + 16], fill=yellow)
        write(L, "my famly", 70, 36, 24, "kid", black, seed + 40)
    img.alpha_composite(crayon(L, seed + 50))
    return img


def p_wanted(w, h):
    img = paper(w, h, (226, 204, 160), 601, burnt=0.3)
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    write(L, "WANTED", 34, 70, 44, "bradley", (40, 20, 20, 255), 602)
    write(L, "have you seen", 40, 116, 28, "scrawl", (40, 20, 20, 255), 603)
    write(L, "this HALO?", 50, 150, 30, "scrawl", (40, 20, 20, 255), 604)
    stroke(L, circle_pts(128, 230, 70, 24), 12, (220, 170, 40, 255), 605)
    stroke(L, circle_pts(128, 226, 62, 18, 200, 340, 10), 4, (255, 240, 180, 255), 606)
    write(L, "lost by: an angel", 30, 300, 22, "scrawl", (40, 20, 20, 255), 607)
    write(L, "reward: 3 souls", 30, 336, 24, "scrawl", (150, 20, 20, 255), 608)
    img.alpha_composite(crayon(L, 609))
    return img


def p_clock(w, h):
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([4, 4, w - 4, h - 4], fill=(236, 226, 200, 255))
    base = np.asarray(img).astype(np.float32)
    n = noise(w, h, 30, 701, 3)
    base[..., :3] *= (0.85 + 0.2 * n)[..., None]
    img = Image.fromarray(base.clip(0, 255).astype(np.uint8))
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    for i in range(13):   # thirteen hours, hand-numbered
        a = -math.pi / 2 + i * math.tau / 13
        x, y = w / 2 + math.cos(a) * 96, h / 2 + math.sin(a) * 96
        s = str(13 if i == 0 else i)
        write(L, s, x - text_width(s, 34, "scrawl") / 2, y + 12, 34, "scrawl", (30, 20, 20, 255) if i else (180, 20, 20, 255), 710 + i)
        x2, y2 = w / 2 + math.cos(a) * 118, h / 2 + math.sin(a) * 118
        stroke(L, [(x2, y2), (w / 2 + math.cos(a) * 112, h / 2 + math.sin(a) * 112)], 3, (30, 20, 20, 255), 730 + i)
    write(L, "(runs backwards)", 66, 176, 16, "scrawl", (120, 30, 30, 255), 750)
    img.alpha_composite(L)
    return img


def p_stars(w, h):
    img = paper(w, h, (248, 236, 214), 801, burnt=0.15)
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    write(L, "WICKEDEST STUDENTS", 22, 40, 28, "teacher", (130, 20, 20, 255), 802)
    names = ["Gnash", "Snivel", "Grizzle", "Cinder", "Hex"]
    d = ImageDraw.Draw(L)
    for i, nm in enumerate(names):
        y = 70 + i * 36
        d.line([(16, y + 8), (368, y + 8)], fill=(120, 100, 90, 255), width=1)
        write(L, nm, 22, y, 22, "kid", (40, 30, 30, 255), 810 + i)
        for k in range(5 - i if i < 4 else 0):   # scorched stars
            cx, cy = 140 + k * 40, y - 6
            pts = []
            for j in range(10):
                a = -math.pi / 2 + j * math.pi / 5
                r = 13 if j % 2 == 0 else 6
                pts.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
            d.polygon(pts, fill=(40, 30, 30, 255) if (i + k) % 3 == 0 else (230, 120, 30, 255))
    write(L, "Hex: see me.", 260, 232, 20, "scrawl", (180, 20, 20, 255), 830)
    img.alpha_composite(crayon(L, 831))
    return img


def p_fire(w, h):
    img = paper(w, h, (250, 120, 60), 901, burnt=0.4)
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    write(L, "IN CASE", 10, 40, 22, "bradley", (30, 10, 10, 255), 902)
    write(L, "OF FIRE:", 10, 68, 22, "bradley", (30, 10, 10, 255), 903)
    write(L, "enjoy", 18, 140, 32, "scrawl", (255, 240, 200, 255), 904)
    for i in range(4):
        stroke(L, [(20 + i * 26, 230), (26 + i * 26, 190), (18 + i * 26, 170)], 8, (250, 220, 60, 255), 905 + i)
    img.alpha_composite(crayon(L, 910))
    return img


def p_lines(w, h):
    # the detention slate: lines, written again and again
    img = Image.new("RGBA", (w, h), (52, 56, 54, 255))
    n = np.asarray(img).astype(np.float32)
    n[..., :3] *= (0.85 + 0.25 * noise(w, h, 12, 1001, 3))[..., None]
    img = Image.fromarray(n.clip(0, 255).astype(np.uint8))
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    for i in range(7):
        write(L, "I will not be nice." if i != 5 else "I will not be nice!!", 8, 20 + i * 16, 15, "scrawl", CHALK, 1010 + i, wobble=1.4)
    img.alpha_composite(chalky(L, 1020, 0.7))
    return img


def alphabet(img):
    # 26 cards along the bottom of the atlas, 64 px each, two rows (y 896 and 960): printed, so they may look it
    f = ImageFont.truetype(os.path.join(FONTS, "segoepr.ttf"), 30)
    cols = [(230, 120, 60), (200, 70, 70), (150, 90, 170), (220, 170, 50), (90, 150, 90)]
    for i in range(26):
        x, y = (i % 16) * 64, 896 + (i // 16) * 64
        card = paper(64, 64, tuple(int(c * 0.35 + 230 * 0.65) for c in cols[i % 5]), 1100 + i, burnt=0.25 if i % 4 == 1 else 0.0, stains=0, holes=False)
        L = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
        ch = chr(65 + i)
        write(L, ch + ch.lower(), 10, 44, 30, "teacher", (60, 20, 20, 255), 1200 + i, wobble=0.4)
        card.alpha_composite(L)
        img.alpha_composite(card, (x, y))


def atlas():
    img = Image.new("RGBA", (ATLAS, ATLAS), (0, 0, 0, 255))
    makers = {"elements": p_elements, "map": p_map, "taunt": p_taunt, "report": p_report, "wanted": p_wanted,
              "clock": p_clock, "stars": p_stars, "fire": p_fire, "lines": p_lines}
    for name, (x, y, w, h) in RECTS.items():
        if name in makers:
            pic = makers[name](w, h)
        else:
            pic = kid_drawing(w, h, 1300 + x + y, name)
        img.alpha_composite(pic, (x, y))
    alphabet(img)
    img.save(os.path.join(OUT, "atlas.png"))


# ---------------------------------------------------------------- the sign over the door

def sign():
    w, h = 1024, 256
    img = Image.new("RGBA", (w, h), (0, 0, 0, 255))
    # black-painted boards, the grain coming through, paint flaking
    a = np.zeros((h, w, 3), np.float32)
    g = noise(w, h, 4, 1401, 2)
    grain = noise(w * 1, h, 60, 1402, 3)
    yy, xx = np.mgrid[0:h, 0:w]
    board = (yy // 64) % 2
    a[...] = np.array([30, 24, 26], np.float32)
    a *= (0.8 + 0.3 * g * (0.6 + 0.4 * np.sin(xx * 0.08 + grain * 20)))[..., None]
    seam = (yy % 64 < 2)
    a[seam] *= 0.3
    flake = noise(w, h, 9, 1403, 3) > 0.76
    a[flake] = a[flake] * 0.4 + np.array([96, 70, 48]) * 0.6
    img = Image.fromarray(a.clip(0, 255).astype(np.uint8)).convert("RGBA")
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    f = ImageFont.truetype(os.path.join(FONTS, "OLDENGL.TTF"), 112)
    t = "Pandemonium Prep"
    tw = f.getlength(t)
    x = (w - tw) / 2
    rng = random.Random(1404)
    for ch in t:   # hand-painted gold leaf: each letter set a little off
        g2 = Image.new("RGBA", (180, 200), (0, 0, 0, 0))
        ImageDraw.Draw(g2).text((30, 20), ch, font=f, fill=(222, 170, 60, 255))
        g2 = g2.rotate((rng.random() - 0.5) * 4, resample=Image.BICUBIC)
        L.alpha_composite(g2, (int(x - 30), int(10 + (rng.random() - 0.5) * 6)))
        x += f.getlength(ch)
    f2 = ImageFont.truetype(os.path.join(FONTS, "CASTELAR.TTF"), 34)
    sub = "SCHOOL FOR WAYWARD IMPS  \u2022  EST. 666"
    sw = f2.getlength(sub)
    ImageDraw.Draw(L).text(((w - sw) / 2, 186), sub, font=f2, fill=(226, 206, 170, 255))
    # the paint has worn off in places
    m = np.asarray(L).astype(np.float32)
    wear = noise(w, h, 5, 1405, 3)
    m[..., 3] *= np.clip((wear - 0.2) * 5, 0, 1) * (0.75 + 0.25 * noise(w, h, 2, 1406, 1))
    L = Image.fromarray(m.clip(0, 255).astype(np.uint8))
    img.alpha_composite(L)
    img.save(os.path.join(OUT, "sign.png"))


# ---------------------------------------------------------------- papers to read close up (Ted, Dec 14)
# "Can you do something similar [to the angel school's legible writing] but for the Demon school?" Each paper is
# a sheet of 512 x 704 px (21 x 29.7 cm: about 2.4 px a millimetre, enough to read with your nose to it), written in
# the same hands as the posters; the bookcase's spine titles are 512 x 128 strips under them. Everything here is
# invented (the pupils are the same little horrors as on the posters and the board).

NOTES = 2048
# name: (x, y, w, h) in notes.png: scripts/demon_school_room.gd NOTES has the same table for the UVs
NOTE_RECTS = {
    "lesson": (0, 0, 512, 704),
    "detention": (512, 0, 512, 704),
    "lines": (1024, 0, 512, 704),
    "sums": (1536, 0, 512, 704),
    "spelling": (0, 704, 512, 704),
    "essay": (512, 704, 512, 704),
    "trip": (1024, 704, 512, 704),
    "passed": (1536, 704, 512, 352),
}
SPINE_Y = 1408           # the spine titles: SPINE_W x SPINE_H strips, four a row, from here down (demon_school_room.gd
SPINE_W, SPINE_H = 512, 128   # SPINE_TITLES lists them in this order)

INK = (34, 40, 92, 255)          # blue-black fountain pen
PENCIL = (64, 64, 72, 255)
RED = (196, 22, 22, 255)         # the teachers' marking pen
MARKER = (26, 22, 24, 255)
OXBLOOD = (132, 20, 20, 255)


def fit(text, px, hand, maxw):
    """the size (no bigger than px) at which text fits in maxw"""
    w = text_width(text, px, hand)
    return px if w <= maxw else px * maxw / w


def say(L, text, x, y, px, hand, fill, seed, maxw=430, **kw):
    """write(), shrunk to fit maxw; returns the end x"""
    return write(L, text, x, y, fit(text, px, hand, maxw), hand, fill, seed, **kw)


def ruled(w, h, seed, top, gap, margin=58, col=(246, 243, 233), stains=1, holes=False):
    """School paper: pale blue rules, a red margin; `holes` punched for a ring binder."""
    img = paper(w, h, col, seed, burnt=0.0, stains=stains, holes=False)
    d = ImageDraw.Draw(img)
    y = top
    while y < h - 18:
        d.line([(6, y), (w - 6, y)], fill=(152, 176, 220, 255), width=2)
        y += gap
    d.line([(margin, 6), (margin, h - 6)], fill=(222, 122, 132, 255), width=2)
    if holes:
        for hy in (h * 0.18, h * 0.5, h * 0.82):
            d.ellipse([16, hy - 9, 34, hy + 9], fill=(58, 46, 40, 255))
    return img


def graphite(layer, seed):
    """Pencil: a little grain in the strokes."""
    a = np.asarray(layer, np.float32)
    h, w = a.shape[:2]
    grain = np.random.default_rng(seed).random((h, w)).astype(np.float32)
    a[..., 3] *= 0.72 + 0.28 * grain
    return Image.fromarray(a.clip(0, 255).astype(np.uint8))


def tick(L, x, y, s, seed, col=RED):
    stroke(L, [(x, y - s * 0.25), (x + s * 0.32, y + s * 0.12), (x + s, y - s * 0.75)], max(3, int(s * 0.13)), col, seed, 1.0)


def cross(L, x, y, s, seed, col=RED):
    w = max(3, int(s * 0.12))
    stroke(L, [(x, y - s * 0.7), (x + s * 0.8, y + s * 0.05)], w, col, seed, 1.0)
    stroke(L, [(x + s * 0.8, y - s * 0.7), (x, y + s * 0.05)], w, col, seed + 1, 1.0)


def n_lesson(w, h):
    img = ruled(w, h, 1501, 150, 34, holes=True)
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    say(L, "LESSON PLAN", 70, 64, 48, "bradley", OXBLOOD, 1502)
    say(L, "Mischief 101  -  week 6  -  Mr. Grimble", 72, 104, 21, "teacher", INK, 1503)
    say(L, "Topic: Intro to Temptation", 70, 146, 31, "teacher", OXBLOOD, 1504)
    stroke(L, [(70, 155), (448, 151)], 3, OXBLOOD, 1505)
    rows = ["Aim: by the bell, every imp can make an",
            "angel WANT something it shouldn't.",
            "1. Warm-up: evil laugh drills (5 min)",
            "2. The apple. A classic. Why it works.",
            "3. \"Go on... just one.\"  (tone of voice!)",
            "4. Free samples (they are never free)",
            "5. Pairs: tempt your partner off their",
            "     diet. Then swap.",
            "6. Practise on the dummy, NOT on",
            "     real angels (yet)",
            "Homework: tempt a sibling.",
            "Bring snacks (for tempting)."]
    for i, r in enumerate(rows):
        say(L, r, 70, 184 + i * 34 - 5, 23, "teacher", INK, 1510 + i, maxw=425)
    say(L, "NB: hide the good biscuits!!", 70, 626 - 5, 26, "scrawl", RED, 1530)
    # an apple with a worm looking out of it, doodled in the corner
    stroke(L, [(436, 632), (418, 626), (402, 640), (400, 664), (412, 684), (430, 690), (436, 686), (442, 690), (460, 684), (472, 664),
               (470, 640), (454, 626), (436, 632)], 3, INK, 1532)
    stroke(L, [(436, 632), (440, 614)], 3, INK, 1533)
    stroke(L, [(440, 620), (458, 610), (450, 626)], 3, INK, 1534)
    stroke(L, [(458, 662), (474, 652), (486, 656), (490, 646)], 4, INK, 1535)
    stroke(L, [(489, 641), (491, 643)], 4, INK, 1536)
    img.alpha_composite(L)
    return img


def n_detention(w, h):
    img = paper(w, h, (241, 237, 227), 1601, stains=0)
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    say(L, "DETENTION", 62, 96, 76, "bradley", (170, 18, 18, 255), 1602, maxw=390)
    stroke(L, [(60, 110), (448, 104)], 5, (170, 18, 18, 255), 1603)
    say(L, "this week, for being NICE:", 62, 148, 28, "scrawl", MARKER, 1604)
    rows = [("Gnash", "was polite to a visitor"), ("Snivel", "helped an old lady across the road (TWICE)"),
            ("Grizzle", "shared his lunch"), ("Pip", "said \"please\" AND \"thank you\""),
            ("Smudge", "handed homework in ON TIME"), ("Murk", "was caught petting a kitten"),
            ("Hex", "smiled. Genuinely.")]
    S = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    y = 196
    for i, (nm, why) in enumerate(rows):
        say(L, nm, 62, y, 32, "teacher", MARKER, 1610 + i)
        say(S, "- " + why, 92, y + 29, 24, "scrawl", MARKER, 1620 + i, maxw=392)
        y += 61
    say(L, "Room 13, after the last bell.", 62, y + 20, 26, "teacher", (170, 18, 18, 255), 1630)
    say(S, "No talking. No crying. No hugging.", 62, y + 56, 24, "scrawl", MARKER, 1631)
    img.alpha_composite(crayon(L, 1632))
    img.alpha_composite(S)
    return img


def n_lines(w, h):
    img = ruled(w, h, 1701, 96, 34, stains=0)
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    say(L, "Lines  -  Pip", 70, 76, 32, "kid", PENCIL, 1702)
    line = "I will not be nice."
    for i in range(15):
        y = 130 + i * 34 - 5
        wob = 1.0 + i * 0.07
        if i == 8:   # a slip, put right in red
            x1 = write(L, "I wil", 70, y, 26, "kid", PENCIL, 1710 + i, wobble=wob)
            write(L, " not be nice.", x1, y, 26, "kid", PENCIL, 1730 + i, wobble=wob)
            stroke(L, [(x1 - 5, y + 8), (x1 + 1, y - 2), (x1 + 7, y + 8)], 3, RED, 1750)
            write(L, "l", x1 - 2, y - 15, 22, "scrawl", RED, 1751)
        elif i == 14:
            x1 = write(L, line, 70, y, 26, "kid", PENCIL, 1710 + i, wobble=wob)
            x2 = write(L, " (sorry)", x1, y, 26, "kid", PENCIL, 1752, wobble=wob)
            stroke(L, [(x1 + 6, y - 8), (x2 + 2, y - 10)], 3, RED, 1753)
        else:
            write(L, line, 70, y, 26, "kid", PENCIL, 1710 + i, wobble=wob)
    say(L, "Don't apologise! Write it again.", 70, 660, 26, "scrawl", RED, 1754)
    img.alpha_composite(graphite(L, 1755))
    return img


def n_sums(w, h):
    img = ruled(w, h, 1801, 140, 66, stains=1)
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    say(L, "Name: Smudge", 70, 56, 28, "kid", PENCIL, 1802)
    say(L, "SUMS  -  homework", 70, 118, 34, "kid", PENCIL, 1803, maxw=270)
    probs = ["3 + 3 = 6", "60 + 6 = 66", "600 + 60 + 6 = 666", "2 + 2 = 5", "13 - 7 = 6", "6 x 111 = 666", "1 + 1 = 11"]
    R = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    for i, s in enumerate(probs):
        y = 140 + (i + 1) * 66 - 6
        if y > 600:
            break
        x = say(L, "%d)  %s" % (i + 1, s), 70, y, 32, "kid", PENCIL, 1810 + i)
        tick(R, x + 18, y - 4, 26, 1820 + i)
        if s == "2 + 2 = 5":
            say(R, "lying - lovely!", x + 56, y - 2, 22, "scrawl", RED, 1830, maxw=440 - x)
    # the mark: circled, top right
    stroke(R, circle_pts(426, 92, 62, 44, -100, 250, 28), 4, RED, 1840)
    say(R, "666", 384, 108, 44, "scrawl", RED, 1841)
    say(R, "WICKED!", 250, 640, 46, "scrawl", RED, 1842)
    say(R, "see me (for a gold star)", 230, 676, 20, "scrawl", RED, 1843)
    img.alpha_composite(graphite(L, 1850))
    img.alpha_composite(R)
    return img


def n_spelling(w, h):
    img = ruled(w, h, 1901, 140, 58, stains=0, holes=True)
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    R = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    say(L, "Spelling test  -  Pip", 70, 66, 32, "kid", PENCIL, 1902, maxw=250)
    words = ["brimstone", "pitchfork", "cauldron", "mayhem", "kindness", "sulfur", "smoulder"]
    for i, wd in enumerate(words):
        y = 140 + (i + 1) * 58 - 8
        x = say(L, "%d.  %s" % (i + 1, wd), 70, y, 34, "kid", PENCIL, 1910 + i)
        if wd == "kindness":
            cross(R, x + 16, y - 4, 26, 1920)
            say(R, "we don't use that word here!", 150, y + 25, 23, "scrawl", RED, 1921, maxw=320)
        else:
            tick(R, x + 16, y - 4, 26, 1930 + i)
    stroke(R, circle_pts(420, 84, 70, 44, -100, 250, 28), 4, RED, 1940)
    say(R, "666/7", 364, 100, 40, "scrawl", RED, 1941)
    say(R, "Fiendish!", 300, 676, 40, "scrawl", RED, 1942)
    img.alpha_composite(graphite(L, 1950))
    img.alpha_composite(R)
    return img


def n_essay(w, h):
    img = ruled(w, h, 2001, 150, 40, stains=1)
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    R = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    say(L, "What I Did On My Holidays", 70, 70, 34, "scrawl", INK, 2002)
    say(L, "by Murk", 300, 110, 24, "scrawl", INK, 2003)
    body = ["I went to the Lake of Fire with my",
            "nan. We toasted marshmallows, then",
            "we toasted a cloud. I tripped a",
            "cherub (by accident) (not by",
            "accident). It rained, so I set the",
            "rain on fire. Nan says I am her",
            "favourite little menace.",
            "Best holiday EVER.     THE END"]
    for i, r in enumerate(body):
        say(L, r, 70, 150 + (i + 1) * 40 - 6, 25, "scrawl", INK, 2010 + i, maxw=420)
    # the marking
    stroke(R, [(288, 312), (382, 310)], 3, RED, 2030)
    stroke(R, [(68, 352), (166, 350)], 3, RED, 2031)
    say(R, "Honesty?!  -10", 250, 504, 28, "scrawl", RED, 2032)
    stroke(R, [(300, 480), (250, 420), (180, 360)], 3, RED, 2037)
    stroke(R, [(176, 376), (180, 360), (196, 366)], 3, RED, 2038)
    stroke(R, circle_pts(104, 588, 40, 40, -100, 250, 24), 4, RED, 2033)
    say(R, "F", 88, 606, 54, "scrawl", RED, 2034)
    say(R, "= Fantastic!", 156, 600, 30, "scrawl", RED, 2035)
    say(R, "More arson next time.", 156, 640, 26, "scrawl", RED, 2036)
    img.alpha_composite(L)
    img.alpha_composite(R)
    return img


def n_trip(w, h):
    # a printed form from the office, filled in by hand
    img = paper(w, h, (248, 246, 240), 2101, stains=1)
    d = ImageDraw.Draw(img)
    ser = ImageFont.truetype(os.path.join(FONTS, "georgia.ttf"), 21)
    serb = ImageFont.truetype(os.path.join(FONTS, "georgiab.ttf"), 27)
    old = ImageFont.truetype(os.path.join(FONTS, "OLDENGL.TTF"), 44)
    ink = (36, 30, 30, 255)
    t = "Pandemonium Prep"
    d.text(((w - old.getlength(t)) / 2, 28), t, font=old, fill=(120, 18, 18, 255))
    t = "FIELD TRIP PERMISSION SLIP"
    d.text(((w - serb.getlength(t)) / 2, 92), t, font=serb, fill=ink)
    d.line([(40, 132), (w - 40, 132)], fill=ink, width=2)
    lines = ["Destination:  the Lake of Fire",
             "When:  Friday the 13th, all day",
             "Bring:  a packed lunch, sun cream",
             "            (SPF 666) and a spare tail",
             "Cost:  3 souls (non-refundable)",
             "Pupils who come back must be",
             "signed for at the gate."]
    for i, s in enumerate(lines):
        d.text((44, 150 + i * 34), s, font=ser, fill=ink)
    d.text((44, 420), "Pupil:", font=ser, fill=ink)
    d.line([(116, 442), (w - 44, 442)], fill=ink, width=1)
    d.text((44, 486), "Parent/guardian signature:", font=ser, fill=ink)
    d.line([(44, 548), (w - 44, 548)], fill=ink, width=1)
    for x in range(30, w - 30, 16):   # cut here
        d.line([(x, 600), (x + 8, 600)], fill=(90, 90, 90, 255), width=2)
    d.text((40, 614), "Return this half to Mrs. Cinderwick.", font=ImageFont.truetype(os.path.join(FONTS, "georgiai.ttf"), 18), fill=(90, 84, 80, 255))
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    say(L, "Snivel", 132, 438, 34, "kid", PENCIL, 2110)
    # a signature, rather wobbly
    write(L, "Mum", 90, 540, 46, "scrawl", INK, 2111, wobble=2.2, slant=-8)
    stroke(L, [(84, 548), (190, 544), (240, 552)], 3, INK, 2112, 3.0)
    say(L, "(forgeries welcome)", 250, 540, 22, "scrawl", RED, 2113)
    img.alpha_composite(L)
    return img


def n_passed(w, h):
    # a note passed under the desks: folded in four, pencil, a doodle
    img = paper(w, h, (244, 240, 228), 2201, stains=0, holes=False)
    a = np.asarray(img).astype(np.float32)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    crease = np.exp(-((xx - w * 0.5) / 3.0) ** 2) * 0.12 + np.exp(-((yy - h * 0.5) / 3.0) ** 2) * 0.1
    a[..., :3] *= (1.0 - crease)[..., None]
    img = Image.fromarray(a.clip(0, 255).astype(np.uint8))
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    say(L, "Do you like me?", 40, 74, 44, "kid", PENCIL, 2202)
    for i, (box, opt) in enumerate([(" ", "yes"), (" ", "no"), ("x", "go to Heck")]):
        y = 140 + i * 58
        stroke(L, [(52, y - 30), (84, y - 30), (84, y + 2), (52, y + 2), (52, y - 30)], 3, PENCIL, 2210 + i, 1.0)
        if box == "x":
            stroke(L, [(56, y - 26), (80, y - 2)], 4, PENCIL, 2220)
            stroke(L, [(80, y - 26), (56, y - 2)], 4, PENCIL, 2221)
        say(L, opt, 100, y, 36, "kid", PENCIL, 2230 + i)
    # a heart with horns
    cx, cy = 400, 200
    lobe_l = circle_pts(cx - 24, cy - 12, 25, 24, 160, 360, 12)
    lobe_r = circle_pts(cx + 24, cy - 12, 25, 24, 180, 380, 12)
    stroke(L, [(cx, cy + 52)] + lobe_l + lobe_r + [(cx, cy + 52)], 4, PENCIL, 2240)
    stroke(L, [(cx - 30, cy - 32), (cx - 46, cy - 66), (cx - 18, cy - 38)], 4, PENCIL, 2241)
    stroke(L, [(cx + 30, cy - 32), (cx + 46, cy - 66), (cx + 18, cy - 38)], 4, PENCIL, 2242)
    say(L, "- S.", 380, 318, 28, "kid", PENCIL, 2243)
    img.alpha_composite(graphite(L, 2250))
    return img


# The spine titles, in the order of demon_school_room.gd's SPINE_TITLES: [title, style, face]. Styles: gilt (gold
# leaf with a rule at each end), bone (bone-white lettering), label (a printed or hand-written paper label).
SPINES = [
    ["Hexes for Beginners", "gilt", "georgiab.ttf"],
    ["Advanced Lurking", "label", "georgia.ttf"],
    ["1001 Taunts", "bone", "BRADHITC.TTF"],
    ["Brimstone & You", "gilt", "CASTELAR.TTF"],
    ["The Imp's Almanac", "gilt", "OLDENGL.TTF"],
    ["Lying: A Primer", "label", "georgia.ttf"],
    ["Pranks   I", "gilt", "georgiab.ttf"],
    ["Pranks   II", "gilt", "georgiab.ttf"],
    ["Pranks   III", "gilt", "georgiab.ttf"],
    ["Fire Safety (ignore)", "label", "segoepr.ttf"],
    ["Possession Made Easy", "bone", "georgiab.ttf"],
    ["Curses & Cusses", "gilt", "BRADHITC.TTF"],
    ["Atlas of the Nine Rings", "gilt", "georgia.ttf"],
    ["Grudges: A History", "bone", "CASTELAR.TTF"],
    ["Snacks of the Underworld", "label", "georgia.ttf"],
    ["Halos: Why They Itch", "gilt", "georgiai.ttf"],
    ["Cackling Exercises", "bone", "georgiab.ttf"],
    ["Horn Care", "gilt", "OLDENGL.TTF"],
    ["How to Ruin a Picnic", "label", "segoepr.ttf"],
    ["REGISTER", "gilt", "CASTELAR.TTF"],
]
GILT = (226, 182, 84, 255)
BONE_INK = (232, 222, 196, 255)


def spine(title, style, face, seed):
    w, h = SPINE_W, SPINE_H
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(L)
    pad = 14
    room = w - pad * 2 - (44 if style == "gilt" else 24)
    if style == "label":
        lab = paper(w - 2 * pad - 20, h - 36, (236, 228, 204), seed, stains=0, holes=False)
        ld = ImageDraw.Draw(lab)
        ld.rectangle([3, 3, lab.size[0] - 4, lab.size[1] - 4], outline=(70, 50, 40, 255), width=2)
        L.alpha_composite(lab, (pad + 10, 18))
        room = lab.size[0] - 30
    ink = {"gilt": GILT, "bone": BONE_INK, "label": (30, 24, 24, 255)}[style]
    px = 64 if style != "label" else 54
    f = ImageFont.truetype(os.path.join(FONTS, face), px)
    while f.getlength(title) > room and px > 14:
        px -= 2
        f = ImageFont.truetype(os.path.join(FONTS, face), px)
    tw = f.getlength(title)
    asc, desc = f.getmetrics()
    T = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(T).text(((w - tw) / 2, (h - asc - desc * 0.4) / 2), title, font=f, fill=ink)
    if style == "gilt":   # a rule each end, and the gold rubbed thin in places
        for x in (pad + 4, w - pad - 10):
            ImageDraw.Draw(T).rectangle([x, 16, x + 5, h - 17], fill=GILT)
        a = np.asarray(T).astype(np.float32)
        wear = noise(w, h, 4, seed + 1, 2)
        a[..., 3] *= np.clip(0.35 + wear * 1.1, 0.0, 1.0)
        T = Image.fromarray(a.clip(0, 255).astype(np.uint8))
    L.alpha_composite(T)
    return L


# ---- two burning runes (Ted, Dec 14: "maybe a burning rune or two"), in the corner under the passed note. Not
# colours: R is the glyph's burning core, G its glow, B the scorch round it ("xs_rune" in demon_school_extras.gd).
# An invented script, all curls and hooks: nothing like a real alphabet's runes or any sign people already use
# (no straight-stick runes, no wheels, crosses, stars, crescents or three-way spirals).
RUNE_RECTS = [(1552, 1104, 224, 224), (1808, 1104, 224, 224)]


def _bez(p0, p1, p2, p3, n=24):
    out = []
    for i in range(n + 1):
        t = i / n
        a = (1 - t) ** 3
        b = 3 * (1 - t) ** 2 * t
        c = 3 * (1 - t) * t * t
        d = t ** 3
        out.append((a * p0[0] + b * p1[0] + c * p2[0] + d * p3[0], a * p0[1] + b * p1[1] + c * p2[1] + d * p3[1]))
    return out


def _spiral(cx, cy, r0, r1, a0, turns, n=40):
    return [(cx + math.cos(a0 + turns * math.tau * i / n) * (r0 + (r1 - r0) * i / n),
             cy + math.sin(a0 + turns * math.tau * i / n) * (r0 + (r1 - r0) * i / n)) for i in range(n + 1)]


def _rune_strokes(which):
    # in a 0..1 square, y down
    if which == 0:
        # the wall's: a ring broken at the top right; in it a wavy base with two tongues of flame rising off it (a tall
        # one leaning left, a short one curling right), a drop hanging under the base, and a nick in the ring
        ring = circle_pts(0.5, 0.5, 0.43, 0.43, -20, 290, 40)
        base = _bez((0.2, 0.62), (0.36, 0.54), (0.52, 0.72), (0.8, 0.6))
        tall = _bez((0.38, 0.6), (0.24, 0.44), (0.5, 0.32), (0.36, 0.14)) + _bez((0.36, 0.14), (0.3, 0.2), (0.3, 0.26), (0.34, 0.28))[1:]
        short = _bez((0.6, 0.64), (0.68, 0.5), (0.54, 0.44), (0.64, 0.34)) + _bez((0.64, 0.34), (0.72, 0.36), (0.72, 0.42), (0.68, 0.44))[1:]
        drop = _bez((0.5, 0.68), (0.42, 0.78), (0.46, 0.84), (0.5, 0.84)) + _bez((0.5, 0.84), (0.56, 0.84), (0.58, 0.78), (0.5, 0.68))[1:]
        nick = [(0.86, 0.66), (0.95, 0.72)]
        return [(ring, 0.034), (base, 0.04), (tall, 0.05), (short, 0.042), (drop, 0.026), (nick, 0.03)]
    # the floor's: a serpent of a stroke, its head a forked tongue at the top right and its tail a small closed loop,
    # two ticks across its body at odd angles, and a wavy dash off to one side
    snake = (_bez((0.3, 0.8), (0.78, 0.82), (0.16, 0.5), (0.5, 0.4)) + _bez((0.5, 0.4), (0.76, 0.32), (0.5, 0.2), (0.66, 0.16))[1:])
    fork_a = [(0.66, 0.16), (0.76, 0.1), (0.8, 0.12)]
    fork_b = [(0.66, 0.16), (0.78, 0.18), (0.81, 0.23)]
    loop = circle_pts(0.24, 0.8, 0.065, 0.055, 0, 360, 20)
    t1 = [(0.28, 0.6), (0.48, 0.7)]
    t2 = [(0.44, 0.47), (0.58, 0.55)]
    dash = _bez((0.7, 0.62), (0.76, 0.56), (0.8, 0.7), (0.88, 0.62))
    return [(snake, 0.05), (fork_a, 0.026), (fork_b, 0.026), (loop, 0.034), (t1, 0.032), (t2, 0.032), (dash, 0.03)]


def rune(which, size):
    ss = 4
    S = size * ss
    core = Image.new("L", (S, S), 0)
    d = ImageDraw.Draw(core)
    rng = random.Random(4100 + which)
    for pts, wid in _rune_strokes(which):
        P = [(x * S, y * S) for x, y in pts]
        w = wid * S
        for i in range(len(P) - 1):
            # a brushed stroke: a touch thicker in the middle of its run, thinner at its ends
            u = i / max(1, len(P) - 2)
            ww = w * (0.7 + 0.45 * math.sin(math.pi * u)) * (0.92 + 0.16 * rng.random())
            d.line([P[i], P[i + 1]], fill=255, width=int(ww))
            d.ellipse([P[i][0] - ww / 2, P[i][1] - ww / 2, P[i][0] + ww / 2, P[i][1] + ww / 2], fill=255)
        d.ellipse([P[-1][0] - w * 0.35, P[-1][1] - w * 0.35, P[-1][0] + w * 0.35, P[-1][1] + w * 0.35], fill=255)
    core = core.resize((size, size), Image.LANCZOS)
    c = np.asarray(core, np.float32) / 255.0
    # the core is hottest down the middle of each stroke
    inner = np.asarray(core.filter(ImageFilter.GaussianBlur(size * 0.008)), np.float32) / 255.0
    r = np.clip(c * (0.55 + 0.45 * inner), 0, 1)
    g = np.asarray(core.filter(ImageFilter.GaussianBlur(size * 0.035)), np.float32) / 255.0
    g = np.clip(g / max(g.max(), 1e-3) * 1.2, 0, 1)
    sc = np.asarray(core.filter(ImageFilter.GaussianBlur(size * 0.07)), np.float32) / 255.0
    sc = sc / max(sc.max(), 1e-3)
    ragged = noise(size, size, 10, 4200 + which, 3)
    b = np.clip((sc * 1.6 + (ragged - 0.5) * 0.55 - 0.12) * 1.5, 0, 1)
    b = np.maximum(b, g * 0.8)
    a = np.maximum(np.maximum(r, g), b)
    rgba = np.stack([r, g, b, a], -1) * 255.0
    return Image.fromarray(rgba.clip(0, 255).astype(np.uint8), "RGBA")


def notes():
    img = Image.new("RGBA", (NOTES, NOTES), (0, 0, 0, 0))
    makers = {"lesson": n_lesson, "detention": n_detention, "lines": n_lines, "sums": n_sums, "spelling": n_spelling,
              "essay": n_essay, "trip": n_trip, "passed": n_passed}
    for name, (x, y, w, h) in NOTE_RECTS.items():
        img.alpha_composite(makers[name](w, h), (x, y))
    for i, (title, style, face) in enumerate(SPINES):
        img.alpha_composite(spine(title, style, face, 2300 + i), ((i % 4) * SPINE_W, SPINE_Y + (i // 4) * SPINE_H))
    for i, (x, y, w, h) in enumerate(RUNE_RECTS):
        img.paste(rune(i, w), (x, y))
    img.save(os.path.join(OUT, "notes.png"))


if __name__ == "__main__":
    import sys
    os.makedirs(OUT, exist_ok=True)
    only = [a.split("=", 1)[1] for a in sys.argv[1:] if a.startswith("--only=")]
    if not only or "boards" in only:
        board("board_down.png", 2048, 512, 21, down_board)
        board("board_up.png", 2048, 512, 22, up_board)
    if not only or "atlas" in only:
        atlas()
    if not only or "sign" in only:
        sign()
    if not only or "notes" in only:
        notes()
    print("demon school textures written to", os.path.abspath(OUT))
