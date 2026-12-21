# The voices of the band's older instruments (Ted, Dec 20: "adding bag-pipes to the instruments, as well as one or
# two 'older' instruments like a lute or harpsichord"): bagpipes, lute and harpsichord. band_music.gd has the songs
# and the clock and calls play() for these three; the props are in band_early.gd.
#
# They were synthesized at first, and none of them sounded real (Ted, Dec 21: "Too harsh or buzzy", "Too plinky or
# thin", "Too tinny or sharp"). Now they are real recordings, note by note (assets/band, all public domain: its README
# says whose), and only the PLAYING is written here:
#
#   bagpipes      three drones that never stop, and a chanter that can't be blown softer or louder: a piper marks
#                 the beat with GRACE notes (a flick of a higher note), so this one does too.
#   lute          pairs of gut strings plucked with the fingertips, each ringing until it is wanted again.
#   harpsichord   every note as loud as every other however the key is struck (a part's accents and soft marks don't
#                 change the loudness; an accent is a mordent), and the jack heard dropping back as a key is let go.
#
# Pure maths, for any thread: nothing here touches the tree. `rng` is the stem's own.
extends RefCounted

const Bank = preload("res://scripts/band_bank.gd")   # (which note is where in the recordings)

const RATE := 22050
const INSTS := ["bagpipes", "lute", "harpsichord"]


# Into out (a loop: what runs past its end comes round to its start). events: band_music.gd's. segs: the drones'
# notes, [[start s, length s, pitch class], ...], the whole loop covered. False if `stop` said so.
static func play(inst: String, events: Array, segs: Array, top: int, out: PackedFloat32Array, rng: RandomNumberGenerator, stop: Callable) -> bool:
	var tape: AudioStreamWAV = load("res://assets/band/%s.wav" % inst)
	if tape == null or tape.format != AudioStreamWAV.FORMAT_16_BITS or tape.mix_rate != RATE or tape.stereo:
		push_error("band: %s.wav has to be imported as it is (16 bit, uncompressed)" % inst)
		return false
	var data := tape.data
	match inst:
		"bagpipes":
			return _drones(data, segs, out, stop) and _chanter(data, events, top, out, rng, stop)
		"lute":
			return _lute(data, events, out, rng, stop)
		"harpsichord":
			return _harpsichord(data, events, out, rng, stop)
	return true


# ---------------------------------------------------------------- the recordings

