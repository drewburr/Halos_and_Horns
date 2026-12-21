# The voices of the band's older instruments (Ted, Dec 20: "adding bag-pipes to the instruments, as well as one or
# two 'older' instruments like a lute or harpsichord"): bagpipes, lute and harpsichord. band_music.gd has the songs
# and the clock and calls play() for these three; the props are in band_early.gd. All synthesized, no samples.
#
#   bagpipes      three drones that never stop, and a chanter that can't be blown softer or louder: a piper marks
#                 the beat with GRACE notes (a flick of a higher note, 30 ms), so this one does too.
#   lute          pairs of gut strings plucked with the fingertips: round, soft on top, ringing on.
#   harpsichord   a quill plucks each string near its end: bright, and every note as loud as every other however the
#                 key is struck (a part's accents and soft marks don't change the loudness; an accent is a mordent).
#
# Pure maths, for any thread: nothing here touches the tree. `rng` is the stem's own.
extends RefCounted

const RATE := 22050
const TABLE := 1024
const INSTS := ["bagpipes", "lute", "harpsichord"]


# Into out (a loop: what runs past its end comes round to its start). events: band_music.gd's. segs: the drones'
# notes, [[start s, length s, pitch class], ...], the whole loop covered. False if `stop` said so.
static func play(inst: String, events: Array, segs: Array, top: int, out: PackedFloat32Array, rng: RandomNumberGenerator, stop: Callable) -> bool:
	match inst:
		"bagpipes":
			return _drones(segs, out, stop) and _chanter(events, top, out, rng, stop)
		"lute":
			return _lute(events, out, rng, stop)
		"harpsichord":
			return _harpsichord(events, out, rng, stop)
	return true


static func hz_of(m: int) -> float:
	return 440.0 * pow(2.0, (m - 69) / 12.0)


# ---------------------------------------------------------------- plucked strings

# One plucked string: the wave runs up and down it, losing its highs a little faster than its lows each time round
# (Karplus and Strong's string, with the pluck's own shape put on it instead of noise). `at`: where along it is
# plucked (0..0.5), `soft`: how fast the harmonics fall away at the pluck, `cut` Hz: the plucking tip's roundness,
# `ring` s: how long until it is 60 dB down, `damp`: how fast the highs go (0..0.25).
static func _string(hz: float, secs: float, at: float, soft: float, cut: float, ring: float, damp: float, amp: float) -> PackedFloat32Array:
	var n := int(secs * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var period := RATE / hz
	var whole := int(period - 1.3)             # the loop: `whole` samples, the filter's one, the all-pass's rest
	var rest := period - 1.0 - whole
	var c := (1.0 - rest) / (1.0 + rest)
	var fill := whole + 3
	# the string as the pluck leaves it
	var w := TAU / period
	var top := int(minf(9500.0, cut * 3.0) / hz)
	for h in range(1, maxi(top, 1) + 1):
		var a := absf(sin(h * PI * at)) / pow(h, soft) * exp(-pow(h * hz / cut, 2.0))
		if a < 0.0005:
			continue
		var ph := h * h * 0.61
		for i in fill:
			out[i] += a * sin(w * h * i + ph)
	var peak := 0.0001
	for i in fill:
		peak = maxf(peak, absf(out[i]))
	for i in fill:
		out[i] *= amp / peak
	var g := pow(10.0, -3.0 * period / (ring * RATE))
	var mid := (1.0 - 2.0 * damp) * g
	var side := damp * g
	var y1 := out[fill - 1]
	var x1 := mid * out[1] + side * (out[2] + out[0])
	for i in range(fill, n):
		var k := i - whole
		var x := mid * out[k - 1] + side * (out[k] + out[k - 2])
		var y := c * (x - y1) + x1
		x1 = x
		y1 = y
		out[i] = y
	return out


# A copy of `note` added to out from sample `start`: `loud`, let go after `held` s, silent `rel` s later.
static func _sound(out: PackedFloat32Array, note: PackedFloat32Array, start: int, loud: float, held: float, rel: float) -> void:
	var frames := out.size()
	var h := int(held * RATE)
	var r := maxi(int(rel * RATE), 1)
	var n := mini(h + r, note.size())
	if h + r > n:
		h = n - r
	var k := posmod(start, frames)
	for i in n:
		var s := note[i] * loud
		if i > h:
			s *= 1.0 - float(i - h) / r
		out[k] += s
		k += 1
		if k >= frames:
			k = 0


# A puff of noise dying in `tau` s, its lows taken out by `hp` (0..1): a quill's click, a fingertip's rub.
static func _tick(secs: float, tau: float, hp: float, amp: float, rng: RandomNumberGenerator) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(secs * RATE))
	var low := 0.0
	for i in out.size():
		var x := rng.randf_range(-1.0, 1.0)
		low += (1.0 - hp * 0.8) * (x - low)
		out[i] = lerpf(low, x - low, hp) * amp * exp(-i / (tau * RATE)) * minf(i / 6.0, 1.0)
	return out


