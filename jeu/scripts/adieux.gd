class_name Adieux extends Node
# Ce qu'on fait sans que personne le demande : adieux, lanternes, beffrois, courses de chute
const VERT := Color("3f8f83"); const OR := Color("c9973f"); const OSS := Color("ede3cf")
const L := [
	{"nom": "Le banc", "qui": "hab_4", "p": Vector2(112, 58), "t": "banc", "o": "Porte-la jusqu'au foyer du Cœur"},
	{"nom": "Trois billes", "qui": "hab_1", "p": Vector2(-64, 116), "t": "billes", "o": "Retrouve les trois billes"},
	{"nom": "La lampe du col", "qui": "hab_2", "p": Vector2(150, -300), "t": "col", "o": "Allume la lampe du col"},
	{"nom": "Le S à l'envers", "qui": "maud", "p": Vector2(48, 336), "t": "noms", "o": "Retrouve les quatre poutres gravées"},
	{"nom": "Le fils d'Orm", "qui": "orm", "p": Vector2(-300, -22), "t": "marteau", "o": "Retrouve le marteau au champ des drakkars"},
	{"nom": "Quatre lampes", "qui": "garde", "p": Vector2(-8, -262), "t": "lampes", "o": "Rallume les lampes de la garde"},
	{"nom": "Cache-cache", "qui": "hab_3", "p": Vector2(-52, 40), "t": "cache", "o": "Trouve Liv. Écoute-la rire"},
	{"nom": "La cloche du lac", "qui": "hab_1", "p": Vector2(-140, 470), "t": "cloche", "o": "Tombe de haut sur la glace du lac"}]
const COURSES := ["Le tour des toits", "Du col au port", "La spirale", "Les cheminées", "Le grand anneau"]
var N: NivVille; var pnj := []; var en_cours := -1; var course_en := false; var _lant := []; var _an := 0.0; var _dep := []; var _pistes := []; var _an_mesh: Mesh; var _an_mat: StandardMaterial3D; var suite := {}; var cible_ := {}
func _ready() -> void:
	await N.get_tree().physics_frame
	if not is_inside_tree(): return
	for i in L.size(): _pose(i)
	for i in N.P.lanternes.size():
		if i in N.ints(G.sv.lant): _lant.append(null)
		else: var p := Mats.v(N.P.lanternes[i]); var n := N.lanterne_feu(p); _lant.append(n); _portee(n, 170.0)
	for i in N.P.beffrois.size(): _beff(i)
	for i in COURSES.size(): _piste(i)
func _portee(n: Node, d: float) -> void: for m: MeshInstance3D in Mats.maillages(n): m.visibility_range_end = d
# ------------------------------------------------ beffrois
func _beff(i: int) -> void:
	var b: Vector3 = Mats.v(N.P.beffrois[i].p); N.ctx(b + Vector3(0, 42, 0), 8.5, "Sonner", "main", func() -> void: beffroi(i))
	if i in N.ints(G.sv.beff): _feu_beff(b)
func _feu_beff(b: Vector3) -> void: var h := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * 9; h.mesh = q; h.material_override = NivVille._halo(); h.cast_shadow = 0; N.add_child(h); h.position = b + Vector3(0, 46, 0)
func beffroi(i: int) -> void:
	var b: Vector3 = Mats.v(N.P.beffrois[i].p); G.son("beffroi_cloche" if G.a_son("beffroi_cloche") else "cloche_grave", b + Vector3(0, 46, 0), 6); G.tremble(.35, 80); Fx.onde(N, b + Vector3(0, 42.2, 0), 9, Color(1, .8, .5), .9)
	if i in N.ints(G.sv.beff): return
	G.sv.beff.append(i); N.braises(2); N.regard(2); _feu_beff(b); G.ui.lieu(N.P.beffrois[i].nom); G.ui.astuce_("Ouvre la carte pour revenir ici quand tu veux.", 4.0); G.sauve()
