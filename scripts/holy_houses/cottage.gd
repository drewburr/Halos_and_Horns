# Heavenly / Hellish Cottage (solid): the walk-in cottage (house_cottage.gd) closed up by holy_houses.gd (the inside
# dropped, a lit liner box behind the windows, the front door shut by the core's _shut_door: two leaves in the wall's
# thickness with a halo knocker / iron ring). build() adds the ornaments. Placed off house_cottage.gd's own numbers
# (metres, front +z, origin bottom middle; the walk-in is built at its own size): walls x +-3.5, z +-3.0 (outer faces),
# 3.1 high; the thatch's top surface y = 6.344 - 0.9 |z| (0.484 thick, measured upright), eaves at z +-3.5 (y 3.194),
# verge end faces at x +-3.8 for |z| 1.667..3.5, half-hips from y 4.844 to the apex x +-2.8625 at the ridge; the straw
# ridge roll tops out at 6.594 (z 0) and ends at x +-2.98; the stack x 2.35..3.1, z -2.745..-2.1, its cap 6.15..6.25.
# The door (x -1.3, 1.7 wide, 2.65 high) in a heavy frame whose face is z 3.05 (posts to |dx| 0.87, head to 0.91).
# Each window's timber trim (hollow_buildings frames()): jambs 0.14 wide, face 0.05 out; lintel to 0.14 over the
# head, face 0.062 out; the sill 0.12 deep under the opening, 0.19 out, 0.2 past each side.
#   heaven: every roof edge (eaves, verges, half-hip eaves, hips, the ridge roll) beaded in gilt; gilt halos cresting
#     the ridge, a gilt finial with a spoked halo at each ridge end; wing bargeboards (a white board, a row of gilt
#     primaries hanging from it, longer toward the eaves, white coverts over their roots: the two verges of an end
#     spread like wings); a
#     winged cherub with a halo and sun rays on each gable; a gilt band round the stack, its cap edged in gilt, a
#     winged halo standing on the cap's front; each window's trim edged in gilt with a sunrise of gilt rays on the
#     lintel; the door frame beaded in gilt, a winged cherub over it, gilt strap hinges on the shut leaves.
#   hell: charred bargeboards strapped in iron, a row of bone fangs under each; a horn grown out of the top of each
#     verge (four: the gable ends' brows); a row of bone spines along the ridge roll, a great curved bone spike out
#     of each ridge end; a big relief skull on each gable; the stack banded in iron with iron spikes
#     on the cap's corners, live coals in the pots; every window a maw (bone fangs down from the lintel, up from the
#     sill); the door between two great tusks rising out of the ground and curving in over it, a skull keystone, a
#     chain swagged between the tusks, iron straps with spikes on the leaves; a bone picket fence (femurs on an iron
#     rail) set into the ground along the front.
# Every piece sits on or sinks into what it belongs to; no two of these pieces share a face plane.
extends RefCounted

const HH = preload("res://scripts/holy_houses.gd")

const HW := 3.5
const HD := 3.0
const R := 6.3443        # the slopes' ridge line (top surface)
const E := 3.1943        # the eaves' top edge
const ZE := 3.5
const X := 3.8           # the verges' end faces
const YC := 4.8443       # the half-hips' eaves
const ZC := 1.6667
const XR := 2.8625       # the hips' apex
const RL := 2.9825       # the ridge roll's ends
const ROLL := 6.5943     # the ridge roll's top
const PITCH := 0.9
const TV := 0.4843
const STACK := [2.35, 3.1, -2.745, -2.1, 6.15]
const DX := -1.3
const DFACE := 3.05
const LEAF_Z := 2.875    # the shut leaves' middle (front faces 0.03 out of it, +-2 mm)
# [side, u, width, bottom, top, state: 0 shut, 1 wide open, 2 ajar]
const WINDOWS := [["front", 1.6, 1.3, 1.0, 2.2, 0], ["back", 0.0, 1.4, 1.0, 2.2, 1], ["left", 0.0, 1.2, 1.0, 2.2, 1],
		["right", 0.3, 1.2, 1.0, 2.2, 2]]

