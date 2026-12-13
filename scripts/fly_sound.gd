# A demon's flight sound (Ted, Dec 13: "a more robust, rich sound. And, more importantly, it needs to make the
# sound no matter how briefly/little you press the fly button"). Synthesized here, never samples (as music.gd and
# the taunts are). Two sounds:
#   - the BURST, played whole on every take-off however short: a low "fwoomp" as the flames catch, one big wing
#     down-stroke whooshing up and away (its filter swept high, then falling, like something rushing past), a swell
#     of flame roar and a spit of crackles; under a second, then it rings out.
#   - the LOOP for sustained flight (3 s, seamless): a low rumble and a 55 Hz body, a roar of flame that breathes
#     with turbulence, wing beats twice a second (a heavy down-stroke whoosh, a softer up-stroke), air rushing past
#     that slowly swings up and down in pitch and loudness (the Doppler-ish movement), and sparse crackling sparks.
#     It fades in under the burst and fades out smoothly on release.
# One FlySound node per flier: main.gd's own (plain AudioStreamPlayers; `source` polled every physics tick so even a
# one-tick flight is heard) and remote_player.gd's (3D players; `on` set from the flying flag already in each state
# update: no new network traffic). The streams are built once, in the background at start-up (`warm`).
extends Node3D

const BgTasks = preload("res://scripts/bg_tasks.gd")

const RATE := 22050
const LOOP_SECONDS := 3.0
const BURST_SECONDS := 0.95
const FADE_IN := 0.55          # seconds for the loop to come up to full under the burst
const FADE_OUT := 0.6          # ... and to die away after letting go
const REARM := 0.18            # off at least this long before the next take-off bursts again (an empty Hatred
                               # bar flips flying on and off every few frames: that must not machine-gun bursts)

var on := false                # remote fliers: set from the network's flying flag
var source := Callable()       # our own flier: returns whether we fly (polled each physics tick)
var _loop_player: Node
var _burst_player: Node
var _gain := 0.0
var _off_for := 99.0
var _was_on := false
var _base_loop := -10.0
var _base_burst := -6.0

static var _streams: Array = []
static var _lock := Mutex.new()


# spatial: 3D players heard from where this node is (other people's demons); otherwise plain ones (our own).
func setup(spatial: bool, loudness_db := 0.0) -> void:
	_base_loop = (-3.0 if spatial else -10.0) + loudness_db
	_base_burst = (-1.0 if spatial else -6.0) + loudness_db
	for i in 2:
		var p: Node
		if spatial:
			var p3 := AudioStreamPlayer3D.new()
			p3.unit_size = 10.0      # (as the old wing loop: loud enough to hear across a room)
			p3.max_distance = 60.0
			p3.bus = "SFX"
			p3.max_polyphony = 2 if i == 1 else 1
			p = p3
		else:
			var p2 := AudioStreamPlayer.new()
			p2.bus = "SFX"
			p2.max_polyphony = 2 if i == 1 else 1   # (a quick second take-off layers over the first's tail)
			p = p2
		add_child(p)
		if i == 0:
			_loop_player = p
		else:
			_burst_player = p
	_loop_player.set("volume_db", -80.0)
	_burst_player.set("volume_db", _base_burst)


func _physics_process(delta: float) -> void:
	if _loop_player == null:
		return
	var now_on := on
	if source.is_valid():
		now_on = bool(source.call())
	if now_on and not _was_on and _off_for >= REARM:
		_ready_streams()
		_burst_player.call("play")
	if now_on:
		_off_for = 0.0
		if not _loop_player.get("playing"):
			_ready_streams()
			_loop_player.call("play")
		_gain = minf(_gain + delta / FADE_IN, 1.0)
	else:
		_off_for += delta
		_gain = maxf(_gain - delta / FADE_OUT, 0.0)
	_was_on = now_on
	if _gain <= 0.0:
		if _loop_player.get("playing"):
			_loop_player.call("stop")
		_loop_player.set("volume_db", -80.0)
	else:
		var g := _gain * _gain * (3.0 - 2.0 * _gain)   # (an S-curve: no step at either end)
		_loop_player.set("volume_db", _base_loop + linear_to_db(maxf(g, 0.0001)))


func _ready_streams() -> void:
	if _loop_player.get("stream") == null:
		var s := streams()
		_loop_player.set("stream", s[0])
		_burst_player.set("stream", s[1])


# Start building the sounds on a worker (main.gd at start-up), so the first take-off doesn't wait for them.
static func warm() -> void:
	if _streams.is_empty():
		BgTasks.add(func(): streams(), "fly sounds")


# [loop, burst]. Built once; a second caller waits for the first.
static func streams() -> Array:
	_lock.lock()
	if _streams.is_empty():
		_streams = [_wav(_make_loop(), true), _wav(_make_burst(), false)]
	var s := _streams
	_lock.unlock()
	return s


