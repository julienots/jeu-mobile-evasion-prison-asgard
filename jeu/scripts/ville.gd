class_name Ville extends Node3D
# La ville et son dehors : terrain, bâti proche et lointain, collisions, chaleur des foyers
const CASE := 128.0
var L: Dictionary; var N := 385; var PAS := 4.0; var D := 768.0; var H := PackedFloat32Array(); var mat: ShaderMaterial; var m_sol: ShaderMaterial; var semis: Array = []; var _corps: Array[RID] = []; var _k := 0; var _crat := []; var _ages := []; var foyers := []; var P: Dictionary; var proche := 100.0; var niveau: Node
static var _ma: ShaderMaterial
static func matiere() -> ShaderMaterial:
	if _ma == null: _ma = ShaderMaterial.new(); _ma.shader = load("res://shaders/ville.gdshader"); _tab(_ma); _ma.set_shader_parameter("bruit", Fx.bruit()); _ma.set_shader_parameter("nei", load("res://assets/tex/neige.png"))
	return _ma
static func _tab(m: ShaderMaterial) -> void: for k in [["d", "d"], ["n", "n"], ["a", "arm"]]: m.set_shader_parameter(k[0], load("res://assets/tex/ville_%s.png" % k[1]))
static func module(n: String, parent: Node, p := Vector3.ZERO, ry := 0.0, e := 1.0, col := true) -> Node3D:
	# un exemplaire isolé (objets de quête, films)
	var o: Node3D = (load("res://assets/env/%s.glb" % n) as PackedScene).instantiate(); parent.add_child(o); o.position = p; o.rotation.y = ry; o.scale = Vector3.ONE * e
	for m: MeshInstance3D in Mats.maillages(o): m.material_override = matiere()
	if col: Mats.corps(n, o)
	return o
func _init() -> void:
	L = Mats.json("ville"); P = L.poi; N = int(L.n); PAS = L.pas; D = (N - 1) * PAS / 2; var b := Marshalls.base64_to_raw(L.h); L.h = ""; H.resize(N * N); for i in N * N: H[i] = b.decode_u16(i * 2) / 65535.0 * 600.0 - 300.0
	for f in P.foyers: foyers.append({"nom": f.nom, "p": Mats.v(f.p), "r": 0.0, "f": 0.0})
	for i in 5: chaleur(i, 0.0, 1.0)
func chaleur(i: int, force: float, r := 0.0) -> void: foyers[i].f = force; foyers[i].r = r if r > 0 else rayon(i); RenderingServer.global_shader_parameter_set("foyer_%d" % i, Vector4(foyers[i].p.x, foyers[i].p.z, foyers[i].r, force))
func rayon(i: int) -> float: return [250.0, 215.0, 235.0, 235.0, 225.0][i]
func chaud(p: Vector3) -> float:
	var c := 0.0; for f in foyers: c = maxf(c, f.f * (1.0 - smoothstep(f.r * .62, f.r, Vector2(p.x - f.p.x, p.z - f.p.z).length())))
	return c
func h(x: float, z: float) -> float:
	var u := clampf((x + D) / PAS, 0, N - 1.001); var v := clampf((z + D) / PAS, 0, N - 1.001); var i := int(u); var j := int(v); var f := u - i; var g := v - j; var a := H[j * N + i]; var b := H[j * N + i + 1]; var c := H[(j + 1) * N + i]; var d := H[(j + 1) * N + i + 1]
	return a + (b - a) * f + (c - a) * g if f + g < 1.0 else d + (c - d) * (1 - f) + (b - d) * (1 - g)
func _ready() -> void: _terrain(); _bati()
func _exit_tree() -> void:
	for r in _corps: PhysicsServer3D.free_rid(r)
	_corps.clear()
