# Heavenly and Hellish houses (Ted, Dec 17: "a few generic, non-enterrable, demon and angel houses... the equivalents
# of contemporary and medieval builds"). Not walk-in: solid "building" kinds (HollowBuildings routes every kind in
# KINDS here). One theming layer over buildings the game already has, not 30 new ones:
#   - the medieval village's hand-built buildings (refined_village_a/b.gd) and three of the town buildings
#     (town_buildings.gd) come from Models._raw(id), exactly as a placed structure would, with collision from
#     Models.faces(id) (the same solid shape the plain one has);
#   - the walk-in Cottage and Townhouse come from HollowBuildings.make(kind) and are closed up: the furnished inside is
#     dropped, the doors lose their script (they stay shut), and a lit liner box just inside the outer walls fills the
#     rooms (seen through every window as a glowing pane, and it is the solid core you bump into).
# Then:
#   1. every vertex colour is swapped for the theme's (`_recolor`): a bucket's own class where the bucket says what it
#      is (stone, plaster, oak, slate...), else a class read off the colour itself (`_classify`). A colour keeps how
#      light or dark it was against its class (stone courses, grain and stripes still read). Alpha (which stone,
#      which town material) is never touched. Window glass glows (`_pane`): warm gold for heaven, ember for hell.
#   2. ornaments go on each building's own anchors (BASES): ridge ends ("g", gables: a winged halo / a pair of horns),
#      ridges ("r": gilt cresting balls / iron spikes), peaks ("p": a gilt finial under a floating halo / an iron
#      spike with an ember bead) and the door ("d": a small winged halo / small horns).
# Looks: heaven 0 Morning (white marble, honey oak, sky-blue roof), 1 Gilded (sandstone, white-painted timber, golden
# roof); hell 0 Charred (black basalt, charred oak, oxblood plaster), 1 Hellstone (red stone, ash plaster, red roof).
# No instance uniforms (Creative pieces); materials are shared, meshes cached per base, theme and look. Everything an
# ornament adds stands a few cm off the faces it sits on (no coplanar faces); ornaments don't collide (all small).
# Front +z, origin the bottom middle, like the buildings they come from.
extends RefCounted

const PG = preload("res://scripts/playground.gd")
const RM = preload("res://scripts/refined_models.gd")

# key -> source: "m" a model id (Models._raw), "w" a walk-in kind (closed up; "shut": its script, whose door(0) is shut).
# Each key's dressing (ornaments, and any change to the built building) is its own file, scripts/holy_houses/<key>.gd:
#   static func build(k: PG.Kit, hv: bool, look: int)      required: geometry into k's buckets (see _mat)
#   static func adjust(root: Node3D, hv: bool, look: int)  optional: change the built building
#   static func material(bucket: String) -> Material       optional: the file's own buckets, named "own_*"
# dress_anchors() below is the first, generic pass (anchors: "g" ridge ends, "r" ridges, "p" peaks, "d" doors).
const BASES := {
	"home_a": {"m": "medieval/building_home_A_blue", "label": "Home A"},
	"home_b": {"m": "medieval/building_home_B_blue", "label": "Home B"},
	"blacksmith": {"m": "medieval/building_blacksmith_blue", "label": "Blacksmith"},
	"tavern": {"m": "medieval/building_tavern_blue", "label": "Tavern"},
	"archery": {"m": "medieval/building_archeryrange_blue", "label": "Archery range"},
	"lumbermill": {"m": "medieval/building_lumbermill_blue", "label": "Lumber mill"},
	"barracks": {"m": "medieval/building_barracks_blue", "label": "Barracks"},
	"castle": {"m": "medieval/building_castle_blue", "label": "Castle"},
	"church": {"m": "medieval/building_church_blue", "label": "Church"},
	"market": {"m": "medieval/building_market_blue", "label": "Market"},
	"windmill": {"m": "medieval/building_windmill_blue", "label": "Windmill"},
	"watermill": {"m": "medieval/building_watermill_blue", "label": "Watermill"},
	"well": {"m": "medieval/building_well_blue", "label": "Well"},
	"cottage": {"w": "cottage", "label": "Cottage", "shut": "res://scripts/house_cottage.gd"},
	"townhouse": {"w": "townhouse", "label": "Townhouse", "shut": "res://scripts/house_townhouse.gd"},
	"town_a": {"m": "city/building_A_withoutBase", "label": "Town building A"},
	"town_c": {"m": "city/building_C_withoutBase", "label": "Town building C"},
	"town_e": {"m": "city/building_E_withoutBase", "label": "Town building E"},
}
const ORDER := ["home_a", "home_b", "blacksmith", "tavern", "archery", "lumbermill", "barracks", "castle", "church", "market",
	"windmill", "watermill", "well", "cottage", "townhouse", "town_a", "town_c", "town_e"]

