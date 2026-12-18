# Heavenly / Hellish Town building E (the wide three-storey shop: a shopfront of two display bays either side of a
# middle door, a canvas awning, five windows on each upper floor, a flat roof behind a coped parapet;
# town_buildings.gd "E"). holy_houses.gd builds and recolours it, then calls build() here for the ornaments and
# adjust() for the walls and windows. Placed off town_buildings.gd's own numbers (metres, front +z, origin bottom
# middle; the built model is exactly those metres): front wall z 2.362, sides x +-4.5, back z -3.038; string courses
# 3.38..3.83 and 6.53..6.98 (corona face 0.225 out); first-floor windows 4.09..5.39 under gauged-brick heads (to 5.63),
# second-floor 7.24..8.54 under stone lintels with keystones (to 8.78), both at x -3.6 / -1.8 / 0 / 1.8 / 3.6; the top
# cornice 9.68..10.125 (corona 0.225 out, the coping's flat top at 10.125 from 0.27 behind the face to 0.175 in
# front); the shop door at x 0 (1.04 wide, its board 0.307 back), the fascia 2.36..2.72 (its face 2.382); the awning
# from 3.37 at the wall to its valance 0.9 out.
#   heaven: the walls white painted brick (Morning) or honey ashlar (Gilded), clean; gilt beads along both string
#     courses and the cornice's lip, a gilt frieze band under the cornice; a gilt arched hood with a sun boss over each
#     first-floor window and a haloed sun roundel between them; gilt keystones with little wings on the second floor;
#     the shop door between two gilt colonnettes, a white panelled door with a halo knocker, a winged halo on the
#     fascia over it; a sky-blue (or gold) shopfront and awning; on the parapet a marble plinth carrying a gilt
#     sunburst halo with spread wings, gilt finials along the coping, urn finials with halos on the corners; every
#     window glows warm (the rooms still seen behind the glass).
#   hell: the walls black-red (Charred) or blood-red (Hellstone) brick whose mortar and cracks glow ember in patches
#     (the town shader with an ember pass); bone horns growing out of the parapet's four corners, a row of bone spines
#     along the front and side copings, a basalt crest in the middle with a skull and two great horns; fangs under
#     the top cornice and the upper string course; horned skulls on iron cartouches over the second-floor keystones,
#     iron bars over the first-floor windows; a tusk door frame round a charred, iron-strapped door, lava light under
#     it, a horned skull on the fascia; chains swagged along the fascia; an oxblood awning; every window lava-lit.
# Every piece is sunk a few mm into what it stands on or against (no coplanar faces, nothing floating).
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const ZF := 2.362         # the front wall's face
const ZB := -3.038        # the back wall's face
const XW := 4.5           # the side walls
const TOP := 10.125       # the parapet's top
const CZ := 2.31          # the front coping's middle (2.092..2.537)
const BZ := -3.0          # the back coping's middle
const WIN_X := [-3.6, -1.8, 0.0, 1.8, 3.6]
const W1 := [4.09, 5.39]  # first-floor window opening (sill, head)
const W2 := [7.24, 8.54]
const FASCIA_Z := 2.382   # the fascia board's face (2.36..2.72)
const DOOR_Z := 2.055     # the dark board at the lobby's back (the door's place), x +-0.52, 0.142..2.247

const GOLD := Color(0.96, 0.8, 0.42)
const MARBLE := Color(0.95, 0.93, 0.89)
const BONE := Color(0.86, 0.8, 0.68)
const IVORY := Color(0.92, 0.87, 0.74)
const HORN_TIP := Color(0.16, 0.12, 0.1)
const IRON := Color(0.13, 0.11, 0.1)
const CHAR := Color(0.12, 0.08, 0.07)
const BASALT := Color(0.16, 0.12, 0.11)


static func build(k, hv: bool, _look: int) -> void:
	if hv:
		_heaven(k)
	else:
		_hell(k)


static func material(_bucket: String) -> Material:
	return HH._mat("horn")   # (own_skull: the crypt's relief skulls, in a SurfaceTool of their own: they carry UV2)


# ---------------------------------------------------------------- the building itself

# The town building's own colours (as seen) for each part, the walls' kind of surface (the town shader's mode, in the
# alpha) where it changes, the solid parts' material (heaven: the clean town shader; hell: the town shader with an
# ember pass in the mortar and cracks) and the glass's (the rooms still drawn, lit warm / lava-red).
static var _cache := {}

