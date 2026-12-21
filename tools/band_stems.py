"""The band's bagpipes, lute and harpsichord, PERFORMED note by note from real recordings (Ted chose these, Dec 21: "All A").

The game ships the finished stems (assets/band/<song>_<instrument>.ogg, one per song: 32 s, looping). Run this after
changing one of their parts, a song's chords or its tempo (test_band.gd fails until it is done):

  1. godot --headless --path . -s res://tools/band_parts.gd -- C:/work            -> C:/work/band_parts.json
  2. python tools/band_stems.py C:/work/band_parts.json C:/recordings C:/work      -> the stems as .wav, to measure and hear
  3. the same with  --ship  at the end                                             -> also assets/band/*.ogg and tests/band_stems.json
  4. godot --headless --path . --import, then tests/test_band.gd

Needs numpy and scipy. --ship also needs libsndfile (1.0.18 or later with Vorbis; found by itself, or --sndfile=<path>).
The same parts and recordings give the same .wav files to the last bit.

C:/recordings holds the originals, untouched (too big for the repository; all CC0, links in assets/band/README.txt):
  guitar/<unpacked>/samples/*.wav     FreePats "Spanish classical guitar" 2019-06-18, SFZ + WAV
  bagpipe/<unpacked>/samples/*.wav    FreePats "Bagpipe" 2026-08-06, SFZ + WAV
  harpsichord/*.wav                   VCSL "Harpsichord, French": the folders Normal and Releases together, # written as s
On Ted's PC they are in E:/PersonalProjects/v015_previews/band_dec21/src.
"""
import ctypes, ctypes.util, glob, json, os, re, sys, wave
import numpy as np
from scipy import signal as S
from scipy.ndimage import maximum_filter1d

SR = 44100
LEN = 32 * SR
INSTS = ['bagpipes', 'lute', 'harpsichord']
SCALE = {'waltz': (2, [0, 2, 3, 5, 7, 8, 11]), 'march': (7, [0, 2, 3, 5, 7, 8, 11]), 'swing': (9, [0, 2, 3, 5, 7, 8, 11]),
         'polka': (0, [0, 2, 4, 5, 7, 9, 11])}                      # each song's key and scale, for the ornaments
LOUD = {'bagpipes': -20.5, 'lute': -20.5, 'harpsichord': -21.}      # as band_music.gd's LOUD
TOP = .62                                                           # no pluck's peak goes over this
QUALITY = .9                                                        # Vorbis: its noise stays under what the music hides


# ---------------------------------------------------------------- measuring

def rd(p):
    w = wave.open(p)
    n, b, r, k = w.getparams()[:4]
    d = np.frombuffer(w.readframes(k), np.uint8)
    if b == 3:
        a = d.reshape(-1, 3).astype(np.int32)
        x = ((a[:, 0] | (a[:, 1] << 8) | (a[:, 2] << 16)) << 8 >> 8) / 8388608.
    else:
        x = np.frombuffer(d.tobytes(), '<i2') / 32768.
    return x.reshape(-1, n).astype(float), r


def kw(x, r):               # the ear's own curve (K-weighting, BS.1770) at any rate
    f0, G, Q = 1681.974450955533, 3.999843853973347, 0.7071752369554196
    K = np.tan(np.pi * f0 / r)
    Vh = 10 ** (G / 20)
    Vb = Vh ** 0.4996667741545416
    a0 = 1 + K / Q + K * K
    y = S.lfilter([(Vh + Vb * K / Q + K * K) / a0, 2 * (K * K - Vh) / a0, (Vh - Vb * K / Q + K * K) / a0], [1, 2 * (K * K - 1) / a0, (1 - K / Q + K * K) / a0], x)
    f0, Q = 38.13547087602444, 0.5003270373238773
    K = np.tan(np.pi * f0 / r)
    a0 = 1 + K / Q + K * K
    return S.lfilter([1, -2, 1], [1, 2 * (K * K - 1) / a0, (1 - K / Q + K * K) / a0], y)


def lufs(x, r):
    y = kw(x, r)
    n = int(.4 * r)
    h = n // 4
    c = np.cumsum(np.r_[0, y * y])
    i = np.arange(0, len(y) - n, h)
    p = (c[i + n] - c[i]) / n
    L = lambda q: -0.691 + 10 * np.log10(q + 1e-12)
    g = p[L(p) > -70]
    if len(g) == 0:
        return -99
    g = g[L(g) > L(g.mean()) - 10]
    return L(g.mean())