const GOLD := Color(0.96, 0.8, 0.42)
const GOLD_LT := Color(0.99, 0.87, 0.55)
const WHITE := Color(0.97, 0.95, 0.9)
const BONE := Color(0.86, 0.8, 0.68)
const IVORY := Color(0.93, 0.88, 0.76)
const TIP := Color(0.2, 0.15, 0.12)
const IRON := Color(0.13, 0.11, 0.1)
const CHAR := Color(0.1, 0.07, 0.06)
const COAL := Color(1.0, 0.5, 0.2)


static func build(k, hv: bool, _look: int) -> void:
	if hv:
		_heaven(k)
	else:
		_hell(k)


# own_bone: Kit-built bone (fangs, spines, femurs): the bone material, in a bucket of its own (they carry UVs; the
# core's horn tubes don't, the crypt skulls carry UV2).
static func material(_bucket: String) -> Material:
	return HH._mat("bone")


# ---------------------------------------------------------------- the built cottage

static var _panes := {}
static var _warmed := {}
# Gilded (heaven look 1) made warm: honey thatch, cream render (the core's look 1 reads near-all-white on a cottage)
const WARM := {"thatch": Color(0.93, 0.74, 0.38), "plaster": Color(0.97, 0.89, 0.72)}


# Every pane of glass (the casements', and the lantern's) lit from inside: warm gold (heaven) or lava (hell); a
# surface override on the walk-in's dressing (its glass surface), the shared meshes untouched. Heaven's Gilded look
# also gets its warm thatch and render.
static func adjust(root: Node3D, hv: bool, look: int) -> void:
	var glass: Material = load("res://scripts/house_kit.gd").dmat("glass")
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		var nm := String(mi.name)
		if nm.begins_with("Ornament") or nm == "Liner" or not (mi.mesh is ArrayMesh):
			continue
		if hv and look == 1:
			mi.mesh = _warm(mi.mesh, nm == "Mesh")
		for si in mi.mesh.get_surface_count():
			if mi.mesh.surface_get_material(si) == glass:
				mi.set_surface_override_material(si, _pane(hv))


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


static func _warm(src: ArrayMesh, linear: bool) -> ArrayMesh:
	var key := src.get_instance_id()
	if _warmed.has(key):
		return _warmed[key]
	var thatches: Array = HH._thatch.values()
	var out := ArrayMesh.new()
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var smat := src.surface_get_material(si)
		var cls := "thatch" if thatches.has(smat) else HH._surface_class(smat)
		var cols = arrays[Mesh.ARRAY_COLOR]
		if WARM.has(cls) and cols != null and (cols as PackedColorArray).size() > 0:
			var pc: PackedColorArray = cols
			var was: Color = HH.HOLY[cls][1]
			var wl := was.r * 0.3 + was.g * 0.59 + was.b * 0.11
			var t: Color = WARM[cls]
			for i in pc.size():
				var s := pc[i].linear_to_srgb() if linear else pc[i]
				var r := clampf((s.r * 0.3 + s.g * 0.59 + s.b * 0.11) / wl, 0.68, 1.15)
				var o := Color(minf(t.r * r, 1.0), minf(t.g * r, 1.0), minf(t.b * r, 1.0), pc[i].a)
				pc[i] = o.srgb_to_linear() if linear else o
			arrays[Mesh.ARRAY_COLOR] = pc
		var fmt := src.surface_get_format(si)
		var flags := 0
		for ch in 4:
			var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= ((fmt >> sh) & Mesh.ARRAY_FORMAT_CUSTOM_MASK) << sh
		out.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays, [], {}, flags)
		out.surface_set_material(si, smat)
		out.surface_set_name(si, src.surface_get_name(si))
	_warmed[key] = out
	return out


# ---------------------------------------------------------------- places

