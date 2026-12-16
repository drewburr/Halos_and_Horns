# Full-set auras (Ted, Dec 16: "particle effects only. I think the set should have to include all pieces (with the
# exception of skin color) to be valid for this effect... Every nice set that includes specific pieces for all slots,
# sans Skin (color) should have a unique aura effect"; then "remember to factor flame into the demon's auras"). Looks
# only: no gameplay, no sound, no light.
#   - **Who qualifies** (`full_set`): head, upper and lower all one character's, its own crown (Characters.set_crown:
#     its CROWN, SET_CROWNS, "none" for BARE_CROWN), and its own blessing or flame (Characters.OWN_TRAILS). The skin
#     colour is ignored. A character with no crown or no blessing/flame of its own has no full set.
#   - **Which ones glow** (`AURAS`): one entry per character, so an angel's aura later is one line. `look` picks the
#     shader's branch (0 is a plain one coloured by `colors`, `shape` 0 soft dot / 1 four-pointed glint: an entry
#     with look 0 needs no shader work); `parts` how many sprites of each of the look's parts.
#   - **Nothing sent:** the body is dressed from the outfit every game already has (s_looks), in Characters._build
#     (`dress`), so everyone who sees the body sees its aura.
#   - **Never a giveaway:** it shows only while the body belongs to a player (a "snow_walker" up the tree: the player,
#     everyone else's copy of them, a minion) who is not disguised (`possessed_type` / `form`), not invisible
#     (`_vanished`, `vanish_time`) and shown; or in the Wardrobe's preview (a Wardrobe.Preview up the tree, or a node
#     with meta "set_aura_stage"). Not on the title, the Wardrobe's baked pictures or the tools (`preview` forces it).
#     **Minions show it too** (ON_MINIONS): a minion is a decoy dressed as its owner, and everyone else's game can't
#     tell it from the demon (net_game lists it like any demon and gives it its owner's power-up aura for the same
#     reason), so an aura missing from it would only unmask it on its owner's screen and nowhere else.
#   - **Cheap:** ONE MultiMesh of camera-facing quads a body (54-58 at most here; Low graphics about half), every one
#     placed and moved in the shader from TIME and its own random numbers (INSTANCE_CUSTOM), ONE material per aura (no
#     instance uniforms), no particle systems. The script only leans the whole aura back as the body runs (one transform
#     a frame) and switches it off and on.
#   - **Gentle:** no flashes: every sprite fades in and out over a good part of its life, twinkles are under 1 Hz and
#     shallow, sprites never shrink below ~2 px (they dim instead) and fade out past ~35 m. Premultiplied alpha,
#     fog_disabled (map_fx.gd's lesson: fog over a premul quad draws its square).
#   - The demons' auras echo their own flames (effects.gd FLY_FIRE_SHADER: the same ramps and shapes): the Infernal
#     Dragon (dragonfire: crimson tongues forked and sooty, shed scales), the Magma Golem (magma: gobs crusting over,
#     drips, embers), the Prismatic Fiend (rainbow glints, rainbow tongues), the Frost Demon (frostfire: snowflakes,
#     splintered ice, cold mist).
# Use: Characters._build calls SetAuras.dress(rig, outfit, role). Tools: SetAuras.preview = true.
extends Node3D

const Effects = preload("res://scripts/effects.gd")

# character (Characters.body_piece of the head) -> its aura. Sizes and counts are first guesses, by eye.
const AURAS := {
	# demons (Ted to look these four over before the rest are built)
	"InfernalDragon": {"look": 1, "parts": [14, 34, 6], "label": "Smouldering scales"},   # tongues round his feet, scales, soot
	"MagmaGolem": {"look": 2, "parts": [16, 28, 10], "label": "Lava sputter"},            # gobs hopping, embers, drips
	"PrismaticFiend": {"look": 3, "parts": [42, 16], "label": "Prism orbits"},           # glints on three rings, rainbow tongues
	"FrostDemon": {"look": 4, "parts": [28, 14, 8], "label": "Rime"},                     # snowflakes, ice shards, cold mist
	# Ted, Dec 16 (after the first four): "every set that has a complete set will receive this aura". The rest each have
	# a file of their own in scripts/auras/ (PARTS, LABEL, the shader's HELPERS / VERTEX / FRAGMENT for its LOOK 100
	# branch; every file's header says what its code can use).
	# angels
	"StormSeraph": {"file": "res://scripts/auras/storm_seraph.gd"},
	"GlassSaint": {"file": "res://scripts/auras/glass_saint.gd"},
	"PrismaticSeraph": {"file": "res://scripts/auras/prismatic_seraph.gd"},
	"RisingPhoenix": {"file": "res://scripts/auras/rising_phoenix.gd"},
	"PegasusKnight": {"file": "res://scripts/auras/pegasus_knight.gd"},
	"DoomHerald": {"file": "res://scripts/auras/doom_herald.gd"},
	"LanternGuide": {"file": "res://scripts/auras/lantern_guide.gd"},
	"Alchemist": {"file": "res://scripts/auras/alchemist.gd"},
	"VeiledWarden": {"file": "res://scripts/auras/veiled_warden.gd"},
	"SquirrelAngel": {"file": "res://scripts/auras/squirrel_angel.gd"},
	# demons
	"SkunkDemon": {"file": "res://scripts/auras/skunk_demon.gd"},
	"FoxfireSwindler": {"file": "res://scripts/auras/foxfire_swindler.gd"},
	"DeepLure": {"file": "res://scripts/auras/deep_lure.gd"},
	"ElementalWater": {"file": "res://scripts/auras/elemental_water.gd"},
	"VenomDemon": {"file": "res://scripts/auras/venom_demon.gd"},
	"LanternGhost": {"file": "res://scripts/auras/lantern_ghost.gd"},
	"BogBrute": {"file": "res://scripts/auras/bog_brute.gd"},
	"TheoDemon": {"file": "res://scripts/auras/theo_demon.gd"},
}
const ON_MINIONS := true        # (see the header: false would unmask a minion on its owner's screen only)
const LEAN_PER_MS := 0.05       # radians the aura leans back per m/s the body runs
const LEAN_MAX := 0.42
const LOW_SHARE := 0.55         # sprites kept on Low graphics
const BOX := AABB(Vector3(-1.4, -0.4, -1.4), Vector3(2.8, 3.0, 2.8))   # (rig metres: everything the shader can place)