# part -> [heaven Morning, heaven Gilded, hell Charred, hell Hellstone]
const COLS := {
	"up": [Color(0.96, 0.95, 0.91), Color(0.93, 0.84, 0.66), Color(0.19, 0.06, 0.05), Color(0.55, 0.14, 0.1)],
	"down": [Color(0.94, 0.89, 0.76), Color(0.96, 0.93, 0.86), Color(0.15, 0.12, 0.11), Color(0.16, 0.1, 0.09)],
	"parapet": [Color(0.96, 0.95, 0.91), Color(0.93, 0.84, 0.66), Color(0.22, 0.09, 0.07), Color(0.45, 0.13, 0.1)],
	"stone": [Color(0.98, 0.97, 0.94), Color(0.98, 0.96, 0.91), Color(0.26, 0.24, 0.23), Color(0.42, 0.39, 0.37)],
	"frame": [Color(0.98, 0.97, 0.94), Color(0.98, 0.96, 0.91), Color(0.11, 0.08, 0.07), Color(0.09, 0.07, 0.07)],
	"shop": [Color(0.6, 0.77, 0.95), Color(0.98, 0.96, 0.91), Color(0.42, 0.07, 0.05), Color(0.1, 0.08, 0.08)],
	"shop_d": [Color(0.42, 0.58, 0.8), Color(0.88, 0.74, 0.44), Color(0.2, 0.05, 0.04), Color(0.4, 0.07, 0.05)],
	"door_b": [Color(0.86, 0.9, 0.95), Color(0.9, 0.86, 0.76), Color(0.1, 0.08, 0.07), Color(0.1, 0.08, 0.07)],
	"metal": [Color(0.8, 0.64, 0.32), Color(0.84, 0.67, 0.32), Color(0.1, 0.09, 0.09), Color(0.1, 0.09, 0.09)],
	"roof": [Color(0.58, 0.58, 0.6), Color(0.6, 0.58, 0.55), Color(0.15, 0.13, 0.12), Color(0.3, 0.09, 0.07)],
	"lead": [Color(0.88, 0.72, 0.38), Color(0.9, 0.74, 0.38), Color(0.14, 0.12, 0.12), Color(0.32, 0.08, 0.06)],
	"awn_a": [Color(0.48, 0.69, 0.93), Color(0.93, 0.76, 0.36), Color(0.45, 0.06, 0.04), Color(0.55, 0.08, 0.05)],
	"awn_b": [Color(0.98, 0.97, 0.94), Color(0.98, 0.97, 0.94), Color(0.1, 0.08, 0.08), Color(0.08, 0.07, 0.07)],
	"dark": [Color(0.9, 0.92, 0.96), Color(0.96, 0.93, 0.86), Color(0.05, 0.04, 0.04), Color(0.05, 0.04, 0.04)],
}
# what each part was in the plain building (its lightness is kept against this)
const REF := {"up": Color(0.7, 0.32, 0.24), "down": Color(0.8, 0.52, 0.3), "parapet": Color(0.6, 0.59, 0.56),
	"stone": Color(0.74, 0.72, 0.68), "frame": Color(0.92, 0.91, 0.87), "shop": Color(0.9, 0.87, 0.78),
	"shop_d": Color(0.675, 0.6525, 0.585), "door_b": Color(0.24, 0.28, 0.26), "metal": Color(0.2, 0.2, 0.2),
	"roof": Color(0.22, 0.22, 0.23), "lead": Color(0.43, 0.45, 0.47), "awn_a": Color(0.86, 0.28, 0.2),
	"awn_b": Color(0.92, 0.91, 0.87), "dark": Color(0.07, 0.07, 0.075)}


static func adjust(root: Node3D, hv: bool, look: int) -> void:
	var TB: GDScript = load("res://scripts/town_buildings.gd")
	var made: Array = TB._meshes.get("E", [])
	var src := {}
	if not made.is_empty():
		for part: Array in made[0]:
			src[part[0]] = part[1]
	for mi in root.find_children("Town_*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		var b := String(m.name).trim_prefix("Town_")
		if b == "glass":
			m.material_override = _glass_mat(TB, hv)
			m.material_overlay = null
			continue
		if src.has(b):
			m.mesh = _recolored(src[b], b, hv, look)
		m.material_override = TB._mat("body", true) if hv else _hell_mat(TB)


static func _recolored(src: ArrayMesh, b: String, hv: bool, look: int) -> ArrayMesh:
	var key := "%s:%s:%d" % [b, hv, look]
	if _cache.has(key):
		return _cache[key]
	var col := (0 if hv else 2) + look
	var out := ArrayMesh.new()
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var pc: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		for i in pc.size():
			var c := pc[i]
			var role := _role(c)
			if role == "":
				continue
			var t: Color = (COLS[role] as Array)[col]
			var ref: Color = REF[role]
			var r := clampf(_lum(c) / maxf(_lum(ref), 0.02), 0.55, 1.25)
			if role == "dark":
				r = 1.0
			var a := c.a
			if hv and role in ["up", "down", "parapet"]:
				a = 0.9   # (painted brick, clean: white or honey)
			pc[i] = Color(minf(t.r * r, 1.0), minf(t.g * r, 1.0), minf(t.b * r, 1.0), a)
		arrays[Mesh.ARRAY_COLOR] = pc
		out.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays)
	_cache[key] = out
	return out


static func _lum(c: Color) -> float:
	return c.r * 0.3 + c.g * 0.59 + c.b * 0.11


