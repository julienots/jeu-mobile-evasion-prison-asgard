class_name Traces extends MultiMeshInstance3D
# Empreintes dans la neige : un anneau de N marques posées à plat sur la pente
const N := 220
var _i := 0; var _k := 0; var _age := PackedFloat32Array(); var _t := 0.0; var _c: Array[Color] = []
func _init() -> void:
	var q := PlaneMesh.new(); q.size = Vector2.ONE; multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.use_colors = true; multimesh.mesh = q; multimesh.instance_count = N
	for i in N: multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ZERO), Vector3(0, -400, 0))); _c.append(Color(0, 0, 0, 0))
	_age.resize(N); cast_shadow = 0; custom_aabb = AABB(Vector3.ONE * -2000, Vector3.ONE * 4000)
	var m := StandardMaterial3D.new(); m.albedo_texture = load("res://assets/tex/trace_d.png"); m.normal_enabled = true; m.normal_texture = load("res://assets/tex/trace_n.png"); m.normal_scale = 1.0; m.roughness = .8; m.metallic_specular = .25; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.vertex_color_use_as_albedo = true; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; m.render_priority = -120; material_override = m
func marque(p: Vector3, n: Vector3, cap: float, gauche: bool, t: float, c: Color) -> void:
	var b := Basis(Vector3.UP, cap); b = Basis(Quaternion(Vector3.UP, n.normalized())) * b * Basis().scaled(Vector3(-t if gauche else t, 1, t)); multimesh.set_instance_transform(_i, Transform3D(b, p + n * .018)); _c[_i] = c; multimesh.set_instance_color(_i, c); _age[_i] = 45.0; _i = (_i + 1) % N
func _process(dt: float) -> void:
	# le vent les comble peu à peu
	for j in 4:
		_k = (_k + 1) % N
		if _age[_k] > 0:
			_age[_k] -= dt * N / 4.0; multimesh.set_instance_color(_k, Color(_c[_k], _c[_k].a * clampf(_age[_k] / 14.0, 0, 1)))
			if _age[_k] <= 0: multimesh.set_instance_transform(_k, Transform3D(Basis().scaled(Vector3.ZERO), Vector3(0, -400, 0)))