func voyage(i: int) -> void:
	# la cloche appelle, la Fin tombe jusqu'à elle
	if N.his.occupe or N._etat != "libre" or course_en: return
	var b: Vector3 = Mats.v(N.P.beffrois[i].p); var t: Vector3 = Vector3(-4.35, 42.0, 1.49).rotated(Vector3.UP, atan2(b.x, b.z)); N._etat = "scene"; await G.ui.fondu(1, .4); if not N.vivant: return
	var D := N.D_; D.global_position = b + t + Vector3(0, .4, 0); D.velocity = Vector3.ZERO; D.reset_physics_interpolation(); N.cam.place(atan2(b.x, b.z)); N.v.tout(D.global_position); N._etat = "libre"; G.son("beffroi_cloche" if G.a_son("beffroi_cloche") else "cloche_grave", null, -2); await N.attend(.3); G.ui.fondu(0, .6); G.sauve()
# ------------------------------------------------ adieux
func _pose(i: int) -> void:
	var d: Dictionary = L[i]; pnj.append(null)
	if i in N.ints(G.sv.adieux) and i != 0: return
	var p := N.libre_pres(Vector3(d.p.x, 0, d.p.y), 1.1); if i in N.ints(G.sv.adieux): return
	var e := {"hab_3": .64, "hab_4": .95, "garde": 1.08}.get(d.qui, 1.0) as float; var h := Humain.new(d.qui, e); N.add_child(h); h.global_position = p; h.rotation.y = randf() * TAU; h.joue({"garde": "Fixing_Kneeling", "orm": "Idle_FoldArms_Loop"}.get(d.qui, "Idle_Loop"), 0); h.ap.seek(randf()); h.mi.visibility_range_end = 130.0; var o := {"i": i, "h": h, "p": p}; pnj[i] = o
	if d.t == "banc": var bp := N.libre_pres(p + Vector3(3.2, 0, 1.5), 1.0); o.banc = Ville.module("v_banc", N, bp, .6, 1.0); o.dort = N.foule.cree(1, bp + Vector3(0, .52, 0), .6 + PI * .5, "allonge", .92)
	o.ctx = N.ctx(p, 3.6, "Écouter", "main", func() -> void: _parle(i))
func _cam(p: Vector3, e := 1.0) -> void:
	var D := N.D_; var u := D.global_position - p; u.y = 0; u = u.normalized() if u.length() > .1 else Vector3.BACK; var c := u.cross(Vector3.UP); var t := p + Vector3(0, 1.55 * e, 0); N.film.plan(p + u * 2.9 + c * 1.5 + Vector3(0, 1.9 * e + .3, 0), t, 42, p + u * 2.3 + c * 1.1 + Vector3(0, 1.7 * e + .2, 0), t, 35, 7.0)
func _tourne_vers(o: Dictionary) -> void:
	var D := N.D_; var h: Humain = o.h; var v := D.global_position - h.global_position; h.rotation.y = atan2(-v.x, -v.z); D.rotation.y = atan2(v.x, v.z); D.cap = D.rotation.y; D.reset_physics_interpolation(); if h.nom != "garde": h.joue("Idle_Talking_Loop", .3)
func _parle(i: int) -> void:
	if en_cours >= 0 or N.his.occupe: G.ui.astuce_("Finis d'abord ce que tu as commencé.", 3.0); return
	var o: Dictionary = pnj[i]; N.ctxs.erase(o.ctx); en_cours = i; N.scene_on(); G.ui.mode = "film"; _tourne_vers(o); _cam(o.p, o.h.ech); var d := N.dit("a%d_a" % (i + 1)); await N.attend(d + .4); if not N.vivant: return
	N.scene_off(); o.h.joue("Idle_Loop" if o.h.nom != "garde" else "Fixing_Kneeling", .4); G.ui.objectif_(L[i].o); (Callable(self, "_a_" + L[i].t)).call(o)
func _fin(i: int, p := Vector3.INF) -> void:
	# la phrase d'après, celle qu'on n'attend pas
	var o: Dictionary = pnj[i]; var D := N.D_; if p != Vector3.INF: o.h.global_position = p; o.p = p
	N.scene_on(); G.ui.mode = "film"; _tourne_vers(o); _cam(o.p, o.h.ech); G.musique("mus_adieu", 1.0); var d := N.dit("a%d_b" % (i + 1)); await N.attend(d + 1.0); if not N.vivant: return
	await G.ui.fondu(1, .7); if not N.vivant: return
	o.h.visible = i == 6; if D.is_inside_tree(): N.scene_off()
	G.ui.fondu(0, .9); G.sv.adieux.append(i); en_cours = -1; cible_ = {}; N.braises(4); N.regard(7); G.ui.objectif_(N.titre_q); G.ui.lieu(L[i].nom); G.sauve(); N._musique()
	if i == 6: N.film.marche(o.h, o.p + Vector3(12, 0, 6), 5.0, "Jog_Fwd_Loop"); await N.attend(5.0)
	if is_instance_valid(o.h): o.h.queue_free()
