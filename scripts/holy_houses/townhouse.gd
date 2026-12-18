# Heavenly / Hellish Townhouse (solid): the walk-in townhouse (house_townhouse.gd) closed up by the core, dressed.
# holy_houses.gd calls build(); see its header for the API. Everything is placed off house_townhouse.gd's own numbers
# (metres, front +z, bottom middle on the origin): brick walls x -4..4, z -3.5..3.5 (faces), 0.25 thick; the stone
# plinth to 0.45 (out 0.05), the string course 3.15..3.45 (out 0.08), the cornice 6.4..6.75 (out 0.15); windows 1.2
# wide (front: -0.6 and -2.6 downstairs, sills 1.0, heads 2.45; -2.4, 0, 2.4 upstairs, sills 4.3, heads 5.8; one on
# each side upstairs at u 0, the right one downstairs too), each under a stone lintel (head +0.15..+0.38, face out
# 0.03, 0.82 either side) with a keystone (0.09 either side, to +0.44, face out 0.05); the door at x 2.0 (1.7 wide),
# its doorcase: pilasters to 2.95 (face out 0.1), a hood 2.95..3.24 (out 0.5 / 0.56) on two brackets, two steps
# (x 0.7..3.3, out 0.75); a hip roof (eaves at 6.54 out 0.45, the ridge x -0.5..0.5 at 9.505, lead rolls 0.07 high over
# the hips and the ridge); two stacks at x +-3.2..3.7 (caps 8.55..8.65, 6 cm over), downpipes at x +-3.65.
# Heaven: gilt beads along the cornice and the string course, rosettes on the cornice, gilt quoin beads up the corners;
# every window framed in gilt with a haloed, winged keystone; the hood carries a gilt sunburst in a halo, spread wings
# either side; gilt hip rolls ending in gilt knobs, a gilt band under each chimney cap, a halo finial on the ridge;
# gilt area railings along the street front (newels with standing halos).
# Hell: the brick and stone get the core's ember cracks; ember beads along the cornice and string course, riveted iron
# straps round the corners; a bone skull on every keystone and a big one over the hood, two great tusks rising from the
# steps round the doorcase; iron straps on the shut door; bone spines along every hip, great horns off the ridge and
# grown out of the hips' feet and the stacks' caps; iron area railings with spear tips, swags of chain between spiked
# newels.
# Every piece stands on or a few mm off the face it belongs to (or grows out of it); none shares a plane with another.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const XW := 4.0           # the walls' faces
const ZF := 3.5
const PLINTH := 0.45
const SC0 := 3.15         # the string course (out 0.08)
const SC1 := 3.45
const COR0 := 6.4         # the cornice (out 0.15)
const COR1 := 6.75
# windows: [side, u, sill, head]
const WINS := [["front", -0.6, 1.0, 2.45], ["front", -2.6, 1.0, 2.45], ["front", -2.4, 4.3, 5.8], ["front", 0.0, 4.3, 5.8],
	["front", 2.4, 4.3, 5.8], ["right", 0.0, 1.0, 2.45], ["right", 0.0, 4.3, 5.8], ["left", 0.0, 4.3, 5.8]]
const DOOR_X := 2.0
# the roof (house_townhouse.roof())
const RX := 4.45
const RZ := 3.95
const XR := 0.5
const RIDGE := 9.505
const EAVE := 6.5425
const ROLL := 0.07        # the lead roll's top over the roof's
# area railings along the street front: [x0, x1], their line
const RAILS := [[-3.96, 0.18], [3.55, 3.96]]
const RAIL_Z := 3.93

const GOLD := Color(0.96, 0.8, 0.42)
const BONE := Color(0.86, 0.8, 0.68)
const IVORY := Color(0.9, 0.86, 0.74)
const TIP := Color(0.16, 0.12, 0.1)
const IRON := Color(0.13, 0.11, 0.1)
const EMBER := Color(1.0, 0.45, 0.15)


static func build(k, hv: bool, look: int) -> void:
	if hv:
		_heaven(k)
	else:
		_hell(k, look)