const KINDS := {
	"holy_home_a": "Heavenly Home A", "hell_home_a": "Hellish Home A",
	"holy_home_b": "Heavenly Home B", "hell_home_b": "Hellish Home B",
	"holy_blacksmith": "Heavenly Blacksmith", "hell_blacksmith": "Hellish Blacksmith",
	"holy_tavern": "Heavenly Tavern", "hell_tavern": "Hellish Tavern",
	"holy_archery": "Heavenly Archery range", "hell_archery": "Hellish Archery range",
	"holy_lumbermill": "Heavenly Lumber mill", "hell_lumbermill": "Hellish Lumber mill",
	"holy_barracks": "Heavenly Barracks", "hell_barracks": "Hellish Barracks",
	"holy_castle": "Heavenly Castle", "hell_castle": "Hellish Castle",
	"holy_church": "Heavenly Church", "hell_church": "Hellish Church",
	"holy_market": "Heavenly Market", "hell_market": "Hellish Market",
	"holy_windmill": "Heavenly Windmill", "hell_windmill": "Hellish Windmill",
	"holy_watermill": "Heavenly Watermill", "hell_watermill": "Hellish Watermill",
	"holy_well": "Heavenly Well", "hell_well": "Hellish Well",
	"holy_cottage": "Heavenly Cottage (solid)", "hell_cottage": "Hellish Cottage (solid)",
	"holy_townhouse": "Heavenly Townhouse (solid)", "hell_townhouse": "Hellish Townhouse (solid)",
	"holy_town_a": "Heavenly Town building A", "hell_town_a": "Hellish Town building A",
	"holy_town_c": "Heavenly Town building C", "hell_town_c": "Hellish Town building C",
	"holy_town_e": "Heavenly Town building E", "hell_town_e": "Hellish Town building E",
}
const HOLY_LOOKS := ["Morning (white marble, sky-blue roof)", "Gilded (sandstone, golden roof)"]
const HELL_LOOKS := ["Charred (black basalt, oxblood)", "Hellstone (red stone, ash)"]
const CASTLE_SET := ["archery", "barracks", "castle"]

# Theme colours, as seen: class -> [look 0, look 1]
const HOLY := {
	"stone": [Color(0.93, 0.91, 0.87), Color(0.95, 0.87, 0.74)],
	"brick": [Color(0.95, 0.93, 0.89), Color(0.96, 0.89, 0.78)],
	"plaster": [Color(0.99, 0.98, 0.95), Color(0.99, 0.95, 0.86)],
	"wood": [Color(0.8, 0.65, 0.42), Color(0.93, 0.91, 0.86)],
	"roof": [Color(0.49, 0.7, 0.92), Color(0.88, 0.72, 0.38)],
	"metal": [Color(0.93, 0.77, 0.4), Color(0.93, 0.77, 0.4)],
	"gold": [Color(0.96, 0.8, 0.42), Color(0.96, 0.8, 0.42)],
	"paint": [Color(0.55, 0.74, 0.95), Color(0.96, 0.8, 0.5)],
	"thatch": [Color(0.95, 0.85, 0.56), Color(0.97, 0.92, 0.76)],
}
const HELL := {
	"stone": [Color(0.31, 0.26, 0.25), Color(0.5, 0.18, 0.13)],
	"brick": [Color(0.3, 0.1, 0.08), Color(0.2, 0.16, 0.15)],
	"plaster": [Color(0.42, 0.12, 0.09), Color(0.27, 0.24, 0.23)],
	"wood": [Color(0.13, 0.1, 0.09), Color(0.17, 0.11, 0.09)],
	"roof": [Color(0.2, 0.15, 0.14), Color(0.38, 0.09, 0.07)],
	"metal": [Color(0.12, 0.1, 0.1), Color(0.12, 0.1, 0.1)],
	"gold": [Color(0.55, 0.24, 0.1), Color(0.55, 0.24, 0.1)],
	"paint": [Color(0.55, 0.07, 0.05), Color(0.12, 0.1, 0.1)],
	"thatch": [Color(0.2, 0.13, 0.1), Color(0.32, 0.1, 0.07)],
}
# how light a class usually is: a colour keeps its own lightness against this (clamped)
const REF := {"stone": 0.5, "brick": 0.33, "plaster": 0.8, "wood": 0.3, "roof": 0.38, "metal": 0.16, "gold": 0.65, "paint": 0.45, "thatch": 0.5}
# bucket (MeshInstance name, lower case, "m_" dropped) -> class; "" = keep as it is; "?" = read each colour
const BUCKETS := {"stone": "stone", "stoneuv": "stone", "plaster": "plaster", "lime": "plaster", "oak": "wood",
	"timber": "wood", "lumber": "wood", "planks": "wood", "slate": "roof", "shakes": "roof", "tiles": "roof", "lead": "roof",
	"glass": "glass", "iron": "metal", "gold": "gold", "canvas": "?", "cloth": "?", "flag": "?", "paint": "?",
	"rope": "", "water": "", "coal": "", "beer": "", "fruit": "", "leaf": "", "bounds": ""}