# A wall's frame: [the face at (u, y 0), along, out].
static func _wall(side: String, u: float) -> Array:
	match side:
		"front": return [Vector3(u, 0, HD), Vector3.RIGHT, Vector3.BACK]
		"back": return [Vector3(u, 0, -HD), Vector3.RIGHT, Vector3.FORWARD]
		"right": return [Vector3(HW, 0, u), Vector3.BACK, Vector3.RIGHT]
	return [Vector3(-HW, 0, u), Vector3.BACK, Vector3.LEFT]


# The four verges: [the top end (at the half-hip's eave), the eave end, out (+-x)].
static func _verges() -> Array:
	var out := []
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			out.append([Vector3(sx * X, YC, sz * ZC), Vector3(sx * X, E, sz * ZE), Vector3(sx, 0, 0)])
	return out


# Catmull-Rom through ctl, n points.
static func _curve(ctl: Array, n: int) -> Array:
	var m := ctl.size()
	var out := []
	for i in n:
		var t := float(i) / (n - 1) * (m - 1)
		var sg := mini(int(t), m - 2)
		var u := t - sg
		var p0: Vector3 = ctl[maxi(sg - 1, 0)]
		var p1: Vector3 = ctl[sg]
		var p2: Vector3 = ctl[sg + 1]
		var p3: Vector3 = ctl[mini(sg + 2, m - 1)]
		out.append(0.5 * (p1 * 2.0 + (p2 - p0) * u + (p0 * 2.0 - p1 * 5.0 + p2 * 4.0 - p3) * u * u + (p1 * 3.0 - p0 - p2 * 3.0 + p3) * u * u * u))
	return out


# A pointed ray in relief: a little ridge from a (w either side) to its point b, h proud along n.
static func _ray(k, st: SurfaceTool, a: Vector3, b: Vector3, w: float, n: Vector3, h: float, col: Color) -> void:
	var dir := (b - a).normalized()
	var side := n.cross(dir).normalized() * w
	var a1 := a - side
	var a2 := a + side
	var ar := a + n * h
	k.tri(st, a1, ar, b, col, n - side.normalized())
	k.tri(st, ar, a2, b, col, n + side.normalized())
	k.tri(st, a1, a2, ar, col, -dir)


# A cone (a fang or spike) from root along dir: root radius r, length ln (the first 0.03 sunk behind the root).
static func _fang(k, st: SurfaceTool, root: Vector3, dir: Vector3, r: float, ln: float, col: Color, tip := Color(0, 0, 0, 0), n := 6) -> void:
	var d := dir.normalized()
	var a := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	var bas := Basis(a, d, a.cross(d))
	var tc := tip if tip.a > 0.0 else col.darkened(0.25)
	k.lathe(st, [[0.0, -0.03, col], [r, -0.03], [r * 0.85, ln * 0.3], [r * 0.4, ln * 0.7, tc], [0.0, ln]], n, root, Callable(), bas)


# ---------------------------------------------------------------- heaven