# adjust():
#  - every pane of glass (the casements' and the transom's: the dressing's glass surface) lit from inside: warm gold
#    (heaven) or lava (hell), a surface override, the shared meshes untouched (as cottage.gd);
#  - heaven's brick: the music-store brick shader's fired-brick mix (pale, blue-grey and pink bricks, grey mortar)
#    reads blotchy once themed white, so the walls' brick surface gets a painted brick of its own: one even colour,
#    each brick a touch off its neighbours, the joints a shade darker (Morning white, Gilded honey sandstone);
#  - heaven's Gilded roof: the core's gold reads olive on these slates, so its tiles are recoloured a warm gold
#    (a cached copy of the themed mesh);
#  - hell: the brick and the stone get the core's ember cracks (a copy of each brick or stone surface's material with
#    the cracks as its next pass, made once; the core caches the themed mesh, so it is set once).
static var _cracked := {}
static var _panes := {}
static var _bricks := {}
static var _gilded := {}

const PAINTED := [Color(0.96, 0.95, 0.92), Color(0.9, 0.75, 0.52)]   # heaven's brick, as seen: Morning, Gilded
const GOLD_ROOF := Color(0.98, 0.72, 0.26)

const BRICK_SHADER := """
shader_type spatial;
render_mode diffuse_burley;
uniform vec3 tint : source_color = vec3(0.96, 0.95, 0.92);
float h21(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
void fragment() {
	vec2 b = UV / vec2(0.3, 0.1);
	float row = floor(b.y);
	b.x += 0.5 * mod(row, 2.0);
	vec2 id = vec2(floor(b.x), row);
	vec2 fr = fract(b);
	float d = min(min(fr.x, 1.0 - fr.x) * 0.3, min(fr.y, 1.0 - fr.y) * 0.1);
	float px = max(fwidth(UV.x), fwidth(UV.y));
	float jw = max(px, 0.003);
	float face = smoothstep(0.006 - jw * 0.5, 0.006 + jw * 0.5, d);
	face = mix(face, 0.84, smoothstep(0.03, 0.08, px));
	vec3 br = tint * (0.95 + 0.08 * h21(id));
	ALBEDO = mix(tint * 0.8, br, face);
	ROUGHNESS = 0.82;
}
"""


static func adjust(root: Node3D, hv: bool, look: int) -> void:
	var glass: Material = load("res://scripts/house_kit.gd").dmat("glass")
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		var nm := String(mi.name)
		if nm.begins_with("Ornament") or nm == "Liner" or not (mi.mesh is ArrayMesh):
			continue
		if nm == "Mesh":
			if hv:
				if look == 1:
					mi.mesh = _gild(mi.mesh)
				for si in mi.mesh.get_surface_count():
					if mi.mesh.surface_get_name(si) == "m300":
						mi.set_surface_override_material(si, _brick(look))
			else:
				_crack(mi.mesh)
		for si in mi.mesh.get_surface_count():
			if mi.mesh.surface_get_material(si) == glass:
				mi.set_surface_override_material(si, _pane(hv))


static func _crack(mesh: ArrayMesh) -> void:
	for si in mesh.get_surface_count():
		var mat := mesh.surface_get_material(si)
		if mat == null or _cracked.values().has(mat):
			continue
		var sn := mesh.surface_get_name(si)
		if not (sn == "m300" or HH._surface_class(mat) == "stone"):
			continue
		var key := mat.get_instance_id()
		if not _cracked.has(key):
			var c := mat.duplicate() as Material
			c.next_pass = HH._mat("cracks")
			_cracked[key] = c
		mesh.surface_set_material(si, _cracked[key])


static func _pane(hv: bool) -> Material:
	if not _panes.has(hv):
		var p := StandardMaterial3D.new()
		p.roughness = 0.25
		p.emission_enabled = true
		if hv:
			p.albedo_color = Color(1.0, 0.86, 0.52)
			p.emission = Color(1.0, 0.74, 0.32)
			p.emission_energy_multiplier = 0.85
		else:
			p.albedo_color = Color(0.4, 0.07, 0.02)
			p.emission = Color(1.0, 0.33, 0.06)
			p.emission_energy_multiplier = 1.5
		_panes[hv] = p
	return _panes[hv]


static func _brick(look: int) -> Material:
	if not _bricks.has(look):
		if not _bricks.has("sh"):
			var sh := Shader.new()
			sh.code = BRICK_SHADER
			_bricks["sh"] = sh
		var sm := ShaderMaterial.new()
		sm.shader = _bricks["sh"]
		sm.set_shader_parameter("tint", PAINTED[look])
		_bricks[look] = sm
	return _bricks[look]


