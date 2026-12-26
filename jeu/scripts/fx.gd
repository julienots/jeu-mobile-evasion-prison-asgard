class_name Fx
# Effets : poussière, éclats, étincelles, ondes, débris physiques
static var _br: Texture2D; static var _qm := {}
static func bruit() -> Texture2D:
	if _br == null: _br = load("res://assets/tex/bruit.png")
	return _br
static func mat_part(lum := 0.0, dens := 1.0) -> ShaderMaterial:
	var k := "%s_%s" % [lum, dens]
	if not _qm.has(k): var m := ShaderMaterial.new(); m.shader = load("res://shaders/part.gdshader"); m.set_shader_parameter("bruit", bruit()); m.set_shader_parameter("lumiere", lum); m.set_shader_parameter("densite", dens); _qm[k] = m
	return _qm[k]
static func _ramp(c: Color, a0: float, a1: float) -> Gradient:
	var g := Gradient.new(); g.set_color(0, Color(c, 0.0)); g.set_color(1, Color(c, 0.0)); g.add_point(.10, Color(c, a0)); g.add_point(.55, Color(c, a1)); return g
static func fumee(p: Node, pos: Vector3, n := 10, taille := 1.6, c := Color(.52, .47, .40), vie := 1.6, vit := 2.2, ext := .6, haut := .6, lum := 0.0, alpha := .55) -> CPUParticles3D:
	var q := CPUParticles3D.new(); q.one_shot = true; q.emitting = false; q.amount = maxi(1, int(n * [.55, .85, 1.0][int(G.rg.qualite)])); q.lifetime = vie; q.explosiveness = .92; q.lifetime_randomness = .4
	var m := QuadMesh.new(); m.size = Vector2.ONE * taille; m.material = mat_part(lum); q.mesh = m
	q.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; q.emission_sphere_radius = ext; q.direction = Vector3(0, haut, 0); q.spread = 180.0 if haut < .3 else 80.0; q.initial_velocity_min = vit * .35; q.initial_velocity_max = vit
	q.gravity = Vector3(0, haut * .5, 0); q.damping_min = vit * .7; q.damping_max = vit * 1.1; q.angle_max = 360; q.angular_velocity_min = -25; q.angular_velocity_max = 25
	var cu := Curve.new(); cu.add_point(Vector2(0, .35)); cu.add_point(Vector2(.3, .8)); cu.add_point(Vector2(1, 1.25)); cu.max_value = 1.5; q.scale_amount_curve = cu; q.scale_amount_min = .7; q.scale_amount_max = 1.35; q.color_ramp = _ramp(c, alpha, alpha * .55)
	p.add_child(q); q.global_position = pos; q.emitting = true; q.finished.connect(q.queue_free); return q
static var _em: Mesh; static var _pm: Mesh
static func etincelles(p: Node, pos: Vector3, n := 14, c := Color(1, .8, .45), vit := 7.0, dirn := Vector3.UP, taille := 1.0) -> void:
	var q := CPUParticles3D.new(); q.one_shot = true; q.emitting = false; q.amount = n; q.lifetime = .55; q.explosiveness = 1.0; q.lifetime_randomness = .5
	if _em == null:
		var b := BoxMesh.new(); b.size = Vector3(.022, .022, .30); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.vertex_color_use_as_albedo = true; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; b.material = m; _em = b
	q.mesh = _em; q.particle_flag_align_y = false; q.direction = dirn; q.spread = 75; q.initial_velocity_min = vit * .4; q.initial_velocity_max = vit; q.gravity = Vector3(0, -14, 0); q.scale_amount_min = .5 * taille; q.scale_amount_max = 1.3 * taille
	q.angle_max = 360; q.color = c * 1.8; var g := Gradient.new(); g.set_color(0, Color.WHITE); g.set_color(1, Color(1, .5, .2, 0)); q.color_ramp = g
	p.add_child(q); q.global_position = pos; q.emitting = true; q.finished.connect(q.queue_free)