# ---------------------------------------------------------------- synthesis

static func _a(fc: float) -> float:   # one-pole low-pass coefficient
	return 1.0 - exp(-TAU * fc / RATE)


static func _rms(v: PackedFloat32Array) -> float:
	var s := 0.0
	for x in v:
		s += x * x
	return sqrt(s / maxf(v.size(), 1.0))


# Add `layer` into `mix` at loudness `rms`.
static func _add(mix: PackedFloat32Array, layer: PackedFloat32Array, rms: float) -> void:
	var k := rms / maxf(_rms(layer), 0.00001)
	for i in mix.size():
		mix[i] += layer[i] * k


# Wing beat envelope at phase ph (0..1 of one beat): a heavy down-stroke, then a softer up-stroke.
static func _beat(ph: float) -> float:
	var down := pow(sin(PI * clampf(ph / 0.42, 0.0, 1.0)), 2.0)
	var up := 0.35 * pow(sin(PI * clampf((ph - 0.5) / 0.38, 0.0, 1.0)), 2.0)
	return down + up


static func _make_loop() -> PackedFloat32Array:
	var n := int(RATE * LOOP_SECONDS)
	var m := int(RATE * 0.3)            # extra at the end, folded back over the start so the loop has no seam
	var total := n + m
	var rng := RandomNumberGenerator.new()   # its own dice: building a sound mustn't shift the game's random numbers
	rng.seed = 6660613
	var rumble := PackedFloat32Array(); rumble.resize(total)
	var roar := PackedFloat32Array(); roar.resize(total)
	var wings := PackedFloat32Array(); wings.resize(total)
	var air := PackedFloat32Array(); air.resize(total)
	var drone := PackedFloat32Array(); drone.resize(total)
	var crackle := PackedFloat32Array(); crackle.resize(total)
	var r1 := 0.0; var r2 := 0.0
	var lo := 0.0; var hi := 0.0
	var turb := 0.0
	var a80 := _a(80.0); var a180 := _a(180.0); var a900 := _a(900.0); var a25 := _a(2.5)
	var a110 := _a(110.0); var a1200 := _a(1200.0)
	var wl := 0.0; var wb := 0.0        # wing whoosh: state-variable filter (low, band)
	var al := 0.0; var ab := 0.0        # air rush: the same
	var thump := 0.0
	var ph := 0.0
	var pop := 0.0; var pop_k := 0.0; var pop_hp := 0.0
	var beats := 6                      # two a second
	var strength := PackedFloat32Array()
	for k in beats:
		strength.append(rng.randf_range(0.8, 1.0))
	for i in total:
		var t := float(i) / RATE
		var u := fmod(t / LOOP_SECONDS, 1.0)
		var w := rng.randf_range(-1.0, 1.0)
		# low rumble: noise twice low-passed at 80 Hz
		r1 += a80 * (w - r1)
		r2 += a80 * (r1 - r2)
		# flame roar: noise between ~180 and ~900 Hz, breathing with slow turbulence
		lo += a180 * (w - lo)
		hi += a900 * (w - hi)
		turb += a25 * (rng.randf_range(-1.0, 1.0) - turb)
		# wing beats
		var bp := fmod(u * beats, 1.0)
		var bi := int(u * beats) % beats
		var e := _beat(bp) * strength[bi]
		var fc := 260.0 + 1250.0 * e
		var f := 2.0 * sin(PI * fc / RATE)
		var w2 := rng.randf_range(-1.0, 1.0)
		wl += f * wb
		var wh := w2 - wl - 0.85 * wb
		wb += f * wh
		thump += a110 * (w2 - thump)
		# air rushing past: band noise whose pitch and loudness swing slowly (once a loop: seamless)
		var swing := sin(TAU * u)
		var fa := 1700.0 * pow(2.0, 0.55 * swing)
		var fa_k := 2.0 * sin(PI * fa / RATE)
		al += fa_k * ab
		var ah := rng.randf_range(-1.0, 1.0) - al - 1.1 * ab
		ab += fa_k * ah
		# body: 55 Hz and its octave, gently bent (the bend averages out over a loop, so the tone loops whole)
		ph += TAU * 55.0 * (1.0 + 0.03 * sin(TAU * u)) / RATE
		var body := sin(ph) + 0.35 * sin(2.0 * ph) + 0.12 * sin(3.0 * ph)
		# crackles: sparse sharp pops
		if pop < 0.002 and rng.randf() < 16.0 / RATE:
			pop = rng.randf_range(0.3, 1.0)
			pop_k = exp(-1.0 / (RATE * rng.randf_range(0.002, 0.006)))
		pop *= pop_k
		var pw := rng.randf_range(-1.0, 1.0)
		pop_hp += a1200 * (pw - pop_hp)
		rumble[i] = r2 * (0.8 + 0.35 * e)
		roar[i] = (hi - lo) * clampf(0.75 + 30.0 * turb, 0.3, 1.3)
		wings[i] = wb * e + thump * e * e * 1.6
		air[i] = ab * (0.65 + 0.35 * sin(TAU * u + 0.6))
		drone[i] = body * (0.75 + 0.25 * e)
		crackle[i] = (pw - pop_hp) * pop
	var mix := PackedFloat32Array(); mix.resize(total)
	_add(mix, rumble, 0.13)
	_add(mix, roar, 0.10)
	_add(mix, wings, 0.15)
	_add(mix, air, 0.045)
	_add(mix, drone, 0.075)
	_add(mix, crackle, 0.03)
	# fold the tail back over the start (equal-power), then keep n samples
	for j in m:
		var x := float(j) / m
		mix[j] = mix[j] * sin(x * PI * 0.5) + mix[n + j] * cos(x * PI * 0.5)
	mix.resize(n)
	return _finish(mix)