# ------------------------------------------------ terrain
func _terrain() -> void:
	var im := Image.create_from_data(N, N, false, Image.FORMAT_RF, H.to_byte_array()); var th := ImageTexture.create_from_image(im); m_sol = ShaderMaterial.new(); m_sol.shader = load("res://shaders/sol3.gdshader"); _tab(m_sol)
	for k in [["haut", th], ["peint", load("res://assets/tex/ville_sol.png")], ["sol_d", Mats.tex("sol_d")], ["fal_d", Mats.tex("falaise_d")], ["fal_n", Mats.tex("falaise_n")], ["bruit", Fx.bruit()], ["nei", load("res://assets/tex/neige.png")], ["pav_d", Mats.tex("pave_d")], ["pav_n", Mats.tex("pave_n")], ["pav_a", Mats.tex("pave_arm")], ["pas", PAS], ["nb", float(N)]]: m_sol.set_shader_parameter(k[0], k[1])
	var M := [_plaque(1), _plaque(2), _plaque(4)]; var c := 32; var nc := (N - 1) / c
	for j in nc:
		for i in nc:
			var mn := 1e9; var mx := -1e9; for y in range(j * c, j * c + c + 1, 2): for x in range(i * c, i * c + c + 1, 2): var q := H[y * N + x]; mn = minf(mn, q); mx = maxf(mx, q)
			if mx < -45.0: continue
			for l in 3:
				var o := MeshInstance3D.new(); o.mesh = M[l]; o.material_override = m_sol; o.position = Vector3(i * c * PAS - D, 0, j * c * PAS - D); o.custom_aabb = AABB(Vector3(0, mn - 4, 0), Vector3(c * PAS, mx - mn + 8, c * PAS)); o.cast_shadow = 0; o.visibility_range_begin = [0.0, 190.0, 430.0][l]; o.visibility_range_end = [190.0, 430.0, 0.0][l]; add_child(o)
	var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0; var s := CollisionShape3D.new(); var hm := HeightMapShape3D.new(); hm.map_width = N; hm.map_depth = N; hm.map_data = H; s.shape = hm; s.scale = Vector3(PAS, 1, PAS); b.add_child(s); add_child(b)
