class_name FxU
# Effets des grands coups : foudre noire, sol fendu, image d'encre, onde rasante, comètes, silhouettes laissées derrière soi
static func plein(sh: String, prio: int) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var k := QuadMesh.new(); k.size = Vector2.ONE; m.mesh = k; m.custom_aabb = AABB(Vector3.ONE * -9000, Vector3.ONE * 18000); m.cast_shadow = 0; m.layers = Miroir.C_SANS; var s := ShaderMaterial.new(); s.shader = load("res://shaders/%s.gdshader" % sh); s.render_priority = prio; m.material_override = s; return m
static func ecran(p: Vector3) -> Vector2:
	var c: Camera3D = G.cam.c3; if c.is_position_behind(p): return Vector2(.5, .5)
	return (c.unproject_position(p) / Vector2(c.get_viewport().get_visible_rect().size)).clamp(Vector2(.05, .05), Vector2(.95, .95))
static var _der := -9.0
static func encre(n: Node, p: Vector3, d := .13, inverse := true) -> void:
	# deux images au plus, jamais plus de deux fois par seconde ; un réglage les coupe
	var mt := Time.get_ticks_msec() / 1000.0; if not G.rg.get("eclats", true) or mt - _der < .5: return
	_der = mt; var m := plein("encre", 122); var s: ShaderMaterial = m.material_override; s.set_shader_parameter("bruit", Fx.bruit()); s.set_shader_parameter("but", ecran(p)); s.set_shader_parameter("graine", randf()); s.set_shader_parameter("inv", 0.0); n.add_child(m)
	var t := m.create_tween(); t.set_ignore_time_scale(true); t.tween_interval(d * .5); if inverse: t.tween_callback(func() -> void: s.set_shader_parameter("inv", 1.0); s.set_shader_parameter("graine", randf()))
	t.tween_interval(d * .5); t.tween_method(func(x: float) -> void: s.set_shader_parameter("force", x), 1.0, 0.0, .07); t.tween_callback(m.queue_free)
static func lisse(n: Node, p: Vector3) -> void:
	# la couleur s'absente une demi-seconde : le même froid que l'Arrêt, en plus bref
	if Ultime.arrete or not G.peut("contact") or int(G.rg.qualite) == 0: return
	var m := plein("arret", 117); var s: ShaderMaterial = m.material_override; s.set_shader_parameter("but", ecran(p)); s.set_shader_parameter("force", .85); n.add_child(m); var t := m.create_tween(); t.set_ignore_time_scale(true); t.tween_method(func(x: float) -> void: s.set_shader_parameter("r", x), 0.0, 2.4, .22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); t.tween_interval(.16); t.tween_method(func(x: float) -> void: s.set_shader_parameter("force", x), .85, 0.0, .26); t.tween_callback(m.queue_free)
static func arc(n: Node, a: Vector3, b: Vector3, l := .16, vie := .28, br := 2) -> Foudre: var f := Foudre.new(); f.vie = vie; f.larg = l; f.br = br; n.add_child(f); f.seg.append([a, b]); f.trace(); return f
static func gerbe_arcs(n: Node, p: Vector3, r: float, nb := 6, l := .2, vie := .34, sol := true) -> void:
	# les éclairs rampent au sol autour du choc
	var f := Foudre.new(); f.vie = vie; f.larg = l; f.br = 1; n.add_child(f); nb = maxi(2, int(nb * [.5, .8, 1.0][int(G.rg.qualite)])); var a0 := randf() * TAU
	for i in nb: var a := a0 + i * TAU / nb + randf_range(-.3, .3); var d := r * randf_range(.55, 1.0); f.seg.append([p + Vector3(0, .25, 0), p + Vector3(cos(a) * d, randf_range(.1, .5) if sol else randf_range(-d, d) * .7, sin(a) * d)])
	f.trace()
