class_name Mats
# Matières partagées et outils de décor
static var _c := {}
const R := {"basalte": [.9, 0.0], "marbre": [.6, 0.0], "or": [1.0, 1.0], "os": [1.0, 1.0], "fer": [1.0, 1.0], "pave": [.9, 0.0], "falaise": [.95, 0.0], "sol": [1.0, 0.0]}
static func tex(n: String) -> Texture2D:
	for e in [".jpg", ".png"]:
		if ResourceLoader.exists("res://assets/tex/" + n + e): return load("res://assets/tex/" + n + e)
	return null
static func m(n: String) -> Material:
	n = n.trim_prefix("M_").split(".")[0]
	if _c.has(n): return _c[n]
	var s := StandardMaterial3D.new(); s.resource_name = n
	if n == "fissure":
		s.albedo_color = Color(.02, .018, .015); s.emission_enabled = true; s.emission = Color(1, .72, .36); s.emission_energy_multiplier = 1.6; _c[n] = s; return s
	if n == "tissu":
		s.albedo_color = Color(.09, .075, .06); s.roughness = .95; s.vertex_color_use_as_albedo = true; s.cull_mode = BaseMaterial3D.CULL_DISABLED; _c[n] = s; return s
	if n == "lumiere":
		s.albedo_color = Color(1, .85, .55); s.emission_enabled = true; s.emission = Color(1, .74, .36); s.emission_energy_multiplier = 3.2; _c[n] = s; return s
	if n == "herbe":
		var h := ShaderMaterial.new(); h.shader = load("res://shaders/herbe.gdshader"); h.set_shader_parameter("alb", tex("herbe_d")); _c[n] = h; return h
	if n == "terrain":
		var t := ShaderMaterial.new(); t.shader = load("res://shaders/terrain.gdshader")
		for k in ["sol", "pave", "falaise"]:
			t.set_shader_parameter(k + "_d", tex(k + "_d")); t.set_shader_parameter(k + "_n", tex(k + "_n")); t.set_shader_parameter(k + "_a", tex(k + "_arm"))
		_c[n] = t; return t
	s.albedo_texture = tex(n + "_d"); s.vertex_color_use_as_albedo = true; s.vertex_color_is_srgb = true
	var nt := tex(n + "_n")
	if nt: s.normal_enabled = true; s.normal_texture = nt; s.normal_scale = 1.15
	var a := tex(n + "_arm")
	if a:
		s.ao_enabled = true; s.ao_texture = a; s.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED; s.ao_light_affect = .3
		s.roughness_texture = a; s.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN; s.roughness = 1.0
		s.metallic_texture = a; s.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE; s.metallic = 1.0
	else: s.roughness = R.get(n, [.9, 0.0])[0]; s.metallic = R.get(n, [.9, 0.0])[1]
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_c[n] = s; return s
static func applique(n: Node, ombre := true) -> void:
	if n is MeshInstance3D and n.mesh:
		for i in n.mesh.get_surface_count():
			var om: Material = n.mesh.surface_get_material(i)
			if om and om.resource_name.begins_with("M_"): n.set_surface_override_material(i, m(om.resource_name))
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if ombre else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children(): applique(c, ombre)
static func a(n: String) -> bool: return ResourceLoader.exists("res://assets/env/%s.glb" % n)
static func pose(n: String, parent: Node, pos := Vector3.ZERO, ry := 0.0, ech := 1.0, col := true, ombre := true) -> Node3D:
	var o: Node3D = (load("res://assets/env/%s.glb" % n) as PackedScene).instantiate(); parent.add_child(o)
	o.position = pos; o.rotation.y = ry; o.scale = Vector3.ONE * ech; applique(o, ombre)
	if col: corps(n, o)
	return o
static func maillages(n: Node, out: Array = []) -> Array:
	if n is MeshInstance3D: out.append(n)
	for c in n.get_children(): maillages(c, out)
	return out
static var _formes := {}
static func formes(n: String) -> Array:
	# [[Shape3D, Transform3D]...] du fichier _col ou du visuel ; tombe_N est un objet de tombe.glb
	if _formes.has(n): return _formes[n]
	var base := "tombe" if n.begins_with("tombe_") else n; var f := base + "_col" if a(base + "_col") else base; var s: Node3D = (load("res://assets/env/%s.glb" % f) as PackedScene).instantiate(); var out := []
	for mi: MeshInstance3D in maillages(s):
		if base != n:
			if mi.name == n.capitalize().replace(" ", "_"): out.append([mi.mesh.create_trimesh_shape(), Transform3D(mi.transform.basis, Vector3.ZERO)])
			continue
		var t := mi.transform; var p := mi.get_parent()
		while p and p != s and p is Node3D: t = (p as Node3D).transform * t; p = p.get_parent()
		out.append([mi.mesh.create_trimesh_shape(), t])
	s.free(); _formes[n] = out; return out
static func corps(n: String, parent: Node3D) -> StaticBody3D:
	var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0; parent.add_child(b)
	for f in formes(n): var c := CollisionShape3D.new(); c.shape = f[0]; c.transform = f[1]; b.add_child(c)
	return b
static func json(n: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://assets/env/%s.json" % n))
static func v(a_: Array) -> Vector3: return Vector3(a_[0], a_[1], a_[2])