const GOLD := Color(0.96, 0.8, 0.42)
const HORN := Color(0.86, 0.8, 0.68)
const HORN_TIP := Color(0.16, 0.12, 0.1)
const IRON := Color(0.13, 0.11, 0.1)

static var _meshes := {}
static var _orn := {}
static var _mats := {}
static var _liners := {}


static func holy(kind: String) -> bool:
	return kind.begins_with("holy_")


static func base(kind: String) -> String:
	return kind.substr(5)


static func looks(kind: String) -> Array:
	return HOLY_LOOKS if holy(kind) else HELL_LOOKS


# Creative's palette sections
static func cats(kind: String) -> Array:
	var out := ["Buildings", "Heavenly garden" if holy(kind) else "Hell garden"]
	if base(kind) in CASTLE_SET:
		out.append("Castle")
	return out


static func _HB() -> GDScript:
	return load("res://scripts/hollow_buildings.gd")


static func _Models() -> GDScript:
	return load("res://scripts/models.gd")


static func size(kind: String) -> Vector3:
	var b: Dictionary = BASES.get(base(kind), BASES["home_a"])
	if b.has("w"):
		return _HB().size(b["w"])
	return _Models().size(b["m"])


static func make(kind: String, look := 0) -> Node3D:
	if not KINDS.has(kind):
		kind = "holy_home_a"
	look = clampi(look, 0, 1)
	var hv := holy(kind)
	var key := base(kind)
	var b: Dictionary = BASES[key]
	var root := Node3D.new()
	root.name = "Building"
	var body := StaticBody3D.new()
	body.name = "Body"
	body.collision_layer = 1
	if b.has("w"):
		var w: Node3D = _HB().make(b["w"], 0)
		_close_up(w, b["w"], hv, look, body)
		root.add_child(w)
	else:
		var h: Node3D = _Models()._raw(b["m"])
		for mi in h.find_children("*", "MeshInstance3D", true, false):
			_theme_mi(mi, hv, look, false, str(b["m"]).begins_with("city/"))
		root.add_child(h)
		var cs := CollisionShape3D.new()
		var sh := ConcavePolygonShape3D.new()
		sh.set_faces(_Models().faces(b["m"]))
		cs.shape = sh
		body.add_child(cs)
	root.add_child(body)
	var pair := _pair(key)
	for e: Array in _ornaments(key, hv, look):
		var mi := MeshInstance3D.new()
		mi.name = "Ornament" + str(e[0]).capitalize()
		mi.mesh = e[1]
		mi.material_override = pair.material(e[0]) if str(e[0]).begins_with("own_") else _mat(e[0])
		root.add_child(mi)
	if _has(pair, "adjust"):
		pair.adjust(root, hv, look)
	return root


# ---------------------------------------------------------------- the swap

static func _theme_mi(mi: MeshInstance3D, hv: bool, look: int, linear: bool, town := false) -> void:
	if not (mi.mesh is ArrayMesh):
		return
	var nm := String(mi.name).to_lower().replace("m_", "")
	if nm.begins_with("arm_"):
		return
	var cls: String = BUCKETS.get(nm, "?")
	if cls == "":
		return
	if cls == "glass":
		mi.material_override = _mat("pane_holy" if hv else "pane_hell")
		return
	mi.mesh = _recolor(mi.mesh, cls, hv, look, linear)
	if not hv and (cls == "stone" or cls == "plaster" or (cls == "?" and town)):
		mi.material_overlay = _mat("cracks")


# A walk-in's surface material -> class (hollow_buildings.gd's enum and house_kit.gd's 400s); unlisted: read each colour.
const MAT_CLASS := {0: "plaster", 1: "brick", 2: "stone", 3: "wood", 4: "roof", 6: "thatch", 7: "wood", 9: "wood", 10: "metal",
	11: "gold", 13: "stone", 14: "stone", 15: "stone", 16: "stone", 18: "", 21: "", 22: "stone", 23: "stone",
	400: "thatch", 401: "roof", 402: "roof", 403: "roof", 404: "roof", 406: "plaster", 408: "wood", 413: "roof"}