static func _heaven(k) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var g: SurfaceTool = k.st("gilt")
	# the thatch's edges beaded in gilt: one loop round the eaves, verges and half-hip eaves; the hips; the roll's top
	k.tube(g, [Vector3(-X, E, ZE), Vector3(X, E, ZE), Vector3(X, YC, ZC), Vector3(X, YC, -ZC), Vector3(X, E, -ZE),
			Vector3(-X, E, -ZE), Vector3(-X, YC, -ZC), Vector3(-X, YC, ZC)], 0.034, GOLD, 8, false, true)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.tube(g, [Vector3(sx * X, YC, sz * ZC), Vector3(sx * XR, R, 0)], 0.03, GOLD, 8)
	k.tube(g, [Vector3(-RL - 0.012, ROLL, 0), Vector3(RL + 0.012, ROLL, 0)], 0.034, GOLD, 8)
	# little halos cresting the ridge, each on a stem out of the roll
	for i in 7:
		var x := lerpf(-2.1, 2.1, i / 6.0)
		k.bar(g, Vector3(x, ROLL - 0.05, 0), Vector3(x, ROLL + 0.1, 0), 0.014, GOLD, 6)
		k.torus(g, Vector3(x, ROLL + 0.19, 0), Vector3.BACK, 0.09, 0.014, GOLD_LT, 14, 4)
	# a gilt finial at each end of the roll: a turned boss, a rod, a spoked level halo, a ball and a point
	for sx: float in [-1.0, 1.0]:
		var b := Vector3(sx * (RL - 0.14), ROLL - 0.06, 0)
		k.lathe(g, [[0.0, 0.0, GOLD], [0.09, 0.0], [0.075, 0.07, null, true], [0.03, 0.16], [0.03, 0.44], [0.0, 0.45]], 12, b)
		var hc := b + Vector3.UP * 0.32
		k.torus(g, hc, Vector3.UP, 0.16, 0.016, GOLD_LT, 20, 5)
		for j in 4:
			var dv := Vector3(cos(j * PI * 0.5 + PI * 0.25), 0, sin(j * PI * 0.5 + PI * 0.25))
			k.bar(g, hc + dv * 0.025, hc + dv * 0.15, 0.008, GOLD, 5)
		k.blob(g, b + Vector3.UP * 0.5, Vector3.ONE * 0.065, GOLD, 6, 10)
		_fang(k, g, b + Vector3.UP * 0.56, Vector3.UP, 0.025, 0.18, GOLD, GOLD, 8)
	# wing bargeboards
	for v: Array in _verges():
		_wing_board(k, v[0], v[1], v[2])
	# a winged cherub with sun rays on each gable
	for sx: float in [-1.0, 1.0]:
		var o := Vector3(sx, 0, 0)
		var c := Vector3(sx * HW, 3.86, 0)
		var al := Vector3(0, 0, -sx)
		for j in 5:
			var ang := deg_to_rad(40.0 + 25.0 * j)
			var dv := al * cos(ang) + Vector3.UP * sin(ang)
			var ln := 0.3 if j % 2 == 0 else 0.22
			_ray(k, g, c + dv * 0.3 - o * 0.004, c + dv * (0.3 + ln) - o * 0.004, 0.035, o, 0.026, GOLD)
		_cherub(k, CH, c, o, 1.0)
	# the stack: a gilt band, the cap's top edges beaded, a winged halo standing on the cap's front
	var sxm := (float(STACK[0]) + float(STACK[1])) * 0.5
	var szm := (float(STACK[2]) + float(STACK[3])) * 0.5
	k.cbox(g, Vector3(sxm, 5.9, szm), Vector3(float(STACK[1]) - float(STACK[0]) + 0.05, 0.09, float(STACK[3]) - float(STACK[2]) + 0.05), 0.015, GOLD)
	var cy: float = float(STACK[4]) + 0.1
	k.tube(g, [Vector3(STACK[0] - 0.06, cy, STACK[2] - 0.06), Vector3(STACK[1] + 0.06, cy, STACK[2] - 0.06),
			Vector3(STACK[1] + 0.06, cy, STACK[3] + 0.06), Vector3(STACK[0] - 0.06, cy, STACK[3] + 0.06)], 0.02, GOLD, 6, false, true)
	var fb := Vector3(sxm, cy - 0.01, -2.15)
	k.lathe(g, [[0.0, 0.0, GOLD], [0.065, 0.0], [0.05, 0.05, null, true], [0.02, 0.12], [0.02, 0.2], [0.0, 0.21]], 10, fb)
	var hc2 := fb + Vector3.UP * 0.36
	k.torus(g, hc2, Vector3.BACK, 0.16, 0.022, GOLD_LT, 22, 6)
	for s: float in [-1.0, 1.0]:
		CH._wing(k, hc2 + Vector3(s * 0.17, -0.04, 0), Vector3(s, 0, 0), 0.5)
	# windows: the trim edged in gilt, a sunrise on the lintel
	for w: Array in WINDOWS:
		_window_holy(k, w)
	# the door: the frame beaded, a cherub over it, gilt strap hinges on the shut leaves
	var dz := DFACE
	k.tube(g, [Vector3(DX - 0.87, 0.16, dz), Vector3(DX - 0.87, 2.56, dz), Vector3(DX - 0.91, 2.56, dz + 0.002), Vector3(DX - 0.91, 2.65, dz + 0.002),
			Vector3(DX + 0.91, 2.65, dz + 0.002), Vector3(DX + 0.91, 2.56, dz + 0.002), Vector3(DX + 0.87, 2.56, dz), Vector3(DX + 0.87, 0.16, dz)], 0.018, GOLD, 6)
	_cherub(k, CH, Vector3(DX, 2.83, HD), Vector3.BACK, 0.66, 0.7)
	for s: float in [-1.0, 1.0]:
		var zf := LEAF_Z + s * 0.002 + 0.03
		for y: float in [0.55, 2.25]:
			k.cbox(g, Vector3(DX + s * 0.5, y, zf + 0.006), Vector3(0.5, 0.045, 0.008), 0.003, GOLD)
			k.blob(g, Vector3(DX + s * 0.25, y, zf + 0.006), Vector3(0.035, 0.035, 0.009), GOLD, 4, 8)


