# A light that follows the daylight (on at dusk, off at dawn, warming up as it comes on) and/or flickers
# all the time. (Ted's wife's Creative notes, Nov 21.) No randomness: the warm-up and the flicker are hashes
# of the clock and of where the lamp stands, so every screen agrees and seeded tests aren't disturbed.
#
# (Sara, Dec 13: "Each flickering street light should flicker at independent rates." Each lamp's flicker runs at its
# own pace (0.5 to 0.9 of the base rate, from its place) and that pace drifts slowly on its own clock, so no two
# lamps in a row keep step. Flicker is a safety issue (Ted: the bus exhaust "will warrant an epilepsy warning"): every
# change of brightness is a smooth swell, never a cut, and no faster than about one a second, whatever rate a map
# asks for. The bad-bulb street light's cut-outs (2.5 a second to 4%) and the 10-a-second sputter at dusk were
# strobes: now the bulb sags to a glow and recovers, and a lamp coming on warms up over a second and a half.)
extends Node3D

static var darkness := 0.0      # graphics.gd: 0 in daylight, about 0.25 at dusk, 1 at night
const DUSK := 0.2               # lights with a sensor come on from about dusk
const MAX_RATE := 1.0           # changes of brightness a second, at most (flicker safety)

var light: Light3D
var base := 1.0                 # its energy when on
var sensor := true              # follows the daylight (false: always on)
var flicker := 0.0              # flickers this many times a second (0: steady); above 2 a bad bulb that sags
var bad_bulb := false           # sags now and then (a street light's bad bulb) at the pace `flicker` asks, up to MAX_RATE
var _on := -1.0
var _since_on := 99.0
var _seed := 0
var _rate := -1.0               # this lamp's own pace (changes a second; -1 until its first frame)


func setup(l: Light3D, follow_daylight: bool, flicker_hz: float, bad := false) -> void:
	light = l
	base = l.light_energy
	sensor = follow_daylight
	flicker = flicker_hz
	bad_bulb = bad or flicker_hz >= 2.0
	add_child(l)


# (on its first frame, not in _ready: by then the piece it belongs to has been put in its place)
func _init_seed() -> void:
	# (its own number from where it stands, to the centimetre)
	var g := global_position
	_seed = _ihash(roundi(g.x * 100.0) * 73856093 ^ roundi(g.y * 100.0) * 19349663 ^ roundi(g.z * 100.0) * 83492791)
	_rate = minf(flicker, MAX_RATE) * (0.5 + 0.4 * _u(_seed, 1))


# A whole-number hash (no sin hash), and a number 0..1 from it and a salt.
static func _ihash(x: int) -> int:
	x = (x ^ (x >> 16)) * 0x45d9f3b
	x = (x ^ (x >> 16)) * 0x45d9f3b
	return (x ^ (x >> 16)) & 0x7fffffff


static func _u(s: int, k: int) -> float:
	return float(_ihash(s + k * 2654435761) % 100000) / 100000.0


# Smooth value noise at t (one new value a unit), its own stream for the salt k.
func _noise(t: float, k: int) -> float:
	var i := floori(t)
	var f := t - float(i)
	f = f * f * (3.0 - 2.0 * f)
	return lerpf(_u(_seed + i * 7919, k), _u(_seed + (i + 1) * 7919, k), f)


func _process(delta: float) -> void:
	if light == null:
		return
	if _rate < 0.0:
		_init_seed()
	var want := 1.0 if not sensor or darkness >= DUSK else 0.0
	if _on < 0.0:
		_on = want   # (already on when the map loads at night: no warm-up)
	elif want > 0.5 and _on < 0.5:
		_since_on = 0.0   # just came on: warm up
	_on = want
	_since_on += delta
	var e := base * _on
	if _on > 0.5 and _since_on < 1.5:
		# warming up: a dim glow swelling to full over 1.5 s, with one soft dip at its own moment
		var w := smoothstep(0.0, 1.5, _since_on)
		var dip := 1.0 - 0.35 * sin(clampf((_since_on - 0.3 - 0.4 * _u(_seed, 2)) / 0.6, 0.0, 1.0) * PI)
		e *= (0.08 + 0.92 * w) * dip
	if _rate > 0.0 and _on > 0.5:
		# the clock everyone shares (so every screen agrees), at this lamp's own drifting pace
		var now := Time.get_unix_time_from_system()
		var pace := _rate * (0.8 + 0.4 * _noise(now * 0.05, 3))
		var ft := now * pace + _u(_seed, 4) * 50.0
		var v := _noise(ft, 5)
		if bad_bulb:
			# a bad bulb: mostly steady, now and then it sags to a dull glow and swells back
			e *= 1.0 - 0.7 * smoothstep(0.55, 0.95, v)
		else:
			e *= 0.4 + 0.6 * v
	# (Dec 9 night, frame cost: only tell the renderer when something changed; a steady lamp used to rewrite its
	# light every frame, ~75 of them on Muffy's Town)
	if e != _last_e:
		_last_e = e
		light.light_energy = e
		light.visible = e > 0.01


var _last_e := -1.0