func _plaque(pas: int) -> Mesh:
	# plaque plate de 32 cases, bords tombants pour cacher les raccords
	var c := 32 / pas; var v := PackedVector3Array(); var ix := PackedInt32Array(); var nr := PackedVector3Array(); var n := c + 3
	for j in n: for i in n: var x := clampi(i - 1, 0, c); var z := clampi(j - 1, 0, c); v.append(Vector3(x * pas * PAS, -3.0 * pas if x != i - 1 or z != j - 1 else 0.0, z * pas * PAS)); nr.append(Vector3.UP)
	for j in n - 1: for i in n - 1: var a := j * n + i; ix.append_array([a, a + 1, a + n, a + 1, a + n + 1, a + n])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = v; A[Mesh.ARRAY_NORMAL] = nr; A[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return m
var _imb: Image
func flaque(p: Vector3) -> bool:
	# même calcul que le sol (sol3.gdshaderinc), en plus grossier
	if chaud(p) < .25: return false
	if _imb == null: _imb = Fx.bruit().get_image(); if _imb.is_compressed(): _imb.decompress()
	var l := func(u: Vector2) -> float: return _imb.get_pixel(posmod(int(u.x * _imb.get_width()), _imb.get_width()), posmod(int(u.y * _imb.get_height()), _imb.get_height())).r
	var u := Vector2(p.x, p.z); var ur := Vector2(.799 * u.x - .602 * u.y, .602 * u.x + .799 * u.y); var g: float = clampf((l.call(u * .045) - .5) * 1.12 + .5, 0, 1); var g2: float = clampf((l.call(u * .0071) + l.call(ur * .0071 * .383 + Vector2(.31, .31)) - 1.0) * .78 + .5, 0, 1)
	return g2 * .36 + g * .64 > .575
func cratere(p: Vector3, r: float) -> void:
	_crat.push_front(Vector4(p.x, p.z, r, 1.0)); if _crat.size() > 8: _crat.resize(8)
	_ages.push_front(Time.get_ticks_msec() * .001); if _ages.size() > 8: _ages.resize(8)
	m_sol.set_shader_parameter("cra_n", 1.0); m_sol.set_shader_parameter("ages", _ages + range(8 - _ages.size()).map(func(_i: int) -> float: return -99.0))
	m_sol.set_shader_parameter("pas_h", _crat + range(8 - _crat.size()).map(func(_i: int) -> Vector4: return Vector4(9999, 9999, 1, 0)))
# ------------------------------------------------ bâti
static func _maille(n: String) -> Array:
	var s: Node3D = (load("res://assets/env/%s.glb" % n) as PackedScene).instantiate(); var o := []
	for m: MeshInstance3D in Mats.maillages(s):
		var t := m.transform; var q := m.get_parent()
		while q and q != s and q is Node3D: t = (q as Node3D).transform * t; q = q.get_parent()
		o = [m.mesh, t]
	s.free(); return o
func _bati() -> void:
	var T := {}
	for g in [["o", true], ["p", false]]:
		for e in L[g[0]]:
			if not T.has(e[0]): T[e[0]] = [g[1], []]
			T[e[0]][1].append(Transform3D(Basis(Vector3.UP, e[4]).scaled(Vector3.ONE * float(e[5])), Vector3(e[1], e[2], e[3])))
	# épicéas : quatre espèces tirées de la position, une seule forêt lointaine
	var bois := []; for n in ["v_pin_1", "v_pin_2"]:
		if T.has(n): bois.append_array(T[n][1].map(func(t: Transform3D) -> Array: return [n, t])); _collisions(n, T[n][1]); T.erase(n)
	if bois.size(): var fo := Foret.new(bois); add_child(fo); semis.append(fo)
	for n in T:
		if not Mats.a(n): push_warning("module absent " + n); continue
		var s := Semis.new(n, T[n][1], T[n][0]); add_child(s); semis.append(s); _collisions(n, T[n][1])
	L.o = []; L.p = []
const SANS_COL := ["v_cordage", "v_glacon", "v_lanterne"]
func _collisions(n: String, L_: Array) -> void:
	if n in SANS_COL: return
	var F := []; if n.begins_with("v_pin"): var c := CylinderShape3D.new(); c.radius = .45; c.height = 9; F = [[c, Transform3D(Basis(), Vector3(0, 4.5, 0))]]
	elif n == "v_lampe": var c := CylinderShape3D.new(); c.radius = .22; c.height = 5; F = [[c, Transform3D(Basis(), Vector3(0, 2.5, 0))]]
	else: F = Mats.formes(n)
	_garde.append(F); var sp := get_world_3d().space
	for t: Transform3D in L_:
		var b := PhysicsServer3D.body_create(); PhysicsServer3D.body_set_mode(b, PhysicsServer3D.BODY_MODE_STATIC); PhysicsServer3D.body_set_collision_layer(b, 1); PhysicsServer3D.body_set_collision_mask(b, 0)
		for f in F: PhysicsServer3D.body_add_shape(b, f[0].get_rid(), Transform3D(Basis().scaled(t.basis.get_scale()), Vector3.ZERO) * f[1])
		PhysicsServer3D.body_set_state(b, PhysicsServer3D.BODY_STATE_TRANSFORM, t.orthonormalized()); PhysicsServer3D.body_set_space(b, sp); _corps.append(b)
var _garde := []
func suit(c: Vector3) -> void:
	# chaque image, une part du bâti choisit entre version proche et lointaine
	for i in 6: _k = (_k + 1) % maxi(semis.size(), 1); semis[_k].suit(c, proche)
func tout(c: Vector3) -> void: for s in semis: s.suit(c, proche)
func qualite(q: int) -> void:
	proche = [56.0, 74.0, 130.0][q]; for s in semis: s.qualite(q)
	m_sol.shader = load("res://shaders/sol3%s.gdshader" % ("_fin" if q == 2 else "")); matiere().shader = load("res://shaders/ville%s.gdshader" % ("_fin" if q == 2 else "")); m_sol.set_shader_parameter("eau", 1.0)
class Semis extends Node3D:
	const VIDE := Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3(0, -900, 0))
	var T: Array; var dedans := PackedByteArray(); var pres: MultiMeshInstance3D; var omb: MultiMeshInstance3D; var rfl: MultiMeshInstance3D; var bl := Transform3D(); var ou := []; var grand := true; var loin := false; var cap := 64; var base := Transform3D(); var seul := false; var mul := 1.0
	func _init(n: String, L_: Array, g: bool) -> void:
		T = L_; grand = g; name = n; dedans.resize(T.size()); var M := Ville._maille(n); base = M[1]; seul = T.size() <= 8 and grand
		pres = _mm(M[0], T.size() if seul else mini(T.size(), cap)); add_child(pres)
		if Mats.a(n + "_l"):
			# l'ombre se dessine avec la version légère : même silhouette, dix fois moins de triangles
			var O := Ville._maille(n + "_l"); bl = O[1]; omb = _mm(O[0], pres.multimesh.instance_count); omb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; pres.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(omb)
			# dans les reflets aussi, la version légère suffit
			pres.layers = Miroir.C_SANS; rfl = MultiMeshInstance3D.new(); rfl.multimesh = omb.multimesh; rfl.material_override = Ville.matiere(); rfl.cast_shadow = 0; rfl.layers = Miroir.C_REFLET; rfl.visible = false; rfl.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; rfl.add_to_group("reflet"); add_child(rfl)
		pres.multimesh.visible_instance_count = 0; pres.custom_aabb = AABB(Vector3.ONE * -1200, Vector3.ONE * 2400)
		if omb: omb.multimesh.visible_instance_count = 0; omb.custom_aabb = pres.custom_aabb; rfl.custom_aabb = pres.custom_aabb
		mul = 1.0 if grand else (1.15 if n.begins_with("v_pin") or n == "v_epave" else .8)
		if not Mats.a(n + "_l"): return
		loin = true; var F := Ville._maille(n + "_l"); var C := {}
		for i in T.size(): var k := Vector2i(int(floorf(T[i].origin.x / CASE)), int(floorf(T[i].origin.z / CASE))); if not C.has(k): C[k] = []
		for i in T.size(): C[Vector2i(int(floorf(T[i].origin.x / CASE)), int(floorf(T[i].origin.z / CASE)))].append(i)
		ou.resize(T.size())
		for k in C:
			var m := _mm(F[0], C[k].size()); m.cast_shadow = 0; add_child(m); var bb := AABB(T[C[k][0]].origin, Vector3.ZERO)
			for j in C[k].size(): var i: int = C[k][j]; ou[i] = [m.multimesh, j, F[1]]; m.multimesh.set_instance_transform(j, T[i] * F[1]); bb = bb.expand(T[i].origin)
			m.custom_aabb = bb.grow(22).expand(bb.get_center() + Vector3(0, 60, 0))
			if not grand and not n.begins_with("v_pin") and not n.begins_with("v_roc") and n != "v_epave": m.visibility_range_end = 210.0; m.set_meta("vr", 1)
			elif not grand: m.visibility_range_end = 620.0
	func _mm(me: Mesh, n: int) -> MultiMeshInstance3D: var m := MultiMeshInstance3D.new(); m.multimesh = MultiMesh.new(); m.multimesh.transform_format = MultiMesh.TRANSFORM_3D; m.multimesh.mesh = me; m.multimesh.instance_count = n; m.material_override = Ville.matiere(); m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; return m
	func suit(c: Vector3, r: float) -> void:
		# monuments : version complète jusqu'à 150 m, silhouette au-delà
		r = maxf(r, 150.0) if seul else r * mul; var r2 := r * r; var l := []; var chg := false
		for i in T.size():
			var d: float = c.distance_squared_to(T[i].origin); var q := d < (r2 * 1.12 if dedans[i] else r2)
			if q: l.append([d, i])
			if q != bool(dedans[i]): chg = true
		if not chg: return
		if l.size() > cap: l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); l.resize(cap)
		var nv := PackedByteArray(); nv.resize(T.size()); for e in l: nv[e[1]] = 1
		if loin:
			for i in T.size(): if nv[i] != dedans[i]: ou[i][0].set_instance_transform(ou[i][1], VIDE if nv[i] else T[i] * ou[i][2])
		dedans = nv
		for j in l.size():
			pres.multimesh.set_instance_transform(j, T[l[j][1]] * base)
			if omb: omb.multimesh.set_instance_transform(j, T[l[j][1]] * bl)
		pres.multimesh.visible_instance_count = l.size(); if omb: omb.multimesh.visible_instance_count = l.size()
	func qualite(q: int) -> void:
		var o := q > 0 or grand
		if omb: omb.visible = o
		else: pres.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if o else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
