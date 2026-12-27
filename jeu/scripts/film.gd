class_name Film extends Niveau
# Film d'ouverture, 0 à 70 s, en temps réel, calé sur mus_film. La suite (70 à 90 s) est jouée par la Geôle.
signal fini
var T := 0.0; var H: Humain; var E := {}; var fin := false; var P := {}; var J: Dictionary; var juges: Array[Humain] = []; var S := [0.0, 0.0, 0.0, 0.0]; var depart := 0.0; var pret := false
const DS := [Vector3(-.62, .34, -1), Vector3(-.22, .47, -1), Vector3(.22, .47, -1), Vector3(.62, .34, -1)]
func _ready() -> void:
	for x in OS.get_cmdline_user_args(): if x.begins_with("--tfilm="): depart = float(x.trim_prefix("--tfilm="))
	for x in OS.get_cmdline_user_args(): if x.begins_with("--camf="): _camf = x.trim_prefix("--camf=").split_floats(",")
	G.ambiance(""); G.ui.mode = "film"; G.ui.montre = false; G.ui.bandes = 1; G.ui._bandes_v = 1; G.ui.noir.color.a = 1
	monde(Color(.30, .32, .36), .6, Color(.10, .08, .06), .003, Vector3(-.3, .5, -.8), Color(1, .82, .56), 0.0); expo = 1.15; lumiere(); y_mort = -500
	fais_heros(Vector3.ZERO, 0); heros.actif = false; heros.freeze_y = true; heros.collision_mask = 0; heros.collision_layer = 0; heros.fige("Idle_Loop", 0); H = heros.h; H.set_pierre(1); H.set_armure(1); cam.cine = true; P.hand_l = H.attache("hand_l"); P.hand_r = H.attache("hand_r")
	for n in ["etoile", "champ", "tribunal", "ext"]: var s := Node3D.new(); s.name = n; add_child(s); E[n] = s
	_fais_etoile(); _fais_champ(); _fais_tribunal(); _fais_ext()
	for n in E:
		for m in E: E[m].visible = m == n
		cam.plan(Vector3(0, 9, 34), Vector3(0, 3, 0), 60); for k in 3: await get_tree().process_frame
	if G.sv.get("film_vu", false) or G.rg.get("film_vu", false): G.ui.passer_ok = true
	G.ui.passe.connect(_passe); T = depart; G.musique("mus_film", .05, false)
	if depart > 0: G._mus[G._mi].seek(depart)
	pret = true
	for sc in [[0.0, _s1], [10.0, _s2], [22.0, _s3], [36.0, _s4], [52.0, _s5], [60.0, _s6], [68.32, _s7]]:
		if sc[0] < depart - .01: continue
		if fin or not vivant: return
		await a(sc[0]); await (sc[1] as Callable).call()
	_passe()
func _passe() -> void:
	if fin: return
	fin = true; G.ralenti = 1.0
	if T < 69.0: G.musique("mus_film", .1); G.sous_titre.emit("", 0.0)
	await G.ui.fondu(1, .25); if vivant: fini.emit()
func _process(d: float) -> void:
	if not pret: return
	T += d; _joue_plan(d)
	if E.etoile.visible: _anime_etoile(d)
	if E.champ.visible: _anime_armee(d)
	if E.tribunal.visible: _anime_tribunal(d)
	if E.ext.visible: P.geole.rotation += Vector3(.010, .022, .006) * d; P.geole.position += Vector3(1.6, .5, -9.0) * d
func a(t: float) -> void:
	while T < t and not fin and vivant: await get_tree().process_frame
	if fin or not vivant: await get_tree().create_timer(9999.0).timeout
# ------------------------------------------------ caméra : chaque plan va d'un cadre à un autre, sans à-coup
var _p := {}; var _camf: PackedFloat64Array = []
func plan(p0: Vector3, l0: Vector3, f0: float, p1: Vector3, l1: Vector3, f1: float, dur: float, roul := 0.0) -> void: _p = {"p0": p0, "l0": l0, "f0": f0, "p1": p1, "l1": l1, "f1": f1, "d": dur, "t": 0.0, "r": roul}; _joue_plan(0)
func _joue_plan(d: float) -> void:
	if _p.is_empty(): return
	_p.t += d; var k: float = clampf(_p.t / _p.d, 0, 1); k = lerpf(k, smoothstep(0, 1, k), .6); var o := Vector3(sin(T * .9), sin(T * 1.23 + 1), sin(T * .7 + 2)) * .018
	if _camf.size() > 6: cam.plan(Vector3(_camf[0], _camf[1], _camf[2]), Vector3(_camf[3], _camf[4], _camf[5]), _camf[6]); return
	cam.plan((_p.p0 as Vector3).lerp(_p.p1, k) + o, (_p.l0 as Vector3).lerp(_p.l1, k) + o * 1.4, lerpf(_p.f0, _p.f1, k), _p.r)