func _retour(o: Dictionary) -> void: cible_ = {"p": o.p, "n": L[o.i].nom}; G.ui.objectif_("Retourne voir " + {"maud": "Maud", "orm": "Orm", "hab_3": "Liv"}.get(L[o.i].qui, "celui qui attend" if L[o.i].qui != "hab_1" else "celle qui attend")); o.ctx = N.ctx(o.p, 4.0, "Parler", "main", func() -> void: N.ctxs.erase(o.ctx); _fin(o.i))
func _a_banc(o: Dictionary) -> void:
	var bp: Vector3 = (o.banc as Node3D).global_position; cible_ = {"p": bp, "n": "Le banc"}; o.ctx = N.ctx(bp, 3.4, "La prendre", "main", func() -> void:
		N.ctxs.erase(o.ctx); N.foule.ote(o.dort); var c := MeshInstance3D.new(); c.mesh = load("res://assets/chars/foule_2.res"); c.material_override = _fige_mat("2", "allonge"); N.add_child(c); var n := Node3D.new(); N.add_child(n); c.reparent(n, false); c.rotation.y = PI * .5; c.position = Vector3(.0, -.15, 0); N.D_.prend(n); N.D_.lent = true; N.D_.sans_pouvoir = true; o.portee = n; G.musique("mus_adieu", 2.0); var f: Vector3 = N.v.foyers[0].p; cible_ = {"p": f, "n": "Le Cœur"}
		o.ctx = N.ctx(f, 10.5, "La poser", "main", func() -> void: N.ctxs.erase(o.ctx); var m := N.D_.depose(); var q := N.sol(N.D_.global_position - N.D_.global_basis.z * 1.6 + Vector3(0, 2, 0), 5); m.global_position = q + Vector3(0, .12, 0); m.rotation = Vector3(0, N.D_.rotation.y, 0); N.D_.lent = false; N.D_.sans_pouvoir = false; _fin(0, N.libre_pres(q + Vector3(2.0, 0, 1.2), .7))))
static func _fige_mat(k: String, clip: String) -> ShaderMaterial: var m := Foule.mat(k); var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/chars/foule.json")); m.set_shader_parameter("fixe", float(J[k].clips[clip][0])); return m
func _chercher(o: Dictionary, P: Array, f: Callable, nom: String, mot: String, son: String) -> void:
	# plusieurs choses à trouver, dans n'importe quel ordre
	var e := {"n": 0}; suite = {"P": P.duplicate(), "nom": nom}
	for p in P:
		var n: Node3D = f.call(p); var c := {}; c.c = N.ctx(p, 3.4, mot, "main", func() -> void:
			N.ctxs.erase(c.c); suite.P.erase(p); e.n += 1; G.son(son if G.a_son(son) else "ui_valide", p, 2); Fx.etincelles(N, p + Vector3(0, .6, 0), 14, Color(1, .75, .4), 4); if n and n.has_meta("prend"): n.queue_free()
			elif n and n.has_method("get_meta") and n.has_meta("allume"): (n.get_meta("allume") as Callable).call()
			G.ui.astuce_("%d / %d" % [e.n, P.size()], 2.0); if e.n == P.size(): suite = {}; _retour(o))