# The Gilded roof's tiles a warm gold (each keeps how light it was against the core's gold); the rest as it is.
static func _gild(src: ArrayMesh) -> ArrayMesh:
	var key := src.get_instance_id()
	if _gilded.has(key):
		return _gilded[key]
	var was: Color = HH.HOLY["roof"][1]
	var wl := was.r * 0.3 + was.g * 0.59 + was.b * 0.11
	var out := ArrayMesh.new()
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var smat := src.surface_get_material(si)
		var cols = arrays[Mesh.ARRAY_COLOR]
		if HH._surface_class(smat) == "roof" and cols != null and (cols as PackedColorArray).size() > 0:
			var pc: PackedColorArray = cols
			for i in pc.size():
				var s := pc[i].linear_to_srgb()
				var r := clampf((s.r * 0.3 + s.g * 0.59 + s.b * 0.11) / wl, 0.75, 1.12)
				var o := Color(minf(GOLD_ROOF.r * r, 1.0), minf(GOLD_ROOF.g * r, 1.0), minf(GOLD_ROOF.b * r, 1.0), pc[i].a)
				pc[i] = o.srgb_to_linear()
			arrays[Mesh.ARRAY_COLOR] = pc
		var fmt := src.surface_get_format(si)
		var flags := 0
		for ch in 4:
			var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= ((fmt >> sh) & Mesh.ARRAY_FORMAT_CUSTOM_MASK) << sh
		out.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays, [], {}, flags)
		out.surface_set_material(si, smat)
		out.surface_set_name(si, src.surface_get_name(si))
	_gilded[key] = out
	return out


# A window's wall: [the point on the outer face under its middle at y 0, along, out]
static func _face(side: String, u: float) -> Array:
	match side:
		"front":
			return [Vector3(u, 0, ZF), Vector3.RIGHT, Vector3.BACK]
		"right":
			return [Vector3(XW, 0, u), Vector3.BACK, Vector3.RIGHT]
	return [Vector3(-XW, 0, u), Vector3.BACK, Vector3.LEFT]


# A bead (round bar) along the four edges of a rectangle round the house at height y, half sizes hx, hz.
static func _loop(k, s: SurfaceTool, y: float, hx: float, hz: float, r: float, col: Color, n := 8) -> void:
	k.tube(s, [Vector3(-hx, y, -hz), Vector3(hx, y, -hz), Vector3(hx, y, hz), Vector3(-hx, y, hz)], r, col, n, false, true)


# The hips: [foot, top] on the lead rolls' tops.
static func _hips() -> Array:
	var out := []
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			out.append([Vector3(sx * RX, EAVE + ROLL, sz * RZ), Vector3(sx * XR, RIDGE + ROLL, 0.0)])
	return out


static func _stack(sx: float) -> Array:   # x0, x1, z0 (house_townhouse._stack_z)
	var z0 := -2.75 if sx > 0.0 else -2.97
	return [minf(sx * 3.2, sx * 3.7), maxf(sx * 3.2, sx * 3.7), z0]


# ================================================================ heaven