static func _make_burst() -> PackedFloat32Array:
	var n := int(RATE * BURST_SECONDS)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6660614
	var thump := PackedFloat32Array(); thump.resize(n)
	var whoosh := PackedFloat32Array(); whoosh.resize(n)
	var roar := PackedFloat32Array(); roar.resize(n)
	var crackle := PackedFloat32Array(); crackle.resize(n)
	var ph := 0.0
	var nl := 0.0
	var wl := 0.0; var wb := 0.0
	var lo := 0.0; var hi := 0.0
	var pop := 0.0; var pop_k := 0.0; var pop_hp := 0.0
	var a220 := _a(220.0); var a160 := _a(160.0); var a1000 := _a(1000.0); var a1200 := _a(1200.0)
	for i in n:
		var t := float(i) / RATE
		# the flames catching: a falling sine thump with a puff of low noise
		var fq := 45.0 + 95.0 * exp(-t / 0.08)
		ph += TAU * fq / RATE
		var w := rng.randf_range(-1.0, 1.0)
		nl += a220 * (w - nl)
		var env_t := minf(t / 0.006, 1.0) * exp(-t / 0.14)
		thump[i] = (sin(ph) + nl * 2.5) * env_t
		# one big down-stroke: the filter sweeps up fast, then falls away (rushing past)
		var rise := smoothstep(0.0, 0.13, t)
		var fall := exp(-maxf(t - 0.13, 0.0) / 0.28)
		var fc := 300.0 + 2000.0 * rise * fall + 200.0 * (1.0 - fall)
		var f := 2.0 * sin(PI * fc / RATE)
		var w2 := rng.randf_range(-1.0, 1.0)
		wl += f * wb
		var wh := w2 - wl - 0.7 * wb
		wb += f * wh
		var env_w := smoothstep(0.0, 0.05, t) * exp(-maxf(t - 0.12, 0.0) / 0.22)
		whoosh[i] = wb * env_w
		# a swell of flame roar
		lo += a160 * (w - lo)
		hi += a1000 * (w - hi)
		var env_r := smoothstep(0.0, 0.07, t) * exp(-t / 0.35)
		roar[i] = (hi - lo) * env_r
		# a spit of crackles, thinning out
		if pop < 0.002 and rng.randf() < 45.0 * exp(-t / 0.3) / RATE:
			pop = rng.randf_range(0.4, 1.0)
			pop_k = exp(-1.0 / (RATE * rng.randf_range(0.0015, 0.005)))
		pop *= pop_k
		var pw := rng.randf_range(-1.0, 1.0)
		pop_hp += a1200 * (pw - pop_hp)
		crackle[i] = (pw - pop_hp) * pop
	var mix := PackedFloat32Array(); mix.resize(n)
	_add(mix, thump, 0.16)
	_add(mix, whoosh, 0.15)
	_add(mix, roar, 0.09)
	_add(mix, crackle, 0.035)
	for i in n:   # ring out to nothing over the last tenth of a second
		var left := float(n - i) / (RATE * 0.1)
		if left < 1.0:
			mix[i] *= left
	return _finish(mix)


# A soft limit, then to 90% of full scale.
static func _finish(mix: PackedFloat32Array) -> PackedFloat32Array:
	var peak := 0.00001
	for i in mix.size():
		mix[i] = tanh(mix[i] * 1.6) / 1.6
		peak = maxf(peak, absf(mix[i]))
	var k := 0.9 / peak
	for i in mix.size():
		mix[i] *= k
	return mix


static func _wav(mix: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(mix.size() * 2)
	for i in mix.size():
		data.encode_s16(i * 2, int(clampf(mix[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = mix.size()
	return wav