func montre(n: String) -> void: for m in E: E[m].visible = m == n
func suit(n: String, v0: float, v1: float, d: float) -> void: create_tween().tween_method(func(v: float) -> void: H.set_p(n, v), v0, v1, d)
func brillance(v0: float, v1: float, d: float) -> void: create_tween().tween_method(H.set_lueur, v0, v1, d)
func noirci(d := .3) -> void: G.ui.fondu(1, d)
func clair(d := .4) -> void: G.ui.fondu(0, d)
func spot(p: Vector3, l: Vector3, c: Color, e: float, r: float, ang: float, par: Node, ombre := false) -> SpotLight3D: var s := SpotLight3D.new(); s.light_color = c; s.light_energy = e; s.spot_range = r; s.spot_angle = ang; s.shadow_enabled = ombre; par.add_child(s); s.look_at_from_position(p, l, Vector3.UP if absf((l - p).normalized().y) < .98 else Vector3.FORWARD); return s
# ------------------------------------------------ 1. l'étoile dans la main
func _fais_etoile() -> void:
	var n: Node3D = E.etoile; var m := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 1; s.height = 2; s.radial_segments = 48; s.rings = 32; m.mesh = s; var q := ShaderMaterial.new(); q.shader = load("res://shaders/etoile.gdshader"); q.set_shader_parameter("bruit", Fx.bruit()); m.material_override = q; m.cast_shadow = 0; n.add_child(m); P.et = m; P.et_m = q
	var c := MeshInstance3D.new(); var qd := QuadMesh.new(); qd.size = Vector2.ONE * 7.0; c.mesh = qd; var qm := ShaderMaterial.new(); qm.shader = load("res://shaders/couronne.gdshader"); qm.set_shader_parameter("bruit", Fx.bruit()); c.material_override = qm; c.cast_shadow = 0; m.add_child(c); P.co_m = qm; P.et_l = omni(Vector3.ZERO, Color(1, .74, .40), 5.0, 9.0, m); P.et_v = 1.0
	P.bord = omni(Vector3(2.2, 4.2, 3.2), Color(.55, .66, .74), 0.0, 9.0, n)
	P.poudre = poussieres(Vector3(0, 2.4, -1.2), Vector3(3.5, 2.5, 3.5), 70, Color(1, .74, .42, .8)); (P.poudre as Node3D).reparent(n)
func _main_d() -> Vector3: return (P.hand_r as Node3D).global_position
func _anime_etoile(_d: float) -> void:
	var v: float = P.et_v; var m: MeshInstance3D = P.et; m.global_position = _main_d() + Vector3(-.02, .60 * clampf(v * 1.4, .2, 1), -.14); m.scale = Vector3.ONE * maxf(.001, .27 * v * (1 + .012 * sin(T * 9))); m.visible = v > .004; (P.et_l as OmniLight3D).light_energy = 5.0 * v * (1 + .10 * sin(T * 13) * sin(T * 7.3)); (P.et_m as ShaderMaterial).set_shader_parameter("force", lerpf(.6, 1.0, v)); m.rotation.y += _d * .12
func _s1() -> void:
	montre("etoile"); heros.global_position = Vector3.ZERO; heros.rotation = Vector3.ZERO; heros.reset_physics_interpolation(); env.fog_density = .0; soleils([Vector4(0, -1, 0, 1), Vector4(0, -1, .01, 1), Vector4(.01, -1, 0, 1), Vector4(0, -1, -.01, 1)]); ciel.set_shader_parameter("jour", 0.0); ciel.set_shader_parameter("anneau", 0.0); env.ambient_light_energy = .22; soleil.light_energy = 0
	H.joue("Idle_Loop", 0, .7); H.set_lueur(.5); P.bord.light_energy = .9; var k := {"cible": Vector3(.62, 2.02, -1.30), "w": 1.0}; H.ik.bras["r"] = k; H.ik.regard = Vector3(.6, 2.6, -1.5); H.ik.w_regard = .75
	await get_tree().process_frame; await get_tree().process_frame; var c := _main_d() + Vector3(0, .60, -.14)
	# plan 1 : la surface de l'étoile, puis on découvre qu'elle tient dans une main
	plan(c + Vector3(.10, .12, -.66), c + Vector3(.02, .02, 0), 34, c + Vector3(-1.15, -.05, -2.7), c + Vector3(-.35, -.06, .2), 42, 4.6); clair(1.4); await a(3.0); G.voix("film_1", "Il éteignait les étoiles, pour écouter le silence.")
	await a(4.6); plan(Vector3(-1.9, 1.7, -4.9), Vector3(.35, 2.5, -.5), 42, Vector3(-1.5, 1.8, -4.3), Vector3(.3, 2.6, -.5), 40, 3.2)
	# il referme la main : l'étoile s'éteint
	await a(4.7); G.son("soleil_eteint", null, 2); await a(6.6); var tw := create_tween(); tw.tween_method(func(v: float) -> void: P.et_v = v, 1.0, 1.35, 1.1).set_trans(Tween.TRANS_SINE); tw.tween_method(func(v: float) -> void: P.et_v = v, 1.35, 0.0, .42).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN);
	await a(8.1); G.tremble(.7, 160); var o := _main_d() + Vector3(0, .3, -.1); Fx.lumiere(E.etoile, o, Color(1, .85, .6), 9, 12, .35)
	Fx.etincelles(E.etoile, o, 40, Color(1, .76, .4), 7); Fx.fumee(E.etoile, o, 16, 1.0, Color(.03, .026, .022), 1.6, 1.8, .2, .4, 0, .9); brillance(.35, 2.2, 1.2); create_tween().tween_property(P.bord, "light_energy", 8.0, .7); create_tween().tween_property(H.ik, "w_regard", 0.0, .8)
	plan(Vector3(-1.5, 1.8, -4.3), Vector3(.2, 2.6, -.2), 40, Vector3(-.4, 1.7, -4.7), Vector3(0, 2.6, 0), 40, 1.9); await a(9.55); noirci(.35); await a(9.98)