static func _heaven(k) -> void:
	var g: SurfaceTool = k.st("gilt")
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	# beads along the cornice (its foot and high on its face), the string course (both edges), rosettes on the cornice
	_loop(k, g, COR0 + 0.004, XW + 0.15, ZF + 0.15, 0.022, GOLD)
	_loop(k, g, COR0 + 0.2, XW + 0.162, ZF + 0.162, 0.016, GOLD)
	_loop(k, g, SC0 + 0.004, XW + 0.08, ZF + 0.08, 0.018, GOLD)
	_loop(k, g, SC1 - 0.004, XW + 0.08, ZF + 0.08, 0.014, GOLD)
	for i in 15:
		var x := -3.85 + 0.55 * i
		k.blob(g, Vector3(x, COR0 + 0.1, ZF + 0.152), Vector3(0.04, 0.04, 0.014), GOLD, 3, 6)
	for sx: float in [-1.0, 1.0]:
		for i in 13:
			var z := -3.3 + 0.55 * i
			k.blob(g, Vector3(sx * (XW + 0.152), COR0 + 0.1, z), Vector3(0.014, 0.04, 0.04), GOLD, 3, 6)
	# quoin beads up the four corners, storey by storey (their ends in the plinth, the string course, the cornice)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			for seg: Array in [[PLINTH - 0.03, SC0 + 0.03], [SC1 - 0.03, COR0 + 0.03]]:
				k.bar(g, Vector3(sx * XW, seg[0], sz * ZF), Vector3(sx * XW, seg[1], sz * ZF), 0.032, GOLD, 10, false)
	# the windows: gilt jambs either side, a bead under the lintel, a halo on the keystone and wings off its sides
	for w: Array in WINS:
		var f := _face(w[0], w[1])
		var o: Vector3 = f[0]
		var al: Vector3 = f[1]
		var out: Vector3 = f[2]
		var y0: float = w[2]
		var t: float = w[3]
		for sd: float in [-1.0, 1.0]:
			var a: Vector3 = o + al * sd * 0.69 + out * 0.024
			k.bar(g, a + Vector3.UP * (y0 - 0.06), a + Vector3.UP * (t + 0.17), 0.02, GOLD, 8, false)
			k.blob(g, a + Vector3.UP * (y0 - 0.08), Vector3.ONE * 0.034, GOLD, 3, 6)
		k.bar(g, o + al * -0.82 + Vector3.UP * (t + 0.152) + out * 0.03, o + al * 0.82 + Vector3.UP * (t + 0.152) + out * 0.03, 0.016, GOLD, 8)
		k.torus(g, o + Vector3.UP * (t + 0.31) + out * 0.062, out, 0.062, 0.013, GOLD, 14, 4)
		for sd: float in [-1.0, 1.0]:
			_wing_lite(k, CH, o + al * sd * 0.1 + Vector3.UP * (t + 0.21) + out * 0.07, al * sd, 0.52)
	_heaven_door(k, CH)
	# gilt hip and ridge rolls, knobs at the hips' feet
	for h: Array in _hips():
		var a: Vector3 = h[0]
		var b: Vector3 = h[1]
		k.bar(g, a + Vector3.UP * 0.012, b + Vector3.UP * 0.012, 0.032, GOLD, 8)
		k.blob(g, a + Vector3.UP * 0.05 - Vector3(signf(a.x) * 0.02, 0, signf(a.z) * 0.02), Vector3.ONE * 0.075, GOLD, 5, 10)
	k.bar(g, Vector3(-XR, RIDGE + ROLL + 0.012, 0), Vector3(XR, RIDGE + ROLL + 0.012, 0), 0.032, GOLD, 8)
	# a gilt band under each chimney cap
	for sx: float in [-1.0, 1.0]:
		var s := _stack(sx)
		var x0: float = s[0] - 0.06
		var x1: float = s[1] + 0.06
		var z0: float = s[2] - 0.06
		var z1: float = s[2] + 1.16
		k.tube(g, [Vector3(x0, 8.552, z0), Vector3(x1, 8.552, z0), Vector3(x1, 8.552, z1), Vector3(x0, 8.552, z1)], 0.022, GOLD, 8, false, true)
	# the ridge finial: a turned stem out of the ridge, a ball, a halo standing on it facing the street
	var top := Vector3(0, RIDGE + ROLL - 0.01, 0)
	k.lathe(g, [[0.0, -0.16, GOLD], [0.15, -0.16], [0.15, 0.0, null, true], [0.12, 0.05], [0.07, 0.13, null, true], [0.04, 0.38], [0.065, 0.44, null, true], [0.0, 0.46]], 14, top)
	k.blob(g, top + Vector3.UP * 0.56, Vector3.ONE * 0.11, GOLD, 6, 12)
	k.torus(g, top + Vector3.UP * (0.56 + 0.1 + 0.34), Vector3.BACK, 0.34, 0.04, GOLD, 30, 6)
	# rays from the ball to the halo, each touching both
	for i in 8:
		var a := TAU * i / 8.0 + PI * 0.5
		var c := top + Vector3.UP * (0.56 + 0.1 + 0.34)
		var d := Vector3(cos(a), sin(a), 0)
		if i == 4:
			continue
		k.bar(g, c + d * 0.1, c + d * 0.31, 0.012 if i % 2 else 0.016, GOLD, 6)
	k.blob(g, top + Vector3.UP * 1.0, Vector3(0.09, 0.09, 0.03), GOLD, 5, 12)
	k.bar(g, top + Vector3.UP * 0.6, top + Vector3.UP * 0.94, 0.02, GOLD, 6)
	# area railings
	for r: Array in RAILS:
		_rail_heaven(k, r[0], r[1])