static var _mat_cls := {}


static func _surface_class(mat: Material) -> String:
	if mat == null:
		return "?"
	if _mat_cls.is_empty():
		var HB := _HB()
		for m: int in MAT_CLASS:
			for low: bool in [false, true]:
				var mm = HB._mat(m, low)
				if mm != null:
					_mat_cls[mm.get_instance_id()] = MAT_CLASS[m]
	return _mat_cls.get(mat.get_instance_id(), "?")


static func _recolor(src: ArrayMesh, cls: String, hv: bool, look: int, linear: bool) -> ArrayMesh:
	var key := "%d:%s:%s:%d" % [src.get_instance_id(), cls, hv, look]
	if _meshes.has(key):
		return _meshes[key]
	var out := ArrayMesh.new()
	for si in src.get_surface_count():
		var arrays := src.surface_get_arrays(si)
		var cols = arrays[Mesh.ARRAY_COLOR]
		var sc := cls if cls != "mat" else _surface_class(src.surface_get_material(si))
		if sc != "" and cols != null and (cols as PackedColorArray).size() > 0:
			var pc: PackedColorArray = cols
			for i in pc.size():
				pc[i] = _swap(pc[i], sc, hv, look, linear)
			arrays[Mesh.ARRAY_COLOR] = pc
		var fmt := src.surface_get_format(si)
		var flags := 0
		for ch in 4:
			var sh := Mesh.ARRAY_FORMAT_CUSTOM_BASE + ch * Mesh.ARRAY_FORMAT_CUSTOM_BITS
			flags |= ((fmt >> sh) & Mesh.ARRAY_FORMAT_CUSTOM_MASK) << sh
		out.add_surface_from_arrays(src.surface_get_primitive_type(si), arrays, [], {}, flags)
		var smat := src.surface_get_material(si)
		out.surface_set_material(si, _clean_thatch(smat) if sc == "thatch" and smat is ShaderMaterial else smat)
		out.surface_set_name(si, src.surface_get_name(si))
	_meshes[key] = out
	return out


static func _swap(c: Color, cls: String, hv: bool, look: int, linear: bool) -> Color:
	var s := c.linear_to_srgb() if linear else c
	var k := cls if cls != "?" else _classify(s)
	if k == "":
		return c
	var t: Color = (HOLY if hv else HELL)[k][look]
	var lum := s.r * 0.3 + s.g * 0.59 + s.b * 0.11
	var r := clampf(lum / float(REF[k]), 0.68, 1.28)
	var o := Color(minf(t.r * r, 1.0), minf(t.g * r, 1.0), minf(t.b * r, 1.0), c.a)
	return o.srgb_to_linear() if linear else o


# A colour's class when its bucket doesn't say (canvas stripes, the walk-ins' one mesh, the town buildings).
static func _classify(s: Color) -> String:
	var lum := s.r * 0.3 + s.g * 0.59 + s.b * 0.11
	var hue := s.h * 360.0
	if s.s < 0.13:
		return "plaster" if lum > 0.68 else ("metal" if lum < 0.13 else "stone")
	if hue >= 70.0 and hue < 170.0:
		return "paint" if s.s > 0.25 else "stone"   # (green shutters, doors and shopfronts; the plants aren't vertex-coloured)
	if hue >= 185.0 and hue < 265.0:
		return "roof" if lum < 0.62 else "paint"
	if hue < 16.0 or hue >= 335.0:
		return "brick" if s.s > 0.3 else "stone"
	if hue < 52.0:
		if s.v < 0.62:
			return "wood"
		return "plaster" if s.s < 0.35 else "gold"
	if hue < 70.0:
		return "gold" if s.s > 0.4 else "plaster"
	return "paint"


# house_kit.gd's thatch mixes fixed silver-grey and moss-green patches in its shader: on golden or charred straw they
# read as blotches, so the themed thatch has those two lines left out (a copy of the material, same parameters).
static var _thatch := {}
static func _clean_thatch(m: ShaderMaterial) -> ShaderMaterial:
	var key := m.get_instance_id()
	if not _thatch.has(key):
		var lines := []
		for l: String in m.shader.code.split("\n"):
			if not ("vec3(0.42, 0.4, 0.36)" in l or "vec3(0.2, 0.26, 0.11)" in l):
				lines.append(l)
		var sh := Shader.new()
		sh.code = "\n".join(lines)
		var c := m.duplicate() as ShaderMaterial
		c.shader = sh
		_thatch[key] = c
	return _thatch[key]