func _a_billes(o: Dictionary) -> void:
	var P := []; for d in [Vector3(16, 0, 9), Vector3(-21, 0, 12), Vector3(4, 0, 27)]: P.append(N.libre_pres(o.p + d, .5))
	_chercher(o, P, func(p: Vector3) -> Node3D: var m := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = .16; s.height = .32; m.mesh = s; var q := StandardMaterial3D.new(); q.albedo_color = Color(.25, .56, .52); q.roughness = .05; q.metallic = .3; q.emission_enabled = true; q.emission = Color(.2, .6, .5); q.emission_energy_multiplier = .8; m.material_override = q; N.add_child(m); m.position = p + Vector3(0, .17, 0); var h := MeshInstance3D.new(); var qd := QuadMesh.new(); qd.size = Vector2.ONE * 1.3; h.mesh = qd; h.material_override = NivVille._halo(); m.add_child(h); m.set_meta("prend", 1); return m, "Une bille", "Ramasser", "bille")
func _lampe(p: Vector3) -> Node3D:
	var n := Ville.module("v_lampe", N, p, randf() * TAU, 1.0); n.set_meta("allume", func() -> void: var h := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * 3.2; h.mesh = q; h.material_override = NivVille._halo(); h.cast_shadow = 0; n.add_child(h); h.position = Vector3(1.5, 3.5, 0); N.omni(Vector3(1.5, 3.5, 0), Color(1, .7, .38), 3.0, 12, n); G.son("foyer_allume" if G.a_son("foyer_allume") else "lueur_absorption", p, -4, 1.4)); return n
func _a_col(o: Dictionary) -> void: _chercher(o, [N.libre_pres(Mats.v(N.P.col), 1.0)], _lampe, "La lampe du col", "Allumer", "lanterne_prise")
func _a_lampes(o: Dictionary) -> void:
	var P := []; for d in [Vector3(30, 0, 14), Vector3(-34, 0, 10), Vector3(24, 0, -44), Vector3(-46, 0, -38)]: P.append(N.libre_pres(o.p + d, 1.0))
	_chercher(o, P, _lampe, "Une lampe", "Rallumer", "lanterne_prise")
func _a_noms(o: Dictionary) -> void:
	var P := []; for d in [Vector3(-30, 0, 22), Vector3(34, 0, 30), Vector3(-62, 0, -26), Vector3(86, 0, -30)]: P.append(N.libre_pres(o.p + d, 1.0))
	_chercher(o, P, func(p: Vector3) -> Node3D: var n := Ville.module("v_bois", N, p, randf() * TAU, 1.0); return n, "Une poutre", "Toucher le nom", "souvenir")
func _a_marteau(o: Dictionary) -> void:
	var e := Mats.v(N.P.epaves[0]); var p := N.libre_pres(e, .8); _chercher(o, [p], func(q: Vector3) -> Node3D: var m: Node3D = (load("res://assets/chars/marteau.glb") as PackedScene).instantiate(); Mats.applique(m); N.add_child(m); m.position = q + Vector3(0, .2, 0); m.rotation = Vector3(PI / 2, .6, 0); mm_gel(N.foule.cree(1, q + Vector3(1.0, .05, .3), 1.0, "allonge")); m.set_meta("prend", 1); return m, "L'épave", "Prendre le marteau", "lancer")
func mm_gel(g: Dictionary) -> void: N.foule.teinte(g, Color(.55, .72, .86))
func _a_cache(o: Dictionary) -> void:
	# elle rit. on suit le rire.
	var h: Humain = o.h; await G.ui.fondu(1, .5); if not N.vivant: return
	var p := N.libre_pres(o.p + Vector3(randf_range(-34, -20), 0, randf_range(22, 40)), .7); h.global_position = p; h.joue("Crouch_Idle_Loop", 0); G.ui.fondu(0, .5); o.p = p; var e := {"v": false}; o.ctx = N.ctx(p, 3.2, "Trouvée", "main", func() -> void: N.ctxs.erase(o.ctx); e.v = true; h.joue("Idle_Loop", .3); _fin(6))
	while not e.v and N.vivant: G.son("enfants_rire" if G.a_son("enfants_rire") else "bille", p + Vector3(0, 1, 0), 8); await N.attend(3.2)
func _a_cloche(o: Dictionary) -> void:
	var c := Mats.v(N.P.lac); cible_ = {"p": c, "n": "Le lac"}; o.lac = c