# Which part a vertex colour belongs to (its alpha is the town shader's kind of surface).
static func _role(c: Color) -> String:
	var mode := int(round(c.a * 10.0))
	match mode:
		10:
			return "down" if _dist(c, REF["down"]) < _dist(c, REF["up"]) else "up"
		9:
			return "parapet"
		8, 7:
			return "stone"
		6:
			var best := "frame"
			for r: String in ["frame", "shop", "shop_d", "door_b"]:
				if _dist(c, REF[r]) < _dist(c, REF[best]):
					best = r
			return best
		5:
			return "metal"
		4:
			return "roof"
		3:
			return "awn_a" if c.r - c.b > 0.25 else "awn_b"
		2:
			return "lead"
		0:
			return "dark"
	return ""


static func _dist(a: Color, b: Color) -> float:
	# (by hue and saturation more than lightness: shaded copies of a colour still find it)
	var la := maxf(_lum(a), 0.02)
	var lb := maxf(_lum(b), 0.02)
	var na := Vector3(a.r, a.g, a.b) / la
	var nb := Vector3(b.r, b.g, b.b) / lb
	return na.distance_to(nb) + absf(la - lb) * 0.6


# The town shader with an ember pass: in patches the brick's mortar glows, and ember veins run across the brick and
# along the dressed stone's cracks (steady, model space; no instance values).
static func _hell_mat(TB: GDScript) -> Material:
	if _cache.has("@hell"):
		return _cache["@hell"]
	var code: String = String(TB.SHADER).replace("\r\n", "\n")   # (the file may have been checked out with CRLF)
	var subs := [
		["\tfloat metal = 0.0;\n", "\tfloat metal = 0.0;\n\tfloat glow = 0.0;\n"],
		["\t\tcol = mix(brick * (1.0 - 0.25 * nick), mortar, joint * (painted ? 0.85 : 0.92));\n",
			"\t\tcol = mix(brick * (1.0 - 0.25 * nick), mortar, joint * (painted ? 0.85 : 0.92));\n" +
			"\t\tglow = joint * smoothstep(0.52, 0.7, fb(q * 0.42 + 17.0 + seed)) * 0.65;\n" +
			"\t\tglow = max(glow, st_crack(q + 5.0 + seed, 0.9, 0.3, 0.004 + px * 0.6) * smoothstep(0.42, 0.6, vn(q * 0.3 + 2.0)));\n"],
		["\t\t\t\tcol *= 1.0 - 0.5 * c;\n", "\t\t\t\tcol *= 1.0 - 0.5 * c;\n\t\t\t\tglow = max(glow, c * 0.8);\n"],
		["\tALBEDO = pow(clamp(col,", "\tcol = mix(col, vec3(0.1, 0.02, 0.01), glow * 0.8);\n\tALBEDO = pow(clamp(col,"],
		["\tMETALLIC = metal;\n", "\tMETALLIC = metal;\n\tEMISSION = vec3(1.0, 0.17, 0.02) * glow * 1.5;\n"],
	]
	for s: Array in subs:
		if not code.contains(s[0]):
			push_warning("town_e: the town shader changed; no ember pass at: " + str(s[0]).strip_edges())
		code = code.replace(s[0], s[1])
	var sh := Shader.new()
	sh.code = code
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("clean", 0.0)
	_cache["@hell"] = m
	return m


# The town glass with its rooms still drawn behind it, lit: warm gold (heaven) or lava-red (hell).
static func _glass_mat(TB: GDScript, hv: bool) -> Material:
	var key := "@glass" + str(hv)
	if _cache.has(key):
		return _cache[key]
	var code: String = String(TB.GLASS_SHADER).replace("\r\n", "\n")
	var line := "\tALBEDO = pow(c, vec3(2.2)) * 0.55 + vec3(0.01, 0.01, 0.008) * grime;\n"
	var lit := "\tvec3 lin = pow(c, vec3(2.2));\n"
	if hv:
		lit += "\tALBEDO = lin * 0.4 + vec3(0.01, 0.01, 0.008) * grime;\n"
		lit += "\tEMISSION = (lin * vec3(1.0, 0.86, 0.6) * 0.9 + vec3(0.3, 0.19, 0.06)) * (1.0 - grime * 0.5);\n"
	else:
		lit += "\tALBEDO = lin * vec3(0.5, 0.15, 0.08) * 0.5;\n"
		lit += "\tEMISSION = (lin * vec3(1.0, 0.3, 0.08) * 1.4 + vec3(0.36, 0.06, 0.01)) * (1.0 - grime * 0.5);\n"
	if not code.contains(line):
		push_warning("town_e: the town glass shader changed; plain panes instead")
		_cache[key] = HH._mat("pane_holy" if hv else "pane_hell")
		return _cache[key]
	var sh := Shader.new()
	sh.code = code.replace(line, lit)
	var m := ShaderMaterial.new()
	m.shader = sh
	_cache[key] = m
	return m


# ---------------------------------------------------------------- heaven