def f0(x, r, guess):        # how far (cents) a note is from the pitch it should have, by its first harmonics
    n = min(len(x), int(1.2 * r))
    N = 2 ** 19
    s = abs(np.fft.rfft(x[:n] * np.hanning(n), N))
    best = (0, 0)
    for c in np.arange(-150, 150, 1.):
        f = guess * 2 ** (c / 1200)
        e = 0
        for h in range(1, 9):
            if f * h < r / 2.2:
                e += np.log(s[int(round(f * h * N / r)) - 1:int(round(f * h * N / r)) + 2].max() + 1e-6)
        if best == (0, 0) or e > best[0]:
            best = (e, c)
    return best[1]


NAMES = {'C': 0, 'C#': 1, 'D': 2, 'D#': 3, 'E': 4, 'F': 5, 'F#': 6, 'G': 7, 'G#': 8, 'A': 9, 'A#': 10, 'B': 11}


def midi(s, off=1):
    return NAMES[s[:-1]] + 12 * (int(s[-1]) + off)


def hz(m):
    return 440 * 2 ** ((m - 69) / 12)


# ---------------------------------------------------------------- the recordings, as notes

def up4(x):
    return S.resample(np.r_[np.zeros(64), x, np.zeros(64)], 4 * (len(x) + 128))


def read(x4, pos):          # samples at fractional places (4x oversampled, cubic)
    p = (pos + 64) * 4
    k = np.floor(p).astype(int)
    f = p - k
    ok = (k > 0) & (k < len(x4) - 3)
    k = np.where(ok, k, 1)
    a, b, c, d = x4[k - 1], x4[k], x4[k + 1], x4[k + 2]
    return (b + .5 * f * (c - a + f * (2 * a - 5 * b + 4 * c - d + f * (3 * (b - c) + d - a)))) * ok


BANDS = np.array([90, 180, 360, 720, 1440, 2880, 5760, 11520.])