# Over the hood: a gilt boss, a sunburst disc in a standing halo on it, a wing spread to either side.
static func _heaven_door(k, CH: GDScript) -> void:
	var g: SurfaceTool = k.st("gilt")
	var hz := ZF + 0.3   # (the hood's top: 3.24, from the wall to ZF + 0.56)
	var base := Vector3(DOOR_X, 3.238, hz)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.13, 0.0], [0.11, 0.04, null, true], [0.06, 0.07], [0.0, 0.08]], 14, base)
	var c := base + Vector3.UP * (0.07 + 0.25)
	k.torus(g, c, Vector3.BACK, 0.25, 0.03, GOLD, 28, 6)
	k.blob(g, c, Vector3(0.1, 0.1, 0.035), GOLD, 5, 12)
	for i in 12:
		var a := TAU * i / 12.0
		var d := Vector3(cos(a), sin(a), 0)
		var long := i % 2 == 0
		k.bar(g, c + d * 0.08, c + d * (0.24 if long else 0.17), 0.014 if long else 0.011, GOLD, 5)
	for sd: float in [-1.0, 1.0]:
		CH._wing(k, base + Vector3(sd * 0.22, 0.0, 0.0), Vector3(sd, 0, 0), 1.0)
	# beads on the hood's front edges and up the pilasters' faces
	k.bar(g, Vector3(DOOR_X - 1.41, 3.24, ZF + 0.56), Vector3(DOOR_X + 1.41, 3.24, ZF + 0.56), 0.018, GOLD, 8)
	k.bar(g, Vector3(DOOR_X - 1.35, 2.95, ZF + 0.5), Vector3(DOOR_X + 1.35, 2.95, ZF + 0.5), 0.018, GOLD, 8)
	for x: float in [DOOR_X - 1.13, DOOR_X + 1.13]:
		k.bar(g, Vector3(x, 0.4, ZF + 0.112), Vector3(x, 2.95, ZF + 0.112), 0.016, GOLD, 8)