# ------------------------------------------------ 2. le champ de bataille
var _sol_g: Array = []
func y_champ(x: float, z: float) -> float:
	var fx := clampf((x + 50) / 5.0, 0, _sol_g[0].size() - 1.001); var fz := clampf((z + 50) / 5.0, 0, _sol_g.size() - 1.001); var i := int(fx); var j := int(fz); var u := fx - i; var v := fz - j
	return lerpf(lerpf(_sol_g[j][i], _sol_g[j][i + 1], u), lerpf(_sol_g[j + 1][i], _sol_g[j + 1][i + 1], u), v)
var A := []; var _vole := -1.0; var _o_choc := Vector3.ZERO; var garde_v: Array = []
func _fais_champ() -> void:
	var n: Node3D = E.champ; Mats.pose("champ", n, Vector3.ZERO, 0, 1, false); _sol_g = Mats.json("champ").grille.y
	var jj: Array = JSON.parse_string(FileAccess.get_file_as_string("res://assets/chars/armee.json")); var mt := ShaderMaterial.new(); mt.shader = load("res://shaders/perso.gdshader"); for k in [["alb", "d"], ["orm", "orm"], ["nrm", "n"]]: mt.set_shader_parameter(k[0], load("res://assets/chars/garde_%s.png" % k[1]))
	mt.set_shader_parameter("lisere", .3); var g := RandomNumberGenerator.new(); g.seed = 4; var tf := func(b: Array) -> Transform3D: return Transform3D(Basis(Vector3(b[0], b[1], b[2]), Vector3(b[3], b[4], b[5]), Vector3(b[6], b[7], b[8])), Vector3(b[9], b[10], b[11]))
	for k in 2:
		var N: int = [38, 46][k]; var lot := {"n": N, "k": k, "pos": [], "rot": [], "vit": [], "ax": [], "a": [], "mm": []}; var me: Mesh = load("res://assets/chars/armee_%d.res" % k)
		for i in N:
			var x: float; var z: float
			if k == 0: x = (i - (N - 1) / 2.0) * 1.42 + g.randf_range(-.12, .12); z = -13.0 - absf(x) * .10 + g.randf_range(-.25, .25)
			else: x = ((i % 23) - 11) * 2.1 + g.randf_range(-.4, .4); z = -16.5 - (i / 23) * 3.4 - absf(x) * .12 + g.randf_range(-.6, .6)
			lot.pos.append(Vector3(x, y_champ(x, z), z)); lot.rot.append(PI + g.randf_range(-.12, .12)); lot.vit.append(Vector3.ZERO); lot.ax.append(Vector3(g.randf_range(-1, 1), g.randf_range(-.4, .4), g.randf_range(-1, 1)).normalized()); lot.a.append(0.0)
		lot.mm.append([_mm(n, me, N, mt), Transform3D()]); var R: Transform3D = (tf.call(jj[k].hand_r) as Transform3D) * Transform3D(Basis(Vector3.RIGHT, PI * .5).scaled(Vector3.ONE * .95), Vector3(0, .09, .02))
		for q: MeshInstance3D in Mats.maillages((load("res://assets/chars/lance_l.glb") as PackedScene).instantiate()): lot.mm.append([_mm(n, q.mesh, N, null, q), R * q.transform])
		if k == 0:
			var B: Transform3D = (tf.call(jj[0].lowerarm_l) as Transform3D) * Transform3D(Basis.from_euler(Vector3(0, PI * .5, PI * .5)).scaled(Vector3.ONE * .92), Vector3(0, .16, .02))
			for q: MeshInstance3D in Mats.maillages((load("res://assets/chars/bouclier_l.glb") as PackedScene).instantiate()): lot.mm.append([_mm(n, q.mesh, N, null, q), B * q.transform])
		A.append(lot); _pose_lot(lot)
	# après le choc : lances plantées, corps, bannières de fumée
	var ap := Node3D.new(); n.add_child(ap); ap.visible = false; P.apres = ap; var mc := _mm(ap, load("res://assets/chars/armee_3.res"), 34, mt); var ml := []
	for q: MeshInstance3D in Mats.maillages((load("res://assets/chars/lance_l.glb") as PackedScene).instantiate()): ml.append([_mm(ap, q.mesh, 60, null, q), q.transform])
	for i in 34: var an := g.randf() * TAU; var r := g.randf_range(6, 27); var x := cos(an) * r; var z := -9 + sin(an) * r * .8; mc.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3.ONE * 1.25), Vector3(x, y_champ(x, z) + .16, z)))
	for i in 60: var an := g.randf() * TAU; var r := g.randf_range(3.5, 30); var x := cos(an) * r; var z := -9 + sin(an) * r; var b := Basis.from_euler(Vector3(PI + g.randf_range(-.45, .45), g.randf() * 6, g.randf_range(-.45, .45))).scaled(Vector3.ONE * 1.25); for e in ml: e[0].multimesh.set_instance_transform(i, Transform3D(b, Vector3(x, y_champ(x, z) + 1.0, z)) * e[1])
	P.ch_l = spot(Vector3(-14, 16, -30), Vector3(0, 0, -6), Color(1, .72, .42), 0.0, 60, 30, n)
	P.cendre = poussieres(Vector3(0, 3, -4), Vector3(12, 4, 12), 150, Color(.85, .74, .60, .7)); (P.cendre as Node3D).reparent(n)
