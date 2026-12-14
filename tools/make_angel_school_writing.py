# Bakes the angel school's legible writing (Ted, Dec 14: "legible writing on the notes on the teacher's desk... the
# kids' work on the kids' desks... beautiful, all legible, one or two almost like calligraphy"; "the printing on the
# spines of the books... is way too uniform. Some of it should be pretty"). Pictures of text, drawn with fonts that
# come with Windows (only the pictures ship, never a font):
#   assets/textures/angel_school/papers.png  the pupils' open exercise books (a page each), the teacher's marking and
#                                             lesson notes, a sticky note: paper, ruling and ink in full colour
#   assets/textures/angel_school/spines.png  every book title and volume number, white on clear (the shader colours
#                                             them gilt or ink)
#   scripts/angel_school_lettering.gd        GENERATED: where each one lies in its picture (angel_school_inside.gd
#                                             reads it). All the words are invented here; nothing is a real book.
# Run: py tools/make_angel_school_writing.py   (then let Godot import the two pictures)
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_TEX = os.path.join(ROOT, "assets", "textures", "angel_school")
OUT_GD = os.path.join(ROOT, "scripts", "angel_school_lettering.gd")
FONTS = "C:/Windows/Fonts/"

F = {
    "print": "segoepr.ttf", "print_b": "segoeprb.ttf", "script": "segoesc.ttf", "script_b": "segoescb.ttf",
    "inkfree": "Inkfree.ttf", "bradley": "BRADHITC.TTF", "kristen": "ITCKRIST.TTF", "lhand": "LHANDW.TTF",
    "callig": "LCALLIG.TTF", "corsiva": "MTCORSVA.TTF", "edwardian": "ITCEDSCR.TTF", "palace": "PALSCRI.TTF",
    "oldeng": "OLDENGL.TTF", "felix": "FELIXTI.TTF", "castellar": "CASTELAR.TTF", "harrington": "HARNGTON.TTF",
    "perpetua_t": "PERTIBD.TTF", "centaur": "CENTAUR.TTF", "bodoni": "BOD_R.TTF", "bodoni_b": "BOD_B.TTF",
    "baskerville": "BASKVILL.TTF", "garamond_i": "GARAIT.TTF", "scriptmt": "SCRIPTBL.TTF", "georgia_i": "georgiai.ttf",
    "tempus": "TEMPSITC.TTF", "bell": "BELL.TTF",
}
_cache = {}


def font(key, px):
    k = (key, int(px))
    if k not in _cache:
        _cache[k] = ImageFont.truetype(FONTS + F[key], int(px))
    return _cache[k]