# A gilt railing on the pavement in front of the house: newels at the ends (and between, never more than ~2.2 m
# apart) with a ball and a halo standing on it, balusters with a ball on every other one, top and bottom rails.
static func _rail_heaven(k, x0: float, x1: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	var z := RAIL_Z
	var spans := maxi(1, ceili((x1 - x0) / 2.2))
	for i in spans + 1:
		var x := lerpf(x0, x1, float(i) / spans)
		var at := Vector3(x, -0.02, z)
		k.lathe(g, [[0.0, 0.0, GOLD], [0.055, 0.0], [0.055, 0.1, null, true], [0.035, 0.14], [0.03, 0.88], [0.05, 0.92, null, true], [0.04, 0.97], [0.0, 0.98]], 10, at)
		k.blob(g, at + Vector3.UP * 1.03, Vector3.ONE * 0.055, GOLD, 5, 10)
		if i == 0 or i == spans:
			k.torus(g, at + Vector3.UP * (1.03 + 0.05 + 0.1), Vector3.BACK, 0.1, 0.013, GOLD, 18, 6)
	k.bar(g, Vector3(x0, 0.86, z), Vector3(x1, 0.86, z), 0.022, GOLD, 8)
	k.bar(g, Vector3(x0, 0.12, z), Vector3(x1, 0.12, z), 0.016, GOLD, 6)
	var n := maxi(2, roundi((x1 - x0) / 0.13))
	for i in range(1, n):
		var x := lerpf(x0, x1, float(i) / n)
		var hgt := 0.92 if i % 2 == 0 else 0.86
		k.bar(g, Vector3(x, -0.02, z), Vector3(x, hgt, z), 0.011, GOLD, 5, false)
		if i % 2 == 0:
			k.blob(g, Vector3(x, hgt + 0.02, z), Vector3.ONE * 0.025, GOLD, 4, 6)
	# returns back to the plinth at the house's corners
	for x: float in [x0, x1]:
		if absf(x) > 3.9:
			k.bar(g, Vector3(x, 0.86, ZF - 0.01), Vector3(x, 0.86, z), 0.02, GOLD, 8)
			k.bar(g, Vector3(x, 0.12, ZF + 0.04), Vector3(x, 0.12, z), 0.014, GOLD, 6)
			for zz: float in [ZF + 0.19, ZF + 0.31]:
				k.bar(g, Vector3(x, -0.02, zz), Vector3(x, 0.86, zz), 0.011, GOLD, 5, false)


# ================================================================ hell

static func _hell(k, _look: int) -> void:
	var CC: GDScript = load("res://scripts/crooked_crypt.gd")
	var bone: SurfaceTool = k.st("bone")
	var em: SurfaceTool = k.st("ember")
	var ir: SurfaceTool = k.st("iron")
	# ember beads along the cornice's foot and the string course's
	_loop(k, em, COR0 + 0.004, XW + 0.15, ZF + 0.15, 0.016, EMBER, 6)
	_loop(k, em, SC0 + 0.004, XW + 0.08, ZF + 0.08, 0.014, EMBER, 6)
	# riveted iron straps round the four corners, storey by storey (an L just off each corner)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			for seg: Array in [[PLINTH - 0.02, SC0 + 0.02], [SC1 - 0.02, COR0 + 0.02]]:
				var y0: float = seg[0]
				var y1: float = seg[1]
				var ym := (y0 + y1) * 0.5
				k.cbox(ir, Vector3(sx * (XW - 0.07), ym, sz * (ZF + 0.01)), Vector3(0.15, y1 - y0, 0.016), 0.004, IRON)
				k.cbox(ir, Vector3(sx * (XW + 0.01), ym, sz * (ZF - 0.07)), Vector3(0.016, y1 - y0, 0.13), 0.004, IRON)
				for i in 2:
					var y := lerpf(y0 + 0.4, y1 - 0.4, float(i))
					_rivet(k, Vector3(sx * (XW - 0.07), y, sz * (ZF + 0.018)), Vector3(0, 0, sz))
					_rivet(k, Vector3(sx * (XW + 0.018), y, sz * (ZF - 0.07)), Vector3(sx, 0, 0))
	# a skull on every keystone of the street front
	var v := 0
	for w: Array in WINS.slice(0, 5):
		var f := _face(w[0], w[1])
		var o: Vector3 = f[0]
		var out: Vector3 = f[2]
		var kk := 0.8
		CC._skull(bone, o + Vector3.UP * (float(w[3]) + 0.16 + 0.2432 * kk) + out * 0.03, out, kk, BONE.darkened(0.05 * (v % 3)), v % 3)
		v += 1
	_hell_door(k, CC)
	# bone spines along the hips (bigger up the roof), great horns off the ridge, horns out of the hips' feet
	for h: Array in _hips():
		var a: Vector3 = h[0]
		var b: Vector3 = h[1]
		var down := Vector3(a.x - b.x, 0, a.z - b.z).normalized()
		var n := 12
		for i in n:
			var t := lerpf(0.13, 0.93, float(i) / (n - 1))
			var root := a.lerp(b, t)
			_spine(k, root, down, lerpf(0.26, 0.5, t), lerpf(0.05, 0.075, t), IVORY.darkened(0.06 * (i % 3)))
		_horn(k, a.lerp(b, 0.045) - Vector3.UP * 0.12, down, 0.62, 12)
	for sd: float in [-1.0, 1.0]:
		_horn(k, Vector3(sd * 0.34, RIDGE + ROLL - 0.2, 0), Vector3(sd, 0, 0.0), 1.0, 16)
	_spine(k, Vector3(0, RIDGE + ROLL, 0), Vector3.BACK, 0.6, 0.085, IVORY)
	# horns out of the stacks' caps, front and back, sweeping out along the stack
	for sx: float in [-1.0, 1.0]:
		var s := _stack(sx)
		var cx: float = (float(s[0]) + float(s[1])) * 0.5
		var z0: float = s[2]
		_horn(k, Vector3(cx, 8.645, z0 + 0.03), Vector3.BACK, 0.45, 10)
		_horn(k, Vector3(cx, 8.645, z0 + 1.07), Vector3.FORWARD, 0.45, 10)
	for r: Array in RAILS:
		_rail_hell(k, r[0], r[1])


# A dome rivet with an ember-hot head on a face (out: the face's outward normal).
static func _rivet(k, at: Vector3, out: Vector3) -> void:
	var up := out.normalized()
	var x := up.cross(Vector3.UP if absf(up.y) < 0.9 else Vector3.RIGHT).normalized()
	var bas := Basis(x, up, x.cross(up))
	k.lathe(k.st("ember"), [[0.02, -0.004, EMBER], [0.015, 0.006], [0.0, 0.011]], 6, at, Callable(), bas)


# A bone spine out of a ridge or hip roll at root: up, raked toward `down` (the way the roof falls), tapering.
static func _spine(k, root: Vector3, down: Vector3, ln: float, r: float, col: Color) -> void:
	var dir := (Vector3.UP + down * 0.35).normalized()
	var pts := [root - Vector3.UP * 0.1, root + dir * ln * 0.35, root + dir * ln * 0.7 + down * ln * 0.08, root + dir * ln + down * ln * 0.22]
	HH._tube(k.st("horn"), pts, [r, r * 0.8, r * 0.45, 0.0], [col, col, col.lerp(TIP, 0.4), TIP], 7)


# A horn grown from `root` (on a surface facing up): its first few cm below the surface, up, bending `out`, the tip
# turning up again. Bone to a black tip, ribbed (town_c.gd's).
static func _horn(k, root: Vector3, out: Vector3, sc: float, sides: int) -> void:
	var ctl := [Vector2(0.0, -0.07), Vector2(0.04, 0.5), Vector2(0.62, 0.68), Vector2(0.74, 1.32)]   # (out, up)
	var pts := []
	var radii := []
	var cols := []
	var N := 13
	for i in N + 1:
		var t := float(i) / N
		var u := 1.0 - t
		var lp: Vector2 = ctl[0] * u * u * u + ctl[1] * 3.0 * u * u * t + ctl[2] * 3.0 * u * t * t + ctl[3] * t * t * t
		pts.append(root + (out * lp.x + Vector3.UP * lp.y) * sc)
		var rib := sin(t * 34.0) * (1.0 - t)
		radii.append(0.17 * sc * pow(1.0 - t, 0.85) * (1.0 + 0.05 * rib) * (1.1 if i == 0 else 1.0) if i < N else 0.0)
		cols.append(BONE.lerp(TIP, smoothstep(0.4, 0.97, t)).darkened(0.12 * maxf(-rib, 0.0)))
	HH._tube(k.st("horn"), pts, radii, cols, sides)


# A tapering bone tusk along a cubic curve (4 control points), r at the root.
static func _tusk(k, ctl: Array, r: float, sides: int, n: int) -> void:
	var pts := []
	var radii := []
	var cols := []
	for i in n + 1:
		var t := float(i) / n
		var u := 1.0 - t
		pts.append((ctl[0] as Vector3) * u * u * u + (ctl[1] as Vector3) * 3.0 * u * u * t + (ctl[2] as Vector3) * 3.0 * u * t * t + (ctl[3] as Vector3) * t * t * t)
		radii.append(r * pow(1.0 - t, 0.7) if i < n else 0.0)
		cols.append(IVORY.lerp(Color(0.5, 0.4, 0.26), smoothstep(0.5, 1.0, t)))
	HH._tube(k.st("horn"), pts, radii, cols, sides)


# The door: two great tusks out of the lower step either side of the doorcase, bowing out round the hood and in over
# it; a big skull on the wall over the hood; iron straps with studs across the shut leaves (in the frame's recess).
static func _hell_door(k, CC: GDScript) -> void:
	for sd: float in [-1.0, 1.0]:
		var m := func(p: Vector3) -> Vector3:
			return Vector3(DOOR_X + sd * (p.x - DOOR_X), p.y, p.z)
		var ctl := [m.call(Vector3(0.8, -0.04, 4.03)), m.call(Vector3(0.66, 1.5, 4.1)),
				m.call(Vector3(0.52, 3.0, 4.3)), m.call(Vector3(1.3, 3.62, 4.28))]
		_tusk(k, ctl, 0.085, 12, 14)
	CC._skull(k.st("bone"), Vector3(DOOR_X, SC1 + 0.02 + 0.2432 * 1.05, ZF), Vector3.BACK, 1.05, BONE, 1)
	var ir: SurfaceTool = k.st("iron")
	var zf := 3.375 + 0.035   # (the leaves' faces: the wall's middle + half their 6 cm, the core's _shut_door)
	for y: float in [0.55, 1.85]:
		k.cbox(ir, Vector3(DOOR_X, y, zf + 0.006), Vector3(1.56, 0.075, 0.012), 0.003, IRON)
		for i in 6:
			k.lathe(ir, [[0.016, -0.002, IRON], [0.012, 0.007], [0.0, 0.011]], 6, Vector3(DOOR_X - 0.7 + 0.28 * i, y, zf + 0.012), Callable(), Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN))