func cratere(p: Vector3, r: float) -> void:
	if en_cours == 7 and pnj[7] and pnj[7].has("lac") and r > 3.8:
		var c: Vector3 = pnj[7].lac; if Vector2(p.x - c.x, p.z - c.z).length() < 26:
			pnj[7].erase("lac"); G.son("glace_casse" if G.a_son("glace_casse") else "verre_casse", p, 6, .6); Fx.eclats(N, p, 30, "marbre", 10, .4); G.tremble(1.0, 250); await N.attend(1.4); G.son("cloche_moyenne", p, 8, .8); await N.attend(2.0); G.son("cloche_moyenne", p, 8, .8); await N.attend(1.6); if N.vivant: _retour(pnj[7])
# ------------------------------------------------ courses de chute
func _trace(i: int) -> Array:
	var o := []; var B := func(k: int, h: float) -> Vector3: return Mats.v(N.P.beffrois[k].p) + Vector3(0, h, 0)
	match i:
		0: for k in 11: var a := .4 + k * .42; o.append(Vector3(cos(a) * 150, 0, sin(a) * 150))
		1: for k in 9: var f := k / 8.0; o.append((B.call(5, 58) as Vector3).lerp(Mats.v(N.P.quais[1]) + Vector3(-6, 8, 0), f) + Vector3(sin(f * 7) * 26, sin(f * PI) * 24, 0))
		2: for k in 12: var a := 3.4 + k * .56; var r := 34.0 + k * 9.0; o.append(Vector3(cos(a) * r, 0, sin(a) * r))
		3: for k in 10: var f := k / 9.0; o.append((B.call(4, 56) as Vector3).lerp(B.call(3, 52), f) + Vector3(-sin(f * PI) * 40, 0, 0))
		4: for k in 16: var a := 1.2 + k * .36; o.append(Vector3(cos(a) * 262, 0, sin(a) * 262))
	for k in o.size():
		var p: Vector3 = o[k]; var h := N.v.h(p.x, p.z); if p.y == 0: p.y = h + 47 + 9 * sin(k * 1.9)
		p.y = maxf(p.y, h + 9); o[k] = p
	return o
func _piste(i: int) -> void:
	var T := _trace(i); var de: Vector3 = (T[0] - T[1]) * Vector3(1, 0, 1); de = T[0] + de.normalized() * 15.0; var d := N.libre_pres(Vector3(de.x, 0, de.z), 1.6); var lg := 0.0; for k in T.size() - 1: lg += T[k].distance_to(T[k + 1])
	_pistes.append({"T": T, "d": d, "t": lg / 19.0 + 9.0}); N.ctx(d, 3.4, "Courir : " + COURSES[i], "pas", func() -> void: _course(i)); var n := _anneau(d + Vector3(0, .25, 0), Vector3.UP, 1.6); _portee(n, 120.0)
func _anneau(p: Vector3, axe: Vector3, r: float) -> Node3D:
	# l'anneau brisé, posé dans le ciel
	if _an_mesh == null:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 40; var q := func(a: float, b: float) -> Vector3: return Vector3(sin(a) * (1.0 + .035 * cos(b)), cos(a) * (1.0 + .035 * cos(b)), .035 * sin(b))
		for k in n:
			var a0 := .45 + k * (TAU - .9) / n; var a1 := .45 + (k + 1) * (TAU - .9) / n
			for f in 6:
				var b0 := f * TAU / 6; var b1 := (f + 1) * TAU / 6
				for v in [q.call(a0, b0), q.call(a1, b1), q.call(a1, b0), q.call(a0, b0), q.call(a0, b1), q.call(a1, b1)]: st.add_vertex(v)
		st.generate_normals(); _an_mesh = st.commit(); _an_mat = StandardMaterial3D.new(); _an_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _an_mat.albedo_color = Color(1.7, 1.2, .62); _an_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var m := MeshInstance3D.new(); m.mesh = _an_mesh; m.material_override = _an_mat; m.cast_shadow = 0; N.add_child(m); m.global_position = p; m.look_at(p + axe, Vector3.UP if absf(axe.normalized().y) < .95 else Vector3.RIGHT); m.scale = Vector3.ONE * r; return m
