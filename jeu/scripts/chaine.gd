class_name Chaine extends Node3D
# Chaîne simulée (Verlet) dessinée en un seul lot de maillons
var a := Vector3.ZERO; var b := Vector3.ZERO; var n := 22; var pts: PackedVector3Array; var old: PackedVector3Array; var mm: MultiMeshInstance3D; var pas := .5; var ech := 1.0; var tension := 0.0; var libre_b := false; var libre_a := false; var t := 0.0; var chaleur := 0.0; var mat: StandardMaterial3D; var L := 10.0; var actif := true
func _init(p0: Vector3, p1: Vector3, mou := 1.06, taille := 1.0) -> void:
	a = p0; b = p1; ech = taille; var me: Mesh = (Mats.maillages((load("res://assets/env/maillon.glb") as PackedScene).instantiate())[0] as MeshInstance3D).mesh; var lg := me.get_aabb().size; pas = maxf(lg.x, maxf(lg.y, lg.z)) * .74 * ech; L = p0.distance_to(p1) * mou; n = maxi(4, int(round(L / pas))); pas = L / n
	pts.resize(n + 1); for i in n + 1: pts[i] = p0.lerp(p1, i / float(n)) - Vector3(0, sin(PI * i / float(n)) * L * .06, 0)
	old = pts.duplicate(); mm = MultiMeshInstance3D.new(); var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = me; m.instance_count = n; mm.multimesh = m; add_child(mm); mat = (Mats.m("os") as StandardMaterial3D).duplicate(); mat.albedo_color = Color(.80, .74, .66); mat.metallic = .35; mat.emission_enabled = true; mat.emission = Color(1, .62, .25); mat.emission_energy_multiplier = 0; mm.material_override = mat; top_level = true; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var ax := lg.max_axis_index(); _base = Basis() if ax == 2 else (Basis(Vector3.UP, PI / 2) if ax == 0 else Basis(Vector3.RIGHT, PI / 2))
	for k in 90: _pas(1 / 60.0)
var _base := Basis()
func _pas(dt: float) -> void:
	var g := Vector3(0, -11, 0) * dt * dt
	for i in n + 1: var p := pts[i]; var v := (p - old[i]) * .985; old[i] = p; pts[i] = p + v + g
	if tension > 0.02: for i in range(1, n): pts[i] += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * .012 * tension
	var d := pas * lerpf(1.0, .93, tension)
	for k in 14:
		if not libre_a: pts[0] = a
		if not libre_b: pts[n] = b
		for q in n:
			var i := q if k % 2 == 0 else n - 1 - q; var e := pts[i + 1] - pts[i]; var l := e.length(); if l < .0001: continue
			var c := e * (.5 * (l - d) / l) * (1.0 if l < d else 1.18); if i > 0 or libre_a: pts[i] += c
			if i < n - 1 or libre_b: pts[i + 1] -= c
	if libre_a or libre_b: for i in n + 1: if pts[i].y < .09 * ech + sol: pts[i].y = .09 * ech + sol; old[i] = old[i].lerp(pts[i], .5); old[i].y = pts[i].y
var sol := 0.0
func _process(dt: float) -> void:
	if not actif: return
	t += dt; _pas(clampf(dt, .008, .022)); mat.emission_energy_multiplier = chaleur * 2.2
	for i in n:
		var p := pts[i]; var q := pts[i + 1]; var z := (q - p).normalized(); var up := Vector3.UP if absf(z.y) < .95 else Vector3.RIGHT; var x := up.cross(z).normalized(); var y := z.cross(x); var B := Basis(x, y, z); if i % 2: B = B.rotated(z, PI / 2)
		mm.multimesh.set_instance_transform(i, Transform3D(B * _base * Basis().scaled(Vector3.ONE * ech), (p + q) * .5))
func rompt(au_bout_b := true) -> void:
	tension = 0; chaleur = .6; create_tween().tween_property(self, "chaleur", 0.0, 1.5)
	if au_bout_b: libre_b = true; for i in n + 1: old[i] = pts[i] - (a - b).normalized() * .20 * (i / float(n)) - Vector3(randf_range(-.03, .03), .04, randf_range(-.03, .03))
	else: libre_a = true
	get_tree().create_timer(7.0).timeout.connect(func() -> void: actif = false)