# A winged cherub in relief on a wall at c (on its face), looking out: a gilt head, a halo behind its crown, a gilt
# wing to each side.
static func _cherub(k, CH: GDScript, c: Vector3, o: Vector3, sc: float, wsc := -1.0) -> void:
	var g: SurfaceTool = k.st("gilt")
	var side := o.cross(Vector3.UP).normalized()
	CH._ell(k, g, c + o * 0.03 * sc, Basis(side, Vector3.UP, o), Vector3(0.1, 0.11, 0.07) * sc, GOLD_LT, 6, 10)
	k.torus(g, c + Vector3.UP * 0.15 * sc + o * 0.008, o, 0.11 * sc, 0.016 * sc, GOLD, 18, 5)
	for s: float in [-1.0, 1.0]:
		CH._wing(k, c + side * s * 0.08 * sc - Vector3.UP * 0.03 * sc + o * 0.03, side * s, 0.85 * sc if wsc < 0.0 else wsc)


# A wing bargeboard on a verge from a (top) to b (eave end): a white board standing off the thatch's end face, a row of
# gilt feathers hanging from it, longer toward the eave, swept that way, alternately a little in and out.
static func _wing_board(k, a: Vector3, b: Vector3, out: Vector3) -> void:
	var d := (b - a).normalized()
	var up := out.cross(d).normalized()
	if up.y < 0.0:
		up = -up
	var L := a.distance_to(b)
	k.cbox(k.st("paint"), (a + b) * 0.5 - up * 0.06 + out * 0.035, Vector3(L + 0.02, 0.16, 0.03), 0.006, WHITE, Basis(d, up, out))
	var g: SurfaceTool = k.st("gilt")
	var pw: SurfaceTool = k.st("paint")
	var hz := Vector3(0, 0, signf(b.z - a.z))
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var n := 11
	for i in n:
		var t := (i + 0.5) / n
		var p := a.lerp(b, t) - up * 0.1 + out * (0.026 if i % 2 == 0 else 0.04)
		var ln := lerpf(0.32, 0.8, pow(t, 0.8))
		var ang := deg_to_rad(lerpf(8.0, 38.0, t))
		var fd := (Vector3.DOWN * cos(ang) + hz * sin(ang)).normalized()
		var wide := fd.cross(out).normalized()
		CH._ell(k, g, p + fd * (ln * 0.5 - 0.03), Basis(wide, fd, out), Vector3(0.1, ln * 0.5, 0.011), GOLD if i % 2 == 0 else GOLD_LT, 4, 8)
	# white coverts over the primaries' roots
	for i in 12:
		var t := (i + 0.5) / 12.0
		var p := a.lerp(b, t) - up * 0.1 + out * 0.058
		var fd := (Vector3.DOWN * cos(0.3) + hz * sin(0.3)).normalized()
		CH._ell(k, pw, p + fd * 0.07, Basis(fd.cross(out).normalized(), fd, out), Vector3(0.075, 0.11, 0.01), WHITE.darkened(0.04 * (i % 2)), 4, 7)