static func _cut(data: PackedByteArray, at: Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(at[1])
	var from: int = int(at[0]) * 2
	for i in out.size():
		out[i] = data.decode_s16(from + i * 2) / 32768.0
	return out


# The recorded note nearest to m whose key starts with `kind` ("" a note, "d" a drone, "r" a key let go), but not
# `skip`: [key, its MIDI note].
static func _near(inst: String, kind: String, m: int, skip := -1) -> Array:
	var best := ["", 999]
	for key: String in Bank.AT[inst]:
		var num := key.trim_prefix(kind)
		if not num.is_valid_int() or (kind == "" and not key.is_valid_int()) or int(num) == skip:
			continue
		if absi(int(num) - m) < absi(int(best[1]) - m):
			best = [key, int(num)]
	return best


# Note m as recorded, or its neighbour moved into tune. `other`: always the neighbour, so that a note struck twice
# running is not the same recording twice.
static func _note(data: PackedByteArray, inst: String, m: int, other := false) -> PackedFloat32Array:
	var near := _near(inst, "", m, m if other else -1)
	var src := _cut(data, Bank.AT[inst][near[0]])
	if int(near[1]) == m:
		return src
	var step := pow(2.0, (m - int(near[1])) / 12.0)
	var out := PackedFloat32Array()
	out.resize(int((src.size() - 3) / step))
	for i in out.size():
		var p := i * step
		var k := int(p)
		out[i] = _between(src[maxi(k - 1, 0)], src[k], src[k + 1], src[k + 2], p - k)
	return out


# The curve through four samples, f of the way from b to c (Catmull and Rom's: straight lines dull the top).
static func _between(a: float, b: float, c: float, d: float, f: float) -> float:
	return b + 0.5 * f * (c - a + f * (2.0 * a - 5.0 * b + 4.0 * c - d + f * (3.0 * (b - c) + d - a)))


# A copy of `note` added to out from `t` s: `loud`, let go after `held` s, silent `rel` s later.
static func _sound(out: PackedFloat32Array, note: PackedFloat32Array, t: float, loud: float, held: float, rel: float) -> void:
	var frames := out.size()
	var h := int(held * RATE)
	var r := maxi(int(rel * RATE), 1)
	var n := mini(h + r, note.size())
	var k := posmod(int(round(t * RATE)), frames)
	for i in n:
		var s := note[i] * loud
		if i > h:
			s *= 1.0 - float(i - h) / r
		out[k] += s
		k += 1
		if k >= frames:
			k = 0


# How long from event ei until note m is struck again, at most `most` s.
static func _until(events: Array, ei: int, m: int, most: float) -> float:
	for j in range(ei + 1, events.size()):
		var wait := float(events[j][0]) - float(events[ei][0])
		if wait >= most:
			break
		if m in events[j][2]:
			return wait
	return most


# ---------------------------------------------------------------- the lute

static func _lute(data: PackedByteArray, events: Array, out: PackedFloat32Array, rng: RandomNumberGenerator, stop: Callable) -> bool:
	var kept := {}
	var turn := {}
	for ei in events.size():
		if stop.call():
			return false
		var e: Array = events[ei]
		var pitches: Array = (e[2] as Array).duplicate()
		pitches.sort()
		for k in pitches.size():
			var m := int(pitches[k])
			turn[m] = 1 - int(turn.get(m, 1))
			var key := m * 2 + int(turn[m])
			if not kept.has(key):
				kept[key] = _note(data, "lute", m, turn[m] == 1)
			# (the thumb a breath ahead of the fingers, and no two plucks quite alike)
			var t := float(e[0]) + 0.009 * k + rng.randf_range(0.0, 0.004)
			var thumb := 1.0 if m < 55 else 0.88
			_sound(out, kept[key], t, float(e[3]) * thumb * rng.randf_range(0.9, 1.06), _until(events, ei, m, 1.3), 0.09)
	return true


# ---------------------------------------------------------------- the harpsichord

static func _harpsichord(data: PackedByteArray, events: Array, out: PackedFloat32Array, rng: RandomNumberGenerator, stop: Callable) -> bool:
	var kept := {}
	var jacks := {}
	for ei in events.size():
		if stop.call():
			return false
		var e: Array = events[ei]
		var pitches: Array = (e[2] as Array).duplicate()
		pitches.sort()
		for k in pitches.size():
			var m := int(pitches[k])
			var held := minf(maxf(float(e[1]) * 0.94, 0.26), _until(events, ei, m, 9.0) - 0.03)
			var t := float(e[0]) + 0.013 * k + rng.randf_range(0.0, 0.003)
			var notes := [[t, m, held]]
			if k == pitches.size() - 1 and float(e[3]) > 0.9 and held > 0.2:   # (a mordent)
				notes = [[t, m, 0.05], [t + 0.055, m - 1, 0.045], [t + 0.105, m, held - 0.105]]
			for note: Array in notes:
				var p: int = note[1]
				if not kept.has(p):
					kept[p] = _note(data, "harpsichord", p)
				_sound(out, kept[p], note[0], 1.0, note[2], 0.05)
			var jack: String = _near("harpsichord", "r", m)[0]
			if not jacks.has(jack):
				jacks[jack] = _cut(data, Bank.AT["harpsichord"][jack])
			_sound(out, jacks[jack], t + held, 1.0, 0.3, 0.01)
	return true


# ---------------------------------------------------------------- the bagpipes

const DRONES := [0.5, 0.36, 0.3]   # the bass and the two tenors against the chanter
const SWAP := 0.12                 # s a drone takes to give way to the next


# A drone holds one note for ever, but this band's songs leave the key's home chord: so the piper leans from one
# set of drones to the other as the harmony wants it (segs: which note, when), and what sounds is always in the chord.
static func _drones(data: PackedByteArray, segs: Array, out: PackedFloat32Array, stop: Callable) -> bool:
	var frames := out.size()
	var ramp := int(SWAP * RATE)
	var bass := _cut(data, Bank.AT["bagpipes"]["d43"])
	var tenor := _cut(data, Bank.AT["bagpipes"]["d55"])
	for sg: Array in segs:
		var low := 36 + posmod(int(sg[2]), 12)      # the bass drone's C2..B2; the tenors an octave over it
		var from := int(round(float(sg[0]) * RATE)) - ramp / 2
		var n := int(round(float(sg[1]) * RATE)) + ramp
		for d in 3:
			if stop.call():
				return false
			var src := bass if d == 0 else tenor
			var size := src.size()
			# (the tenors a hair apart, so that they beat slowly against each other as a real pair does)
			var step := pow(2.0, (low - 43) / 12.0) * (1.0012 if d == 2 else 1.0)
			var p := fposmod(from * step + d * size * 0.37, size)
			var k := posmod(from, frames)
			var g: float = DRONES[d]
			for i in n:
				var j := int(p)
				var f := p - j
				var s := lerpf(src[j], src[j + 1 if j + 1 < size else 0], f) * g
				if i < ramp:
					s *= sin(PI * 0.5 * i / ramp)
				elif i >= n - ramp:
					s *= sin(PI * 0.5 * (n - i) / ramp)
				out[k] += s
				p += step
				if p >= size:
					p -= size
				k += 1
				if k >= frames:
					k = 0
	return true


const GRACE := 0.036           # s
const LIFT := 0.007            # s


# The chanter: one unbroken reed, its pitch jumping from hole to hole, silent only where the tune rests. The grace
# notes are the key's home note or its fifth (home = top % 12), the next one above what is being played.
static func _chanter(data: PackedByteArray, events: Array, top: int, out: PackedFloat32Array, rng: RandomNumberGenerator, stop: Callable) -> bool:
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
	# (each hole's reed is a stretch of the recording that goes round without a seam; a finger lifting is LIFT s long)
	var reeds := {}
	var frames := out.size()
	var lift := int(LIFT * RATE)
	var prev_end := -1.0
	var old: PackedFloat32Array
	var old_p := 0.0
	var old_step := 1.0
	for fi in fingers.size():
		if fi % 16 == 0 and stop.call():
			return false
		var f: Array = fingers[fi]
		var m: int = f[2]
		var near := _near("bagpipes", "", m)
		if not reeds.has(near[0]):
			reeds[near[0]] = _cut(data, Bank.AT["bagpipes"][near[0]])
		var reed: PackedFloat32Array = reeds[near[0]]
		var size := reed.size()
		var step := pow(2.0, (m - int(near[1])) / 12.0)
		var p := rng.randf() * (size - 1)
		var start := int(round(float(f[0]) * RATE))
		var n := int(round(float(f[1]) * RATE)) - start
		var fresh := absf(float(f[0]) - prev_end) > 0.002
		var ends: bool = fi + 1 >= fingers.size() or absf(float(fingers[fi + 1][0]) - float(f[1])) > 0.002
		var tail := int(0.03 * RATE) if ends else 0
		for i in n + tail:
			var j := int(p)
			var s := lerpf(reed[j], reed[j + 1 if j + 1 < size else 0], p - j)
			if i < lift:
				var u := float(i) / lift
				if fresh:
					s *= u
				else:
					var oj := int(old_p)
					s = s * sin(PI * 0.5 * u) + old[oj] * cos(PI * 0.5 * u)
					old_p = fposmod(old_p + old_step, old.size())
			if i > n:
				s *= 1.0 - float(i - n) / tail
			out[(start + i) % frames] += s
			p += step
			if p >= size:
				p -= size
		old = reed
		old_p = p
		old_step = step
		prev_end = f[1]
	return true