func _mm(par: Node, me: Mesh, N: int, mat: Material, src: MeshInstance3D = null) -> MultiMeshInstance3D:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = me; m.instance_count = N; var i := MultiMeshInstance3D.new(); i.multimesh = m; i.custom_aabb = AABB(Vector3(-60, -10, -60), Vector3(120, 60, 120)); par.add_child(i)
	if mat: i.material_override = mat
	elif src: var me2: ArrayMesh = me.duplicate(); for s in me2.get_surface_count(): me2.surface_set_material(s, Mats.m((me.surface_get_material(s)).resource_name)); m.mesh = me2
	return i
func _pose_lot(l: Dictionary) -> void:
	for i in l.n:
		var b := Basis(Vector3.UP, l.rot[i]); if l.a[i] != 0.0: b = Basis(l.ax[i], l.a[i]) * b
		var c := Vector3(0, 1.0, 0) * 1.25; var X := Transform3D(b.scaled(Vector3.ONE * 1.25), l.pos[i] + c - b * c); for m in l.mm: m[0].multimesh.set_instance_transform(i, X * m[1])
func _anime_armee(d: float) -> void:
	if _vole < 0: return
	_vole += d; var r := _vole * 34.0
	for l in A:
		for i in l.n:
			var p: Vector3 = l.pos[i]
			if l.vit[i] == Vector3.ZERO:
				var v := p - _o_choc; v.y = 0; var D := v.length(); if D < r and l.a[i] == 0.0: l.vit[i] = v.normalized() * lerpf(23, 11, clampf(D / 30, 0, 1)) * randf_range(.7, 1.2) + Vector3(0, randf_range(7, 15), 0); l.a[i] = .01
				continue
			l.vit[i] += Vector3(0, -17, 0) * d; p += l.vit[i] * d; l.a[i] += d * 7.0; l.pos[i] = p
		_pose_lot(l)