# An iron railing: square bars to spear tips over the top rail, spiked newels with an ember collar, swags of chain
# between the newels, returns back to the plinth at the corners.
static func _rail_hell(k, x0: float, x1: float) -> void:
	var ir: SurfaceTool = k.st("iron")
	var z := RAIL_Z
	var spans := maxi(1, ceili((x1 - x0) / 2.2))
	var posts := []
	for i in spans + 1:
		var x := lerpf(x0, x1, float(i) / spans)
		posts.append(x)
		k.cbox(ir, Vector3(x, 0.47, z), Vector3(0.075, 0.98, 0.075), 0.01, IRON)
		k.lathe(ir, [[0.0, 0.0, IRON], [0.06, 0.0], [0.05, 0.04, null, true], [0.02, 0.08], [0.0, 0.32]], 6, Vector3(x, 0.955, z))
		k.torus(k.st("ember"), Vector3(x, 0.985, z), Vector3.UP, 0.04, 0.014, EMBER, 12, 5)
	k.cbox(ir, Vector3((x0 + x1) * 0.5, 0.86, z), Vector3(x1 - x0, 0.035, 0.03), 0.006, IRON)
	k.cbox(ir, Vector3((x0 + x1) * 0.5, 0.12, z), Vector3(x1 - x0, 0.03, 0.026), 0.006, IRON)
	var n := maxi(2, roundi((x1 - x0) / 0.12))
	for i in range(1, n):
		var x := lerpf(x0, x1, float(i) / n)
		k.bar(ir, Vector3(x, -0.02, z), Vector3(x, 0.95, z), 0.011, IRON, 4, false)
		k.lathe(ir, [[0.0, 0.0, IRON], [0.026, 0.0], [0.03, 0.025], [0.0, 0.13]], 4, Vector3(x, 0.94, z))
	for i in posts.size() - 1:
		_chain(k, Vector3(posts[i] + 0.04, 0.78, z + 0.04), Vector3(posts[i + 1] - 0.04, 0.78, z + 0.04), 0.24)
	for x: float in [x0, x1]:
		if absf(x) > 3.9:
			k.cbox(ir, Vector3(x, 0.86, (ZF - 0.01 + z) * 0.5), Vector3(0.03, 0.035, z - ZF + 0.01), 0.006, IRON)
			k.cbox(ir, Vector3(x, 0.12, (ZF + 0.04 + z) * 0.5), Vector3(0.026, 0.03, z - ZF - 0.04), 0.006, IRON)
			for zz: float in [ZF + 0.19, ZF + 0.31]:
				k.bar(ir, Vector3(x, -0.02, zz), Vector3(x, 0.95, zz), 0.011, IRON, 4, false)
				k.lathe(ir, [[0.0, 0.0, IRON], [0.026, 0.0], [0.03, 0.025], [0.0, 0.13]], 4, Vector3(x, 0.94, zz))


