class_name CosFx
# Effets et foules du chapitre II, pensés pour un seul appel de dessin chacun
static func mat(sh: String, p := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh)
	if sh not in ["or_vif", "verre", "trait_or", "vitesse"]: m.set_shader_parameter("bruit", Fx.bruit())
	for k in p: m.set_shader_parameter(k, p[k])
	return m
static var _sph: SphereMesh
static func sphere() -> Mesh:
	if _sph == null: _sph = SphereMesh.new(); _sph.radius = 1; _sph.height = 2; _sph.radial_segments = 40; _sph.rings = 22
	return _sph
static func choc(p: Node, pos: Vector3, R: float, d := .6, c := Color(1, .86, .62), vide := 0.0, f := 1.0, fin := 3.0) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = sphere(); m.cast_shadow = 0; var q := mat("choc", {"couleur": c, "vide": vide, "force": f, "finesse": fin}); m.material_override = q; p.add_child(m); m.global_position = pos; m.scale = Vector3.ONE * R * .06; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var t := m.create_tween().set_parallel(); t.tween_property(m, "scale", Vector3.ONE * R, d).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT); t.tween_method(func(v: float) -> void: q.set_shader_parameter("force", v), f, 0.0, d).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.chain().tween_callback(m.queue_free); return m
static func disque(p: Node, pos: Vector3, n: Vector3, R: float, d := 1.2, c := Color(1, .86, .62), f := 1.6) -> void:
	# anneau de choc plat, orienté
	var m := Fx.onde(p, pos, R, c, d, f); m.global_position = pos; n = n.normalized(); if absf(n.y) < .999: m.global_basis = Basis(Quaternion(Vector3.UP, n))
	m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
static func eclair(p: Node, pos: Vector3, R: float, c := Color(1, .9, .7), d := .5, f := 1.0) -> void:
	# éclat de lumière : panneau doux qui s'ouvre et meurt
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * 2; m.mesh = q; var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; s.billboard_keep_scale = true; s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.albedo_texture = Niveau.rond(); s.albedo_color = Color(c.r * f, c.g * f, c.b * f, 1); s.disable_fog = true; s.no_depth_test = false; s.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; m.material_override = s; m.cast_shadow = 0; p.add_child(m); m.global_position = pos; m.scale = Vector3.ONE * R * .3; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var t := m.create_tween().set_parallel(); t.tween_property(m, "scale", Vector3.ONE * R, d).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT); t.tween_property(s, "albedo_color", Color(0, 0, 0, 1), d).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.chain().tween_callback(m.queue_free)
static func fumee_noire(p: Node, pos: Vector3, n: int, t: float, vie := 1.0, vit := 4.0, ext := .6) -> void: Fx.fumee(p, pos, n, t, Color(.022, .019, .017), vie, vit, ext, .02, 0, .85)
static func gerbe(p: Node, pos: Vector3, dirn: Vector3, c: Color, n: int, vit: float, taille: float, vie := 1.2, grav := 0.0) -> void:
	# braises étirées, dans le vide : sans pesanteur
	var q := CPUParticles3D.new(); q.one_shot = true; q.emitting = false; q.amount = maxi(4, int(n * [.5, .8, 1.0][int(G.rg.qualite)])); q.lifetime = vie; q.explosiveness = 1.0; q.lifetime_randomness = .5; var m := QuadMesh.new(); m.size = Vector2(.10, .9) * taille; var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.vertex_color_use_as_albedo = true; s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.albedo_texture = Niveau.rond(); s.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y if false else BaseMaterial3D.BILLBOARD_DISABLED; s.cull_mode = BaseMaterial3D.CULL_DISABLED; s.disable_fog = true; m.material = s; q.mesh = m
	q.particle_flag_align_y = true; q.direction = dirn if dirn != Vector3.ZERO else Vector3.UP; q.spread = 180.0 if dirn == Vector3.ZERO else 55.0; q.gravity = Vector3(0, -grav, 0); q.initial_velocity_min = vit * .25; q.initial_velocity_max = vit; q.damping_min = vit * .3; q.damping_max = vit * .8; q.scale_amount_min = .4; q.scale_amount_max = 1.5; q.color = Color(c.r * 1.6, c.g * 1.6, c.b * 1.6); var g := Gradient.new(); g.set_color(0, Color.WHITE); g.set_color(1, Color(.6, .2, .05, 0)); q.color_ramp = g
	p.add_child(q); q.global_position = pos; q.emitting = true; q.finished.connect(q.queue_free)