# Stained glass and the like: vertex colour (as seen), half lit from inside.
const STAINED_SHADER := """
shader_type spatial;
render_mode diffuse_burley;
void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(2.2));
	ALBEDO = c * 0.55;
	EMISSION = c * 0.6;
	ROUGHNESS = 0.18;
	SPECULAR = 0.6;
}
"""

# Hell's stone and plaster: thin glowing ember cracks in patches over the walls (an added overlay pass; model space,
# no instance values). Faces that face up or down get none. A crack is never thinner than ~1.5 px: where it would be,
# it fades out (no shimmer). Steady, never pulsing.
const CRACKS_SHADER := """
shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, shadows_disabled, fog_disabled, cull_back;
varying vec3 mp;
varying vec3 mn;
void vertex() {
	mp = VERTEX;
	mn = NORMAL;
}
float h3(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}
float vn(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
vec3 h33(vec3 p) {
	return vec3(h3(p), h3(p + vec3(19.1, 7.3, 3.7)), h3(p + vec3(5.9, 31.7, 11.3)));
}
// (cell edges: F2 - F1 of a jittered 3D grid, small in a thin band along each border,
// so the glow runs as straight-ish branching cracks, not wavy loops)
float edge(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int z = -1; z <= 1; z++) {
		for (int y = -1; y <= 1; y++) {
			for (int k = -1; k <= 1; k++) {
				vec3 g = vec3(float(k), float(y), float(z));
				vec3 r = g + h33(i + g) * 0.9 - f;
				float d = dot(r, r);
				if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) { d2 = d; }
			}
		}
	}
	return sqrt(d2) - sqrt(d1);
}
void fragment() {
	float wall = 1.0 - smoothstep(0.35, 0.6, abs(normalize(mn).y));
	vec3 q = mp * 0.9 + (vec3(vn(mp * 2.3), vn(mp * 2.3 + 4.1), vn(mp * 2.3 + 8.7)) - 0.5) * 0.35;
	float d = edge(q);
	float px = fwidth(d);
	float w = max(0.022, px * 0.8);
	float line = 1.0 - smoothstep(w, w + max(px, 0.01), d);
	line *= 1.0 - smoothstep(0.12, 0.3, px);
	float patch = smoothstep(0.55, 0.72, vn(mp * 0.3 + 3.0));
	float m = line * patch * wall;
	ALBEDO = vec3(1.0, 0.2, 0.03) * m * 0.85;
}
"""


static func _mat(m: String) -> Material:
	if _mats.has(m):
		return _mats[m]
	var out: Material
	match m:
		"pane_holy", "liner_holy":
			var p := StandardMaterial3D.new()
			p.albedo_color = Color(1.0, 0.94, 0.78)
			p.roughness = 0.25
			p.emission_enabled = true
			p.emission = Color(1.0, 0.78, 0.45)
			p.emission_energy_multiplier = 0.5 if m == "pane_holy" else 0.35
			out = p
		"pane_hell", "liner_hell":
			var p := StandardMaterial3D.new()
			p.albedo_color = Color(0.3, 0.05, 0.02)
			p.roughness = 0.35
			p.emission_enabled = true
			p.emission = Color(1.0, 0.3, 0.07)
			p.emission_energy_multiplier = 0.9 if m == "pane_hell" else 0.6
			out = p
		"gilt":
			out = load("res://scripts/cloud_houses.gd").material("gilt")
		"lava":
			out = RM._glow(Color(1.0, 0.3, 0.06), 2.2)
		"stained", "cracks":
			var sh := Shader.new()
			sh.code = STAINED_SHADER if m == "stained" else CRACKS_SHADER
			var sm := ShaderMaterial.new()
			sm.shader = sh
			out = sm
		"horn", "bone":   # (bone: Kit-built skulls etc., kept apart from the UV-less horn tubes)
			out = RM._paint(Color.WHITE, 0.55, 0.0)
		"iron":
			out = RM._paint(Color.WHITE, 0.6, 0.45)
		"ember":
			out = RM._glow(Color(1.0, 0.38, 0.1), 1.6)
		_:
			out = RM._paint(Color.WHITE, 0.8, 0.0)
	_mats[m] = out
	return out


# ---------------------------------------------------------------- walk-ins, closed up