def prof(y, r):             # level in octaves of the attack and first half second, dB
    n = min(len(y), int(.6 * r))
    s = abs(np.fft.rfft(y[:n] * np.r_[np.ones(n // 2), np.hanning(2 * (n - n // 2))[n - n // 2:]], 2 ** 16)) ** 2
    f = np.fft.rfftfreq(2 ** 16, 1 / r)
    return np.array([10 * np.log10(s[(f > b / 1.414) & (f < b * 1.414)].sum() + 1e-9) for b in BANDS])


def minphase(gdb, r, n=4096):   # the gentlest filter with these gains at BANDS
    f = np.fft.rfftfreq(n, 1 / r)
    m = np.interp(np.log2(f + 1), np.log2(BANDS), gdb) * np.log(10) / 20
    c = np.fft.irfft(m)
    w = np.zeros(n)
    w[0] = 1
    w[1:n // 2] = 2
    w[n // 2] = 1
    return np.fft.irfft(np.exp(np.fft.rfft(c * w)))[:n // 2]


def curve(y, db, r):        # {hz: dB} as a smooth curve
    k = sorted(db)
    return S.fftconvolve(y, minphase(np.interp(np.log2(BANDS), np.log2(k), [db[q] for q in k]), r))[:len(y)]


def klev(y, r, s):
    return 20 * np.log10(np.sqrt((kw(y, r)[:int(s * r)] ** 2).mean()) + 1e-9)


class Bank:
    def __init__(b):
        b.t = {}            # midi -> [take]

    def add(b, m, y, r, cents):
        b.t.setdefault(m, []).append(dict(y=y, r=r, c=cents))

    def match(b, secs, colour=.7, level=.85, ref=-20.):     # each note's colour drawn towards its neighbours'
        ms = sorted(b.t)
        P = {m: prof(b.t[m][0]['y'], b.t[m][0]['r']) for m in ms}
        L = {m: klev(b.t[m][0]['y'], b.t[m][0]['r'], secs) for m in ms}
        P = {m: P[m] - L[m] for m in ms}
        lv = np.polyfit(ms, [L[m] for m in ms], 1)
        for m in ms:
            w = np.array([np.exp(-((q - m) / 4.) ** 2 / 2) for q in ms])
            t = (np.array([P[q] for q in ms]) * w[:, None]).sum(0) / w.sum()
            g = np.clip(colour * (t - P[m]), -9, 9)
            g[BANDS * 1.414 < hz(m) * .9] = 0               # (nothing to lift under the note itself)
            for k in b.t[m]:
                y = S.fftconvolve(k['y'], minphase(g, k['r']))[:len(k['y'])]
                want = ref + (1 - level) * (L[m] - np.polyval(lv, m))
                k['y'] = y * 10 ** ((want - klev(y, k['r'], secs)) / 20)

    def ready(b):
        for v in b.t.values():
            for k in v:
                k['x4'] = up4(k['y'])

    def near(b, m, n=0, lean=0):    # the n-th nearest take to m + lean
        q = sorted(((abs(k - (m + lean)) + .01 * i + (.1 if k > m else 0), k, i) for k in b.t for i in range(len(b.t[k]))))
        _, k, i = q[n % len(q)]
        return k, b.t[k][i]

    def note(b, m, secs, n=0, lean=0, cents=0., at=0., bend=None):
        k, t = b.near(m, n, lean)
        step = 2 ** ((m - k) / 12 + (cents - t['c']) / 1200) * t['r'] / SR
        N = int(secs * SR)
        pos = at * t['r'] + (np.arange(N) * step if bend is None else np.r_[0, np.cumsum(step * 2 ** (bend[:N - 1] / 1200))])
        return read(t['x4'], pos)


def cut(y, r, pre=.004, thr=.12):
    e = np.array([abs(y[i:i + r // 500]).max() for i in range(0, min(len(y), r // 2), r // 500)])
    i = max(0, int(np.argmax(e > thr * e.max())) * (r // 500) - int(pre * r))
    y = y[i:].copy()
    n = min(int(pre * r * .8), i if i else int(.0005 * r)) + 1
    y[:n] *= np.linspace(0, 1, n)
    return y


def guitar(src):
    b = Bank()
    for f in glob.glob(src + 'guitar/*/samples/*.wav'):
        n = os.path.basename(f)[:-4]
        m = midi(n)
        x, r = rd(f)
        if m < 36 or n == 'A1':
            continue
        y = cut(x[:, 0], r)
        b.add(m, y, r, f0(y[int(.05 * r):], r, hz(m)))
    b.match(.4)
    b.ready()
    return b


def harpsichords(src):      # its notes, and the sound of each key let go
    b = Bank()
    rel = Bank()
    for f in sorted(glob.glob(src + 'harpsichord/*Normal*')):
        m = midi(re.search('Normal_(.*?)_', f)[1].replace('s', '#'), 2)
        if not 34 <= m <= 84:
            continue
        x, r = rd(f)
        y = x[:, 0].copy()
        y[:24] *= np.linspace(0, 1, 24)
        b.add(m, y[:int(7 * r)], r, f0(y[int(.05 * r):], r, hz(m)))
    L = {m: klev(v[0]['y'], v[0]['r'], .5) for m, v in b.t.items()}
    for f in sorted(glob.glob(src + 'harpsichord/*Rel*')):
        m = midi(re.search('Rel_(.*?)_', f)[1].replace('s', '#'), 2)
        if m not in b.t:
            continue
        x, r = rd(f)
        y = x[:int(.6 * r), 0].copy()
        y[:24] *= np.linspace(0, 1, 24)
        y[-int(.2 * r):] *= np.linspace(1, 0, int(.2 * r)) ** 2
        y = S.sosfilt(S.butter(2, 110, 'hp', fs=r, output='sos'), y)
        rel.add(m, y * 10 ** ((-20 - L[m]) / 20), r, 0)     # (as loud against its own note as it was in the room)
    b.match(.5)
    b.ready()
    rel.ready()
    return b, rel


def pipes(src):             # the chanter's notes, and the drones
    b = Bank()
    d = Bank()
    for f in sorted(glob.glob(src + 'bagpipe/*/samples/*.wav')):
        n = os.path.basename(f)[:-4]
        dr = 'drone' in n
        m = midi(n.split('_')[1 if dr else 0])
        x, r = rd(f)
        y = x[:, 0]
        y = y[int(.15 * r):-int(.12 * r)]
        c = f0(y[int(.3 * r):], r, hz(m))
        if not dr:          # a breath that wavers less than this player's did
            e = np.sqrt(S.sosfiltfilt(S.butter(2, 2.5, 'lp', fs=r, output='sos'), kw(y, r) ** 2).clip(1e-6))
            y = y * (np.median(e) / e).clip(.5, 2) ** .75
        (d if dr else b).add(m, y, r, c)
    b.match(4, colour=.9, level=1.)
    for v in b.t.values():
        for k in v:
            k['y'] = curve(k['y'], {200: 0, 1000: 0, 3500: -3, 9000: -4.5}, k['r'])
            k['y'] *= 10 ** ((-20 - klev(k['y'], k['r'], 4)) / 20)
    for v in d.t.values():
        for k in v:
            k['y'] *= 10 ** ((-20 - klev(k['y'], k['r'], 2)) / 20)
    b.ready()
    d.ready()
    return b, d


# ---------------------------------------------------------------- playing

def add(out, x, t):         # (what runs past the end comes round to the start)
    i = int(round(t * SR)) % LEN
    n = len(x)
    while n > 0:
        k = min(n, LEN - i)
        out[i:i + k] += x[:k]
        x = x[k:]
        n -= k
        i = 0


def smooth(rng, sd, lo, hi):    # a slow wander that comes round with the loop
    f = np.zeros(LEN // 441 + 1, complex)
    k = np.arange(int(lo * 32), int(hi * 32) + 1)
    f[k] = rng.normal(size=len(k)) + 1j * rng.normal(size=len(k))
    x = np.fft.irfft(f, LEN // 441)
    return x / x.std() * sd


def at(w, t):
    return w[int(t * 100) % len(w)]


def room(out, rng, rt, wet_db, dark):   # a small stone room: a few first reflections, then a tail that darkens as it dies
    n = int(1.4 * rt * SR)
    t = np.arange(n) / SR
    ir = np.zeros(n)
    for q in np.sort(rng.uniform(.007, .045, 9)):
        ir[int(q * SR)] += rng.choice([-1, 1]) * (1 - q / .06) * .9
    z = rng.normal(size=n) * (1 - np.exp(-np.maximum(t - .012, 0) / .02))
    tail = np.zeros(n)
    for lo, hi, k in ((120, 500, 1.), (500, 2000, .9), (2000, dark, .55)):
        tail += S.sosfilt(S.butter(2, [lo, hi], 'bp', fs=SR, output='sos'), z) * 10 ** (-3 * t / (rt * k))
    tail /= np.sqrt((tail ** 2).sum())
    ir = S.sosfilt(S.butter(1, dark, 'lp', fs=SR, output='sos'), ir)
    ir /= np.sqrt((ir ** 2).sum())
    ir = .6 * ir + .8 * tail
    h = np.zeros(LEN)
    h[:n] = ir
    w = np.fft.irfft(np.fft.rfft(out) * np.fft.rfft(h), LEN)
    return out + w * 10 ** (wet_db / 20) * out.std() / w.std()


def softer(x, db):          # a string touched lightly is darker as well as quieter
    if db < -.2:
        a = min(.9, -db * .075)
        y = S.lfilter([.18], [1, -.82], x)
        x = x * (1 - a) + y * a
    return x * 10 ** (db / 20)


def release(x, held, rel):
    i = int(held * SR)
    n = int(rel * SR)
    if i + n < len(x):
        x = x[:i + n].copy()
        x[i:] *= np.cos(np.linspace(0, np.pi / 2, n)) ** 2
    else:
        k = min(len(x), int(.05 * SR))
        x = x.copy()
        x[-k:] *= np.linspace(1, 0, k)
    return x


def wrapeq(x, db):
    return curve(np.r_[x[-8192:], x], db, SR)[8192:]


class Song:
    def __init__(q, song, inst):
        q.id = song['id']
        q.beat = 60 / song['bpm']
        q.bar = q.beat * int(song['beats'])
        q.e = song['parts'][inst]
        q.chords = song['chords']       # [[start, pitch classes]]
        q.home = int(song['home'])

    def scale_up(q, m):
        r, sc = SCALE[q.id]
        m += 1
        while (m - r) % 12 not in sc:
            m += 1
        return m

    def change(q, t):       # when the harmony next moves on
        for c, p in q.chords:
            if c > t + .01:
                cur = [x for a, x in q.chords if a <= t + .01][-1]
                if sorted(p) != sorted(cur):
                    return c
        return 32. + 1e-6

    def lilt(q, t):         # the off-beats lean back a little (notes inegales); Slink is swung as written
        x = (t / q.beat) % 1
        if q.id == 'swing':
            return 0.
        if q.id == 'march':
            return .010 if abs(x * 4 % 2 - 1) < .05 else 0.
        return .022 * q.beat / .44 if abs(x - .5) < .05 else 0.

    def shape(q, t):        # loudness over a four bar phrase, dB: grows to its third bar, falls away
        p = (t / q.bar % 4) / 4
        return 1.6 * np.sin(np.pi * min(1, p / .62) / 2) - (2.4 * ((p - .62) / .38) ** 1.5 if p > .62 else 0) - .4


def lute(q, banks, rng):    # a guitar's strings of 4 frets lower, moved up: the small body of a lute; and they go in pairs
    b = banks
    out = np.zeros(LEN)
    dr = smooth(rng, .0045, .1, .9)
    E = q.e
    turn = {}
    N = len(E)
    lean = -4
    top = [max(e[2]) for e in E]
    for i, e in enumerate(E):
        t, dur, ps, v = e
        ps = sorted(ps)
        b1 = t / q.bar % 1 < .01
        t0 = t + q.lilt(t) + at(dr, t) + (.006 if b1 else 0)
        roll = 0 if len(ps) == 1 else (.016 if len(ps) == 2 else (.045 if q.id in ('waltz', 'swing') else .028))
        db = q.shape(t) + {1.: 2., .75: 0., .5: -3.}.get(v, 0) + (1.2 if b1 else -1.4 if (t / q.beat) % 1 > .05 else 0)
        up = top[i] >= top[i - 1] and top[i] >= top[(i + 1) % N]
        for k, m in enumerate(ps):
            bass = m < 56 and k == 0
            d = db + rng.normal(0, .7) + (.6 if bass else (1.0 if up and k == len(ps) - 1 else -1.2 if len(ps) < 3 else -2. + .7 * k))
            tk = t0 + roll * k + rng.normal(0, .0025) - (.008 if bass and len(ps) > 1 else 0)
            # it rings until its string is wanted again, or the hand moves to the next chord
            end = min(q.change(t) + .05, 32 + E[0][0] + .05)
            for j in range(i + 1, i + 40):
                g = E[j % N]
                gt = g[0] + (32 if j >= N else 0)
                if gt >= end:
                    break
                if bass and min(g[2]) < 56 or not bass and any(abs(p - m) <= 1 and p >= 56 for p in g[2]):
                    end = gt - .004
                    break
            held = max(.09, end - tk + (rng.uniform(0, .03)))
            turn[m] = turn.get(m, -1) + 1
            x = b.note(m, held + .25, n=turn[m] % 3, lean=lean + (-2 if bass else 0), cents=rng.normal(0, 1.2))
            # the pair's other string: an octave up in the bass, near enough a unison above
            oc = m < 53
            y = b.note(m + (12 if oc else 0), held + .25, n=(turn[m] + 1) % 3, lean=lean, cents=(3.2 if m % 2 else -2.8) + rng.normal(0, .6))
            dl = int(rng.uniform(.003, .0085) * SR)
            g = 10 ** (((-7 if oc else -3) + rng.normal(0, .8)) / 20)
            x[dl:] += g * y[:len(x) - dl]
            add(out, release(softer(x, d), held, .10 if not bass else .16), tk)
    return room(wrapeq(out, {80: -2, 200: -1.5, 700: 1.5, 2000: 3, 5000: 3.5, 10000: 2}), rng, .9, -13, 6500)


def harpsichord(q, banks, rng):     # one set of strings
    b, rel = banks
    out = np.zeros(LEN)
    dr = smooth(rng, .004, .1, .9)
    E = q.e
    N = len(E)
    turn = {}
    orn = 0
    polka = q.id == 'polka'

    def pluck(m, t, held, db=0.):
        turn[m] = turn.get(m, -1) + 1
        c = rng.normal(0, .5)
        d = db + rng.normal(0, .5)
        x = b.note(m, held + .3, n=turn[m] % 2, cents=c)
        add(out, release(x, held, .07) * 10 ** (d / 20), t)
        add(out, rel.note(m, .55) * 10 ** ((d + 4) / 20), t + held + .01)

    for i, e in enumerate(E):
        t, dur, ps, v = e
        ps = sorted(ps)
        b1 = (t / q.bar) % 1 < .01
        phrase = (t / q.bar) % 4 < .01
        t0 = t + q.lilt(t) + at(dr, t) + (.011 if phrase else .006 if b1 else 0)
        ch = q.change(t)
        up = len(ps) > 2
        roll = (.036 if q.id in ('waltz', 'swing') else .021) if up else .014
        if up and rng.random() < .3:
            roll *= 1.35
        # (the middle section on the other keyboard: a shade less of everything)
        db = -1.6 if (q.id in ('waltz', 'polka') and int(t / 32 * 3) == 1) else 0.
        for k, m in enumerate(ps):
            tk = t0 + roll * k * (1 if not up else .9 + .05 * k) + rng.normal(0, .002)
            bass = k == 0 and m < 56
            end = min(ch, 32 + E[0][0]) + .02
            cnt = 0
            most = int(rng.choice([2, 3, 4, 6], p=[.25, .3, .25, .2]))
            for j in range(i + 1, i + 40):  # fingers stay down over the next few notes while the harmony lasts; the bass till the next bass
                g = E[j % N]
                gt = g[0] + (32 if j >= N else 0)
                cnt += 1
                if gt >= end:
                    break
                if bass and min(g[2]) < 56:
                    end = gt - (.05 if not polka else .12)
                    break
                if not bass and (m in g[2] or cnt >= most):
                    end = gt + (-.035 if m in g[2] else .03)
                    break
            held = max(.07, end - tk + rng.normal(0, .008))
            if not bass and k == len(ps) - 1 and dur > q.beat * .45 and rng.random() < .3 and (t / q.beat) % 1 < .05:
                held = min(held, dur * .72)     # (now and then a lifted finger)
            if k == len(ps) - 1 and v > .9 and dur > .15:   # an accent is an ornament, and not always the same one
                orn += 1
                u = q.scale_up(m)
                g = .052 if not polka else .042
                if orn % 3 == 0 and dur > .2:
                    seq = [(u, 0, g * 1.1), (m, g * 1.1, g * .95), (u, g * 2.05, g * .9), (m, g * 2.95, None)]
                elif orn % 3 == 1:
                    seq = [(m, 0, g), (m - 1, g, g * .9), (m, g * 1.9, None)]
                else:
                    seq = [(u, 0, g * 1.5), (m, g * 1.5, None)]
                for p, a, h in seq:
                    pluck(p, tk + a, h if h else max(.08, held - a), db)
            else:
                pluck(m, tk, held, db)
    return room(wrapeq(out, {80: -1, 300: 0, 1500: 0, 4000: -1.5, 9000: -2.5}), rng, 1.15, -12, 7000)


def bagpipes(q, banks, rng):    # an unbroken reed with a piper's grace notes, over drones that never change
    b, d = banks
    home = q.home
    E = q.e
    N = len(E)
    dr = smooth(rng, .0035, .1, .8)
    # the tune as sounded: a bag never stops, so a rest is the last note held; short notes pushed late and short
    st = []
    for i, e in enumerate(E):
        t, dur, ps, v = e
        nx = E[(i + 1) % N][0] + (32 if i == N - 1 else 0)
        pt = 0.
        if dur < q.beat * .4 and E[i - 1][1] > dur * 1.4:
            pt = .16 * dur
        st.append((t + pt + at(dr, t) + rng.normal(0, .002), ps[0], nx - t, t))
    F = []
    for i, (t, m, dur, g) in enumerate(st):
        end = st[i + 1][0] if i + 1 < N else 32 + st[0][0]
        pm = st[i - 1][1]
        b1 = (g / q.bar) % 1 < .01
        onb = (g / q.beat) % 1 < .05
        hi = max(m, pm) + 1
        while (hi - home) % 12 not in (0, 7):
            hi += 1
        L = rng.uniform(.030, .040)
        a = []
        third = q.scale_up(q.scale_up(m))
        if (b1 or dur > q.beat * 1.6) and dur > .42:        # a doubling
            a = [(hi, L), (m, L * 1.25), (third, L * .95)]
            lead = L * .8
        elif onb or m == pm:
            a = [(hi, L)]
            lead = L * .6
        elif dur > .2 and rng.random() < .35:
            a = [(third, L * .85)]
            lead = L * .5
        else:
            lead = 0
        p = t - lead
        if F:
            F[-1][1] = p
        for n, l in a:
            F.append([p, p + l, n, 0])
            p += l
        F.append([p, end, m, 1])
    F[-1][1] = 32 + F[0][0]
    # the arm on the bag: one slow wander for chanter and drones alike
    P = smooth(rng, 2.2, .12, .9)
    A = smooth(rng, .45, .12, 1.2)
    arm = lambda t, n: np.interp((t * 100 + np.arange(n) / 441.) % len(P), np.arange(len(P) + 1), np.r_[P, P[0]])
    out = np.zeros(LEN)
    turn = {}
    X = int(.005 * SR)
    for t, end, m, main in F:
        n = int((end - t) * SR) + X
        bend = arm(t, n)
        if main and end - t > .55:      # a long note is shaken by the finger over the hole below it, once it has settled
            u = np.arange(n) / SR
            w = np.clip((u - .28) / .35, 0, 1) * np.clip((end - t - u) / .12, 0, 1)
            bend = bend - 11 * w * (.5 - .5 * np.cos(2 * np.pi * (5.1 + .3 * np.sin(u * 2)) * (u - .28)))
        turn[m] = turn.get(m, -1) + 1
        take = turn[m] % 2 if abs(b.near(m, turn[m] % 2)[0] - m) <= 1 else 0
        k, tk = b.near(m, take)
        left = max(.05, len(tk['y']) / tk['r'] - (end - t) * 2 ** ((m - k) / 12) - .15)
        x = b.note(m, n / SR, n=take, at=rng.uniform(.03, left) if left > .05 else .03, bend=bend)
        w = np.sin(np.linspace(0, np.pi / 2, X))
        x = x[:n]
        x[:X] *= w
        x[-X:] *= w[::-1]
        add(out, x * 10 ** ((-1.0 if not main else 0) / 20), t)
    # the drones: a bass and two tenors, the tenors a hair apart
    y = np.zeros(LEN)
    for src, oc, g, c in ((43, 0, .62, 0.), (55, 12, .42, -1.3), (55, 12, .36, 1.6)):
        m = 36 + home % 12 + oc
        tk = d.t[src][0]
        step = 2 ** ((m - src) / 12 + (c - tk['c']) / 1200) * tk['r'] / SR
        w = int(.5 * SR)
        z = forever(tk, LEN + w, step, arm(0., LEN + w) * .6)
        r = np.linspace(0, np.pi / 2, w)
        z[:w] = z[:w] * np.sin(r) + z[LEN:LEN + w] * np.cos(r)
        y += z[:LEN] * g
    out = out + y * .8
    out *= 10 ** (np.interp(np.arange(LEN) / 441., np.arange(len(A) + 1), np.r_[A, A[0]]) / 20)
    return room(out, rng, .8, -13, 6500)


def forever(tk, n, step, bend):     # long stretches of the recording, each melted into the next
    r = tk['r']
    secs = len(tk['y']) / r
    out = np.zeros(n)
    w = int(.35 * SR)
    L = min(int((secs - .1) * r / step), int(6 * SR))
    f = np.sin(np.linspace(0, np.pi / 2, w))
    i = 0
    while i < n:
        pos = .04 * r + np.r_[0, np.cumsum(step * 2 ** (bend[np.minimum(np.arange(i, i + L - 1), len(bend) - 1)] / 1200))]
        x = read(tk['x4'], pos)
        if i > 0:
            x[:w] *= f
        x[-w:] *= f[::-1]
        k = min(L, n - i)
        out[i:i + k] += x[:k]
        i += L - w
    return out


def finish(x, loud):        # to its loudness, the hardest plucks held under TOP a few ms ahead of them
    x = S.sosfiltfilt(S.butter(2, 45, 'hp', fs=SR, output='sos'), np.r_[x[-SR:], x, x[:SR]])[SR:-SR]
    for _ in range(3):
        x = x * 10 ** ((loud - lufs(np.r_[x[-SR:], x], SR)) / 20)
        w = int(.004 * SR)
        e = np.r_[abs(x), abs(x[:SR])]
        g = np.minimum(1, TOP / np.maximum(maximum_filter1d(e, 2 * w + 1), 1e-9))
        a = np.exp(-1 / (.05 * SR))
        r = np.maximum(1 - g, 0)
        k = np.maximum(S.lfilter([1 - a], [1, -a], r), r)
        h = np.hanning(2 * w + 1)
        h /= h.sum()
        k = S.fftconvolve(k, h, 'same')
        k = np.r_[k[LEN:LEN + SR // 2], k[SR // 2:LEN]]
        x = x * (1 - k)
    return x


# ---------------------------------------------------------------- files

def save(p, x):
    w = wave.open(p, 'wb')
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes((np.clip(x, -1, 1) * 32767).round().astype('<i2').tobytes())
    w.close()


def sndfile(path=''):
    path = path or ctypes.util.find_library('sndfile') or 'C:/Program Files/LMMS/libsndfile-1.dll'     # (LMMS brings one)
    if os.name == 'nt' and os.path.isabs(path):
        os.add_dll_directory(os.path.dirname(os.path.abspath(path)))
    L = ctypes.CDLL(path)
    L.sf_open.restype = ctypes.c_void_p
    L.sf_open.argtypes = [ctypes.c_char_p, ctypes.c_int, ctypes.c_void_p]
    L.sf_close.argtypes = [ctypes.c_void_p]
    L.sf_command.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p, ctypes.c_int]
    L.sf_writef_float.argtypes = [ctypes.c_void_p, ctypes.c_void_p, ctypes.c_int64]
    L.sf_writef_float.restype = ctypes.c_int64
    return L


class Info(ctypes.Structure):
    _fields_ = [('frames', ctypes.c_int64), ('rate', ctypes.c_int), ('channels', ctypes.c_int), ('format', ctypes.c_int), ('sections', ctypes.c_int), ('seekable', ctypes.c_int)]


def ogg(L, wav, dst):
    x = np.ascontiguousarray(rd(wav)[0][:, 0], '<f4')
    info = Info(0, SR, 1, 0x200000 | 0x60, 0, 0)            # (Ogg, Vorbis)
    h = L.sf_open(dst.encode(), 0x20, ctypes.byref(info))
    if not h:
        sys.exit('libsndfile cannot write ' + dst)
    q = ctypes.c_double(QUALITY)
    if L.sf_command(h, 0x1300, ctypes.byref(q), 8) != 1:    # (SFC_SET_VBR_ENCODING_QUALITY)
        sys.exit('libsndfile would not take the quality')
    n = 0
    while n < len(x):                                       # (in pieces: one long write can overflow the encoder's stack)
        n += L.sf_writef_float(h, x[n:n + 4096].ctypes.data, len(x[n:n + 4096]))
    L.sf_close(h)


if __name__ == '__main__':
    names = [a for a in sys.argv[1:] if not a.startswith('--')]
    if len(names) != 3:
        sys.exit(__doc__)
    songs = json.load(open(names[0]))
    src = names[1].replace('\\', '/').rstrip('/') + '/'
    work = names[2]
    ship = '--ship' in sys.argv
    lib = sndfile(next((a[10:] for a in sys.argv if a.startswith('--sndfile=')), '')) if ship else None
    repo = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
    marks = {}
    for inst in INSTS:
        play, banks = {'bagpipes': (bagpipes, pipes), 'lute': (lute, guitar), 'harpsichord': (harpsichord, harpsichords)}[inst]
        banks = banks(src)
        for s, song in enumerate(songs):
            rng = np.random.default_rng([ord('A'), s, len(inst)])
            x = finish(play(Song(song, inst), banks, rng), LOUD[inst])
            name = song['id'] + '_' + inst
            wav = os.path.join(work, name + '.wav')
            save(wav, x)
            print('%-20s %.1f LUFS, peak %.2f' % (name, lufs(np.r_[x[-SR:], x], SR), abs(x).max()))
            marks[name] = song['marks'][inst]
            if ship:
                ogg(lib, wav, os.path.join(repo, 'assets', 'band', name + '.ogg'))
    if ship:
        with open(os.path.join(repo, 'tests', 'band_stems.json'), 'w', newline='\n') as f:
            f.write(json.dumps(marks, indent='\t', sort_keys=True) + '\n')