# A swag of round iron links from a to b sagging `sag` in the middle (each link turned a quarter to the last).
static func _chain(k, a: Vector3, b: Vector3, sag: float) -> void:
	var ir: SurfaceTool = k.st("iron")
	var ln := a.distance_to(b) + sag
	var n := maxi(4, roundi(ln / 0.062))
	var prev := a
	for i in n + 1:
		var t := float(i) / n
		var p := a.lerp(b, t) + Vector3.DOWN * sag * 4.0 * t * (1.0 - t)
		var t2 := minf(1.0, t + 1.0 / n)
		var q := a.lerp(b, t2) + Vector3.DOWN * sag * 4.0 * t2 * (1.0 - t2)
		var dir := (q - p).normalized() if i < n else (p - prev).normalized()
		var ax := Vector3.BACK if i % 2 == 0 else dir.cross(Vector3.BACK).normalized()
		k.torus(ir, p, ax, 0.034, 0.008, IRON, 6, 3)
		prev = p


# A light gilt wing (cloud_houses._wing's shape, four feathers, low detail): for the many small ones on the keystones.
static func _wing_lite(k, CH: GDScript, root: Vector3, out: Vector3, sc: float) -> void:
	var o := Vector3(out.x, 0.0, out.z).normalized()
	var up := Vector3.UP
	var side := o.cross(up).normalized()
	var g: SurfaceTool = k.st("gilt")
	CH._ell(k, g, root + o * 0.05 * sc + up * 0.03 * sc, Basis(o, up, side), Vector3(0.12, 0.08, 0.045) * sc, GOLD, 3, 6)
	var fan := [[78.0, 0.36], [54.0, 0.5], [30.0, 0.48], [8.0, 0.36]]
	for j in fan.size():
		var ang := deg_to_rad(float(fan[j][0]))
		var ln: float = float(fan[j][1]) * sc
		var dir := (o * cos(ang) + up * sin(ang)).normalized()
		var thin := side.rotated(dir, deg_to_rad(5.0 * j - 7.5))
		var wide := thin.cross(dir).normalized()
		CH._ell(k, g, root + dir * (ln * 0.5 + 0.03 * sc), Basis(dir, wide, thin), Vector3(ln * 0.5, 0.06 * sc, 0.02 * sc), GOLD, 3, 6)