static var preview := false     # tools: show it with no player or Wardrobe round it
static var _shaders := {}       # look -> Shader
static var _mats := {}          # aura -> ShaderMaterial
static var _quad_mesh: QuadMesh

var aura := ""
var _mmi: MultiMeshInstance3D
var _walker: Node = null
var _stage := false
var _found := false
var _last := Vector3.INF
var _vel := Vector3.ZERO
var _rng := RandomNumberGenerator.new()


# ---------------- who qualifies ----------------

static func _chars() -> GDScript:
	return load("res://scripts/characters.gd")   # (loaded, not preloaded: characters.gd loads this one)


# The character whose full set this outfit is ("" if it isn't one): head, upper and lower that character's, its own
# crown and its own blessing / flame. The skin is never looked at.
static func full_set(o: Dictionary, role: String) -> String:
	var C := _chars()
	var head := str(o.get("head", ""))
	var h: String = C.body_piece(head)
	if h == "" or not C.is_tall(h):
		return ""
	if C.body_piece(str(o.get("upper", ""))) != h or C.body_piece(str(o.get("lower", ""))) != h:
		return ""
	var trail: String = C.own_trail(h, role)
	if trail == "" or str(o.get("trail", "")) != trail:
		return ""
	# (its crown: the head's own set crown, or its first's for a variant head: Vesper wears the Angler's lure)
	var crowns := [str(C.set_crown(head)), str(C.set_crown(h))].filter(func(c): return c != "")
	if crowns.is_empty() or not str(o.get("crown", "")) in crowns:
		return ""
	return h


# The aura this outfit shows ("" none): a full set whose character has one in AURAS.
static func aura_of(o: Dictionary, role: String) -> String:
	var h := full_set(o, role)
	return h if AURAS.has(h) else ""


# The Wardrobe's matching sets of a team that are full sets ([character, its label]): who could have an aura.
static func qualifying(role: String) -> Array:
	var out := []
	var seen := {}
	for e in _chars().matching_sets(role):
		var h := full_set(e[1], role)
		if h != "" and not seen.has(h):
			seen[h] = true
			out.append([h, e[0]])
	return out


# Dresses a body built for this outfit with its aura, if it has one (Characters._build; any thread: the sprites are
# made when it enters the tree). Returns the body.
static func dress(rig: Node3D, o: Dictionary, role: String) -> Node3D:
	if rig == null:
		return rig
	var a := aura_of(o, role)
	if a == "":
		return rig
	var n: Node3D = load("res://scripts/set_auras.gd").new()
	n.name = "SetAura"
	n.aura = a
	rig.add_child(n)
	return rig


# Hidden from view, or looking like a prop: then no aura (it would give a demon away). As frost_trail.gd.
static func hidden_for(w: Node) -> bool:
	if w == null:
		return true
	for field in ["possessed_type", "form"]:
		var v = w.get(field)
		if v != null and str(v) != "":
			return true
	if w.get("_vanished") == true:
		return true
	var vt = w.get("vanish_time")
	return vt != null and float(vt) > 0.0


static func _is_minion(w: Node) -> bool:
	var s = w.get_script()
	return s is Script and (s as Script).resource_path.ends_with("/minion.gd")


# ---------------- drawing ----------------

# An aura's entry, with what its own file says (PARTS, LABEL) folded in.
static func spec_of(a: String) -> Dictionary:
	var spec: Dictionary = (AURAS.get(a, {"look": 0}) as Dictionary).duplicate()
	if spec.has("file"):
		var cm: Dictionary = (load(str(spec["file"])) as GDScript).get_script_constant_map()
		spec["parts"] = cm.get("PARTS", [24])
		spec["label"] = cm.get("LABEL", "")
	return spec