static func fissure(n: Node, p: Vector3, u: Vector3, L: float, larg := 2.6, dur := .5, tenue := 5.0) -> Fissure: var f := Fissure.new(); f.o = p; f.u = u; f.L = L; f.larg = larg; f.dur = dur; f.tenue = tenue; n.add_child(f); return f
static func rose(n: Node, p: Vector3, r: float, nb := 5, tenue := 4.0) -> void: var a := randf() * TAU; for i in nb: fissure(n, p, Vector3(cos(a + i * TAU / nb + randf_range(-.25, .25)), 0, sin(a + i * TAU / nb)), r * randf_range(.75, 1.1), 1.3, .22, tenue)
static func fantome(n: Node, h: Humain, d := .45) -> void:
	# l'endroit qu'il vient de quitter : quelques lambeaux noirs à la place des membres
	for o in ["Head", "spine_03", "pelvis", "hand_l", "hand_r", "foot_l", "foot_r"]: Fx.fumee(n, h.os_monde(o), 2, .9, Color(.022, .019, .017), d * 1.6, .5, .12, .3, 0, .85)
	gerbe_arcs(n, h.os_monde("spine_02"), 2.4, 5, .07, .3, false); lisse(n, h.os_monde("spine_02"))
class Foudre extends MeshInstance3D:
	var seg := []; var im := ImmediateMesh.new(); var vie := .28; var t := 0.0; var larg := .16; var br := 2; var _p := 0.0; var suit: Callable; static var _m: ShaderMaterial
	func _init() -> void:
		mesh = im; cast_shadow = 0; top_level = true; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; custom_aabb = AABB(Vector3.ONE * -9000, Vector3.ONE * 18000)
		if _m == null: _m = ShaderMaterial.new(); _m.shader = load("res://shaders/foudre.gdshader"); _m.render_priority = 119   # au-dessus du voile de l'Arrêt
		material_override = _m
	func _process(dt: float) -> void:
		t += dt; _p += dt; if t > vie: queue_free(); return
		if _p > .045: _p = 0.0; if suit.is_valid(): seg = suit.call()
		if _p == 0.0: trace()
	func trace() -> void:
		im.clear_surfaces(); if seg.is_empty(): return
		global_position = seg[0][0]; var a := clampf(1.4 - 1.4 * t / vie, 0, 1); var c: Vector3 = G.cam.c3.global_position
		for s in seg:
			_ruban(s[0], s[1], larg, a, c)
			for i in br: var k := randf_range(.25, .8); var L: float = (s[0] as Vector3).distance_to(s[1]); var o: Vector3 = (s[0] as Vector3).lerp(s[1], k); _ruban(o, o + Vector3(randf_range(-1, 1), randf_range(-.5, 1), randf_range(-1, 1)).normalized() * L * randf_range(.14, .3), larg * .55, a, c)
	func _ruban(a: Vector3, b: Vector3, l: float, al: float, c: Vector3) -> void:
		var L := a.distance_to(b); if L < .05: return
		var n := clampi(int(L * 1.6) + 3, 4, 16); var P := []; for i in n + 1: var u := i / float(n); var j := sin(u * PI) * L * .10 + .02; P.append(a.lerp(b, u) + (Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * j if i > 0 and i < n else Vector3.ZERO) - global_position)
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in n + 1: var u := i / float(n); var d: Vector3 = P[mini(i + 1, n)] - P[maxi(i - 1, 0)]; var x := d.cross(P[i] + global_position - c).normalized() * l * (1.0 - .75 * u); im.surface_set_color(Color(1, 1, 1, al)); im.surface_set_uv(Vector2(u, 0)); im.surface_add_vertex(P[i] - x); im.surface_set_color(Color(1, 1, 1, al)); im.surface_set_uv(Vector2(u, 1)); im.surface_add_vertex(P[i] + x)
		im.surface_end()