static func _heaven(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	# gilt beads along both string courses' coronas and the cornice's lip; a gilt band in the cornice's frieze
	for y: float in [3.70, 6.85]:
		k.bar(g, Vector3(-XW + 0.006, y, ZF + 0.25), Vector3(XW - 0.006, y, ZF + 0.25), 0.024, GOLD, 10)
	k.bar(g, Vector3(-XW + 0.006, 10.065, ZF + 0.249), Vector3(XW - 0.006, 10.065, ZF + 0.249), 0.022, GOLD, 10)
	k.cbox(g, Vector3(0, 9.775, ZF + 0.046), Vector3(2.0 * XW - 0.1, 0.1, 0.024), 0.008, GOLD)
	# first floor: a gilt arched hood over each window (on the wall over its gauged-brick head), a sun boss at its crown;
	# a haloed sun roundel on the wall between each pair of windows
	for x: float in WIN_X:
		_hood(k, x, W1[1] + 0.255, 0.52, 0.15)
	for x: float in [-2.7, -0.9, 0.9, 2.7]:
		_roundel(k, Vector3(x, 4.74, ZF))
	# second floor: a gilt face on each keystone, a little wing spread either side of it along the lintel
	for x: float in WIN_X:
		k.cbox(g, Vector3(x, W2[1] + 0.105, ZF + 0.057), Vector3(0.1, 0.21, 0.02), 0.006, GOLD)
		k.blob(g, Vector3(x, W2[1] + 0.21, ZF + 0.07), Vector3(0.035, 0.035, 0.018), GOLD, 5, 10)
		for s: float in [-1.0, 1.0]:
			_wing(k, Vector3(x + s * 0.085, W2[1] + 0.075, ZF + 0.02), Vector3(s, 0, 0), Vector3.BACK, 0.4)
	# the shop door: gilt colonnettes either side, a white panelled door with a halo knocker, a winged halo on the fascia
	for s: float in [-1.0, 1.0]:
		k.lathe(g, [[0.0, -0.02, GOLD], [0.07, -0.02], [0.07, 0.05, null, true], [0.055, 0.08], [0.042, 0.12, null, true],
				[0.04, 1.95], [0.05, 1.99, null, true], [0.068, 2.07], [0.068, 2.11, null, true], [0.0, 2.11]], 12, Vector3(s * 0.7, 0.0, ZF + 0.16))
		k.blob(g, Vector3(s * 0.7, 2.17, ZF + 0.16), Vector3.ONE * 0.065, GOLD, 6, 12)
	_door(k, true)
	var hc := Vector3(0, 2.54, FASCIA_Z)
	k.torus(g, hc + Vector3.BACK * 0.03, Vector3.BACK, 0.12, 0.02, GOLD, 24, 6)
	k.blob(g, hc + Vector3.BACK * 0.01, Vector3(0.055, 0.055, 0.03), GOLD, 5, 10)
	for s: float in [-1.0, 1.0]:
		_wing(k, hc + Vector3(s * 0.14, -0.07, 0), Vector3(s, 0, 0), Vector3.BACK, 0.42)
	# the parapet: a marble plinth carrying a gilt sunburst halo with spread wings; gilt finials along the coping;
	# urn finials with halos on the corners
	k.cbox(k.st("paint"), Vector3(0, TOP + 0.065, CZ), Vector3(0.74, 0.17, 0.38), 0.02, MARBLE)
	k.cbox(g, Vector3(0, TOP + 0.155, CZ), Vector3(0.78, 0.03, 0.42), 0.008, GOLD)
	var sc := Vector3(0, TOP + 0.6, CZ + 0.08)
	k.torus(g, sc, Vector3.BACK, 0.4, 0.04, GOLD, 32, 6)
	k.blob(g, sc, Vector3(0.13, 0.13, 0.06), GOLD, 6, 12)
	for i in 16:
		var a := TAU * i / 16.0 + PI / 16.0
		var d := Vector3(cos(a), sin(a), 0.0)
		if d.y < -0.6:
			continue
		_cone(k, g, sc + d * 0.1, d, (0.38 if i % 2 == 0 else 0.25), 0.03, GOLD, 6)
	for s: float in [-1.0, 1.0]:
		_wing(k, Vector3(s * 0.3, TOP + 0.2, CZ - 0.1), Vector3(s, 0, 0), Vector3.BACK, 1.35)
	for x: float in [-3.6, -2.85, -2.1, -1.35, 1.35, 2.1, 2.85, 3.6]:
		k.lathe(g, [[0.0, -0.02, GOLD], [0.05, -0.02], [0.05, 0.03, null, true], [0.028, 0.06], [0.022, 0.13], [0.0, 0.14]], 10, Vector3(x, TOP, CZ))
		k.blob(g, Vector3(x, TOP + 0.18, CZ), Vector3.ONE * 0.05, GOLD, 5, 10)
	for c: Vector3 in [Vector3(-4.33, TOP, CZ), Vector3(4.33, TOP, CZ), Vector3(-4.33, TOP, BZ), Vector3(4.33, TOP, BZ)]:
		_urn(k, c - Vector3.UP * 0.02, Vector3.BACK if c.z > 0.0 else Vector3.FORWARD)


# A gilt hood: a half-round moulding along a shallow arch over a window (crown `rise` over its feet at y), flat on the
# wall (its back 4 mm off it), a little sun boss at the crown and a drop at each foot.
static func _hood(k, x: float, y: float, half: float, rise: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	var R := (half * half + rise * rise) / (2.0 * rise)
	var cy := y + rise - R
	var th := asin(half / R)
	var path := []
	var ups := []
	var n := 14
	for i in n + 1:
		var a := lerpf(-th, th, float(i) / n)
		path.append(Vector3(x + sin(a) * R, cy + cos(a) * R, ZF + 0.004))
		ups.append(Vector3.BACK)
	var prof := []
	var r := 0.032
	for i in 7:
		var a := PI * i / 6.0
		prof.append(Vector2(cos(a) * r, sin(a) * r * 1.15))
	k.sweep(g, prof, path, ups, GOLD)
	k.blob(g, Vector3(x, y + rise + 0.01, ZF + 0.03), Vector3(0.055, 0.055, 0.03), GOLD, 5, 10)
	for s: float in [-1.0, 1.0]:
		k.blob(g, Vector3(x + s * half, y - 0.02, ZF + 0.026), Vector3(0.03, 0.045, 0.024), GOLD, 4, 8)


# A haloed sun on a wall: a gilt ring, a boss in it, eight short rays between them.
static func _roundel(k, c: Vector3) -> void:
	var g: SurfaceTool = k.st("gilt")
	k.torus(g, c + Vector3.BACK * 0.024, Vector3.BACK, 0.16, 0.02, GOLD, 24, 5)
	k.blob(g, c + Vector3.BACK * 0.008, Vector3(0.06, 0.06, 0.032), GOLD, 5, 10)
	for i in 8:
		var a := TAU * i / 8.0 + PI / 8.0
		var d := Vector3(cos(a), sin(a), 0.0)
		_cone(k, g, c + d * 0.055 + Vector3.BACK * 0.008, d, 0.08 if i % 2 == 0 else 0.06, 0.018, GOLD, 4)


# A gilt wing at root, spread toward o (level, along a wall) and up, lying flat against the wall whose normal is n:
# a shoulder and five feathers fanned from nearly upright to level, each turned a few degrees from the next.
static func _wing(k, root: Vector3, o: Vector3, n: Vector3, sc: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	var up := Vector3.UP
	var at := root + n * 0.026 * sc
	var small := sc < 0.5   # (the small ones, high on the wall: fewer facets)
	_ell(k, g, at + o * 0.05 * sc + up * 0.03 * sc, Basis(o, up, n), Vector3(0.12, 0.08, 0.04) * sc, 4 if small else 5, 8 if small else 10)
	var fan := [[80.0, 0.34], [61.0, 0.45], [42.0, 0.52], [23.0, 0.47], [5.0, 0.36]]
	for j in fan.size():
		var ang := deg_to_rad(float(fan[j][0]))
		var ln: float = float(fan[j][1]) * sc
		var dir := (o * cos(ang) + up * sin(ang)).normalized()
		var th := n.rotated(dir, deg_to_rad(4.0 * j - 8.0))
		var wide := th.cross(dir).normalized()
		_ell(k, g, at + dir * (ln * 0.5 + 0.03 * sc), Basis(dir, wide, th), Vector3(ln * 0.5, 0.055 * sc, 0.017 * sc), 3 if small else 4, 6 if small else 8)


# An ellipsoid at c, half-sizes r along bas's three axes (x the long one, its poles), in gold.
static func _ell(k, st: SurfaceTool, c: Vector3, bas: Basis, r: Vector3, lat: int, lon: int) -> void:
	k.grp(st)
	var grid := []
	for i in lat + 1:
		var t := PI * i / lat
		var row := []
		for j in lon:
			var a := TAU * j / lon
			row.append(c + bas.x * (-cos(t) * r.x) + bas.y * (cos(a) * sin(t) * r.y) + bas.z * (sin(a) * sin(t) * r.z))
		grid.append(row)
	for i in lat:
		for j in lon:
			var j1 := (j + 1) % lon
			var v00: Vector3 = grid[i][j]
			var v01: Vector3 = grid[i][j1]
			var v10: Vector3 = grid[i + 1][j]
			var v11: Vector3 = grid[i + 1][j1]
			var out := (v00 + v11) * 0.5 - c
			if i == 0:
				k.tri(st, v00, v10, v11, GOLD, out)
			elif i == lat - 1:
				k.tri(st, v00, v10, v01, GOLD, out)
			else:
				k.quad(st, v00, v10, v11, v01, GOLD, out)


# A cone from a (base radius r) along dir, len long, to a point.
static func _cone(k, st: SurfaceTool, a: Vector3, dir: Vector3, ln: float, r: float, col: Color, n: int) -> void:
	var d := dir.normalized()
	var x := d.cross(Vector3.FORWARD if absf(d.z) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(d)
	k.lathe(st, [[0.0, 0.0, col], [r, 0.0], [r * 0.7, ln * 0.45], [0.0, ln]], n, a, Callable(), Basis(x, d, z))


# A gilt urn finial on the coping (base sunk 2 cm), a halo standing on its flame, facing `face`.
static func _urn(k, base: Vector3, face: Vector3) -> void:
	var g: SurfaceTool = k.st("gilt")
	k.lathe(g, [[0.0, 0.0, GOLD], [0.13, 0.0], [0.13, 0.06, null, true], [0.085, 0.08, null, true], [0.06, 0.11],
			[0.11, 0.18], [0.135, 0.25], [0.12, 0.31], [0.07, 0.36], [0.045, 0.385, null, true], [0.065, 0.41],
			[0.05, 0.47], [0.02, 0.53], [0.0, 0.56]], 14, base)
	k.torus(g, base + Vector3.UP * (0.56 + 0.13 - 0.03), face, 0.13, 0.022, GOLD, 20, 6)


# The shop door: a leaf at the lobby's back (in front of the dark board, inside the lobby's sides), heaven white with
# raised panels and a gilt halo knocker, hell charred with iron straps, studs and a ring, lava light under it.
static func _door(k, hv: bool) -> void:
	var s: SurfaceTool = k.st("paint")
	var zc := DOOR_Z + 0.032
	var zf := zc + 0.025
	var col := MARBLE if hv else CHAR
	k.cbox(s, Vector3(0, 1.195, zc), Vector3(1.02, 2.09, 0.05), 0.008, col)
	if hv:
		for p: Array in [[0.62, 0.7], [1.66, 0.95]]:
			for sx: float in [-1.0, 1.0]:
				k.cbox(s, Vector3(sx * 0.235, p[0], zf + 0.008), Vector3(0.36, p[1], 0.024), 0.01, col.darkened(0.04))
				# a gilt bead round the panel
				var gp: SurfaceTool = k.st("gilt")
				var hw := 0.2
				var hh: float = float(p[1]) * 0.5 + 0.02
				var zz := zf + 0.006
				var cx := sx * 0.235
				for e: Array in [[Vector3(cx - hw, p[0] - hh, zz), Vector3(cx + hw, p[0] - hh, zz)], [Vector3(cx - hw, p[0] + hh, zz), Vector3(cx + hw, p[0] + hh, zz)],
						[Vector3(cx - hw, p[0] - hh, zz), Vector3(cx - hw, p[0] + hh, zz)], [Vector3(cx + hw, p[0] - hh, zz), Vector3(cx + hw, p[0] + hh, zz)]]:
					k.bar(gp, e[0], e[1], 0.009, GOLD, 6)
		k.torus(k.st("gilt"), Vector3(0, 1.08, zf + 0.012), Vector3.BACK, 0.06, 0.012, GOLD, 20, 6)
		k.blob(k.st("gilt"), Vector3(0.4, 1.12, zf + 0.02), Vector3(0.03, 0.03, 0.03), GOLD, 5, 10)
	else:
		var ir: SurfaceTool = k.st("iron")
		for y: float in [0.42, 1.2, 1.98]:
			k.cbox(ir, Vector3(0, y, zf + 0.004), Vector3(0.99, 0.075, 0.016), 0.004, IRON)
			for i in 3:
				k.blob(ir, Vector3(-0.4 + 0.4 * i, y, zf + 0.012), Vector3(0.018, 0.018, 0.012), IRON, 3, 6)
		k.torus(ir, Vector3(0.3, 0.98, zf + 0.026), Vector3.BACK, 0.07, 0.013, IRON, 16, 6)
		k.blob(ir, Vector3(0.3, 1.065, zf + 0.012), Vector3(0.03, 0.03, 0.02), IRON, 4, 8)
		# lava light under the door (a glowing sill strip on the lobby floor, in front of the leaf)
		k.cbox(k.st("lava"), Vector3(0, 0.15, zf + 0.015), Vector3(0.96, 0.018, 0.02), 0.004, Color.WHITE)


# ---------------------------------------------------------------- hell

static func _hell(k) -> void:
	# (the turned pieces go into the horn bucket first: they set UVs, the tubes after them don't)
	var hs: SurfaceTool = k.st("horn")
	# bone spines along the front coping (leaning out over the street) and the side copings
	for i in 6:
		for sx: float in [-1.0, 1.0]:
			var x := sx * (0.95 + 0.5 * i)
			_spine(k, hs, Vector3(x, TOP - 0.03, CZ), 0.62 if i % 2 == 0 else 0.4, 0.08 if i % 2 == 0 else 0.062, Vector3.BACK)
	for sx: float in [-1.0, 1.0]:
		for i in 4:
			_spine(k, hs, Vector3(sx * 4.35, TOP - 0.03, 1.5 - 1.2 * i), 0.42 if i % 2 == 0 else 0.3, 0.06, Vector3(sx, 0, 0))
	# fangs under the top cornice's corona (between its brackets) and under the upper string course
	for i in range(1, 16):
		_fang(k, hs, Vector3(-XW + 0.5625 * i, 9.99, ZF + 0.17), 0.2 if i % 2 == 0 else 0.14, 0.03)
	for i in 15:
		_fang(k, hs, Vector3(-4.2 + 0.6 * i, 6.77, ZF + 0.165), 0.19 if i % 2 == 0 else 0.13, 0.03)
	# horns out of the parapet's four corners (the front two big), sweeping out, up and back in
	for sx: float in [-1.0, 1.0]:
		_horn(k, Vector3(sx * 4.2, TOP - 0.08, CZ), Vector3(sx * 0.32, 0.32, 0.06), Vector3(sx * 0.42, 0.95, 0.2), Vector3(sx * 0.1, 1.5, 0.36), 0.17)
		_horn(k, Vector3(sx * 4.28, TOP - 0.07, BZ), Vector3(sx * 0.22, 0.28, -0.08), Vector3(sx * 0.3, 0.72, -0.2), Vector3(sx * 0.08, 1.08, -0.34), 0.12)
	# the crest: a basalt block on the coping, a skull set in its face, two great horns out of its top
	var sk: SurfaceTool = k.st("own_skull")
	var CC: GDScript = load("res://scripts/crooked_crypt.gd")
	k.cbox(k.st("paint"), Vector3(0, TOP + 0.28, CZ), Vector3(0.92, 0.6, 0.4), 0.03, BASALT)
	CC._skull(sk, Vector3(0, TOP + 0.42, CZ + 0.2), Vector3.BACK, 1.5, BONE, 0)
	for sx: float in [-1.0, 1.0]:
		_horn(k, Vector3(sx * 0.3, TOP + 0.5, CZ), Vector3(sx * 0.36, 0.22, 0.02), Vector3(sx * 0.78, 0.72, 0.1), Vector3(sx * 0.62, 1.3, 0.18), 0.14)
	# second floor: a horned skull on an iron cartouche over each keystone
	var ir: SurfaceTool = k.st("iron")
	for i in WIN_X.size():
		var x: float = WIN_X[i]
		k.cbox(ir, Vector3(x, W2[1] + 0.115, ZF + 0.044), Vector3(0.28, 0.33, 0.042), 0.012, IRON)
		CC._skull(sk, Vector3(x, W2[1] + 0.19, ZF + 0.065), Vector3.BACK, 0.8, BONE, i % 2)
		for s: float in [-1.0, 1.0]:
			_horn(k, Vector3(x + s * 0.07, W2[1] + 0.2, ZF + 0.1), Vector3(s * 0.08, 0.0, 0.02), Vector3(s * 0.17, 0.05, 0.03), Vector3(s * 0.19, 0.16, 0.02), 0.035)
	# first floor: iron bars over the windows, bent back into the wall over their heads
	for x: float in WIN_X:
		for u: float in [-0.19, 0.0, 0.19]:
			k.tube(ir, [Vector3(x + u, W1[0] - 0.03, ZF + 0.045), Vector3(x + u, W1[1] + 0.3, ZF + 0.045), Vector3(x + u, W1[1] + 0.3, ZF - 0.02)], 0.013, IRON, 6)
		k.bar(ir, Vector3(x - 0.47, (W1[0] + W1[1]) * 0.5, ZF + 0.072), Vector3(x + 0.47, (W1[0] + W1[1]) * 0.5, ZF + 0.072), 0.014, IRON, 6)
		for u: float in [-0.47, 0.47]:
			k.bar(ir, Vector3(x + u, (W1[0] + W1[1]) * 0.5, ZF + 0.072), Vector3(x + u, (W1[0] + W1[1]) * 0.5, ZF - 0.02), 0.014, IRON, 6)
	# the shop door: tusks rising either side to a horned skull on the fascia, a charred door, chains along the fascia
	CC._skull(sk, Vector3(0, 2.62, FASCIA_Z), Vector3.BACK, 0.85, BONE, 1)
	for s: float in [-1.0, 1.0]:
		_horn(k, Vector3(s * 0.07, 2.6, FASCIA_Z + 0.05), Vector3(s * 0.08, -0.01, 0.02), Vector3(s * 0.17, 0.03, 0.03), Vector3(s * 0.21, 0.1, 0.02), 0.028)
		_tusk(k, s)
	_door(k, false)
	for s: float in [-1.0, 1.0]:
		_chain(k, Vector3(s * 3.5, 2.62, FASCIA_Z + 0.1), Vector3(s * 0.98, 2.62, FASCIA_Z + 0.1), 0.18)


# A horn from root (sunk into what it grows from: a short stub runs on back along its first direction, closed), along
# a cubic curve through root + c1, c2, c3; a tapering ribbed tube, bone to a black tip.
static func _horn(k, root: Vector3, c1: Vector3, c2: Vector3, c3: Vector3, r0: float) -> void:
	var t0 := c1.normalized()
	var back := root - t0 * r0 * 1.2
	var pts := [back - t0 * 0.002, back]
	var radii := [0.0, r0]
	var cols := [BONE, BONE]
	var N := 16 if r0 > 0.06 else 8
	var ctl := [Vector3.ZERO, c1, c2, c3]
	for i in N + 1:
		var t := float(i) / N
		var u := 1.0 - t
		var lp: Vector3 = ctl[0] * u * u * u + ctl[1] * 3.0 * u * u * t + ctl[2] * 3.0 * u * t * t + ctl[3] * t * t * t
		pts.append(root + lp)
		var rib := sin(t * 34.0) * (1.0 - t) if r0 > 0.06 else 0.0
		radii.append(r0 * pow(1.0 - t, 0.75) * (1.0 + 0.06 * rib) if i < N else 0.0)
		cols.append(BONE.lerp(HORN_TIP, smoothstep(0.4, 0.97, t)).darkened(0.12 * maxf(-rib, 0.0)))
	HH._tube(k.st("horn"), pts, radii, cols, 12 if r0 > 0.06 else 8)


# A bone spine on a coping (base sunk 3 cm), leaning a little toward `lean`, bone to a dark tip.
static func _spine(k, st: SurfaceTool, base: Vector3, h: float, r: float, lean: Vector3) -> void:
	var ax := Vector3.UP.cross(lean).normalized()
	var bas := Basis(ax, deg_to_rad(16.0))
	k.lathe(st, [[0.0, 0.0, BONE], [r, 0.0], [r * 0.82, h * 0.25], [r * 0.45, h * 0.6, BONE.lerp(HORN_TIP, 0.35)], [0.0, h, HORN_TIP]], 10, base, Callable(), bas)


# A fang hanging from a moulding (its root closed and sunk in it at `root`), `ln` long below it.
static func _fang(k, st: SurfaceTool, root: Vector3, ln: float, r: float) -> void:
	k.lathe(st, [[0.0, 0.0, BONE], [r, 0.03], [r * 0.85, 0.03 + ln * 0.4], [r * 0.4, 0.03 + ln * 0.8, BONE.lerp(HORN_TIP, 0.25)], [0.0, 0.03 + ln, BONE.lerp(HORN_TIP, 0.5)]],
			6, root, Callable(), Basis(Vector3.RIGHT, Vector3.DOWN, Vector3.FORWARD))


# A tusk beside the shop door (s -1 left, +1 right of it): from an iron collar on the pavement, up past the bay's
# frame, then curving in over the door head toward the skull on the fascia. Ivory, browning to its tip.
static func _tusk(k, s: float) -> void:
	var xr := s * 0.72
	var z := ZF + 0.18
	var p0 := Vector3(xr, 0.02, z)
	var p1 := Vector3(xr + s * 0.07, 1.35, z + 0.02)
	var p2 := Vector3(xr - s * 0.04, 2.42, z + 0.06)
	var p3 := Vector3(s * 0.2, 2.58, z + 0.01)
	var pts := []
	var radii := []
	var cols := []
	var N := 20
	for i in N + 1:
		var t := float(i) / N
		var u := 1.0 - t
		pts.append(p0 * u * u * u + p1 * 3.0 * u * u * t + p2 * 3.0 * u * t * t + p3 * t * t * t)
		radii.append(0.092 * pow(1.0 - t, 0.6) if i < N else 0.0)
		cols.append(IVORY.lerp(Color(0.6, 0.48, 0.32), smoothstep(0.55, 1.0, t)))
	HH._tube(k.st("horn"), pts, radii, cols, 10)
	k.lathe(k.st("iron"), [[0.13, 0.0, IRON], [0.13, 0.05, null, true], [0.112, 0.07], [0.112, 0.17, null, true], [0.128, 0.19],
			[0.128, 0.23, null, true], [0.1, 0.25], [0.0, 0.25]], 14, Vector3(xr, 0.0, z))


# A chain swagged from a to b (sagging `sag` in the middle), round iron links each turned a quarter from the last,
# an iron eye plate on the fascia at each end.
static func _chain(k, a: Vector3, b: Vector3, sag: float) -> void:
	var ir: SurfaceTool = k.st("iron")
	var big := 0.065
	var bar := 0.013
	var pitch := 2.0 * (big - bar) * 0.94
	# the curve, finely, then links placed along it by length
	var fine := []
	for i in 61:
		var t := float(i) / 60.0
		fine.append(a.lerp(b, t) - Vector3.UP * sag * 4.0 * t * (1.0 - t))
	var along := 0.0
	var next := 0.0
	var n := 0
	for i in fine.size() - 1:
		var p: Vector3 = fine[i]
		var q: Vector3 = fine[i + 1]
		var seg := p.distance_to(q)
		while next <= along + seg:
			var c := p.lerp(q, (next - along) / seg)
			var t := (q - p).normalized()
			var ax := Vector3.BACK if n % 2 == 0 else t.cross(Vector3.BACK).normalized()
			k.torus(ir, c, ax, big - bar, bar, IRON, 10, 4)
			n += 1
			next += pitch
		along += seg
	for e: Vector3 in [a, b]:
		k.cbox(ir, Vector3(e.x, e.y + 0.03, FASCIA_Z + 0.012), Vector3(0.09, 0.12, 0.016), 0.004, IRON)
		k.bar(ir, Vector3(e.x, e.y + 0.03, FASCIA_Z + 0.015), Vector3(e.x, e.y + 0.03, e.z), 0.012, IRON, 6)