func _s2() -> void:
	montre("champ"); ciel.set_shader_parameter("anneau", 1.0); ciel.set_shader_parameter("jour", .55); ciel.set_shader_parameter("horizon", Color(.62, .40, .20)); ciel.set_shader_parameter("zenith", Color(.07, .08, .085)); soleils([Vector4(0, -1, 0, 1), Vector4(0, -1, .01, 1), Vector4(.01, -1, 0, 1), Vector4(0, -1, -.01, 1)]); env.fog_density = .012; env.fog_light_color = Color(.42, .30, .19); env.ambient_light_color = Color(.42, .42, .44); env.ambient_light_energy = .75
	soleil.look_at_from_position(Vector3(-.5, .34, -.75), Vector3.ZERO); soleil.light_color = Color(1, .76, .48); soleil.light_energy = 2.4; H.ik.bras.clear(); H.ik.w_regard = 0; H.set_lueur(1.0); heros.rotation.y = 0; var z0 := 9.0; var pos := func(z: float) -> void: heros.global_position = Vector3(0, y_champ(0, z) + .03, z); heros.reset_physics_interpolation()
	pos.call(z0); H.joue("Walk_Formal_Loop", 0, .62); create_tween().tween_method(pos, z0, z0 - 5.4, 5.0); for i in 7: get_tree().create_timer(.35 + i * .70, false).timeout.connect(func() -> void: if vivant and T < 15.0: G.son("pas_pierre", null, 0, .7); G.tremble(.10))
	plan(Vector3(2.6, y_champ(2, 15) + .8, 16.5), Vector3(-.4, 2.4, -6), 42, Vector3(1.5, y_champ(1, 13) + 1.3, 13.0), Vector3(-.2, 2.5, -10), 44, 4.4); clair(.5); G.son("garde_alerte", null, -2); await a(11.4); G.voix("film_2", "Nous avons envoyé nos armées. Il n'en est rien resté.")
	await a(13.6); plan(Vector3(-9.0, 4.0, -20), Vector3(2, 2.0, 5), 44, Vector3(-7.6, 3.9, -19), Vector3(1.6, 2.1, 5), 40, 1.6)
	# il lève le poing et frappe le sol
	await a(14.9); pos.call(3.4); H.joue("Sword_Attack", .1, .92, true); brillance(1.0, 3.4, .8); plan(Vector3(3.4, y_champ(3, 0) + .7, -.6), Vector3(0, 2.7, 3.4), 46, Vector3(3.0, y_champ(3, 0) + .9, -.2), Vector3(0, 1.8, 3.2), 50, .9); G.son("coup_lourd_charge", null, 2)
	await a(15.65); _o_choc = Vector3(0, 0, 2.2); _vole = 0; G.son("onde_choc", null, 6, .7); G.son("mur_explosion", null, 5); G.tremble(1.4, 300); G.arret(.08); var y := y_champ(0, 2.0); for i in 3: Fx.onde(E.champ, Vector3(0, y + .2 + i * .1, 2.0), 14 + i * 14, Color(.95, .88, .74), .7 + i * .35, .75)
	Fx.eclats(E.champ, Vector3(0, y + .3, 1.6), 80, "falaise", 17, .17); Fx.fumee(E.champ, Vector3(0, y + .5, 1.6), 34, 4.2, Color(.55, .45, .34), 3.0, 15, 1.8, .2, 0, .5); Fx.lumiere(E.champ, Vector3(0, y + 1.5, 1), Color(1, .94, .82), 5, 20, .5)
	await a(15.95); plan(Vector3(11, 5.5, 13), Vector3(0, 2.5, -8), 56, Vector3(12.5, 7.0, 15), Vector3(0, 5.0, -12), 58, 2.6); for i in 6: Fx.fumee(E.champ, Vector3(randf_range(-14, 14), 1.5, -12 - randf() * 6), 9, 4.5, Color(.55, .45, .34), 2.8, 9, 2.5, .4, 0, .45)
	await a(18.1); noirci(.22); await a(18.4); for l in A: for m in l.mm: m[0].visible = false
	_vole = -1; P.apres.visible = true; brillance(3.4, 1.0, 1.0); env.fog_density = .026; env.fog_light_color = Color(.30, .235, .17); soleil.light_energy = 1.5; H.joue("Walk_Formal_Loop", 0, .55); create_tween().tween_method(pos, 0.0, -4.0, 4.0)
	plan(Vector3(2.9, 1.6, -9.6), Vector3(.1, 2.0, -1), 40, Vector3(2.3, 1.9, -8.9), Vector3(0, 2.3, -3), 42, 3.6); clair(.35); G.son("lueur_souffle", null, -4, .6); await a(21.55); noirci(.4); await a(21.98)
# ------------------------------------------------ 3 à 5. le Tribunal
var mir: Miroir
func _fais_tribunal() -> void:
	var n: Node3D = E.tribunal; mir = Miroir.new(self); mir.qualite(int(G.rg.qualite)); add_child(mir); mir.utile = func() -> bool: return E.tribunal.visible
	mir.dalles(Mats.pose("tribunal", n, Vector3.ZERO, 0, 1, false), 0.0, {"marbre": .75, "basalte": .3}); J = Mats.json("tribunal")
	for i in 4: var h := Humain.new("juge%d" % (i + 1), 6.0); n.add_child(h); juges.append(h); h.set_p("lisere", .5); h.mi.layers = 3; _assis(i)
	P.cle = spot(Vector3(0, 20, 22), Vector3(0, 7, -16), Color(1, .86, .66), 95.0, 70, 34, n); P.cle.light_cull_mask = 2; P.puits = spot(Vector3(0, 26, -1), Vector3.ZERO, Color(.93, .93, .92), 16, 34, 9, n, true); P.rai = rai(Vector3(0, 26, 0), 7.5, 26, Vector3.ZERO, .16); (P.rai as Node3D).reparent(n); P.contre = omni(Vector3(0, 6, -9), Color(1, .74, .42), 1.2, 16, n); P.face = omni(Vector3(1.5, 3.2, 5.0), Color(.62, .72, .80), 1.1, 9, n)
	P.chaines = []; P.traits = []; (poussieres(Vector3(0, 5, 0), Vector3(12, 6, 12), 90) as Node3D).reparent(n)