# ---------------------------------------------------------------- the lute

# Every course is two strings, never quite together or quite in tune; the low ones have an octave string beside
# them. A note rings until its course is wanted again.
static func _course(m: int, rng: RandomNumberGenerator, again: bool) -> PackedFloat32Array:
	var hz := hz_of(m)
	var ring := clampf(3.4 * pow(110.0 / hz, 0.45), 1.1, 3.4)
	var secs := 1.5
	var at := 0.2 if not again else 0.165
	var a := _string(hz, secs, at, 1.0, 2300.0, ring, 0.055, 0.62)
	var b := _string(hz * (2.0 if m < 50 else 1.0) * 1.0012, secs, at + 0.03, 1.05, 2100.0, ring * 0.85, 0.06, 0.4)
	var late := int((0.0025 + 0.002 * rng.randf()) * RATE)
	for i in range(late, a.size()):
		a[i] += b[i - late]
	var rub := _tick(0.02, 0.005, 0.25, 0.16, rng)
	for i in rub.size():
		a[i] += rub[i]
	for i in 26:                                # (a fingertip lets go, it doesn't click)
		a[i] *= i / 26.0
	return a


static func _lute(events: Array, out: PackedFloat32Array, rng: RandomNumberGenerator, stop: Callable) -> bool:
	var kept := {}
	# when each note is next struck: it rings on till then
	var secs := float(out.size()) / RATE
	for ei in events.size():
		if stop.call():
			return false
		var e: Array = events[ei]
		var pitches: Array = (e[2] as Array).duplicate()
		pitches.sort()
		for k in pitches.size():
			var m := int(pitches[k])
			var key := m * 2 + ei % 2
			if not kept.has(key):
				kept[key] = _course(m, rng, ei % 2 == 1)
			var until := 1.35
			for j in range(ei + 1, mini(ei + 14, events.size())):
				if m in events[j][2]:
					until = minf(until, float(events[j][0]) - float(e[0]))
					break
			var bass := 1.0 if m < 55 else 0.86
			# (thumb and finger together, the thumb a breath ahead)
			var start := int(round((float(e[0]) + 0.007 * k) * RATE))
			_sound(out, kept[key], start, float(e[3]) * bass * rng.randf_range(0.93, 1.05), minf(until, secs), 0.06)
	return true


# ---------------------------------------------------------------- the harpsichord

# One key: two strings at pitch and a little one an octave up, each with its own quill, a moment apart.
static func _key(m: int, rng: RandomNumberGenerator) -> PackedFloat32Array:
	var hz := hz_of(m)
	var ring := clampf(4.5 * pow(110.0 / hz, 0.4), 1.5, 4.5)
	var secs := 1.0
	var a := _string(hz, secs, 0.11, 0.32, 5200.0, ring, 0.012, 0.5)
	var b := _string(hz * 1.0009, secs, 0.16, 0.42, 4600.0, ring * 0.9, 0.014, 0.36)
	var late := int(0.0035 * RATE)
	for i in range(late, a.size()):
		a[i] += b[i - late]
	if hz * 2.0 < 2200.0:
		var c := _string(hz * 2.0 * 0.9995, secs, 0.13, 0.5, 6000.0, ring * 0.6, 0.014, 0.2)
		late = int(0.0015 * RATE)
		for i in range(late, a.size()):
			a[i] += c[i - late]
	var click := _tick(0.012, 0.0022, 0.9, 0.3, rng)
	for i in click.size():
		a[i] += click[i]
	for i in 5:
		a[i] *= i / 5.0
	return a