static func _close_up(w: Node3D, wkind: String, hv: bool, look: int, body: StaticBody3D) -> void:
	var gone := []
	for n in w.find_children("*", "", true, false):
		if n.has_meta("inside") or String(n.name).ends_with("Inside"):
			gone.append(n)
		elif n.get_script() != null and n is Node3D and String((n.get_script() as Script).resource_path).ends_with("door_leaf.gd"):
			n.call("set_open", false, true)   # (a door the walk-in draws propped open: swung shut first)
			n.set_script(null)   # (shut for good: no "door" group, nothing to open)
	for n in gone:
		if is_instance_valid(n):
			n.get_parent().remove_child(n)
			n.free()
	for mi in w.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		if m.mesh is ArrayMesh:
			m.mesh = _recolor(m.mesh, "mat", hv, look, String(m.name) == "Mesh")
	# the walls' own collision moves to our body; the liner is the solid core
	var ob := w.get_node_or_null("Body")
	if ob != null:
		for cs in ob.get_children():
			ob.remove_child(cs)
			body.add_child(cs)
		w.remove_child(ob)
		ob.free()
	var box: Array = load("res://scripts/perf.gd").INSIDE[wkind]
	var x0: float = box[0] + 0.1
	var x1: float = box[1] - 0.1
	var z0: float = box[2] + 0.1
	var z1: float = box[3] - 0.1
	var y0 := 0.16
	var y1: float = box[4] - 0.05
	var liner := MeshInstance3D.new()
	liner.name = "Liner"
	liner.mesh = _liner(Vector3(x0, y0, z0), Vector3(x1, y1, z1))
	liner.material_override = _mat("liner_holy" if hv else "liner_hell")
	liner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.add_child(liner)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(x1 - x0, y1 - y0, z1 - z0)
	cs.shape = bs
	cs.position = Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5)
	body.add_child(cs)