static func _window_holy(k, w: Array) -> void:
	var g: SurfaceTool = k.st("gilt")
	var f := _wall(w[0], w[1])
	var c0: Vector3 = f[0]
	var al: Vector3 = f[1]
	var o: Vector3 = f[2]
	var hw := float(w[2]) * 0.5
	var b := float(w[3])
	var t := float(w[4])
	var p := func(a: float, y: float, n: float) -> Vector3: return c0 + al * a + Vector3.UP * y + o * n
	k.tube(g, [p.call(-(hw + 0.146), b + 0.012, 0.056), p.call(-(hw + 0.146), t + 0.146, 0.056), p.call(hw + 0.146, t + 0.146, 0.056),
			p.call(hw + 0.146, b + 0.012, 0.056)], 0.022, GOLD, 6)
	var sun: Vector3 = p.call(0.0, t + 0.14, 0.0)
	load("res://scripts/cloud_houses.gd")._ell(k, g, sun, Basis(al, Vector3.UP, o), Vector3(0.13, 0.13, 0.035), GOLD_LT, 6, 12)
	for i in 9:
		var ang := deg_to_rad(10.0 + 20.0 * i)
		var dv := al * cos(ang) + Vector3.UP * sin(ang)
		var ln := 0.22 if i % 2 == 0 else 0.14
		_ray(k, g, sun + dv * 0.15 - o * 0.003, sun + dv * (0.17 + ln) - o * 0.003, 0.03, o, 0.024, GOLD)


# ---------------------------------------------------------------- hell