static func _harpsichord(events: Array, out: PackedFloat32Array, rng: RandomNumberGenerator, stop: Callable) -> bool:
	var kept := {}
	var thud := _tick(0.03, 0.007, 0.0, 0.1, rng)     # the jack dropping back, its felt on the string
	for e: Array in events:
		if stop.call():
			return false
		var pitches: Array = (e[2] as Array).duplicate()
		pitches.sort()
		var held := maxf(float(e[1]) * 0.96, 0.3)
		for k in pitches.size():
			var m := int(pitches[k])
			var t := float(e[0]) + 0.011 * k
			var notes := [[t, m, held]]
			if k == pitches.size() - 1 and float(e[3]) > 0.9 and float(e[1]) > 0.1:
				notes = [[t, m, 0.045], [t + 0.045, m - 1, 0.04], [t + 0.085, m, held]]   # (a mordent)
			for note: Array in notes:
				var p: int = note[1]
				if not kept.has(p):
					kept[p] = _key(p, rng)
				_sound(out, kept[p], int(round(float(note[0]) * RATE)), 1.0, note[2], 0.035)
				_sound(out, thud, int(round((float(note[0]) + float(note[2]) + 0.02) * RATE)), 1.0, 0.02, 0.01)
	return true


# ---------------------------------------------------------------- the bagpipes

# One cycle of a reed. The chanter's bore is a cone: every harmonic, the second and third over the first, a nasal
# hump round 1.1 and 2.4 kHz. A drone's is a straight pipe with a single reed: a hollow buzz.
static func _reed(hz: float, drone: bool) -> PackedFloat32Array:
	var t := PackedFloat32Array()
	t.resize(TABLE)
	for n in range(1, int(minf(8500.0 / hz, 44.0)) + 1):
		var f := n * hz
		var a := 0.0
		if drone:
			a = (1.0 if n % 2 == 1 else 0.62) / pow(n, 0.85) * (1.0 + 1.1 * exp(-pow((f - 420.0) / 260.0, 2.0))) / (1.0 + pow(f / 2100.0, 3.0))
		else:
			a = (0.5 + 1.0 * exp(-pow((f - 1150.0) / 480.0, 2.0)) + 0.62 * exp(-pow((f - 2450.0) / 620.0, 2.0))) / (1.0 + pow(f / 3300.0, 3.0))
		if a < 0.0005:
			continue
		var ph := n * n * 0.37 + n * 0.8
		for i in TABLE:
			t[i] += a * sin(TAU * n * i / TABLE + ph)
	var sum := 0.0
	for i in TABLE:
		sum += t[i] * t[i]
	var k := 0.35 / sqrt(maxf(sum / TABLE, 0.000001))   # (all as loud as each other, near enough)
	for i in TABLE:
		t[i] *= k
	return t


const DRONES := 0.4            # all three against the chanter
const SWAP := 0.12             # s a drone takes to give way to the next


# A drone holds one note for ever, but this band's songs leave the key's home chord: so the piper leans from one
# set of drones to the other as the harmony wants it (segs: which note, when), and what sounds is always in the
# chord. Each is tuned to a whole number of cycles in the loop (a third of a cent off at worst), so it has no seam.
static func _drones(segs: Array, out: PackedFloat32Array, stop: Callable) -> bool:
	var frames := out.size()
	var loop := float(frames) / RATE
	var ramp := int(SWAP * RATE)
	var tables := {}
	for sg: Array in segs:
		if stop.call():
			return false
		var low := 36 + posmod(int(sg[2]), 12)      # the bass drone's C2..B2; the tenors an octave over it
		var reeds := []
		for r: Array in [[low, 0.0, 0.85], [low + 12, 0.0, 0.62], [low + 12, 0.34, 0.55]]:
			if not tables.has(r[0]):
				tables[r[0]] = _reed(hz_of(r[0]), true)
			var cycles := roundf((hz_of(r[0]) + float(r[1])) * loop)
			reeds.append([tables[r[0]], cycles / frames, float(r[2]) * DRONES])
		var from := int(round(float(sg[0]) * RATE)) - ramp / 2
		var n := int(round(float(sg[1]) * RATE)) + ramp
		var t0: PackedFloat32Array = reeds[0][0]
		var t1: PackedFloat32Array = reeds[1][0]
		var i0: float = reeds[0][1]
		var i1: float = reeds[1][1]
		var i2: float = reeds[2][1]
		var p0 := fposmod(from * i0, 1.0)
		var p1 := fposmod(from * i1, 1.0)
		var p2 := fposmod(from * i2, 1.0)
		var g0: float = reeds[0][2]
		var g1: float = reeds[1][2]
		var g2: float = reeds[2][2]
		var k := posmod(from, frames)
		for i in n:
			var s := t0[int(p0 * TABLE)] * g0 + t1[int(p1 * TABLE)] * g1 + t1[int(p2 * TABLE)] * g2
			if i < ramp:
				s *= float(i) / ramp
			elif i >= n - ramp:
				s *= float(n - i) / ramp
			out[k] += s
			p0 += i0
			if p0 >= 1.0:
				p0 -= 1.0
			p1 += i1
			if p1 >= 1.0:
				p1 -= 1.0
			p2 += i2
			if p2 >= 1.0:
				p2 -= 1.0
			k += 1
			if k >= frames:
				k = 0
	return true