func _course(i: int) -> void:
	if N.his.occupe or course_en or en_cours >= 0: G.ui.astuce_("Finis d'abord ce que tu as commencé.", 3.0); return
	course_en = true; var pi: Dictionary = _pistes[i]; var T: Array = pi.T; var A := []; for k in T.size(): var ax: Vector3 = (T[mini(k + 1, T.size() - 1)] - T[maxi(k - 1, 0)]).normalized(); var a := _anneau(T[k], ax, 6.5); a.visible = k < 3; A.append(a)
	N.sans_marque_tmp(); G.musique("mus_chute" if G.a_son("mus_chute") else "mus_cosmos_combat", .5); G.ui.lieu(COURSES[i]); var t := 0.0; var k := 0; var D := N.D_; D.elan = 1.0; var pp := D.centre()
	while k < T.size() and N.vivant and D.etat != "mort":
		await get_tree().physics_frame; if not N.vivant: return
		var c := D.centre(); t += get_physics_process_delta_time(); G.ui.objectif = "%s   %d / %d   %.1f s" % [COURSES[i], k, T.size(), pi.t - t]; G.ui._obj_t = .5; cible_ = {"p": T[k], "n": ""}
		if Geometry3D.get_closest_point_to_segment(T[k], pp, c).distance_to(T[k]) < 7.6: A[k].visible = false; Fx.etincelles(N, T[k], 22, Color(1, .8, .45), 11); G.son("souvenir", null, -6, 1.0 + k * .05, 0); D.elan = minf(1.0, D.elan + .35); k += 1; if k + 2 < T.size(): A[k + 2].visible = true
		pp = c; if t > pi.t: break
	for a in A: a.queue_free()
	if not N.vivant: return
	course_en = false; cible_ = {}; G.ui.objectif_(N.titre_q); N._musique()
	if k >= T.size():
		var av := float(G.sv.courses.get(str(i), 0.0)); G.sv.courses[str(i)] = t if av == 0.0 else minf(av, t); G.ui.lieu("%.1f secondes" % t); G.son("cloche_moyenne", null, 0); N.braises(5 if av == 0.0 else 1); N.regard(2); G.sauve()
	else: G.ui.astuce_("Trop tard. L'anneau t'attend au départ.", 3.0)
# ------------------------------------------------ boucle, repères
func _physics_process(dt: float) -> void:
	_an -= dt; if _an > 0 or N == null or N.D_ == null: return
	_an = .08; var p := N.D_.centre()
	for i in _lant.size():
		var n: Node3D = _lant[i]; if n == null: continue
		if n.global_position.distance_squared_to(p) < 9.0:
			_lant[i] = null; Fx.etincelles(N, n.global_position, 20, Color(1, .72, .36), 5); n.queue_free(); G.sv.lant.append(i); G.son("lanterne_prise" if G.a_son("lanterne_prise") else "souvenir", null, 0); N.braises(1); var r := N.P.lanternes.size() - G.sv.lant.size() as int; G.ui.astuce_("%d lanternes perdues encore dehors" % r if r > 1 else ("Une dernière lanterne" if r == 1 else "Toutes les lanternes sont rentrées"), 2.5)
			if r == 0: G.son("choeur_lanternes", null, 4); N.braises(20); N.regard(15); G.ui.lieu("Toutes les lanternes")
			if i % 3 == 0: G.sauve()
func reperes(R: Array, hp: Vector3) -> void:
	if not cible_.is_empty(): R.append({"p": cible_.p + Vector3(0, 2.4 if not course_en else 0.0, 0), "n": cible_.n, "c": VERT if not course_en else OR, "min": 4.0})
	if not suite.is_empty(): for p in suite.P: if p.distance_to(hp) < 90 or suite.P.size() == 1: R.append({"p": p + Vector3(0, 1.6, 0), "n": suite.nom, "c": VERT, "min": 5.0})
	if N.his.occupe or course_en or en_cours >= 0: return
	for o in pnj: if o != null and o.has("h") and is_instance_valid(o.h) and not o.i in N.ints(G.sv.adieux) and o.p.distance_to(hp) < 85: R.append({"p": o.p + Vector3(0, 2.6, 0), "n": "", "c": VERT, "min": 5.0})
	for q in _pistes: if q.d.distance_to(hp) < 60: R.append({"p": q.d + Vector3(0, 2.2, 0), "n": "Course", "c": OSS, "min": 5.0})