static func material(a: String) -> ShaderMaterial:
	if not _mats.has(a):
		var spec: Dictionary = spec_of(a)
		var look = int(spec.get("look", 0))
		if spec.has("file"):
			look = str(spec["file"])   # (an aura of its own: its branch is LOOK 100, its code in its own file)
		if not _shaders.has(look):
			var sh := Shader.new()
			if look is String:
				var cm: Dictionary = (load(look) as GDScript).get_script_constant_map()
				sh.code = SHADER.replace("const int LOOK = 0;", "const int LOOK = 100;") \
						.replace("// @HELPERS", str(cm.get("HELPERS", ""))) \
						.replace("// @VERTEX", str(cm.get("VERTEX", ""))).replace("// @FRAGMENT", str(cm.get("FRAGMENT", "")))
			else:
				sh.code = SHADER.replace("const int LOOK = 0;", "const int LOOK = %d;" % look)
			_shaders[look] = sh
		var m := ShaderMaterial.new()
		m.shader = _shaders[look]
		m.render_priority = 1
		var cols: Array = spec.get("colors", [])
		if cols.size() > 0:
			m.set_shader_parameter("col_a", Color(cols[0]))
			m.set_shader_parameter("col_b", Color(cols[mini(1, cols.size() - 1)]))
		m.set_shader_parameter("shape", float(spec.get("shape", 0)))
		_mats[a] = m
	return _mats[a]


static func _quad() -> QuadMesh:
	if _quad_mesh == null:
		_quad_mesh = QuadMesh.new()
		_quad_mesh.size = Vector2.ONE
	return _quad_mesh


# Every aura's material drawn once, tiny (fx_warmup.gd puts it in front of a new camera).
static func warm_node() -> Node3D:
	var root := Node3D.new()
	root.scale = Vector3.ONE * 0.002
	for a in AURAS:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = _quad()
		mm.instance_count = (spec_of(a)["parts"] as Array).size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, Transform3D.IDENTITY)
			mm.set_instance_custom_data(i, Color(0.5, 0.5, 0.5, i / 8.0))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = material(a)
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.extra_cull_margin = 4.0
		root.add_child(mmi)
	return root


func _ready() -> void:
	var spec: Dictionary = spec_of(aura) if AURAS.has(aura) else {}
	if spec.is_empty():
		queue_free()
		return
	_rng.seed = hash(aura) ^ get_instance_id()   # (two of the same side by side aren't in step)
	var counts := []
	var total := 0
	for c in spec["parts"]:
		var k: int = maxi(1, int(round(float(c) * (LOW_SHARE if clampi(Effects.quality, 0, 2) == 0 else 1.0))))
		counts.append(k)
		total += k
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _quad()
	mm.instance_count = total
	var i := 0
	for p in counts.size():
		for j in counts[p]:
			# (x: its phase, spread evenly through the part; y, z its own random numbers; w which part)
			mm.set_instance_transform(i, Transform3D.IDENTITY)
			mm.set_instance_custom_data(i, Color((j + _rng.randf()) / counts[p], _rng.randf(), _rng.randf(), p / 8.0))
			i += 1
	_mmi = MultiMeshInstance3D.new()
	_mmi.name = "Sprites"
	_mmi.multimesh = mm
	_mmi.material_override = material(aura)
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_mmi.custom_aabb = BOX
	_mmi.visible = false
	add_child(_mmi)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PARENTED or what == NOTIFICATION_ENTER_TREE:
		_found = false   # (a capsule adopting the built body moves this to it: look again)


func _process(delta: float) -> void:
	step(delta)


# One frame (tests call it themselves).
func step(delta: float) -> void:
	if _mmi == null:
		return
	var on := wanted()
	if _mmi.visible != on:
		_mmi.visible = on
	if not on:
		_last = Vector3.INF
		_vel = Vector3.ZERO
		if transform.basis != Basis.IDENTITY:
			transform.basis = Basis.IDENTITY
		return
	_lean(delta)


# Should it show now?
func wanted() -> bool:
	var p := get_parent() as Node3D
	if p == null or not p.is_visible_in_tree():
		return false
	if preview:
		return true
	if not _found:
		_find()
	if is_instance_valid(_walker):
		if hidden_for(_walker):
			return false
		return ON_MINIONS or not _is_minion(_walker)
	return _stage


func _find() -> void:
	_found = true
	_walker = null
	_stage = false
	var n := get_parent()
	while n != null:
		if n.is_in_group("snow_walker"):
			_walker = n
			return
		if n.has_meta("set_aura_stage") or (n is SubViewportContainer and n.has_method("show_outfit")):
			_stage = true   # (the Wardrobe's preview, and the shrine's, which is the same)
			return
		n = n.get_parent()


# Running, the whole aura leans back from the way the body goes (pivoting at its feet), so what rises streams behind.
func _lean(delta: float) -> void:
	var p := get_parent() as Node3D
	var gp := p.global_position
	if _last != Vector3.INF and delta > 0.0:
		var st := (gp - _last) / delta
		_vel = _vel.lerp(Vector3(st.x, 0.0, st.z), minf(delta * 6.0, 1.0)) if st.length() < 30.0 else Vector3.ZERO
	_last = gp
	var sp := _vel.length()
	var ang := minf(sp * LEAN_PER_MS, LEAN_MAX)
	if ang < 0.004:
		if transform.basis != Basis.IDENTITY:
			transform.basis = Basis.IDENTITY
		return
	var axis := Vector3.UP.cross(-_vel / sp).normalized()
	var r := p.global_transform.basis.orthonormalized()
	transform.basis = r.inverse() * Basis(axis, ang) * r