# ------------------------------------------------ forêt : épicéas en rameaux de près, une carte orientée au loin
class Foret extends Node3D:
	const VIDE := Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3(0, -900, 0)); const CAP := 28
	var T: Array = []; var esp := PackedByteArray(); var dedans := PackedByteArray(); var pres := []; var base := []; var ou := []; var tl := []; var mul := .74
	static func mat(loin: bool) -> ShaderMaterial:
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/ville_pin%s.gdshader" % ("_loin" if loin else "")); m.set_shader_parameter("t", load("res://assets/tex/ville_pin.png")); m.set_shader_parameter("tn", load("res://assets/tex/ville_pin_n.png")); m.set_shader_parameter("bruit", Fx.bruit()); return m
	static func carte() -> ArrayMesh:
		var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-.5, 0, 0), Vector3(.5, 0, 0), Vector3(.5, .45, 0), Vector3(-.5, .45, 0), Vector3(.12, 1, 0), Vector3(-.12, 1, 0)]); var uv := PackedVector2Array(); for v in A[Mesh.ARRAY_VERTEX]: uv.append(Vector2(v.x + .5, 1.0 - v.y))
		var nr := PackedVector3Array(); nr.resize(6); nr.fill(Vector3.BACK); var tg := PackedFloat32Array(); for i in 6: tg.append_array([1, 0, 0, 1])
		A[Mesh.ARRAY_TEX_UV] = uv; A[Mesh.ARRAY_NORMAL] = nr; A[Mesh.ARRAY_TANGENT] = tg; A[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 2, 1, 0, 3, 2, 3, 4, 2, 3, 5, 4]); var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return m
	func _init(B: Array) -> void:
		name = "foret"; var J: Dictionary = Mats.json("ville_modules"); var mp := mat(false); var ml := mat(true); var C := {}; var dim := []; dedans.resize(B.size()); esp.resize(B.size()); ou.resize(B.size())
		for k in 4: var n := "v_pin_%d" % (k + 1); var M := Ville._maille(n); base.append(M[1]); dim.append(J[n].carte); var m := _mm(M[0], CAP, mp, false); m.multimesh.visible_instance_count = 0; m.custom_aabb = AABB(Vector3.ONE * -1200, Vector3.ONE * 2400); add_child(m); pres.append(m)
		for i in B.size():
			var t: Transform3D = B[i][1]; var u := absi(hash(Vector2i(int(t.origin.x * 10), int(t.origin.z * 10)))) % 20; T.append(t); esp[i] = ([0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3] if B[i][0] == "v_pin_1" else [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 0, 0, 0, 3, 3])[u]
			var c := Vector2i(int(floorf(t.origin.x / 192.0)), int(floorf(t.origin.z / 192.0))); if not C.has(c): C[c] = []
			C[c].append(i)
		var q := carte()
		for c in C:
			var m := _mm(q, C[c].size(), ml, true); m.cast_shadow = 0; add_child(m); var bb := AABB(T[C[c][0]].origin, Vector3.ZERO)
			for j in C[c].size():
				var i: int = C[c][j]; var e: float = T[i].basis.get_scale().y; var d: Array = dim[esp[i]]; var t: Transform3D = Transform3D(Basis.from_scale(Vector3(d[0] * e, d[1] * e, d[0] * e)), T[i].origin); tl.resize(maxi(tl.size(), i + 1)); tl[i] = t; ou[i] = [m.multimesh, j]
				m.multimesh.set_instance_transform(j, t); m.multimesh.set_instance_custom_data(j, Color(esp[i], hash(i) % 2, 0, 0)); bb = bb.expand(T[i].origin)
			m.custom_aabb = bb.grow(8).expand(bb.get_center() + Vector3(0, 30, 0)); m.visibility_range_end = 720.0
	func _mm(me: Mesh, n: int, ma: Material, cus: bool) -> MultiMeshInstance3D: var m := MultiMeshInstance3D.new(); m.multimesh = MultiMesh.new(); m.multimesh.transform_format = MultiMesh.TRANSFORM_3D; m.multimesh.use_custom_data = cus; m.multimesh.mesh = me; m.multimesh.instance_count = n; m.material_override = ma; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; return m
	func suit(c: Vector3, r: float) -> void:
		r *= mul; var r2 := r * r; var l := [[], [], [], []]; var chg := false
		for i in T.size():
			var d: float = c.distance_squared_to(T[i].origin); var q := d < (r2 * 1.12 if dedans[i] else r2)
			if q: l[esp[i]].append([d, i])
			if q != bool(dedans[i]): chg = true
		if not chg: return
		var nv := PackedByteArray(); nv.resize(T.size())
		for k in 4:
			var e: Array = l[k]; if e.size() > CAP: e.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); e.resize(CAP)
			for j in e.size(): nv[e[j][1]] = 1; pres[k].multimesh.set_instance_transform(j, T[e[j][1]] * base[k])
			pres[k].multimesh.visible_instance_count = e.size()
		for i in T.size(): if nv[i] != dedans[i]: ou[i][0].set_instance_transform(ou[i][1], VIDE if nv[i] else tl[i])
		dedans = nv
	func qualite(q: int) -> void: for m in pres: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q > 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