func _assis(i: int) -> void: var t: Dictionary = J.trones[i]; var h := juges[i]; h.position = Mats.v(t.assise) - Vector3(0, 2.95, 0); h.rotation.y = deg_to_rad(t.rotation_y_deg) + PI; h.joue("Sitting_Idle_Loop", 0, .5); h.ap.seek(i * .4)
func _debout(i: int, an := "Idle_Loop") -> void: var t: Dictionary = J.trones[i]; var h := juges[i]; var s := Mats.v(t.sol); var dv := Mats.v(t.devant); h.position = s.lerp(dv, .62) + Vector3(0, 1.25, 0); h.joue(an, .3, .5)
func _avant(i: int) -> Vector3: var y := deg_to_rad(J.trones[i].rotation_y_deg); return Vector3(sin(y), 0, cos(y))
func _anime_tribunal(_d: float) -> void:
	var L := []; for i in 4: L.append(Vector4(DS[i].x, DS[i].y, DS[i].z, S[i]) if S[i] > .01 else Vector4(0, -1, .01 * i, 1))
	soleils(L)
	for q in P.traits: q.maj.call()
	for e in P.chaines: var c: Chaine = e.c; c.b = c.a.lerp((P[e.s] as Node3D).global_position, e.v); c.pas = c.a.distance_to(c.b) * 1.03 / c.n
func _decor_tribunal() -> void:
	montre("tribunal"); ciel.set_shader_parameter("anneau", 0.0); ciel.set_shader_parameter("jour", .06); env.fog_density = .0015; env.fog_light_color = Color(.16, .12, .08); env.ambient_light_color = Color(.36, .38, .42); env.ambient_light_energy = .55; soleil.look_at_from_position(Vector3(.1, .55, -.85), Vector3.ZERO); soleil.light_color = Color(1, .80, .54); soleil.light_energy = .5
	heros.global_position = Vector3(0, .02, 0); heros.rotation.y = 0; heros.reset_physics_interpolation(); H.set_lueur(1.0); H.ik.w_regard = 0
func _s3() -> void:
	_decor_tribunal(); H.joue("Crouch_Idle_Loop", 0, .4); for i in 4: _assis(i)
	plan(Vector3(0, 2.6, 33), Vector3(0, 7.5, -14), 50, Vector3(0, 4.6, 19), Vector3(0, 7.0, -14), 46, 6.4); clair(.8); G.son("cloche_grave", null, 0, .8); await a(23.6); G.voix("film_3", "Alors, les quatre juges d'Asgard se sont levés.")
	# ils se lèvent un à un
	for i in 4:
		await a(28.3 + i * 1.35); var y := deg_to_rad(J.trones[i].rotation_y_deg); _debout(i, "Idle_Loop"); var p := juges[i].position; var f := _avant(i); var c := f.cross(Vector3.UP) * (1.0 if i % 2 else -1.0); juges[i].rotation.y = y + PI
		var b := p.y; juges[i].position.y -= 1.6; create_tween().tween_property(juges[i], "position:y", b, 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); plan(p + f * 10.5 + c * 2.6 + Vector3(0, 3.2, 0), p + Vector3(0, 8.6, 0), 40, p + f * 9.6 + c * 2.0 + Vector3(0, 3.6, 0), p + Vector3(0, 9.4, 0), 37, 1.5); G.son("impact_pierre", null, 1, .5); G.tremble(.35, 30)
	await a(33.7); plan(Vector3(2.4, 1.2, -4.6), Vector3(0, 1.7, 0), 40, Vector3(1.5, 1.0, -3.6), Vector3(0, 1.9, 0), 36, 2.4); H.joue("Zombie_Idle_Loop", 1.2, .5); await a(36.0)