const GRACE := 0.03            # s


# The chanter: one unbroken reed, its pitch jumping from hole to hole, silent only where the tune rests. The grace
# notes are the key's home note or its fifth (home = top % 12), the next one above what is being played.
static func _chanter(events: Array, top: int, out: PackedFloat32Array, rng: RandomNumberGenerator, stop: Callable) -> bool:
	# the tune as the fingers play it: [start, end, note], graces and all
	var fingers := []
	var last := -1
	var last_end := -1.0
	for e: Array in events:
		var m := int(e[2][0])
		var t: float = e[0]
		var end := t + float(e[1])
		var joined := absf(t - last_end) < 0.002
		if joined and float(e[1]) > 0.15:
			var g := maxi(m, last) + 1
			while not posmod(g - top, 12) in [0, 7]:
				g += 1
			fingers.append([t, t + GRACE, g])
			if float(e[1]) > 0.4:              # (a longer note gets a doubling: the note, and a second flick)
				fingers.append([t + GRACE, t + GRACE * 2.4, m])
				fingers.append([t + GRACE * 2.4, t + GRACE * 3.3, m + 2 if posmod(m + 2 - top, 12) in [2, 5, 7, 10, 0] else m + 3])
				fingers.append([t + GRACE * 3.3, end, m])
			else:
				fingers.append([t + GRACE, end, m])
		else:
			fingers.append([t, end, m])
		last = m
		last_end = end
	var tables := {}
	var ph := 0.0
	var push := 0.0
	var prev_end := -1.0
	var from: PackedFloat32Array
	var frames := out.size()
	for fi in fingers.size():
		if fi % 16 == 0 and stop.call():
			return false
		var f: Array = fingers[fi]
		var m: int = f[2]
		if not tables.has(m):
			tables[m] = _reed(hz_of(m), false)
		var to: PackedFloat32Array = tables[m]
		var start := int(round(float(f[0]) * RATE))
		var stop_at := int(round(float(f[1]) * RATE))
		var fresh := absf(float(f[0]) - prev_end) > 0.002
		var ends: bool = fi + 1 >= fingers.size() or absf(float(fingers[fi + 1][0]) - float(f[1])) > 0.002
		if fresh:
			from = to
		var inc := hz_of(m) / RATE
		var n := stop_at - start
		var tail := int(0.022 * RATE) if ends else 0
		for i in n + tail:
			push += (rng.randf_range(-1.0, 1.0) - push) * 0.002       # (the arm on the bag is never quite steady)
			var t := float(i) / RATE
			ph += inc * (1.0 + push * 0.012 - (0.02 * exp(-t / 0.012) if fresh else 0.0))
			if ph >= 1.0:
				ph -= 1.0
			var k := int(ph * TABLE)
			var s := to[k]
			if i < 48 and not fresh:
				s = lerpf(from[k], s, i / 48.0)
			if fresh:
				s *= minf(t / 0.012, 1.0)
			if i > n:
				s *= 1.0 - float(i - n) / tail
			out[(start + i) % frames] += s * (1.0 + push * 1.2)
		from = to
		prev_end = f[1]
	return true
