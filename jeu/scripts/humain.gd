class_name Humain extends Node3D
# Corps animé commun : héros (pierre + vraie forme), gardes, juges, Sonneur
static var lib: AnimationLibrary
var sk: Skeleton3D; var ap: AnimationPlayer; var mi: MeshInstance3D; var mat: ShaderMaterial; var ik: Ik; var sc: Node3D
var actuel := ""; var nom := ""; var flash := 0.0; var ech := 1.0
# héros : corps de pierre par-dessus la vraie forme
var vrai: MeshInstance3D; var voile: MeshInstance3D; var m_corps: ShaderMaterial; var m_arm: ShaderMaterial; var m_voile: ShaderMaterial; var anneau: Node3D; var chute := 0.0; var mat_an: ShaderMaterial
var etoffe: Etoffe; var _det := -1; var _mats: Array[ShaderMaterial] = []; var _ef := -1; var vie: Vie
const MAILLE := {"heros": 13.0, "vrai": 13.0, "garde": 9.0, "givre": 9.0, "hab_1": 11.0, "hab_2": 11.0, "hab_3": 11.0, "hab_4": 11.0, "maud": 11.0, "orm": 11.0, "colosse_g": 16.0}
func _mat(n: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/perso.gdshader")
	for k in [["alb", "d"], ["orm", "orm"], ["nrm", "n"]]: m.set_shader_parameter(k[0], load("res://assets/chars/%s_%s.png" % [n, k[1]]))
	for k in ["fin_a", "fin_b"]: m.set_shader_parameter(k, load("res://assets/chars/%s.png" % k))
	m.set_shader_parameter("maille", MAILLE.get(n, 13.0)); m.set_shader_parameter("mineral", 1.0 if n in ["vrai", "givre", "colosse_g"] else 0.0); _mats.append(m); return m
func _init(n: String, echelle := 1.0) -> void:
	nom = n; name = n; ech = echelle
	sc = (load("res://assets/chars/%s.glb" % n) as PackedScene).instantiate()
	add_child(sc); sc.scale = Vector3.ONE * echelle; sc.rotation.y = PI  # avant = -Z
	sk = sc.find_children("*", "Skeleton3D", true, false)[0]; mi = sc.find_children("*", "MeshInstance3D", true, false)[0]
	mat = _mat(n); mi.material_override = mat; mi.extra_cull_margin = 2.0
	if n == "heros": _vraie()
	vie = Vie.new(self); sk.add_child(vie)
	if lib == null:
		lib = load("res://assets/chars/anims.res"); var g: AnimationLibrary = load("res://assets/chars/gestes.res")
		for a in g.get_animation_list(): if not lib.has_animation(a): lib.add_animation(a, g.get_animation(a))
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
	m_voile = ShaderMaterial.new(); m_voile.shader = load("res://shaders/voile.gdshader"); _mats.append(m_voile); for k in [["bruit", "tex/bruit"], ["alb", "chars/voile_d"], ["nrm", "chars/voile_c"], ["fin_b", "chars/fin_b"]]: m_voile.set_shader_parameter(k[0], load("res://assets/%s.png" % k[1]))
	voile.material_override = m_voile
	voile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if int(G.rg.qualite) < 2: for m: MeshInstance3D in [mi, vrai, voile]: _ombre(m)
	etoffe = Etoffe.new(sk, m_voile); sk.skeleton_updated.connect(_tissu)
	anneau = _anneau(); var b := attache("spine_03"); b.add_child(anneau); anneau.position = Vector3(0, .10, -.34)
	set_pierre(0.0); set_armure(0.0)
static var _legers := {}
static func _tasse(A: Array) -> Array:
	# ne garde que les sommets encore utilisés : le téléphone n'anime que ceux-là
	var ix: PackedInt32Array = A[Mesh.ARRAY_INDEX]; var nv := (A[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(); var m := PackedInt32Array(); m.resize(nv); m.fill(-1); var gar := PackedInt32Array(); var jx := PackedInt32Array(); jx.resize(ix.size())
	for i in ix.size():
		var o := ix[i]
		if m[o] < 0: m[o] = gar.size(); gar.append(o)
		jx[i] = m[o]
	var B := []; B.resize(Mesh.ARRAY_MAX)
	for k in Mesh.ARRAY_MAX - 1:
		if A[k] == null: continue
		var s: Variant = A[k]; var pas: int = s.size() / nv; var t: Variant = s.duplicate(); t.resize(gar.size() * pas)
		for j in gar.size(): for e in pas: t[j * pas + e] = s[gar[j] * pas + e]
		B[k] = t
	B[Mesh.ARRAY_INDEX] = jx; return B
static func _leger(m: Mesh) -> Mesh:
	# le moteur garde le détail complet quand la caméra touche le corps : on prend nous-mêmes un niveau allégé (4000 triangles au plus)
	if _legers.has(m): return _legers[m]
	var r := ArrayMesh.new()
	for i in m.get_surface_count():
		var A := m.surface_get_arrays(i); var d := RenderingServer.mesh_get_surface(m.get_rid(), i); var gros: bool = d.vertex_count >= 65536
		for l in d.get("lods", []):
			var b: PackedByteArray = l.index_data; var n := b.size() / (4 if gros else 2); var ix := PackedInt32Array(); ix.resize(n)
			for k in n: ix[k] = b.decode_u32(k * 4) if gros else b.decode_u16(k * 2)
			A[Mesh.ARRAY_INDEX] = ix
			if n <= 12000: break
		A = _tasse(A)
		r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, m.surface_get_format(i) & (Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS | (Mesh.ARRAY_FORMAT_CUSTOM_MASK << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)))
	r.custom_aabb = m.get_aabb(); _legers[m] = r; return r
func _ombre(m: MeshInstance3D) -> void:
	# l'ombre portée se dessine avec une version allégée du même corps : même matière, même squelette
	var o := MeshInstance3D.new(); o.mesh = _leger(m.mesh); o.material_override = m.material_override; o.extra_cull_margin = 2.0; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in m.mesh.get_surface_count(): o.set_surface_override_material(i, m.get_surface_override_material(i))
	m.add_child(o); o.skin = m.skin; o.skeleton = o.get_path_to(m.get_node(m.skeleton)) if m.is_inside_tree() else NodePath("../..")
func _anneau() -> Node3D:
	# anneau brisé qui flotte derrière les épaules : treize éclats de basalte serti d'or, un manque
	var r := Node3D.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var g := RandomNumberGenerator.new(); g.seed = 5; var S := [Vector2(-.030, .000), Vector2(-.021, .011), Vector2(-.006, .012), Vector2(.008, .012), Vector2(.040, .000), Vector2(.008, -.012), Vector2(-.006, -.012), Vector2(-.021, -.011)]; var nv := 0
	for i in 13:
		var a0 := .55 + i * (TAU - 1.1) / 13.0 + .02; var a1 := a0 + (TAU - 1.1) / 13.0 * g.randf_range(.70, .92); var R := .50 + g.randf_range(-.012, .012); var ns := 7; var z0 := g.randf_range(-.02, .02); var pen := g.randf_range(-.10, .10); var gros := g.randf_range(.80, 1.12)
		for k in ns + 1:
			var f := k / float(ns); var a := lerpf(a0, a1, f); var bout := minf(1.0, minf(f, 1.0 - f) * 4.4); var w := gros * (.46 + .54 * bout) * g.randf_range(.94, 1.05)
			for e in 9:
				var s: Vector2 = S[e % 8] * w; var ca := a + (g.randf_range(-.030, .030) if (k == 0 or k == ns) and e < 8 else 0.0); var d := Vector3(sin(ca), cos(ca), 0)
				st.set_color(Color(1.0 if e % 8 in [2, 3, 5, 6] else 0.0, 1.0 - bout, g.randf(), 1)); st.set_uv(Vector2(a * 1.6, e * .11 + i * .37)); st.add_vertex(d * (R + s.x) + Vector3(0, 0, z0 + s.y + (f - .5) * pen * .3))
			if k > 0:
				for e in 8: var q := nv + (k - 1) * 9 + e; for x in [q, q + 1, q + 10, q, q + 10, q + 9]: st.add_index(x)
		for k in [0, ns]:
			for e in range(1, 7): var q := nv + int(k) * 9; for x in ([q, q + e + 1, q + e] if k == 0 else [q, q + e, q + e + 1]): st.add_index(x)
		nv += (ns + 1) * 9
	st.generate_normals(); st.generate_tangents(); var m := MeshInstance3D.new(); m.mesh = st.commit(); mat_an = ShaderMaterial.new(); mat_an.shader = load("res://shaders/anneau.gdshader"); mat_an.set_shader_parameter("fin_a", load("res://assets/chars/fin_a.png")); m.material_override = mat_an; r.add_child(m); return r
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
func couche(fondu := .12) -> void: actuel = "Couche"; ap.speed_scale = 1.0; ap.play("LayToIdle", fondu, .0001)   # étendu au sol : la vitesse propre est nulle, le fondu avance quand même
func temps() -> float: return ap.current_animation_position if ap.is_playing() else 99.0
func prog() -> float: return ap.current_animation_position / maxf(ap.current_animation_length, .001) if ap.is_playing() else 1.0
func attache(os: String) -> BoneAttachment3D: var b := BoneAttachment3D.new(); b.bone_name = os; sk.add_child(b); return b
func os_monde(os: String) -> Vector3: return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(os)).origin
func set_p(k: String, v: Variant) -> void:
	mat.set_shader_parameter(k, v)
	if vrai and k in ["flash", "poussiere"]: m_corps.set_shader_parameter(k, v); m_arm.set_shader_parameter(k, v)
func _tissu() -> void:
	# après l'animation et l'inverse des membres : une fois par image, seulement si l'étoffe se voit
	var f := Engine.get_process_frames(); if f == _ef or not voile.visible: return
	_ef = f; etoffe.pas(get_process_delta_time())
func _process(d: float) -> void:
	var q := int(G.rg.get("qualite", 1)); if q != _det: _det = q; for m in _mats: m.set_shader_parameter("detail", 1.0 if q > 0 else 0.0)
	if etoffe and _ef < Engine.get_process_frames() - 1: _tissu()
	if flash > 0.0: flash = maxf(0.0, flash - d * 5.0); set_p("flash", flash * .8)
	if anneau and anneau.visible: anneau.rotation.z += d * .22
func set_lueur(k: float) -> void:
	if m_corps: m_corps.set_shader_parameter("brillance", 1.0 * k); m_arm.set_shader_parameter("brillance", .35 * k)