const VOIX4 := [["film_4a", "Ton Poing."], ["film_4b", "Ton Pas."], ["film_4c", "Ton Ombre."], ["film_4d", "Ton Nom."]]
func _s4() -> void:
	if not E.tribunal.visible: _decor_tribunal(); H.joue("Zombie_Idle_Loop", 0, .5); for i in 4: _debout(i); juges[i].rotation.y = deg_to_rad(J.trones[i].rotation_y_deg) + PI
	plan(Vector3(-1.7, 4.4, 6.4), Vector3(0, 5.0, -14), 50, Vector3(-1.3, 4.0, 5.4), Vector3(0, 6.0, -14), 48, 1.1); if T < 36.8: clair(.2)
	var os := ["hand_r", "foot_l", "spine_03", "Head"]
	for i in 4:
		await a(36.75 + i * 4); var p := juges[i].position; juges[i].joue("Spell_Simple_Enter", .15, .8, true); var ds: Vector3 = (DS[i] as Vector3).normalized(); if T < 36.76 + i * 4 + .2: _cadre_juge(p, ds, -1.0 if i == 2 else 1.0)
		await a(37.0 + i * 4); G.son("cloche_grave", null, 4, [.80, .75, .70, .62][i]); G.voix(VOIX4[i][0], VOIX4[i][1]); G.tremble(.5, 80); create_tween().tween_method(func(v: float) -> void: S[i] = v, .02, 1.0, 1.1).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT); create_tween().tween_property(soleil, "light_energy", .4 + .28 * (i + 1), 1.0); create_tween().tween_property(env, "ambient_light_energy", .55 + .07 * (i + 1), 1.0); _trait(i, os[i])
		await a(38.7 + i * 4); H.joue("Hit_Chest" if i % 2 == 0 else "Hit_Head", .05, .45, true); brillance(1.0 - i * .24, 1.0 - (i + 1) * .24, .9); G.son("lueur_absorption", null, 0, 1.1 - i * .1); suit("flash", .10, 0.0, .5)
		var q: Array = [[Vector3(-3.0, 1.5, -3.8), Vector3(.3, 1.9, 0)], [Vector3(3.2, 1.0, -4.4), Vector3(0, 1.9, 0)], [Vector3(-3.6, 3.6, 4.4), Vector3(0, 2.0, 0)], [Vector3(.6, 1.5, -2.9), Vector3(0, 2.2, 0)]][i]; plan(q[0], q[1], 46, q[0] * .92, q[1], 42, 2.1)
		await a(39.5 + i * 4); H.joue("Zombie_Idle_Loop", .7, .45)
	create_tween().tween_method(H.set_armure, 1.0, .72, 1.5); await a(52.0)
func _cadre_juge(p: Vector3, ds: Vector3, sg := 1.0) -> void:
	# le soleil se lève juste à côté de sa tête
	var t := p + Vector3(0, 9.8, 0); var c := ds.cross(Vector3.UP).normalized() * sg; plan(t - ds * 13 + c * 1.6, t + c * 1.4 + Vector3(0, .7, 0), 47, t - ds * 11.5 + c * 1.8, t + c * 1.5 + Vector3(0, 1.0, 0), 47, 1.9)
func _trait(i: int, os: String) -> void:
	# la force arrachée : un ruban d'os et d'or, du héros à la main du juge
	var m := MeshInstance3D.new(); var im := ImmediateMesh.new(); m.mesh = im; m.cast_shadow = 0; E.tribunal.add_child(m); var mt := ShaderMaterial.new(); mt.shader = load("res://shaders/trait.gdshader"); mt.set_shader_parameter("bruit", Fx.bruit()); m.material_override = mt; m.custom_aabb = AABB(Vector3(-40, -5, -40), Vector3(80, 60, 80)); var e := {"k": 0.0}; var boule := lueur(Vector3.ZERO, 1.6); boule.reparent(E.tribunal)
	var maj := func() -> void:
		im.clear_surfaces(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, null); var a0 := H.os_monde(os); var b0 := juges[i].os_monde("hand_l") + Vector3(0, .9, 0) + _avant(i) * .6; var mid := a0.lerp(b0, .4) + Vector3(0, 7, 0); var cp: Vector3 = cam.c3.global_position; var k: float = e.k
		for s in 33:
			var u := s / 32.0; var t := lerpf(maxf(0, k - .85), minf(1, k), u); var p := a0.lerp(mid, t).lerp(mid.lerp(b0, t), t); var p2 := a0.lerp(mid, t + .01).lerp(mid.lerp(b0, t + .01), t + .01); var o := Vector3(sin(t * 21 + T * 6), cos(t * 17 + T * 5), sin(t * 13 - T * 7)) * .16 * sin(PI * t); p += o; var x := (p2 - p).cross(cp - p).normalized() * .34 * (sin(PI * u) + .06)
			im.surface_set_uv(Vector2(u, 0)); im.surface_add_vertex(p - x); im.surface_set_uv(Vector2(u, 1)); im.surface_add_vertex(p + x)
			if s == 32: boule.global_position = p
		im.surface_end()
	var q := {"maj": maj}; P.traits.append(q); var tw := create_tween(); tw.tween_method(func(v: float) -> void: e.k = v, .02, 1.0, 1.0).set_trans(Tween.TRANS_SINE); tw.tween_interval(.7); tw.tween_method(func(v: float) -> void: e.k = v, 1.0, 1.86, .8); tw.tween_callback(func() -> void: P.traits.erase(q); m.queue_free(); boule.queue_free())
func _s5() -> void:
	if not E.tribunal.visible: _decor_tribunal(); S = [1.0, 1.0, 1.0, 1.0]; soleil.light_energy = 1.5; H.joue("Zombie_Idle_Loop", 0, .45); for i in 4: _debout(i); juges[i].rotation.y = deg_to_rad(J.trones[i].rotation_y_deg) + PI
	clair(.2); for i in 4: juges[i].joue("Idle_Loop", .5, .4)
	plan(Vector3(0, 1.4, 4.6), Vector3(0, 6.4, -14), 56, Vector3(0, 2.4, 8.0), Vector3(0, 7.6, -14), 58, 4.4); await a(52.4); G.voix("film_5", "La mort serait une grâce. Nous te condamnons, à un million d'hivers.")
	await a(56.3); H.joue("Crouch_Idle_Loop", 1.3, .4); plan(Vector3(0, 21, 5), Vector3(0, 0, -1.5), 46, Vector3(0, 25, 7), Vector3(0, 0, -2.5), 50, 3.9); await a(60.0)