static func _hell(k) -> void:
	var CC: GDScript = load("res://scripts/crooked_crypt.gd")
	var bone: SurfaceTool = k.st("own_bone")
	var iron: SurfaceTool = k.st("iron")
	# charred bargeboards with bone fangs under them, iron straps; a horn out of the top of each verge
	for v: Array in _verges():
		var a: Vector3 = v[0]
		var b: Vector3 = v[1]
		var out: Vector3 = v[2]
		var d := (b - a).normalized()
		var up := out.cross(d).normalized()
		if up.y < 0.0:
			up = -up
		var L := a.distance_to(b)
		var bas := Basis(d, up, out)
		k.cbox(k.st("paint"), (a + b) * 0.5 - up * 0.07 + out * 0.035, Vector3(L + 0.02, 0.2, 0.05), 0.008, CHAR, bas)
		for t: float in [0.22, 0.55, 0.85]:
			k.cbox(iron, a.lerp(b, t) - up * 0.07 + out * 0.035, Vector3(0.06, 0.23, 0.07), 0.006, IRON, bas)
		for i in 9:
			var t := (i + 0.5) / 9.0
			if absf(t - 0.22) < 0.04 or absf(t - 0.55) < 0.04 or absf(t - 0.85) < 0.04:
				continue
			_fang(k, bone, a.lerp(b, t) - up * 0.165 + out * 0.035, Vector3.DOWN, 0.026, 0.1 + 0.08 * (i % 2) + 0.06 * t, BONE)
		var zr := signf(a.z) * 1.95
		var root := Vector3(out.x * 3.74, R - absf(zr) * PITCH - 0.22, zr)
		HH._horn(k, root, Basis(Vector3(0, 0, signf(a.z)), Vector3.UP, out), 0.72)
	# bone spines along the ridge roll; a great curved bone spike out of each end of it
	for i in 15:
		var x := lerpf(-2.6, 2.6, i / 14.0)
		var h := 0.3 + 0.14 * float(i % 2) - 0.08 * absf(x) / 2.6
		var lean := Basis(Vector3.BACK, -0.25 * x / 2.6)
		_fang(k, bone, Vector3(x, ROLL - 0.06, 0), lean * Vector3.UP, 0.06, h + 0.05, BONE)
	for sx: float in [-1.0, 1.0]:
		var base := Vector3(sx * (RL - 0.16), ROLL - 0.16, 0)
		var pts := []
		var radii := []
		var cols := []
		for i in 13:
			var t := i / 12.0
			pts.append(base + Vector3(sx * 0.6 * t * t, 0.78 * t, 0))
			radii.append(0.1 * pow(1.0 - t, 0.8) if i < 12 else 0.0)
			cols.append(IVORY.lerp(TIP, smoothstep(0.4, 1.0, t)))
		HH._tube(k.st("horn"), pts, radii, cols, 9)
	# a skull on each gable
	for sx: float in [-1.0, 1.0]:
		CC._skull(k.st("bone"), Vector3(sx * HW, 3.9, 0), Vector3(sx, 0, 0), 2.2, BONE, 0 if sx > 0.0 else 1)
	# the stack: banded in iron, iron spikes on the cap's corners, live coals in the pots
	var sxm := (float(STACK[0]) + float(STACK[1])) * 0.5
	var szm := (float(STACK[2]) + float(STACK[3])) * 0.5
	k.cbox(iron, Vector3(sxm, 5.92, szm), Vector3(float(STACK[1]) - float(STACK[0]) + 0.05, 0.08, float(STACK[3]) - float(STACK[2]) + 0.05), 0.012, IRON)
	var cy: float = float(STACK[4]) + 0.1
	for cx: float in [STACK[0] - 0.02, STACK[1] + 0.02]:
		for cz: float in [STACK[2] - 0.02, STACK[3] + 0.02]:
			_fang(k, iron, Vector3(cx, cy, cz), Vector3.UP, 0.035, 0.26, IRON, IRON, 6)
	for i in 2:
		var px := lerpf(STACK[0], STACK[1], 0.3 + 0.4 * i)
		k.blob(k.st("ember"), Vector3(px, cy + 0.4 + 0.08 * i - 0.012, szm), Vector3(0.095, 0.02, 0.095), COAL, 4, 10)
	# windows: maws
	for w: Array in WINDOWS:
		_window_hell(k, w)
	_door_hell(k, CC)
	# a bone picket fence along the front (femurs on an iron rail), set into the ground; open at the door
	for seg: Array in [[-3.45, -2.62, 4], [0.08, 3.45, 13]]:
		var z := 3.47
		var n: int = seg[2]
		for i in n:
			var x := lerpf(seg[0], seg[1], float(i) / (n - 1))
			var top := 0.52 + 0.05 * sin(x * 7.3)
			k.tube(bone, [Vector3(x, -0.05, z), Vector3(x, top, z)], 0.024, BONE.darkened(0.05 * (i % 2)), 6)
			for s: float in [-1.0, 1.0]:
				k.blob(bone, Vector3(x + s * 0.026, top + 0.012, z), Vector3(0.034, 0.03, 0.03), BONE, 3, 6)
		k.bar(iron, Vector3(seg[0], 0.36, z), Vector3(seg[1], 0.36, z), 0.014, IRON, 6)