# The sprites. Each quad's INSTANCE_CUSTOM: x its phase, y and z its own random numbers, w its part / 8. Everything is
# placed in the aura's own space (rig metres: feet at 0, about 1.84 m tall, facing -z), then turned to face the camera
# standing up along the aura's up (it leans when running). A sprite lives `P` seconds and is born again somewhere new
# (per-life random numbers from a whole-number hash of its life's count: no sin hash). Colours are written as seen
# where they are hexes, and as linear HDR in the ramps (copied from effects.gd's FLY_FIRE_SHADER, so they match the
# flames). Premultiplied: ALBEDO = colour * coverage, ALPHA = coverage * (1 - glow).
const SHADER := """
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec4 col_a : source_color = vec4(1.0, 0.92, 0.6, 1.0);
uniform vec4 col_b : source_color = vec4(1.0, 0.7, 0.3, 1.0);
uniform float shape = 0.0;
const int LOOK = 0;
varying vec2 uvv;          // -1..1 across the sprite, y up
varying vec4 md;           // x its age 0..1, y a random number for this life, z look's own (spin, hue), w how much shows
varying float vsz;         // its size (m), for the soft depth fade
varying flat int part;

uint ih(uint x) { x ^= x >> 16u; x *= 2146121005u; x ^= x >> 15u; x *= 2221713035u; x ^= x >> 16u; return x; }
// a number 0..1 for life `cy` of the sprite whose seed is s
float hf(float cy, float s) { return float(ih(uint(int(cy) + 7919) ^ ih(uint(int(s * 65536.0)) + 2654435769u)) & 16777215u) / 16777215.0; }
float h3(vec3 p) { ivec3 c = ivec3(floor(p)); return float(ih(uint(c.x) ^ ih(uint(c.y) ^ ih(uint(c.z) + 374761393u))) & 16777215u) / 16777215.0; }
float vnoise(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1.0, 0.0, 0.0)), f.x), mix(h3(i + vec3(0.0, 1.0, 0.0)), h3(i + vec3(1.0, 1.0, 0.0)), f.x), f.y),
			mix(mix(h3(i + vec3(0.0, 0.0, 1.0)), h3(i + vec3(1.0, 0.0, 1.0)), f.x), mix(h3(i + vec3(0.0, 1.0, 1.0)), h3(i + vec3(1.0, 1.0, 1.0)), f.x), f.y), f.z);
}
vec3 lin(vec3 c) { return pow(max(c, vec3(0.0)), vec3(2.2)); }
// the Prismatic pair's rainbow, as seen: 0 red .. 1 violet
vec3 spectrum(float t) {
	float h = clamp(t, 0.0, 1.0) * 0.8;
	return clamp(abs(fract(h + vec3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
}
vec3 prism_ramp(float k, float hu) {
	vec3 s = pow(spectrum(hu), vec3(2.2));
	s *= 0.75 / (0.35 + dot(s, vec3(0.3, 0.59, 0.11)));
	vec3 c = mix(s * 0.12 + vec3(0.02, 0.0, 0.04), s * 0.75 + vec3(0.02), smoothstep(0.0, 0.3, k));
	c = mix(c, s * 1.5 + vec3(0.03), smoothstep(0.28, 0.62, k));
	return mix(c, mix(s, vec3(1.0, 0.95, 0.88), 0.45) * 2.2, smoothstep(0.84, 1.15, k));
}
vec3 dragon_ramp(float k) {
	vec3 c = mix(vec3(0.018, 0.004, 0.006), vec3(0.3, 0.014, 0.016), smoothstep(0.0, 0.3, k));
	c = mix(c, vec3(1.0, 0.05, 0.03), smoothstep(0.25, 0.62, k));
	c = mix(c, vec3(1.9, 0.38, 0.04), smoothstep(0.74, 0.98, k));
	return mix(c, vec3(2.3, 1.45, 0.35), smoothstep(1.02, 1.25, k));
}
vec3 magma_ramp(float k) {
	vec3 c = mix(vec3(0.12, 0.012, 0.004), vec3(0.75, 0.07, 0.005), smoothstep(0.0, 0.3, k));
	c = mix(c, vec3(1.9, 0.42, 0.03), smoothstep(0.28, 0.6, k));
	c = mix(c, vec3(2.6, 1.45, 0.3), smoothstep(0.6, 0.9, k));
	return mix(c, vec3(3.0, 2.5, 1.2), smoothstep(0.92, 1.15, k));
}
vec3 frost_ramp(float k) {
	vec3 c = mix(vec3(0.04, 0.08, 0.32), vec3(0.15, 0.5, 1.2), smoothstep(0.0, 0.35, k));
	c = mix(c, vec3(0.65, 1.35, 1.9), smoothstep(0.35, 0.7, k));
	return mix(c, vec3(2.1, 2.4, 2.6), smoothstep(0.75, 1.05, k));
}
// crust plates (magma): x how far from the nearest crack, y the plate's own number
vec2 cells(vec2 q) {
	vec2 i = floor(q); vec2 f = fract(q);
	float d1 = 9.0; float d2 = 9.0; float id = 0.0;
	for (int yy = -1; yy <= 1; yy++) {
		for (int xx = -1; xx <= 1; xx++) {
			vec2 g = vec2(float(xx), float(yy));
			vec2 o = vec2(h3(vec3(i + g, 1.7)), h3(vec3(i + g, 4.1))) * 0.8 + 0.1;
			float d = length(g + o - f);
			if (d < d1) { d2 = d1; d1 = d; id = h3(vec3(i + g, 9.3)); } else if (d < d2) { d2 = d; }
		}
	}
	return vec2(d2 - d1, id);
}
// a flame tongue in the sprite (p -1..1, y up): x its value (> 0 inside), y heat; fork 0..1 notches its tip
vec2 tongue(vec2 p, float rnd, float tt, float age, float fork) {
	float y = (p.y + 0.92) / 1.84;
	float n1 = vnoise(vec3(p.x * 1.6 + rnd * 13.0, p.y * 1.4 - tt * 2.6, rnd * 5.0));
	float n2 = vnoise(vec3(p.x * 3.6 - rnd * 7.0, p.y * 3.0 - tt * 4.2, 2.0 + rnd * 3.0));
	float x = p.x * 1.4 + (n1 - 0.5) * 0.8 * y;
	float w = 0.8 * pow(sin(3.14159 * pow(clamp(y, 0.0, 1.0), 0.6)), 0.8);
	float v = 1.0 - abs(x) / max(w, 0.02) - (n2 - 0.35) * 1.1 * y - age * 0.25;
	v -= fork * smoothstep(0.5, 0.95, y) * (1.0 - smoothstep(0.0, 0.2, abs(x))) * 0.8;
	return vec2(v, v * 0.75 + (1.0 - y) * 0.42 - age * 0.55 + (n2 - 0.5) * 0.15);
}

// @HELPERS

void vertex() {
	vec4 c = INSTANCE_CUSTOM;
	part = int(c.w * 8.0 + 0.5);
	float s1 = c.x;
	float s2 = c.y;
	float s3 = c.z;
	float tm = TIME;
	vec3 pc = vec3(0.0, 1.0, 0.0);   // its middle
	float sz = 0.05;                 // its size (m)
	vec2 asp = vec2(1.0);            // its width and height, times sz
	float age = 0.0;
	float rnd = 0.0;
	float ex = 0.0;
	float fade = 1.0;
	float P = 3.0;
	float t = 0.0;
	float cy = 0.0;
	if (LOOK == 1) {
		if (part == 0) {
			// tongues of crimson fire licking up round his feet, forked and sooty at their tips
			P = mix(1.3, 1.9, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + (rnd - 0.5) * 0.6;
			float r = 0.36 + 0.14 * hf(cy, s3 + 0.3);
			sz = 0.26 + 0.2 * hf(cy, s3 + 0.6);
			asp = vec2(0.6, 1.0);
			pc = vec3(cos(an) * r, sz * 0.46, sin(an) * r);
			fade = smoothstep(0.0, 0.3, age) * (1.0 - smoothstep(0.5, 1.0, age));
		} else if (part == 1) {
			// scales shed from his hide, rims glowing, turning over as they spiral up round him and cool
			P = mix(3.6, 5.4, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 1.5 + age * (1.0 + 0.6 * s2);
			float r = 0.34 + 0.16 * rnd + 0.16 * age;
			pc = vec3(cos(an) * r, 0.12 + 0.45 * hf(cy, s3 + 0.5) + age * 1.4, sin(an) * r);
			sz = 0.065 + 0.035 * hf(cy, s3 + 0.9);
			ex = tm * (0.7 + 0.9 * rnd) + rnd * 20.0;   // its tumble (under 1 turn a second)
			fade = smoothstep(0.0, 0.15, age) * (1.0 - smoothstep(0.65, 1.0, age));
		} else {
			// a breath of soot rising off his shoulders and thinning away
			P = mix(3.5, 5.0, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + rnd;
			float r = 0.16 + 0.12 * age;
			pc = vec3(cos(an) * r, 1.25 + 0.1 * rnd + age * 0.7, sin(an) * r);
			sz = 0.14 + 0.22 * age;
			fade = smoothstep(0.0, 0.3, age) * (1.0 - smoothstep(0.4, 0.9, age)) * 0.7;
		}
	} else if (LOOK == 2) {
		if (part == 0) {
			// gobs of lava sputtering up out of the ground round him and falling back, crusting over as they fly
			P = mix(1.6, 2.4, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + rnd * 0.8 + age * 0.5;
			float r = 0.4 + 0.12 * hf(cy, s3 + 0.2) + 0.1 * age;
			float up = 0.3 + 0.35 * hf(cy, s3 + 0.4);
			pc = vec3(cos(an) * r, 0.04 + up * 4.0 * age * (1.0 - age), sin(an) * r);
			sz = 0.075 + 0.04 * hf(cy, s3 + 0.7);
			asp = vec2(0.9, 1.15);
			ex = age;
			fade = smoothstep(0.0, 0.12, age) * (1.0 - smoothstep(0.72, 1.0, age));
		} else if (part == 1) {
			// embers floating up off him, wandering, cooling from yellow to a dull red
			P = mix(2.6, 4.0, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 2.0;
			float r = 0.3 + 0.28 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r + sin(age * 5.0 + rnd * 9.0) * 0.06, 0.08 + age * 1.6 + 0.4 * hf(cy, s3 + 0.6), sin(an) * r + cos(age * 4.0 + rnd * 7.0) * 0.06);
			sz = 0.032 + 0.018 * hf(cy, s3 + 0.8);
			fade = smoothstep(0.0, 0.15, age) * (1.0 - smoothstep(0.6, 1.0, age));
		} else {
			// beads of lava welling up on him, swelling, then dropping to the ground
			P = mix(2.2, 3.2, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 3.0;
			float r = 0.28 + 0.1 * hf(cy, s3 + 0.3);
			float y0 = 0.75 + 0.7 * hf(cy, s3 + 0.5);
			float tf = max(age - 0.3, 0.0) * P;
			float y = max(y0 - 2.6 * tf * tf, 0.02);
			pc = vec3(cos(an) * r, y, sin(an) * r);
			sz = 0.05 * (0.6 + 0.4 * smoothstep(0.0, 0.3, age));
			asp = vec2(1.0, 1.0 + min(5.2 * tf, 1.4));   // drawn out as it falls
			fade = smoothstep(0.0, 0.2, age) * (1.0 - smoothstep(0.0, 0.18, 0.02 - y + 0.18)) * (1.0 - smoothstep(0.85, 1.0, age));
		}
	} else if (LOOK == 3) {
		if (part == 0) {
			// glints of every colour going round him on three tilted rings, each ring a rainbow, turning slowly
			int ring = int(s3 * 3.0);
			float w = ring == 0 ? 0.45 : (ring == 1 ? -0.36 : 0.28);
			float an = s1 * 6.2832 + tm * w;
			float r = ring == 0 ? 0.55 : (ring == 1 ? 0.6 : 0.5);
			vec3 q = vec3(cos(an) * r, 0.0, sin(an) * r);
			float ti = ring == 0 ? 0.42 : (ring == 1 ? -0.38 : 0.16);
			if (ring == 1) { q = vec3(q.x * cos(ti) - q.y * sin(ti), q.x * sin(ti) + q.y * cos(ti), q.z); }
			else { q = vec3(q.x, q.y * cos(ti) - q.z * sin(ti), q.y * sin(ti) + q.z * cos(ti)); }
			pc = q + vec3(0.0, ring == 0 ? 1.05 : (ring == 1 ? 1.2 : 0.7), 0.0);
			sz = 0.075 + 0.035 * s2;
			ex = fract(s1 + tm * 0.025);   // its hue: the ring's rainbow drifting round it (40 s)
			rnd = s2;
			fade = 0.85 + 0.15 * sin(tm * 3.6 + s2 * 40.0);   // (a slow, shallow twinkle: 0.6 Hz)
		} else {
			// little rainbow tongues rising off him, red at his feet to violet over his head
			P = mix(2.2, 3.2, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 2.0;
			float r = 0.28 + 0.16 * hf(cy, s3 + 0.4);
			pc = vec3(cos(an) * r, 0.15 + age * 1.9, sin(an) * r);
			sz = 0.16 + 0.08 * hf(cy, s3 + 0.7);
			asp = vec2(0.55, 1.0);
			ex = clamp(pc.y / 2.1, 0.0, 1.0);
			fade = smoothstep(0.0, 0.25, age) * (1.0 - smoothstep(0.55, 1.0, age));
		}
	} else if (LOOK == 4) {
		if (part == 0) {
			// snowflakes drifting down round him, swaying and turning
			P = mix(4.5, 6.5, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s3 * 6.2832 + rnd * 2.0 + age * 0.6;
			float r = 0.26 + 0.34 * hf(cy, s3 + 0.3);
			pc = vec3(cos(an) * r + sin(age * 7.0 + rnd * 9.0) * 0.07, 2.05 - age * 2.0, sin(an) * r);
			sz = 0.06 + 0.035 * hf(cy, s3 + 0.6);
			ex = tm * (0.4 + 0.5 * rnd) + rnd * 6.0;
			fade = smoothstep(0.0, 0.15, age) * (1.0 - smoothstep(0.82, 1.0, age));
		} else if (part == 1) {
			// splinters of ice going slowly round him at his middle, turning end over end
			float an = s1 * 6.2832 + tm * (0.3 + 0.12 * s2);
			float r = 0.5 + 0.07 * sin(tm * 0.5 + s2 * 6.0);
			pc = vec3(cos(an) * r, 0.55 + s3 * 0.95 + 0.06 * sin(tm * 0.7 + s1 * 9.0), sin(an) * r);
			sz = 0.1 + 0.05 * s2;
			ex = tm * (0.35 + 0.3 * s3) + s2 * 6.0;   // its turn
			rnd = s2;
			fade = 1.0;
		} else {
			// cold mist rolling off him along the ground, spreading and thinning
			P = mix(3.2, 4.6, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
			float an = s1 * 6.2832 + rnd;
			float r = 0.22 + 0.4 * age;
			pc = vec3(cos(an) * r, 0.1 + 0.05 * rnd, sin(an) * r);
			sz = 0.32 + 0.3 * age;
			asp = vec2(1.0, 0.6);
			fade = smoothstep(0.0, 0.3, age) * (1.0 - smoothstep(0.5, 1.0, age));
		}
	} else if (LOOK == 100) {
// @VERTEX
	} else {
		// the plain aura (an AURAS entry with look 0): motes in its colours spiralling up round the body
		P = mix(2.6, 4.0, s2); t = tm / P + s1; cy = floor(t); age = fract(t); rnd = hf(cy, s3);
		float an = s3 * 6.2832 + rnd * 1.5 + age * 1.2;
		float r = 0.34 + 0.18 * hf(cy, s3 + 0.3);
		pc = vec3(cos(an) * r, 0.1 + age * 1.8, sin(an) * r);
		sz = (shape > 0.5 ? 0.08 : 0.045) + 0.02 * hf(cy, s3 + 0.6);
		fade = smoothstep(0.0, 0.2, age) * (1.0 - smoothstep(0.6, 1.0, age));
	}
	// to the camera: its middle in view space, the quad standing up along the aura's own up
	vec3 vc = (MODELVIEW_MATRIX * vec4(pc, 1.0)).xyz;
	float s = sz * length(MODEL_MATRIX[1].xyz);
	float dist = max(-vc.z, 0.05);
	float px = 2.0 * dist / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);   // a pixel, in metres, there
	float lo = min(asp.x, asp.y);
	float k = max(1.0, px * 2.0 / max(s * lo, 1e-5));   // (never under ~2 px: it dims instead of twinkling)
	fade *= 1.0 / (k * k) * (1.0 - smoothstep(25.0, 38.0, dist));
	vec3 upv = (MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	vec2 u2 = length(upv.xy) > 1e-4 ? normalize(upv.xy) : vec2(0.0, 1.0);
	vec2 r2 = vec2(u2.y, -u2.x);
	vec2 o = VERTEX.xy;
	uvv = o * 2.0;
	VERTEX = vc + vec3((r2 * o.x * asp.x + u2 * o.y * asp.y) * s * k, 0.0);
	vsz = s * k * max(asp.x, asp.y);
	md = vec4(age, rnd, ex, fade);
}

void fragment() {
	vec2 p = uvv;
	float age = md.x;
	float rnd = md.y;
	float tm = TIME;
	float a = 0.0;       // coverage
	vec3 col = vec3(0.0);
	float glow = 0.6;    // the share that adds light rather than covering
	float r2 = dot(p, p);
	if (LOOK == 1) {
		if (part == 0) {
			vec2 f = tongue(p, rnd, tm * (1.1 + 0.5 * rnd), age, 1.0);
			a = smoothstep(0.0, 0.3, f.x);
			col = dragon_ramp(f.y);
			glow = 0.3 + 0.62 * smoothstep(0.5, 1.1, f.y);   // (as his flame: the crimson covers, deep red by day)
		} else if (part == 1) {
			// a scale: a dark plate of his hide, almond-shaped, a keel down its middle, its edge glowing like his ember
			// seams; tilted its own way, turning over slowly (the hot underside a little brighter)
			float cs = cos(md.z);
			float tl = rnd * 6.2832;
			vec2 q = vec2(p.x * cos(tl) - p.y * sin(tl), p.x * sin(tl) + p.y * cos(tl));
			q.x /= max(abs(cs), 0.16);
			float d = max(length(q - vec2(0.5, 0.0)), length(q + vec2(0.5, 0.0))) - 0.95;   // (two circles: a lens)
			float rim = smoothstep(-0.2, -0.04, d);
			float keel = exp(-abs(q.x) * 16.0) * 0.18;
			float heat = 1.0 - age * 0.7;
			float h = (rim * 0.75 + keel) * heat + (cs < 0.0 ? 0.24 : 0.14);
			a = 1.0 - smoothstep(-0.03, 0.02, d);
			col = dragon_ramp(h);
			glow = 0.1 + 0.75 * rim * heat;
		} else {
			// soot: a soft dark puff, a dull ember glow in its heart while it's young
			float b = vnoise(vec3(p * 1.8 + rnd * 20.0, tm * 0.4 + rnd * 3.0));
			float e = length(p) * 1.4 + (b - 0.5) * 0.8;
			a = (1.0 - smoothstep(0.25, 0.95, e)) * 0.45;
			col = mix(vec3(0.012, 0.008, 0.008), vec3(0.05, 0.03, 0.03), b) + vec3(0.6, 0.06, 0.02) * (1.0 - smoothstep(0.0, 0.35, age)) * (1.0 - smoothstep(0.0, 0.6, e)) * 0.4;
			glow = 0.08;
		}
	} else if (LOOK == 2) {
		if (part == 0) {
			// a gob of lava, its skin cooling into dark plates of crust one by one, the cracks between them glowing
			vec2 q = vec2(p.x * 1.1, p.y * (p.y > 0.0 ? 0.85 : 1.1));
			float wob = (vnoise(vec3(p * 2.2 + rnd * 9.0, tm * 1.2)) - 0.5) * 0.3;
			float v = 1.0 - length(q) / 0.78 + wob;
			vec2 cc = cells(p * 2.4 + rnd * 17.0);
			float crust = smoothstep(0.25, 0.8, md.z * 1.2 + (cc.y - 0.5) * 0.6) * smoothstep(0.05, 0.16, cc.x) * smoothstep(0.0, 0.25, v);
			float h = v * 0.62 + 0.32 - md.z * 0.25;
			a = smoothstep(0.0, 0.18, v);
			col = mix(magma_ramp(h), mix(vec3(0.022, 0.016, 0.014), vec3(0.09, 0.07, 0.062), cc.y), crust);
			glow = (0.5 + 0.4 * smoothstep(0.3, 1.0, h)) * (1.0 - crust);
		} else if (part == 1) {
			a = exp(-r2 * 6.0) * 0.4 + exp(-r2 * 26.0);
			col = magma_ramp(1.05 - age * 0.6);
			glow = 0.9;
		} else {
			// a drop of lava, drawn out above
			float r3 = p.x * p.x + p.y * p.y * (p.y > 0.0 ? 0.35 : 1.0);
			a = exp(-r3 * 7.0) * 0.4 + exp(-r3 * 28.0);
			col = magma_ramp(0.95 - age * 0.3);
			glow = 0.8;
		}
	} else if (LOOK == 3) {
		if (part == 0) {
			// a four-pointed glint of one colour of the rainbow
			a = exp(-r2 * 9.0) * 0.35 + exp(-r2 * 40.0) + (exp(-abs(p.x) * 16.0 - abs(p.y) * 2.6) + exp(-abs(p.y) * 16.0 - abs(p.x) * 2.6)) * 0.6;
			col = prism_ramp(0.62 + exp(-r2 * 40.0) * 0.4, md.z);
			glow = 0.9;
		} else {
			vec2 f = tongue(p, rnd, tm * (1.0 + 0.4 * rnd), age, 0.0);
			a = smoothstep(0.0, 0.35, f.x);
			col = prism_ramp(f.y + 0.08, md.z);
			glow = 0.55 + 0.4 * smoothstep(0.3, 1.0, f.y);
		}
	} else if (LOOK == 4) {
		if (part == 0) {
			// a snowflake: six fine arms with a little bar across each, turning
			float ang = md.z;
			a = exp(-r2 * 30.0) * 0.6;
			for (int i = 0; i < 3; i++) {
				vec2 d = vec2(cos(ang + float(i) * 1.0472), sin(ang + float(i) * 1.0472));
				float al = dot(p, d);
				float ac = dot(p, vec2(-d.y, d.x));
				a += exp(-abs(ac) * 24.0 - abs(al) * 2.2) * 0.8;
				a += exp(-abs(abs(al) - 0.42) * 22.0 - abs(ac) * 8.0) * 0.35;   // (the bars)
			}
			a = min(a, 1.0) * (1.0 - smoothstep(0.7, 0.98, length(p)));
			col = frost_ramp(0.85);
			glow = 0.6;
		} else if (part == 1) {
			// a splinter of ice: a long thin six-sided crystal, two facets lit differently, a bright edge
			float ang = md.z;
			vec2 q = vec2(p.x * cos(ang) - p.y * sin(ang), p.x * sin(ang) + p.y * cos(ang));
			float d = max(abs(q.x) * 3.2 + abs(q.y) * 0.62, abs(q.y)) ;
			a = 1.0 - smoothstep(0.82, 0.9, d);
			float facet = q.x > 0.0 ? 0.55 : 0.85;
			float edge = smoothstep(0.62, 0.84, d) * 0.5 + exp(-abs(q.x) * 40.0) * 0.4;
			col = frost_ramp(facet * 0.7 + edge * 0.5 + 0.05 * sin(tm * 2.4 + rnd * 30.0));
			glow = 0.4 + 0.4 * edge;
			a *= 0.85;
		} else {
			// cold mist: a soft pale billow
			float b = vnoise(vec3(p * 1.6 + rnd * 20.0, tm * 0.35 + rnd * 3.0)) * 0.65 + vnoise(vec3(p * 3.8 + 7.0, tm * 0.5)) * 0.35;
			float e = length(p) * 1.35 + (b - 0.5) * 0.8;
			a = (1.0 - smoothstep(0.2, 0.95, e)) * 0.35;
			col = lin(vec3(0.7, 0.82, 0.96)) * (0.5 + 0.2 * b);   // (unshaded: kept dim, or it glows white at night)
			glow = 0.15;
		}
	} else if (LOOK == 100) {
// @FRAGMENT
	} else {
		// the plain aura: a soft dot, or a four-pointed glint
		a = exp(-r2 * 6.0) * 0.45 + exp(-r2 * 26.0);
		if (shape > 0.5) {
			a = exp(-r2 * 9.0) * 0.35 + exp(-r2 * 40.0) + (exp(-abs(p.x) * 16.0 - abs(p.y) * 2.6) + exp(-abs(p.y) * 16.0 - abs(p.x) * 2.6)) * 0.6;
		}
		col = mix(col_a.rgb, col_b.rgb, rnd) * (1.0 + 0.6 * exp(-r2 * 30.0));
		glow = 0.85;
	}
	// everything gone well inside its square (r < 1 here); melting softly into whatever it touches
	a *= 1.0 - smoothstep(0.9, 1.0, max(abs(p.x), abs(p.y)));
	vec4 sv = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_tex, SCREEN_UV).r, 1.0);
	a *= clamp((VERTEX.z - sv.z / sv.w) / max(0.4 * vsz, 0.02), 0.0, 1.0);
	a = clamp(a * md.w, 0.0, 1.0);
	if (a < 0.002) {
		discard;
	}
	ALBEDO = col * a;
	ALPHA = a * (1.0 - glow);
}
"""