static func eclats(p: Node, pos: Vector3, n := 10, mat := "basalte", vit := 5.0, taille := .16, dirn := Vector3.UP) -> void:
	var q := CPUParticles3D.new(); q.one_shot = true; q.emitting = false; q.amount = n; q.lifetime = 1.1; q.explosiveness = 1.0; q.lifetime_randomness = .3
	if _pm == null:
		# éclat de roche : icosaèdre cabossé, facettes franches
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(-1); var f := 1.618; var g := RandomNumberGenerator.new(); g.seed = 11; var pts := []
		for q0 in [Vector3(-1, f, 0), Vector3(1, f, 0), Vector3(-1, -f, 0), Vector3(1, -f, 0), Vector3(0, -1, f), Vector3(0, 1, f), Vector3(0, -1, -f), Vector3(0, 1, -f), Vector3(f, 0, -1), Vector3(f, 0, 1), Vector3(-f, 0, -1), Vector3(-f, 0, 1)]: pts.append((q0 as Vector3).normalized() * g.randf_range(.30, .62) * Vector3(1.0, .72, .88))
		for t in [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]:
			var n0: Vector3 = ((pts[t[1]] - pts[t[0]]) as Vector3).cross(pts[t[2]] - pts[t[0]]).abs(); for i in [t[0], t[2], t[1]]: var v: Vector3 = pts[i]; st.set_uv((Vector2(v.y, v.z) if n0.x > n0.y and n0.x > n0.z else (Vector2(v.x, v.z) if n0.y > n0.z else Vector2(v.x, v.y))) * .6); st.set_color(Color.WHITE); st.add_vertex(v)
		st.generate_normals(); st.generate_tangents(); _pm = st.commit()
	q.mesh = _pm; q.material_override = Mats.m(mat); q.direction = dirn; q.spread = 65; q.initial_velocity_min = vit * .4; q.initial_velocity_max = vit; q.gravity = Vector3(0, -15, 0); q.scale_amount_min = taille * .5; q.scale_amount_max = taille * 1.6; q.angle_max = 360; q.angular_velocity_min = -400; q.angular_velocity_max = 400
	var cu := Curve.new(); cu.add_point(Vector2(0, 1)); cu.add_point(Vector2(.75, 1)); cu.add_point(Vector2(1, 0)); q.scale_amount_curve = cu
	p.add_child(q); q.global_position = pos; q.emitting = true; q.finished.connect(q.queue_free)
static func onde(p: Node, pos: Vector3, rayon := 6.0, c := Color(1, .78, .42), duree := .55, force := 1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2.ONE * rayon * 2.0; mi.mesh = pl; var m := ShaderMaterial.new(); m.shader = load("res://shaders/rayon.gdshader"); m.set_shader_parameter("mode", 1.0); m.set_shader_parameter("bruit", bruit()); m.set_shader_parameter("couleur", c); mi.material_override = m; mi.cast_shadow = 0
	p.add_child(mi); mi.global_position = pos + Vector3(0, .12, 0); var t := mi.create_tween().set_parallel(); t.tween_method(func(v: float) -> void: m.set_shader_parameter("t", v), .05, .95, duree).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); t.tween_method(func(v: float) -> void: m.set_shader_parameter("force", v), force, 0.0, duree); t.chain().tween_callback(mi.queue_free); return mi
static func lumiere(p: Node, pos: Vector3, c := Color(1, .8, .5), e := 4.0, r := 7.0, duree := .3) -> void:
	var l := OmniLight3D.new(); l.light_color = c; l.light_energy = e; l.omni_range = r; p.add_child(l); l.global_position = pos; var t := l.create_tween(); t.tween_property(l, "light_energy", 0.0, duree); t.tween_callback(l.queue_free)
static func impact(p: Node, pos: Vector3, dirn: Vector3, mat := "or", f := 1.0) -> void:
	etincelles(p, pos, int(12 * f) + 4, Color(1, .82, .5), 7.0 * f, (dirn + Vector3.UP * .5).normalized(), f); eclats(p, pos, int(5 * f) + 2, mat, 4.5 * f, .11 * f, (dirn + Vector3.UP).normalized()); fumee(p, pos, 4, .9 * f, Color(.7, .6, .45), .5, 2.0, .2, .3, .25, .4); lumiere(p, pos, Color(1, .82, .5), 3.0 * f, 5.0, .16)
static func debris(p: Node, pos: Vector3, mat: String, n: int, ext: Vector3, impuls: Vector3, taille := .5) -> void:
	if _pm == null: eclats(p, pos, 1, mat)
	n = int(n * [.5, .8, 1.0][int(G.rg.qualite)]) + 1
	for i in n:
		var b := RigidBody3D.new(); b.collision_layer = 8; b.collision_mask = 1; var s := taille * randf_range(.5, 1.3); var mi := MeshInstance3D.new(); mi.mesh = _pm; mi.scale = Vector3(s, s * randf_range(.7, 1.2), s); mi.material_override = Mats.m(mat); b.add_child(mi)
		var c := CollisionShape3D.new(); var sp := SphereShape3D.new(); sp.radius = s * .38; c.shape = sp; b.add_child(c); b.mass = 4; p.add_child(b); b.global_position = pos + Vector3(randf_range(-1, 1) * ext.x, randf_range(-1, 1) * ext.y, randf_range(-1, 1) * ext.z); b.rotation = Vector3(randf() * 6, randf() * 6, randf() * 6)
		b.linear_velocity = impuls * randf_range(.4, 1.2) + Vector3(randf_range(-2, 2), randf_range(1, 4), randf_range(-2, 2)); b.angular_velocity = Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-6, 6))
		var t := b.create_tween(); t.tween_interval(randf_range(3.0, 5.5)); t.tween_property(mi, "scale", Vector3.ONE * .01, .5); t.tween_callback(b.queue_free)