# ------------------------------------------------ poussière d'étoiles
class Vitesse extends MultiMeshInstance3D:
	var m: ShaderMaterial
	func _init(n := 260, c := Color(1, .92, .78), f := 1.0) -> void:
		var q := QuadMesh.new(); q.size = Vector2.ONE; m = CosFx.mat("vitesse", {"couleur": c, "force": f}); multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.mesh = q; multimesh.instance_count = n; material_override = m; cast_shadow = 0; custom_aabb = AABB(Vector3.ONE * -9000, Vector3.ONE * 18000); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		for i in n: multimesh.set_instance_transform(i, Transform3D(Basis(), Vector3(randf(), randf(), randf()) * 90.0))
# ------------------------------------------------ sillage : ruban noir bordé d'os
class Sillage extends MeshInstance3D:
	var pts: Array[Vector3] = []; var im := ImmediateMesh.new(); var larg := .5; var maxi_ := 26; var on := false; var a := 0.0; var m: ShaderMaterial; var suit: Callable; var _d := 0.0
	func _init(f: Callable, l := .5, n := 26) -> void: suit = f; larg = l; maxi_ = n; mesh = im; m = CosFx.mat("faisceau", {"longueur": 30.0, "trainee": 1.0}); material_override = m; cast_shadow = 0; top_level = true; custom_aabb = AABB(Vector3.ONE * -9000, Vector3.ONE * 18000); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	func _process(dt: float) -> void:
		a = move_toward(a, 1.0 if on else 0.0, dt * (4.0 if on else 1.6)); im.clear_surfaces(); if a < .01 and pts.is_empty(): return
		var p: Vector3 = suit.call(); global_transform = Transform3D(Basis(), p); _d += dt
		if on:
			if pts.is_empty() or _d > .018: pts.push_front(p); _d = 0.0
		elif not pts.is_empty() and _d > .012: _d = 0.0; pts.pop_back()
		if pts.size() > maxi_: pts.resize(maxi_)
		if pts.size() < 3: return
		m.set_shader_parameter("force", a); var c: Vector3 = G.cam.c3.global_position; im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var n := pts.size()
		for i in n:
			var q := p if i == 0 else pts[i]; var s := (pts[maxi(i - 1, 0)] - pts[mini(i + 1, n - 1)]); var x := s.cross(q - c).normalized() * larg * (1.0 - .85 * i / float(n)) * (1.0 + i * .02); var u := i / float(n - 1); im.surface_set_uv(Vector2(.03 + u * .97, 0)); im.surface_add_vertex(q - x - p); im.surface_set_uv(Vector2(.03 + u * .97, 1)); im.surface_add_vertex(q + x - p)
		im.surface_end()
# ------------------------------------------------ traits d'or : réserve commune
class Traits extends MultiMeshInstance3D:
	const N := 160
	var p := PackedVector3Array(); var v := PackedVector3Array(); var vie := PackedFloat32Array(); var deg := PackedFloat32Array(); var gros := PackedFloat32Array(); var _i := 0; var niv: Node; var _t := 0.0
	func _init() -> void:
		var q := QuadMesh.new(); q.size = Vector2.ONE * 2; multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.mesh = q; multimesh.instance_count = N; material_override = CosFx.mat("trait_or"); cast_shadow = 0; custom_aabb = AABB(Vector3.ONE * -9000, Vector3.ONE * 18000); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		p.resize(N); v.resize(N); vie.resize(N); deg.resize(N); gros.resize(N)
		for i in N: multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * .0001), Vector3.ZERO))
	func tire(pos: Vector3, vel: Vector3, d := 6.0, g := 1.0, duree := 5.0) -> void: p[_i] = pos; v[_i] = vel; vie[_i] = duree; deg[_i] = d; gros[_i] = g; _i = (_i + 1) % N
	func vide_autour(c: Vector3, r: float) -> int:
		var n := 0
		for i in N:
			if vie[i] > 0 and p[i].distance_squared_to(c) < r * r: vie[i] = -1.0; n += 1; multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * .0001), Vector3.ZERO))
		return n
	func _process(dt: float) -> void:
		var H = G.heros; if H == null or not is_instance_valid(H) or not (H is Fin): return
		var hc: Vector3 = H.centre(); var hr: float = 1.5 * H.taille_v
		for i in N:
			if vie[i] <= 0: continue
			vie[i] -= dt; var a := p[i]; var b := a + v[i] * dt; p[i] = b
			if vie[i] <= 0: multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * .0001), Vector3.ZERO)); continue
			var q := Geometry3D.get_closest_point_to_segment(hc, a, b)
			if q.distance_to(hc) < hr + gros[i] * .5:
				var r: String = H.recoit(deg[i], a, "leger", null); if r != "esquive" or H.invuln > .2: vie[i] = -1.0; Fx.etincelles(niv, q, 8, Color(1, .75, .4), 9); multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * .0001), Vector3.ZERO)); continue
			var z := v[i].normalized(); var x := z.cross(Vector3.UP if absf(z.y) < .95 else Vector3.RIGHT).normalized(); var g := gros[i]; multimesh.set_instance_transform(i, Transform3D(Basis(x * g * .55, z.cross(x) * g * .55, z * g * 2.6), b))