class Fissure extends MeshInstance3D:
	# ruban posé sur le terrain, qui s'ouvre à la vitesse du choc puis refroidit
	var vide := false; var o := Vector3.ZERO; var u := Vector3.FORWARD; var L := 40.0; var larg := 2.6; var dur := .5; var tenue := 5.0; var t := 0.0; var m: ShaderMaterial; var P := []
	func _ready() -> void:
		physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; top_level = true; cast_shadow = 0; global_transform = Transform3D(Basis(), o); if vide: _dans_le_vide(); return
		u.y = 0; u = u.normalized(); var x := u.cross(Vector3.UP); var sp := get_world_3d().direct_space_state; var n := maxi(3, int(L / 1.6)); var y := o.y; var h0 := y
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var k := 0
		for i in n + 1:
			var c := o + u * L * i / float(n); var hs := []; for e in 3: var q := c + x * larg * (e - 1); var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(q.x, y + 2.4, q.z), Vector3(q.x, y - 6.0, q.z), 1)); hs.append(r.position.y if r and r.normal.y > .5 else y)
			y = hs[1]; if i > 0 and absf(y - h0) > 2.6: break   # un mur ou un vide l'arrête
			h0 = y; P.append(Vector3(c.x, y, c.z)); for e in 3: st.set_uv(Vector2(L * i / float(n), e * .5)); st.add_vertex(c + x * larg * (e - 1) + Vector3(0, hs[e] - c.y + .07, 0) - o)
			if i > 0: for e in 2: for z in [k - 3 + e, k - 2 + e, k + e, k - 2 + e, k + 1 + e, k + e]: st.add_index(z)
			k += 3
		if P.size() < 3: queue_free(); return
		mesh = st.commit(); m = CosFx.mat("fissure", {"longueur": L * (P.size() - 1) / float(n), "graine": randf(), "avance": 0.0, "large": 1.0}); m.render_priority = -20; material_override = m
	func _dans_le_vide() -> void:
		# déchirure dans le vide : ruban tourné vers l'œil, mêmes lèvres, même braise
		var x := u.cross(o + u * L * .4 - G.cam.c3.global_position).normalized() * larg; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := int(L / 5.0)
		for i in n + 1:
			for e in 2: st.set_uv(Vector2(L * i / float(n) * .45, float(e))); st.add_vertex(u * L * i / float(n) + x * (e * 2 - 1) * .5)
			var k := i * 2
			if i > 0:
				for z in [k - 2, k - 1, k, k - 1, k + 1, k]: st.add_index(z)
		mesh = st.commit(); L *= .45; m = CosFx.mat("fissure", {"longueur": L, "graine": randf(), "avance": 0.0, "large": 1.0}); material_override = m
	func _process(dt: float) -> void:
		t += dt; if m == null: return
		m.set_shader_parameter("avance", L * 1.05 * minf(1.0, t / dur) + 1.2 * float(t > dur)); m.set_shader_parameter("chaud", exp(-maxf(0.0, t - dur) * .85)); m.set_shader_parameter("vie", 1.0 - smoothstep(tenue - 1.5, tenue, t)); if t > tenue: queue_free()
class Comete extends Node3D:
	# roche en feu et sa queue : un seul ruban, une seule matière par étoile
	var a := Vector3.ZERO; var b := Vector3.ZERO; var d := .7; var t := 0.0; var ret := 0.0; var gros := 1.0; var au_sol: Callable; var r: MeshInstance3D; var q: MeshInstance3D; var im := ImmediateMesh.new(); static var _mr: StandardMaterial3D
	func _ready() -> void:
		physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; top_level = true; global_position = a
		if _mr == null: _mr = StandardMaterial3D.new(); _mr.albedo_color = Color(.05, .03, .02); _mr.emission_enabled = true; _mr.emission = Color(1, .42, .12); _mr.emission_energy_multiplier = 2.6; _mr.roughness = 1.0
		r = MeshInstance3D.new(); r.mesh = CosFx.Rocs.maille(randi()); r.material_override = _mr; r.scale = Vector3.ONE * .55 * gros; r.cast_shadow = 0; add_child(r); q = MeshInstance3D.new(); q.mesh = im; q.material_override = CosFx.mat("comete", {"graine": randf()}); q.cast_shadow = 0; q.custom_aabb = AABB(Vector3.ONE * -400, Vector3.ONE * 800); add_child(q); visible = false
	func _process(dt: float) -> void:
		t += dt; if t < ret: return
		visible = true; var u := clampf((t - ret) / d, 0, 1); var p := a.lerp(b, u * u * .35 + u * .65); global_position = p; r.rotate(Vector3(.5, .7, .3).normalized(), dt * 9); var v := (b - a).normalized(); var L := minf(p.distance_to(a) + 1.0, 24.0 * gros); var c: Vector3 = G.cam.c3.global_position; im.clear_surfaces(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 9: var k := i / 8.0; var o := v * (1.25 * gros) - v * L * k; var x := v.cross(p + o - c).normalized() * gros * lerpf(1.25, .5, k); im.surface_set_uv(Vector2(k, 0)); im.surface_add_vertex(o - x); im.surface_set_uv(Vector2(k, 1)); im.surface_add_vertex(o + x)
		im.surface_end(); if u >= 1.0: if au_sol.is_valid(): au_sol.call(b, gros)
		if u >= 1.0: queue_free()