static func _window_hell(k, w: Array) -> void:
	var bone: SurfaceTool = k.st("own_bone")
	var f := _wall(w[0], w[1])
	var c0: Vector3 = f[0]
	var al: Vector3 = f[1]
	var o: Vector3 = f[2]
	var sc := float(w[2]) / 1.2
	var b := float(w[3])
	var t := float(w[4])
	var ajar := int(w[5]) == 2
	for e: Array in [[-0.4, 0.12], [-0.2, 0.17], [0.0, 0.25], [0.2, 0.17], [0.4, 0.12]]:
		if ajar and absf(float(e[0])) > 0.1:
			continue
		_fang(k, bone, c0 + al * float(e[0]) * sc + Vector3.UP * (t + 0.02) + o * 0.03, Vector3.DOWN, 0.033, float(e[1]) + 0.02, BONE)
	if ajar:
		return
	for e: Array in [[-0.3, 0.1], [-0.1, 0.14], [0.1, 0.14], [0.3, 0.1]]:
		_fang(k, bone, c0 + al * float(e[0]) * sc + Vector3.UP * (b + 0.0) + o * 0.07, Vector3.UP, 0.03, float(e[1]) + 0.012, BONE)


static func _door_hell(k, CC: GDScript) -> void:
	var iron: SurfaceTool = k.st("iron")
	# two tusks out of the ground beside the frame, curving in over it toward the skull
	var tusk_at := {}
	for s: float in [-1.0, 1.0]:
		var x0 := DX + s * 1.08
		var ctl := []
		for e: Vector3 in [Vector3(0.0, -0.06, 0.0), Vector3(-0.02, 0.7, 0.0), Vector3(-0.02, 1.5, 0.0), Vector3(0.03, 2.15, 0.01),
				Vector3(0.16, 2.6, 0.03), Vector3(0.36, 2.84, 0.06), Vector3(0.58, 2.92, 0.085)]:
			ctl.append(Vector3(x0 - s * e.x, e.y, 3.17 - e.z))
		var pts := _curve(ctl, 18)
		var radii := []
		var cols := []
		for i in pts.size():
			var t := float(i) / (pts.size() - 1)
			radii.append((0.085 * pow(1.0 - t, 0.7) + 0.006) if i < pts.size() - 1 else 0.0)
			cols.append(IVORY.lerp(BONE.darkened(0.1), t * 0.6).lerp(TIP, smoothstep(0.75, 1.0, t)))
		HH._tube(k.st("horn"), pts, radii, cols, 10)
		# where the chain hangs from: the tusk at y ~2.3
		for p: Vector3 in pts:
			if p.y > 2.3:
				tusk_at[s] = p
				break
	CC._skull(k.st("bone"), Vector3(DX, 2.85, HD), Vector3.BACK, 1.0, BONE, 1)
	# a chain swagged between the tusks, in front of the door's head
	var a: Vector3 = tusk_at[-1.0]
	var b: Vector3 = tusk_at[1.0]
	var L := a.distance_to(b)
	var nl := int(L / 0.08)
	for i in nl + 1:
		var t := float(i) / nl
		var p := a.lerp(b, t) + Vector3.DOWN * 0.3 * (1.0 - pow(2.0 * t - 1.0, 2.0))
		var t2 := minf(t + 0.01, 1.0)
		var t1 := maxf(t - 0.01, 0.0)
		var tan := (a.lerp(b, t2) + Vector3.DOWN * 0.3 * (1.0 - pow(2.0 * t2 - 1.0, 2.0))) - (a.lerp(b, t1) + Vector3.DOWN * 0.3 * (1.0 - pow(2.0 * t1 - 1.0, 2.0)))
		var ax := Vector3.BACK if i % 2 == 0 else tan.normalized().cross(Vector3.BACK).normalized()
		k.torus(iron, p, ax, 0.045, 0.011, IRON, 8, 4)
	# iron straps with spikes on the shut leaves
	for s: float in [-1.0, 1.0]:
		var zf := LEAF_Z + s * 0.002 + 0.03
		for y: float in [0.5, 1.3, 2.25]:
			k.cbox(iron, Vector3(DX + s * 0.39, y, zf + 0.007), Vector3(0.7, 0.06, 0.01), 0.003, IRON)
			for j in 3:
				_fang(k, iron, Vector3(DX + s * (0.14 + 0.22 * j), y, zf + 0.012), Vector3.BACK, 0.016, 0.05, IRON, IRON, 5)