# ------------------------------------------------------------------ the spines
# As angel_school_inside.gd's SHELF_SETS: a list a shelf (bottom first), a set a [font, titles] (one title for the whole
# set is every volume's, numbered; a set is listed last volume first, so it reads 1, 2, 3 from the left). A set whose
# number goes in a band at the foot (lettering style 3) has [font, title, number font].
SHELF = [
    [["felix", ["ENCYCLOPAEDIA\nANGELICA"], "bodoni_b"], ["callig", ["Wings Through\nthe Ages  III", "Wings Through\nthe Ages  II", "Wings Through\nthe Ages  I"]],
     ["mixed", [("corsiva", "Feather Care"), ("castellar", "STARS &\nTHEIR NAMES"), ("harrington", "Rainbow\nScience"), ("print_b", "Cloud Shapes")]]],
    [["mixed", [("palace", "Halo Care\n& Polish"), ("edwardian", "Harps for\nLittle Hands")]], ["oldeng", ["Hymns"]],
     ["kristen", ["Gentle Giants", "The Brave Lamb", "Little Lights", "Kind Words", "Good Deeds", "Sunbeams"]], ["bradley", ["Flying Lessons"], "print_b"]],
    [["scriptmt", ["Songs"]], ["centaur", ["Seasons", "Weather", "Telling Time", "Colours", "Shapes", "Sums", "Reading", "Spelling"]],
     ["perpetua_t", ["ATLAS"]]],
]
COUNTS = [[12, 3, 4], [2, 8, 6, 7], [10, 8, 6]]   # (must match SHELF_SETS)
ROMAN = ["", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII"]
DESK = [("kristen", "My First Reader"), ("print_b", "Sums & Numbers"), ("inkfree", "Spelling Words"), ("bradley", "Wing Drills"),
        ("callig", "Harp Studies")]
PILE = [("baskerville", "Lesson Plans"), ("bodoni_b", "Class Register"), ("garamond_i", "Marking Guide")]
SPINE_PX = 52   # (the type size the titles are drawn at: about 2.5 texels to a screen pixel at a metre)


def spine_jobs():
    """[(font, text)] for every distinct title, plus the layout as nested lists of keys."""
    jobs = []
    shelf_keys = []
    for si, sets in enumerate(SHELF):
        sk = []
        for j, s in enumerate(sets):
            n = COUNTS[si][j]
            vols = []
            for i in range(n):
                vol = n - i
                num = None
                if s[0] == "mixed":
                    fk, txt = s[1][i]
                elif len(s[1]) == n:
                    fk, txt = s[0], s[1][i]
                elif len(s) > 2:   # (style 3: the title, its number in the band)
                    fk, txt = s[0], s[1][0]
                    num = (s[2], str(vol))
                else:
                    fk = s[0]
                    txt = "%s  %s" % (s[1][0], ROMAN[vol] if fk in ("perpetua_t", "felix", "castellar") else str(vol))
                jobs.append((fk, txt))
                if num:
                    jobs.append(num)
                vols.append([(fk, txt), num])
            sk.append(vols)
        shelf_keys.append(sk)
    jobs += DESK + PILE
    return jobs, shelf_keys


def bake_spines():
    jobs, shelf_keys = spine_jobs()
    uniq = []
    for j in jobs:
        if j not in uniq:
            uniq.append(j)
    W, H = 2048, 800
    img = Image.new("RGBA", (W, H), (255, 255, 255, 0))
    d = ImageDraw.Draw(img)
    rects = {}
    x, y, row_h = 4, 4, 0
    for fk, txt in uniq:
        f = font(fk, SPINE_PX * {"castellar": 0.8, "felix": 0.85, "perpetua_t": 0.8, "palace": 1.4, "edwardian": 1.35}.get(fk, 1.0))
        l, t, r, b = d.multiline_textbbox((0, 0), txt, font=f, align="center", spacing=2)
        w, h = r - l + 8, b - t + 8
        if x + w > W - 4:
            x, y = 4, y + row_h + 6
            row_h = 0
        if y + h > H - 4:
            raise SystemExit("spines.png is full")
        d.multiline_text((x + 4 - l, y + 4 - t), txt, font=f, fill=(255, 255, 255, 255), align="center", spacing=2)
        rects[(fk, txt)] = (x, y, w, h)
        x += w + 6
        row_h = max(row_h, h)
    img.save(os.path.join(OUT_TEX, "spines.png"))
    print("spines.png: %d titles, %d px used" % (len(uniq), y + row_h))

    def r(k):
        return None if k is None else rects[k]
    shelf = [[[[r(v[0]), r(v[1])] for v in vols] for vols in sk] for sk in shelf_keys]
    return {"SHELF": shelf, "DESK": [r(k) for k in DESK], "PILE": [r(k) for k in PILE], "SPINES_SIZE": (W, H)}


# ------------------------------------------------------------------ the papers
PAGE_MM = (200, 285)        # an exercise book's page (as _exercise draws it)
PAGE_PX = (476, 678)
SHEET_MM = (240, 320)       # a sheet of the teacher's marking
SHEET_PX = (480, 640)
NOTE_MM = (76, 76)
NOTE_PX = (136, 136)
PAPER = (250, 250, 243)
BLUE_INK = (28, 46, 120)
BLACK_INK = (34, 34, 48)
PENCIL = (92, 92, 100)
RED = (205, 40, 40)
GREEN = (40, 120, 70)
RULE = (150, 182, 228)
MARGIN = (226, 120, 130)


class Sheet:
    def __init__(self, img, ox, oy, px, mm):
        self.d = ImageDraw.Draw(img)
        self.ox, self.oy = ox, oy
        self.k = px[0] / mm[0]   # pixels to a millimetre
        self.px = px
        self.big = 1.0   # (every size written is this much bigger: an exercise page fits its widest line)

    def p(self, x, y):
        return (self.ox + x * self.k, self.oy + y * self.k)

    def text(self, x, y, s, fk, mm, col, anchor="ls"):
        """s written with its baseline at y mm (anchor 'ls' left, 'ms' centred)."""
        self.d.text(self.p(x, y), s, font=font(fk, mm * self.big * self.k), fill=col, anchor=anchor)

    def width(self, s, fk, mm):
        return self.d.textlength(s, font=font(fk, mm * self.k)) / self.k

    def rule(self, top, pitch, n, x0=0.0, x1=None, margin=None):
        x1 = self.px[0] / self.k if x1 is None else x1
        for i in range(n):
            y = top + i * pitch
            self.d.line([self.p(x0, y), self.p(x1, y)], fill=RULE, width=max(1, int(self.k * 0.35)))
        if margin is not None:
            self.d.line([self.p(margin, 0), self.p(margin, self.px[1] / self.k)], fill=MARGIN, width=max(1, int(self.k * 0.4)))

    def fill(self, col):
        self.d.rectangle([self.ox, self.oy, self.ox + self.px[0] - 1, self.oy + self.px[1] - 1], fill=col)

    def star(self, cx, cy, r, col=(240, 190, 40), edge=(200, 130, 20)):
        import math
        pts = []
        for i in range(10):
            a = -math.pi / 2 + i * math.pi / 5
            rr = r if i % 2 == 0 else r * 0.45
            pts.append(self.p(cx + math.cos(a) * rr, cy + math.sin(a) * rr))
        self.d.polygon(pts, fill=col, outline=edge)

    def tick(self, x, y, s=4.0, col=RED):
        w = max(2, int(self.k * 0.7))
        self.d.line([self.p(x, y - s * 0.35), self.p(x + s * 0.35, y), self.p(x + s, y - s)], fill=col, width=w, joint="curve")

    def ring(self, cx, cy, rx, ry, col=RED):
        a, b = self.p(cx - rx, cy - ry), self.p(cx + rx, cy + ry)
        self.d.ellipse([a, b], outline=col, width=max(2, int(self.k * 0.6)))


def exercise_page(s, side, lines, fk, mm, ink, top=34.0, pitch=16.0, n=16, title=None, extra=None):
    """A ruled page: the margin by the outer edge on the left page, by the gutter on the right; `lines` written on the
    rules from the second, `title` on the first."""
    s.fill(PAPER)
    margin = 22.0
    s.rule(top, pitch, n, 0.0, None, margin)
    x = margin + 4.0
    widest = max([s.width(ln, fk, mm) for ln in lines if ln] + ([s.width(title[3], title[0], title[1])] if title else []))
    s.big = min(1.65, (PAGE_MM[0] - 8.0 - x) / widest)
    row = 0
    if title:
        tf, tmm, tcol, txt = title
        s.text(x, top - 2.0, txt, tf, tmm, tcol)
        row = 1
    for ln in lines:
        if ln is None:
            row += 1
            continue
        s.text(x, top + row * pitch - 2.0, ln, fk, mm, ink)
        row += 1
    if extra:
        extra(s, x, top, pitch)


def bake_papers():
    W, H = 2048, 2048
    img = Image.new("RGB", (W, H), PAPER)
    rects = {}

    def page(name, col, row):
        x, y = col * PAGE_PX[0], row * PAGE_PX[1]
        rects[name] = (x, y, PAGE_PX[0], PAGE_PX[1])
        return Sheet(img, x, y, PAGE_PX, PAGE_MM)

    # 0: downstairs, sums (Segoe Print, pencil), the teacher's ticks and a star
    def sums_marks(s, x, top, pitch):
        for i in range(6):
            s.tick(118.0, top + (i + 1) * pitch - 4.0, 5.0)
        s.star(160.0, top + 10 * pitch, 11.0)
        s.text(126.0, top + 12 * pitch - 2.0, "Super!", "script", 6.5, RED)
    exercise_page(page("sums_l", 0, 0), 0, ["3 + 4 = 7", "8 - 5 = 3", "6 + 6 = 12", "10 - 7 = 3", "4 x 2 = 8", "9 + 9 = 18"],
                  "print", 6.0, PENCIL, title=("print_b", 7.0, BLUE_INK, "Sums - Monday"), extra=sums_marks)

    def wp_marks(s, x, top, pitch):
        s.tick(150.0, top + 3 * pitch - 4.0, 5.0)
        s.tick(150.0, top + 6 * pitch - 4.0, 5.0)
        s.text(x + 6.0, top + 9 * pitch - 2.0, "Well done, Ezra!", "script", 6.5, RED)
        s.star(150.0, top + 9 * pitch - 4.0, 6.0)
    exercise_page(page("sums_r", 1, 0), 1, ["1. Five clouds and three", "    more clouds. How many?", "    8 clouds", "2. Twelve harp strings,", "    four snap. How many left?",
                  "    8 strings"], "print", 6.0, PENCIL, title=("print_b", 7.0, BLUE_INK, "Word Problems"), extra=wp_marks)

    # 1: downstairs, spelling (Ink Free, blue)
    def spell_marks(s, x, top, pitch):
        for i in range(8):
            s.tick(100.0, top + (i + 1) * pitch - 4.0, 4.5)
        s.text(110.0, top + 10 * pitch - 2.0, "8/8", "script_b", 8.0, RED)
        s.star(150.0, top + 10 * pitch - 3.0, 7.0)
    exercise_page(page("spell_l", 2, 0), 0, ["kindness", "gentle", "feather", "thunder", "promise", "whisper", "heaven", "rainbow"],
                  "inkfree", 7.0, BLUE_INK, title=("inkfree", 8.0, BLUE_INK, "Spelling - Week 6"), extra=spell_marks)
    exercise_page(page("spell_r", 3, 0), 1, ["My feather is soft and white.", None, "The thunder was loud", "but I was brave.", None, "I promise to share", "my crayons."],
                  "inkfree", 6.5, BLUE_INK, title=("inkfree", 8.0, BLUE_INK, "Sentences"))

    # 2: downstairs, "What I want to be when I grow up" (Bradley Hand, blue-black)
    exercise_page(page("grow_l", 0, 1), 0, ["When I grow up I want to", "be a guardian angel. I", "would watch over a little",
                  "girl who is scared of the", "dark, and leave a night", "light on for her.", None, "I would also help lost", "kittens find their way home."],
                  "bradley", 6.2, BLACK_INK, title=("bradley", 7.4, BLUE_INK, "When I Grow Up"))

    def grow_marks(s, x, top, pitch):
        s.big = 1.0
        y = top + 8 * pitch - 3.0
        w = s.width("What a kind dream!", "script", 9.0)
        s.ring(x + 8.0 + w * 0.5, y - 2.5, w * 0.5 + 6.0, 7.5)
        s.text(x + 8.0, y, "What a kind dream!", "script", 9.0, RED)
        s.text(x + 40.0, top + 10 * pitch - 2.0, "10/10", "script_b", 10.0, RED)
        s.star(x + 95.0, top + 10 * pitch - 6.0, 9.0)
    exercise_page(page("grow_r", 1, 1), 1, ["Guardian angels have to", "be patient and kind, so", "I am practising every day.", None,
                  "My teacher says my halo", "is very shiny.", None, "by Lumi, age 8"], "bradley", 6.2, BLACK_INK, extra=grow_marks)

    # 3: upstairs, penmanship: copperplate and a calligraphic hand (Ted: "one or two almost like calligraphy")
    p = page("pen_l", 2, 1)
    p.fill(PAPER)
    p.rule(36.0, 13.0, 19, 0.0, None, 22.0)
    p.text(100.0, 30.0, "Penmanship", "edwardian", 17.0, BLUE_INK, "ms")
    for i in range(3):
        p.text(28.0, 36.0 + (i * 2 + 2) * 13.0 - 2.5, "Blessed are the kind", "edwardian", 15.0, BLUE_INK)
    p.text(28.0, 36.0 + 8 * 13.0 - 2.5, "Aa Bb Cc Dd Ee Ff Gg", "edwardian", 15.0, BLUE_INK)
    p.text(28.0, 36.0 + 10 * 13.0 - 2.5, "Hh Ii Jj Kk Ll Mm Nn", "edwardian", 15.0, BLUE_INK)
    p.text(28.0, 36.0 + 12 * 13.0 - 2.5, "Oo Pp Qq Rr Ss Tt", "edwardian", 15.0, BLUE_INK)
    p = page("pen_r", 3, 1)
    p.fill(PAPER)
    p.rule(36.0, 13.0, 19, 0.0, None, 22.0)
    p.text(28.0, 36.0 + 2 * 13.0 - 2.5, "Let your light shine", "callig", 9.6, (20, 60, 110))
    p.text(28.0, 36.0 + 4 * 13.0 - 2.5, "Let your light shine", "callig", 9.6, (20, 60, 110))
    p.text(28.0, 36.0 + 7 * 13.0 - 2.5, "Grace  Hope  Joy", "palace", 21.0, (120, 40, 90))
    p.text(28.0, 36.0 + 10 * 13.0 - 2.5, "Peace on earth,", "callig", 9.6, (20, 60, 110))
    p.text(28.0, 36.0 + 11 * 13.0 - 2.5, "goodwill to all", "callig", 9.6, (20, 60, 110))
    p.text(104.0, 36.0 + 14 * 13.0 - 2.5, "Beautiful!", "script", 9.0, RED)
    p.star(170.0, 36.0 + 14 * 13.0 - 4.0, 7.0)

    # 4: upstairs, flying lessons and harp practice (Kristen, then Segoe Print)
    exercise_page(page("fly_l", 0, 2), 0, ["1. Stretch your wings first.", "2. Flap, flap, glide.", "3. Look where you want", "    to land.", "4. Never fly over the harp!",
                  "5. Land feet first.", None, "Today I flew all the way", "round the room twice!"], "kristen", 5.6, BLUE_INK,
                  title=("kristen", 7.0, (60, 110, 60), "Flying Lessons"))

    def harp(s, x, top, pitch):
        y0 = top + 2 * pitch - 6.0
        for i in range(5):   # a staff of five lines, notes drawn on it in pencil
            yy = y0 + i * 2.2
            s.d.line([s.p(x, yy), s.p(185.0, yy)], fill=PENCIL, width=1)
        s.d.line([s.p(x, y0), s.p(x, y0 + 8.8)], fill=PENCIL, width=2)
        import math
        for i, st in enumerate([8, 7, 6, 5, 4, 5, 6, 7, 8, 6]):
            cx = x + 14.0 + i * 15.0
            cy = y0 + st * 1.1 - 1.1
            a, b = s.p(cx - 2.0, cy - 1.5), s.p(cx + 2.0, cy + 1.5)
            s.d.ellipse([a, b], fill=BLACK_INK)
            s.d.line([s.p(cx + 1.8, cy), s.p(cx + 1.8, cy - 8.0)], fill=BLACK_INK, width=2)
    exercise_page(page("fly_r", 1, 2), 1, [None, None, None, "Scales in C, up and down.", "Practised 20 minutes.", None, "Next: \"Morning Clouds\""],
                  "print", 5.8, BLUE_INK, title=("print_b", 7.0, (120, 60, 140), "Harp Practice"), extra=harp)

    # the teacher's desk: a pupil's sheet on top of the marking (ticked, a ring round it, "Lovely!"), and her own lesson
    # notes beside it, half written, in a calligraphic hand
    x0 = 2 * PAGE_PX[0]
    y0 = 2 * PAGE_PX[1]
    rects["mark_top"] = (x0, y0, SHEET_PX[0], SHEET_PX[1])
    s = Sheet(img, x0, y0, SHEET_PX, SHEET_MM)
    s.fill((252, 252, 248))
    s.rule(62.0, 16.0, 16, 12.0, 228.0)
    s.text(16.0, 24.0, "Name: Pip", "print", 9.0, BLUE_INK)
    s.text(150.0, 24.0, "Tuesday", "print", 9.0, BLUE_INK)
    s.text(120.0, 46.0, "Three Kind Things", "print_b", 12.0, BLUE_INK, "ms")
    for i, ln in enumerate(["1. I helped Nori tie her", "    sandals.", "2. I gave my best feather", "    to the new boy.", "3. I said sorry to a cloud", "    I bumped into."]):
        s.text(18.0, 62.0 + (i + 1) * 16.0 - 3.0, ln, "print", 10.5, BLUE_INK)
    for i in (1, 3, 5):
        s.tick(205.0, 62.0 + (i + 1) * 16.0 - 5.0, 7.0)
    s.ring(165.0, 62.0 + 9 * 16.0 - 7.0, 32.0, 11.0)
    s.text(165.0, 62.0 + 9 * 16.0 - 2.5, "Lovely!", "script_b", 11.0, RED, "ms")
    rects["notes"] = (x0 + SHEET_PX[0], y0, SHEET_PX[0], SHEET_PX[1])
    s = Sheet(img, x0 + SHEET_PX[0], y0, SHEET_PX, SHEET_MM)
    s.fill((253, 251, 244))
    s.text(120.0, 32.0, "Lesson Notes", "callig", 12.0, (22, 40, 96), "ms")
    s.text(120.0, 45.0, "Thursday", "corsiva", 10.0, (22, 40, 96), "ms")
    s.d.line([s.p(70.0, 50.0), s.p(170.0, 50.0)], fill=(190, 150, 60), width=2)
    for i, ln in enumerate(["Reading: The Little Cloud, ch. 3", "Sums: carrying tens", "     (count on the harp strings!)",
                            "Flight: gentle landings,", "     outside if fine", "Remember: choir at two o'clock"]):
        s.text(18.0, 72.0 + i * 16.0, ln, "callig", 9.4, (22, 40, 96))
    # a sticky note, by the coffee
    rects["sticky"] = (x0 + 2 * SHEET_PX[0], y0, NOTE_PX[0], NOTE_PX[1])
    s = Sheet(img, x0 + 2 * SHEET_PX[0], y0, NOTE_PX, NOTE_MM)
    s.fill((255, 238, 140))
    s.text(38.0, 20.0, "Polish the", "print", 8.4, (40, 40, 90), "ms")
    s.text(38.0, 32.0, "halo trophy", "print", 8.4, (40, 40, 90), "ms")
    s.text(38.0, 44.0, "before Friday!", "print", 8.4, (40, 40, 90), "ms")
    s.star(38.0, 58.0, 7.0, (230, 120, 160), (190, 70, 110))
    img.save(os.path.join(OUT_TEX, "papers.png"))
    print("papers.png: %d sheets" % len(rects))
    return rects


def gd(v):
    if v is None:
        return "null"
    if isinstance(v, tuple) and len(v) == 4:
        return "Rect2i(%d, %d, %d, %d)" % v
    if isinstance(v, (list, tuple)):
        return "[" + ", ".join(gd(e) for e in v) + "]"
    return repr(v)


def main():
    sp = bake_spines()
    pa = bake_papers()
    lines = ["# GENERATED by tools/make_angel_school_writing.py: where each title and sheet lies in its picture (pixels).",
             "# Do not edit by hand: change the script and run it again.", "extends RefCounted", "",
             "const SPINES_SIZE := Vector2i(%d, %d)" % sp["SPINES_SIZE"],
             "const PAPERS_SIZE := Vector2i(2048, 2048)",
             "# SHELF[shelf][set][book] = [title, number (style 3's band) or null], each set listed last volume first",
             "const SHELF := " + gd(sp["SHELF"]),
             "const DESK := " + gd(sp["DESK"]),
             "const PILE := " + gd(sp["PILE"]),
             "const PAPERS := {"]
    for k, v in pa.items():
        lines.append('\t"%s": %s,' % (k, gd(v)))
    lines.append("}")
    with open(OUT_GD, "w", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    print("wrote", OUT_GD)


if __name__ == "__main__":
    main()