# ------------------------------------------------ 6. les chaînes, puis la Geôle à la dérive
func _bras(br: Dictionary, but: Vector3) -> void: var c0: Vector3 = br.cible; var w0: float = br.w; create_tween().tween_method(func(v: float) -> void: br.w = lerpf(w0, 1.0, v); br.cible = c0.lerp(but, v), 0.0, 1.0, .28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func _s6() -> void:
	if not E.tribunal.visible: _decor_tribunal(); S = [1.0, 1.0, 1.0, 1.0]; soleil.light_energy = 1.5; for i in 4: _debout(i); juges[i].rotation.y = deg_to_rad(J.trones[i].rotation_y_deg) + PI
	clair(.2); H.joue("Zombie_Idle_Loop", .6, .4); var os := ["hand_r", "hand_l", "hand_l", "hand_r"]; var L: Array = J.ancres_chaines
	var cad := [[Vector3(2.2, 1.5, -7.2), Vector3(1.5, 1.8, -1.4), Vector3(1.9, 1.6, -6.0), Vector3(.8, 2.0, -.8)], [Vector3(-7.4, 2.2, -1.2), Vector3(-1.4, 1.6, -1.6), Vector3(-6.2, 2.0, -1.0), Vector3(-.6, 1.9, -.8)], [Vector3(-3.0, 3.4, 6.2), Vector3(-.4, 1.6, 0), Vector3(-2.6, 3.0, 5.4), Vector3(0, 1.9, 0)], [Vector3(.2, 1.3, -4.8), Vector3(0, 2.0, 0), Vector3(.1, 1.6, -3.7), Vector3(0, 2.2, 0)]]
	for i in 4:
		var an := Mats.v(L[i]); var s: String = os[i]; plan(cad[i][0], cad[i][1], 48, cad[i][2], cad[i][3], 43, 2.0)
		await a(60.58 + i * 2); var c := Chaine.new(an, (P[s] as Node3D).global_position, 1.03, .62); E.tribunal.add_child(c); var e := {"c": c, "s": s, "v": .06}; P.chaines.append(e); G.son("chaine_tension", null, -2, 1.2); create_tween().tween_method(func(v: float) -> void: e.v = v, .06, 1.0, .40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await a(61.0 + i * 2); var h: Vector3 = (P[s] as Node3D).global_position; G.son("impact_armure", null, 4, .55); G.son("chaine_rupture", null, 2, .6); G.tremble(.7, 130); G.arret(.05); Fx.etincelles(E.tribunal, h, 34, Color(1, .78, .42), 8); Fx.lumiere(E.tribunal, h, Color(1, .8, .5), 4, 6, .4); c.tension = .4; c.chaleur = .14; create_tween().tween_property(c, "chaleur", 0.0, 1.6); create_tween().tween_property(c, "tension", 0.0, 1.2); H.joue("Hit_Chest", .05, .5, true)
		var k := s.right(1); var ep := H.os_monde("upperarm_" + k); if not H.ik.bras.has(k): H.ik.bras[k] = {"cible": h, "w": 0.0}
		var br: Dictionary = H.ik.bras[k]; var but := ep + (Vector3(signf(an.x) * 1.0, -.12, signf(an.z) * .35 if i < 2 else .0)).normalized() * 1.05; _bras(br, but); await a(61.35 + i * 2); H.joue("Zombie_Idle_Loop", .5, .4)
	await a(68.05); noirci(.25); await a(68.30)
func _s7() -> void:
	montre("ext"); for e in P.chaines: e.c.visible = false
	heros.visible = false; ciel.set_shader_parameter("anneau", 1.0); ciel.set_shader_parameter("jour", 0.0); env.fog_density = 0; soleils([Vector4(-.35, .10, -1, 1), Vector4(-.16, .16, -1, 1), Vector4(.05, .17, -1, 1), Vector4(.26, .12, -1, 1)]); soleil.look_at_from_position(Vector3(-.4, .35, -.6), Vector3.ZERO); soleil.light_energy = 2.6; env.ambient_light_energy = .5
	plan(Vector3(0, 14, 40), Vector3(6, 6, -200), 50, Vector3(0, 18, 46), Vector3(16, 8, -230), 46, 2.0); clair(.25); G.son("porte_or", null, 3, .5); await a(69.85)
func _fais_ext() -> void: var g := Mats.pose("geole_ext", E.ext, Vector3(8, -6, -150), .4, .42, false); P.geole = g
