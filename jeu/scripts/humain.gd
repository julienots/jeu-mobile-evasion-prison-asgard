class_name Humain extends Node3D
# Corps animé commun : héros (pierre + vraie forme), gardes, juges, Sonneur
static var lib: AnimationLibrary
var sk: Skeleton3D; var ap: AnimationPlayer; var mi: MeshInstance3D; var mat: ShaderMaterial; var ik: Ik; var sc: Node3D
var actuel := ""; var nom := ""; var flash := 0.0; var ech := 1.0
# héros : corps de pierre par-dessus la vraie forme
var vrai: MeshInstance3D; var voile: MeshInstance3D; var m_corps: ShaderMaterial; var m_arm: ShaderMaterial; var m_voile: ShaderMaterial; var anneau: Node3D; var chute := 0.0; var mat_an: ShaderMaterial
func _mat(n: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/perso.gdshader")
	for k in [["alb", "d"], ["orm", "orm"], ["nrm", "n"]]: m.set_shader_parameter(k[0], load("res://assets/chars/%s_%s.png" % [n, k[1]]))
	return m
func _init(n: String, echelle := 1.0) -> void:
	nom = n; name = n; ech = echelle
	sc = (load("res://assets/chars/%s.glb" % n) as PackedScene).instantiate()
	add_child(sc); sc.scale = Vector3.ONE * echelle; sc.rotation.y = PI  # avant = -Z
	sk = sc.find_children("*", "Skeleton3D", true, false)[0]; mi = sc.find_children("*", "MeshInstance3D", true, false)[0]
	mat = _mat(n); mi.material_override = mat; mi.extra_cull_margin = 2.0
	if n == "heros": _vraie()
	if lib == null: lib = load("res://assets/chars/anims.res")
	ap = AnimationPlayer.new(); sc.add_child(ap); ap.root_node = NodePath(".."); ap.add_animation_library("", lib); ap.playback_default_blend_time = 0.22
func _vraie() -> void:
	mat.set_shader_parameter("pierre", 1.0); mat.set_shader_parameter("plaques", load("res://assets/chars/heros_p.png"))
	var v: Node3D = (load("res://assets/chars/vrai.glb") as PackedScene).instantiate()
	for m: MeshInstance3D in v.find_children("*", "MeshInstance3D", true, false):
		m.owner = null; m.get_parent().remove_child(m); sk.add_child(m); m.skeleton = NodePath(".."); m.extra_cull_margin = 2.0
		if m.mesh.get_surface_count() > 1: vrai = m
		else: voile = m
	v.free(); m_corps = _mat("vrai"); m_arm = _mat("vrai")
	for m in [m_corps, m_arm]: m.set_shader_parameter("brillance", 1.0); m.set_shader_parameter("lisere", .55)
	m_arm.set_shader_parameter("brillance", .35)
	for i in vrai.mesh.get_surface_count(): vrai.set_surface_override_material(i, m_arm if "armure" in vrai.mesh.surface_get_material(i).resource_name else m_corps)
	m_voile = ShaderMaterial.new(); m_voile.shader = load("res://shaders/voile.gdshader"); m_voile.set_shader_parameter("bruit", load("res://assets/tex/bruit.png")); voile.material_override = m_voile
	voile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	anneau = _anneau(); var b := attache("spine_03"); b.add_child(anneau); anneau.position = Vector3(0, .10, -.34)
	set_pierre(0.0); set_armure(0.0)
func _anneau() -> Node3D:
	# anneau brisé qui flotte derrière les épaules : onze éclats, un manque
	var r := Node3D.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var g := RandomNumberGenerator.new(); g.seed = 5
	for i in 13:
		var a0 := .55 + i * (TAU - 1.1) / 13.0 + .03; var a1 := a0 + (TAU - 1.1) / 13.0 * g.randf_range(.62, .86); var R := .50 + g.randf_range(-.012, .012); var ns := 4; var z0 := g.randf_range(-.02, .02); var prev := []
		for k in ns + 1:
			var a := lerpf(a0, a1, k / float(ns)); var w := .030 * (1.0 - .35 * absf(k / float(ns) * 2.0 - 1.0)); var dirn := Vector3(sin(a), cos(a), 0); var pts := [dirn * (R - w) + Vector3(0, 0, z0), dirn * R + Vector3(0, 0, z0 + .016), dirn * (R + w * 1.25) + Vector3(0, 0, z0), dirn * R + Vector3(0, 0, z0 - .016)]
			if k > 0:
				for e in 4:
					var A: Vector3 = prev[e]; var B: Vector3 = prev[(e + 1) % 4]; var C: Vector3 = pts[(e + 1) % 4]; var D: Vector3 = pts[e]; var c := Color(1, 1, 1) if e in [1, 2] else Color(0, 0, 0)
					for q in [A, C, B, A, D, C]: st.set_color(c); st.add_vertex(q)
			if k == 0 or k == ns:
				var o := pts if k == 0 else [pts[3], pts[2], pts[1], pts[0]]
				for q in [o[0], o[1], o[2], o[0], o[2], o[3]]: st.set_color(Color(.5, .5, .5)); st.add_vertex(q)
			prev = pts
	st.generate_normals(); var m := MeshInstance3D.new(); m.mesh = st.commit(); mat_an = ShaderMaterial.new(); var sh := Shader.new()
	sh.code = "shader_type spatial; render_mode cull_disabled; uniform float a = 1.0; void fragment(){ if (a < 0.02) discard; ALBEDO = vec3(0.03,0.026,0.022); METALLIC = 0.6; ROUGHNESS = 0.35; float f = pow(1.0-abs(dot(NORMAL,VIEW)),2.0); EMISSION = vec3(0.93,0.87,0.74)*(COLOR.r*0.42+f*0.35)*a; }"
	mat_an.shader = sh; m.material_override = mat_an; r.add_child(m); return r
func set_pierre(c: float) -> void:
	# 0 = rocher entier ; 1 = plus une pierre sur lui
	chute = clampf(c, 0, 1); mat.set_shader_parameter("chute", chute); mi.visible = chute < .995; vrai.visible = chute > .002
func set_armure(a: float) -> void:
	m_arm.set_shader_parameter("apparition", a); m_voile.set_shader_parameter("apparition", a); mat_an.set_shader_parameter("a", a); anneau.visible = a > .02; voile.visible = a > .02; anneau.scale = Vector3.ONE * lerpf(.3, 1.0, a)
func avec_ik(c: CharacterBody3D) -> void: ik = Ik.new(); ik.corps = c; sk.add_child(ik)
func joue(a: String, fondu := 0.22, vit := 1.0, force := false) -> float:
	if a == actuel and not force: ap.speed_scale = vit; return 0.0
	if force and a == actuel: ap.stop(true)
	actuel = a; ap.speed_scale = vit; ap.play(a, fondu); return ap.get_animation(a).length / maxf(vit, .01)
func temps() -> float: return ap.current_animation_position if ap.is_playing() else 99.0
func prog() -> float: return ap.current_animation_position / maxf(ap.current_animation_length, .001) if ap.is_playing() else 1.0
func attache(os: String) -> BoneAttachment3D: var b := BoneAttachment3D.new(); b.bone_name = os; sk.add_child(b); return b
func os_monde(os: String) -> Vector3: return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(os)).origin
func set_p(k: String, v: Variant) -> void:
	mat.set_shader_parameter(k, v)
	if vrai and k in ["flash", "poussiere"]: m_corps.set_shader_parameter(k, v); m_arm.set_shader_parameter(k, v)
func _process(d: float) -> void:
	if flash > 0.0: flash = maxf(0.0, flash - d * 5.0); set_p("flash", flash * .8)
	if anneau and anneau.visible: anneau.rotation.z += d * .22
func set_lueur(k: float) -> void:
	if m_corps: m_corps.set_shader_parameter("brillance", 1.0 * k); m_arm.set_shader_parameter("brillance", .35 * k)