# ------------------------------------------------ ceinture de rochers : cassables, arrachables
class Rocs extends Node3D:
	var P: Array[Vector3] = []; var R := PackedFloat32Array(); var B: Array[Basis] = []; var vif := PackedByteArray(); var W: Array[Vector3] = []; var mm: Array[MultiMeshInstance3D] = []; var niv: Node; var n := 0; var _k := 0; var mat := "falaise"; var _rep := {}
	static func maille(i: int) -> Mesh: return load("res://assets/env/roc_%d.res" % (i % 3))
	static var _mats := {}
	static func matiere(m: String) -> Material:
		if not _mats.has(m):
			var s: StandardMaterial3D = Mats.m(m).duplicate(); s.uv1_triplanar = true; s.uv1_scale = Vector3.ONE * .9; s.vertex_color_use_as_albedo = true; _mats[m] = s
		return _mats[m]
	func _init(liste: Array, m := "falaise") -> void:
		mat = m; n = liste.size()
		for e in liste: P.append(e[0]); R.append(e[1]); B.append(Basis.from_euler(Vector3(randf() * 6, randf() * 6, randf() * 6))); vif.append(1); W.append(Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * .12)
		for k in 3: var i := MultiMeshInstance3D.new(); i.multimesh = MultiMesh.new(); i.multimesh.transform_format = MultiMesh.TRANSFORM_3D; i.multimesh.mesh = maille(k); i.multimesh.instance_count = (n + 2 - k) / 3; i.material_override = matiere(m); i.custom_aabb = AABB(Vector3.ONE * -9000, Vector3.ONE * 18000); i.cast_shadow = 0; i.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(i); mm.append(i)
		for i in n: _pose(i)
	func _pose(i: int) -> void: mm[i % 3].multimesh.set_instance_transform(i / 3, Transform3D(B[i].scaled(Vector3.ONE * (R[i] if vif[i] else .0001)), P[i]))
	func _process(dt: float) -> void:
		for q in 40:
			_k = (_k + 1) % maxi(n, 1)
			if vif[_k]: B[_k] = B[_k].rotated(W[_k].normalized(), W[_k].length() * dt * n / 40.0).orthonormalized(); _pose(_k)
			elif _rep.has(_k):
				_rep[_k] -= dt * n / 40.0
				if _rep[_k] < 0 and P[_k].distance_to(G.cam.c3.global_position) > 260: vif[_k] = 1; _rep.erase(_k); _pose(_k)
	func casse(i: int, u: Vector3, fx := true) -> void:
		vif[i] = 0; _rep[i] = 45.0; _pose(i)
		if fx:
			var r := R[i]; Fx.eclats(niv, P[i], 10, mat, 14 + r * 2, r * .32, u); Fx.fumee(niv, P[i], 8, r * 1.7, Color(.30, .27, .23), 1.6, r * 2.5, r * .5, .02, 0, .5); G.son("roche_craque", P[i], 2, clampf(1.4 - r * .08, .5, 1.3))
	func dans(c: Vector3, r: float) -> Array:
		var o := []
		for i in n: if vif[i] and P[i].distance_to(c) < r + R[i]: o.append(i)
		return o
	func proche(c: Vector3, r: float, rmax := 5.0) -> int:
		var best := -1; var bd := r
		for i in n:
			if not vif[i] or R[i] > rmax: continue
			var d := P[i].distance_to(c)
			if d < bd: bd = d; best = i
		return best