static func _liner(a: Vector3, b: Vector3) -> ArrayMesh:
	var key := "%s%s" % [a, b]
	if _liners.has(key):
		return _liners[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c := [Vector3(a.x, a.y, a.z), Vector3(b.x, a.y, a.z), Vector3(b.x, a.y, b.z), Vector3(a.x, a.y, b.z),
		Vector3(a.x, b.y, a.z), Vector3(b.x, b.y, a.z), Vector3(b.x, b.y, b.z), Vector3(a.x, b.y, b.z)]
	# four sides and the top, facing out (seen through the windows)
	for f: Array in [[3, 2, 6, 7, Vector3.BACK], [1, 0, 4, 5, Vector3.FORWARD], [2, 1, 5, 6, Vector3.RIGHT], [0, 3, 7, 4, Vector3.LEFT], [7, 6, 5, 4, Vector3.UP]]:
		st.set_normal(f[4])
		for i in [0, 1, 2, 0, 2, 3]:
			st.add_vertex(c[f[i]])
	var m := st.commit()
	_liners[key] = m
	return m


# ---------------------------------------------------------------- ornaments

static func _pair(key: String) -> GDScript:
	return load("res://scripts/holy_houses/%s.gd" % key)


static func _has(scr: GDScript, fn: String) -> bool:
	for m: Dictionary in scr.get_script_method_list():
		if m["name"] == fn:
			return true
	return false


static func _ornaments(key: String, hv: bool, look: int) -> Array:
	var ck := "%s:%s:%d" % [key, hv, look]
	if _orn.has(ck):
		return _orn[ck]
	var k := PG.Kit.new()
	var b: Dictionary = BASES[key]
	_pair(key).build(k, hv, look)
	if b.has("shut"):
		_shut_door(k, load(b["shut"]).door(0), hv)
	var out := []
	var names: Array = k.sts.keys()
	names.sort()
	for m: String in names:
		var st: SurfaceTool = k.sts[m]
		st.index()
		st.generate_normals()
		out.append([m, st.commit()])
	_orn[ck] = out
	return out


# The generic first pass (a pair file may call it): a: {"g": [[ridge end, out, scale]], "r": [[a, b, spacing]],
# "p": [[top, scale]], "d": [[over the door, out, scale]]}.
static func dress_anchors(k, hv: bool, b: Dictionary) -> void:
	for g: Array in b.get("g", []):
		if hv:
			_winged_halo(k, g[0], g[1], g[2])
		else:
			_horn_pair(k, g[0] - Vector3.UP * 0.32 * float(g[2]), g[1], g[2])
	for r: Array in b.get("r", []):
		_ridge(k, r[0], r[1], r[2], hv)
	for p: Array in b.get("p", []):
		if hv:
			_finial(k, p[0], p[1])
		else:
			_spike(k, p[0], p[1])
	for d: Array in b.get("d", []):
		if hv:
			_winged_halo(k, d[0], d[1], d[2])
		else:
			_door_skull(k, d[0], d[1], d[2])


# The walk-in's front door is drawn propped open INTO the house (gone with the inside): a pair of shut leaves in the
# middle of the wall's thickness instead (behind the frame and linings, so nothing lies in their planes), white with a
# gilt halo knocker, or charred with an iron ring. Under a transom the leaves stop at it (the light above glows).
static func _shut_door(k, d: Dictionary, hv: bool) -> void:
	var at: Vector3 = d["at"]
	var y0: float = at.y + float(d["bottom"])
	var y1: float = at.y + (float(d["transom"]) if float(d.get("transom", 0.0)) > 0.0 else float(d["h"]))
	var lw: float = float(d["lw"]) + 0.02
	var col := Color(0.96, 0.94, 0.89) if hv else Color(0.12, 0.08, 0.07)
	var s: SurfaceTool = k.st("paint")
	for side: float in [-1.0, 1.0]:
		var cx := at.x + side * (lw * 0.5 + 0.004)
		k.cbox(s, Vector3(cx, (y0 + y1) * 0.5, at.z + side * 0.002), Vector3(lw, y1 - y0, 0.06), 0.008, col)
	var kn := Vector3(at.x, y0 + (y1 - y0) * 0.55, at.z + 0.04)
	if hv:
		k.torus(k.st("gilt"), kn, Vector3.BACK, 0.09, 0.014, GOLD, 20, 6)
	else:
		k.torus(k.st("iron"), kn, Vector3.BACK, 0.08, 0.016, IRON, 16, 6)


# A halo standing up over the ridge end, facing out, with a gilt wing spread to either side of it.
static func _winged_halo(k, at: Vector3, out: Vector3, sc: float) -> void:
	var CH: GDScript = load("res://scripts/cloud_houses.gd")
	var o := Vector3(out.x, 0, out.z).normalized()
	var side := o.cross(Vector3.UP).normalized()
	var g: SurfaceTool = k.st("gilt")
	var c := at + o * 0.12 * sc + Vector3.UP * 0.42 * sc
	k.torus(g, c, o, 0.3 * sc, 0.045 * sc, GOLD, 28, 6)
	k.blob(g, at + o * 0.1 * sc + Vector3.UP * 0.06 * sc, Vector3.ONE * 0.09 * sc, GOLD, 6, 12)
	for s: float in [-1.0, 1.0]:
		CH._wing(k, at + o * 0.1 * sc + side * s * 0.12 * sc + Vector3.UP * 0.1 * sc, side * s, 1.35 * sc)


# A gilt finial (a turned boss, a ball) with a level halo hovering over it.
static func _finial(k, top: Vector3, sc: float) -> void:
	var g: SurfaceTool = k.st("gilt")
	k.lathe(g, [[0.0, 0.0, GOLD], [0.11 * sc, 0.0], [0.07 * sc, 0.12 * sc, null, true], [0.035 * sc, 0.3 * sc], [0.0, 0.32 * sc]], 12, top)
	k.blob(g, top + Vector3.UP * 0.42 * sc, Vector3.ONE * 0.11 * sc, GOLD, 6, 12)
	k.torus(g, top + Vector3.UP * 0.78 * sc, Vector3.UP, 0.36 * sc, 0.045 * sc, GOLD, 28, 6)


# An iron spike with a glowing ember bead at its collar.
static func _spike(k, top: Vector3, sc: float) -> void:
	var s: SurfaceTool = k.st("iron")
	k.lathe(s, [[0.0, 0.0, IRON], [0.16 * sc, 0.0], [0.12 * sc, 0.1 * sc, null, true], [0.06 * sc, 0.2 * sc], [0.0, 1.15 * sc]], 8, top)
	k.blob(k.st("ember"), top + Vector3.UP * 0.2 * sc, Vector3(0.1, 0.07, 0.1) * sc, Color(1, 0.5, 0.2), 5, 10)
	# two little horns swept back from the collar
	for sd: float in [-1.0, 1.0]:
		_horn(k, top + Vector3(sd * 0.1 * sc, 0.12 * sc, 0), Basis(Vector3(sd, 0, 0), Vector3.UP, Vector3.BACK), 0.35 * sc)


# Cresting along a ridge: gilt balls on little stems (heaven), or iron spikes (hell), every `step` m.
static func _ridge(k, a: Vector3, b: Vector3, step: float, hv: bool) -> void:
	var n := maxi(1, roundi(a.distance_to(b) / step))
	for i in n + 1:
		var p := a.lerp(b, float(i) / n) + Vector3.UP * 0.02
		if hv:
			var g: SurfaceTool = k.st("gilt")
			k.lathe(g, [[0.0, 0.0, GOLD], [0.045, 0.0], [0.02, 0.1], [0.0, 0.11]], 8, p)
			k.blob(g, p + Vector3.UP * 0.15, Vector3.ONE * 0.055, GOLD, 5, 10)
		else:
			k.lathe(k.st("iron"), [[0.0, 0.0, IRON], [0.085, 0.0], [0.05, 0.08], [0.0, 0.55 if i % 2 == 0 else 0.38]], 6, p)


# A horned skull over the door, half sunk in the wall (the crooked crypt's relief skull), little horns at its temples.
static func _door_skull(k, at: Vector3, out: Vector3, sc: float) -> void:
	var o := Vector3(out.x, 0, out.z).normalized()
	var side := o.cross(Vector3.UP).normalized()
	load("res://scripts/crooked_crypt.gd")._skull(k.st("bone"), at, o, 1.4 * sc, Color(0.84, 0.79, 0.68), 0)
	for s: float in [-1.0, 1.0]:
		_horn(k, at + side * s * 0.16 * sc + Vector3.UP * 0.14 * sc + o * 0.08 * sc, Basis(side * s, Vector3.UP, o), 0.42 * sc)


# Two horns out of a gable just under its ridge, curling out to the sides and up (a demon's brow on the house).
static func _horn_pair(k, at: Vector3, out: Vector3, sc: float) -> void:
	var o := Vector3(out.x, 0, out.z).normalized()
	var side := o.cross(Vector3.UP).normalized()
	for s: float in [-1.0, 1.0]:
		_horn(k, at + side * s * 0.28 * sc + o * 0.05, Basis(side * s, Vector3.UP, o), sc)


# One horn from root: bas.x = the side it sweeps to, bas.z = out. A tapering ribbed tube along a cubic curve, bone
# to a black tip (brimstone_forge.gd's horn, turned to any face and scaled).
static func _horn(k, root: Vector3, bas: Basis, sc: float) -> void:
	var ctl := [Vector3(0, 0, 0.04), Vector3(0.45, -0.05, 0.32), Vector3(1.05, 0.2, 0.45), Vector3(1.0, 1.05, 0.6)]
	var pts := [root - bas.z * 0.08 * sc]
	var radii := [0.0]
	var cols := [HORN]
	var N := 18
	for i in N + 1:
		var t := float(i) / N
		var u := 1.0 - t
		var lp: Vector3 = ctl[0] * u * u * u + ctl[1] * 3.0 * u * u * t + ctl[2] * 3.0 * u * t * t + ctl[3] * t * t * t
		pts.append(root + bas * lp * sc)
		var rib := sin(t * 30.0) * (1.0 - t)
		radii.append(0.17 * sc * pow(1.0 - t, 0.8) * (1.0 + 0.06 * rib) if i < N else 0.0)
		cols.append(HORN.lerp(HORN_TIP, smoothstep(0.35, 0.95, t)).darkened(0.12 * maxf(-rib, 0.0)))
	_tube(k.st("horn"), pts, radii, cols, 9)


static func _tube(st: SurfaceTool, pts: Array, radii: Array, cols: Array, sides: int) -> void:
	var rings := []
	var side := Vector3.RIGHT
	var n := pts.size()
	for i in n:
		var t: Vector3
		if i == 0:
			t = ((pts[1] as Vector3) - (pts[0] as Vector3)).normalized()
		elif i == n - 1:
			t = ((pts[i] as Vector3) - (pts[i - 1] as Vector3)).normalized()
		else:
			t = ((pts[i + 1] as Vector3) - (pts[i - 1] as Vector3)).normalized()
		side = side - t * side.dot(t)
		if side.length() < 0.01:
			side = t.cross(Vector3.FORWARD)
		side = side.normalized()
		var up := t.cross(side)
		var ring := []
		for j in sides:
			var a := TAU * j / sides
			ring.append((pts[i] as Vector3) + (side * cos(a) + up * sin(a)) * float(radii[i]))
		rings.append(ring)
	for i in n - 1:
		for j in sides:
			var j2 := (j + 1) % sides
			var a: Vector3 = rings[i][j]
			var b: Vector3 = rings[i][j2]
			var c: Vector3 = rings[i + 1][j2]
			var d: Vector3 = rings[i + 1][j]
			for tri: Array in [[a, c, b, cols[i], cols[i + 1], cols[i]], [a, d, c, cols[i], cols[i + 1], cols[i + 1]]]:
				if ((tri[1] as Vector3) - (tri[0] as Vector3)).cross((tri[2] as Vector3) - (tri[0] as Vector3)).length_squared() < 1e-12:
					continue
				st.set_color(tri[3])
				st.add_vertex(tri[0])
				st.set_color(tri[4])
				st.add_vertex(tri[1])
				st.set_color(tri[5])
				st.add_vertex(tri[2])
