extends Node3D
# essai de la foule : args = sortie mode(tout|pas) ; un appel de dessin par modèle
var MM := {}; var J := {}; var L := {}
func pose(N: String, clip: String, T: Transform3D, ph := 0.0, c := Color.WHITE, vit := 1.0) -> void:
	if not L.has(N): L[N] = []
	var q: Array = J[N].clips[clip]; L[N].append([T, Color(q[0], q[1], q[1] / q[2] * vit, ph), c])
func bati() -> void:
	for N in L:
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = true; m.use_custom_data = true; m.mesh = load("res://assets/chars/foule_%s.res" % N); m.instance_count = L[N].size()
		for i in L[N].size(): m.set_instance_transform(i, L[N][i][0]); m.set_instance_custom_data(i, L[N][i][1]); m.set_instance_color(i, L[N][i][2])
		var mt := ShaderMaterial.new(); mt.shader = load("res://shaders/foule.gdshader"); mt.set_shader_parameter("pos", load("res://assets/chars/foule_%s_pos.res" % N)); mt.set_shader_parameter("nrm", load("res://assets/chars/foule_%s_nrm.res" % N)); mt.set_shader_parameter("alb", load("res://assets/chars/foule_%s_d.png" % N))
		var n := MultiMeshInstance3D.new(); n.multimesh = m; n.material_override = mt; add_child(n); MM[N] = [n, mt]
func _ready() -> void:
	var ar := OS.get_cmdline_user_args(); J = JSON.parse_string(FileAccess.get_file_as_string("res://assets/chars/foule.json"))
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.15,.17,.19); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.5,.58,.66); e.ambient_light_energy = 1.4; e.tonemap_mode = Environment.TONE_MAPPER_ACES; we.environment = e; add_child(we)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-38,-40,0); l.light_energy = 2.0; l.light_color = Color(1,.88,.7); l.shadow_enabled = true; l.directional_shadow_max_distance = 60; add_child(l)
	var f := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(80, 80); f.mesh = p; var s := StandardMaterial3D.new(); s.albedo_color = Color(.13,.14,.15); f.material_override = s; add_child(f)
	var cam := Camera3D.new(); add_child(cam); var R := RandomNumberGenerator.new(); R.seed = 4
	if ar[1] == "tout":
		var cl: Array = J["1"].clips.keys(); for j in 5: for i in cl.size():
			var N := str(j + 1); var c: String = cl[i]; if not J[N].clips.has(c): c = ["calme", "marche", "court", "attaque", "allonge"][i % 5]
			var k := .85 + .3 * R.randf(); pose(N, c, Transform3D(Basis(Vector3.UP, PI + .5), Vector3((i - 5) * 1.5, 0, j * 2.0 - 5)), R.randf(), Color(k, k, k))
		bati(); cam.fov = 30; cam.look_at_from_position(Vector3(-.0, 6.0, 15.5), Vector3(-.0, .3, -1.2))
		for k in 3:
			for N in MM: MM[N][1].set_shader_parameter("temps", 1.0 + k * .37)
			for z in 4: await get_tree().process_frame
			get_viewport().get_texture().get_image().save_jpg("%s_%d.jpg" % [ar[0], k], .9)
		print("appels ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	elif ar[1] == "pas":
		# le même marcheur photographié tous les 1/8 de cycle, avancé de sa vitesse : le pied posé ne doit pas bouger sur la règle
		var lg := 0; for N in ["1", "2", "5"]: for c in ["marche", "court"]:
			var q: Array = J[N].clips[c]; for k in 8: var t: float = q[2] * k / 8.0; pose(N, c, Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(-7 + k * 1.9 , 0, -lg * 2.2)), k / 8.0, Color.WHITE, .0001); var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(.02, .02, 1.2); m.mesh = b; add_child(m); m.position = Vector3(-7 + k * 1.9 - float(J[N]["v_" + c]) * t, .01, -lg * 2.2)
			lg += 1
		bati(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 15.5; cam.look_at_from_position(Vector3(0, 8, 14), Vector3(0, 0, -4.6))
		for z in 6: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_jpg(ar[0] + ".jpg", .9)
	elif ar[1] == "froid":
		# clip « froid » de dos : à 3 m (rangée du haut du cadre = de dos, bas = trois quarts dos), caméra à hauteur d'yeux
		for j in 4: pose(str(j + 1), "froid", Transform3D(Basis(Vector3.UP, .15 - .1 * j), Vector3((j - 1.5) * .95, 0, 0)), .3 + .1 * j, Color.WHITE, .0001)
		bati(); cam.fov = 48; cam.look_at_from_position(Vector3(0, 1.95, 3.0), Vector3(0, 1.0, 0))
		for z in 6: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_jpg(ar[0] + ".jpg", .9)
	elif ar[1] == "pres":
		var ry := float(ar[5]) if ar.size() > 5 else .5; var i := 0; for c in ar[2].split(","): var N := ar[3]; pose(N, c, Transform3D(Basis(Vector3.UP, PI + ry), Vector3((i - (ar[2].split(",").size() - 1) * .5) * 1.5, 0, 0)), float(ar[4]), Color.WHITE, .0001); i += 1
		bati(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 1.5 * i / 1.6 * 1.05; cam.position = Vector3(0, .95, 9); 
		for z in 6: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_jpg(ar[0] + ".jpg", .9)
	get_tree().quit()
