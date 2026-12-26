class_name Histoire extends Node
# Le fil du Dernier Foyer. Chaque étape repart de son début si on meurt ou si on quitte.
signal jamais
var N: NivVille; var F: Film3; var boss := false; var occupe := false; var tire := false; var _b: Boss3; var tour: Node3D; var _res := -1; var jt := {}
const NOMS := ["Le socle", "Le froid derrière toi", "Un seul bras", "Le dernier arbre", "Le marteau", "Les Hauts", "Le dernier pas", "Le dernier soir"]
func lance() -> void:
	F = N.film; N.D_.mort.connect(_meurt); _tour_prepare(); if int(G.sv.m3) >= 5: N.etoile = 0.0; N.aube(true); N.aube_f = 1.0
	if G.has_meta("film_seul"): return  # essais : un film sans la mission autour
	while true:
		occupe = false; N.sans_marque(); var m := int(G.sv.m3); G.sauve()
		match m:
			0: await _m0()
			1: await _m1()
			2: await _m2()
			3: await _m3()
			4: await _m4()
			5: await _m5()
			6: await _m6()
			_: _apres(); return
		G.sv.m3 = m + 1; G.sauve(); await s(.5)
func _meurt() -> void:
	if boss and _b and is_instance_valid(_b): G.sv["aide_" + _b.qui] = int(G.sv.get("aide_" + _b.qui, 0)) + 1; G.sauve()
# ------------------------------------------------ attentes
func tic() -> void:
	await get_tree().process_frame
	if not N.vivant or N.D_.etat == "mort": await jamais
func s(d: float) -> void:
	var t := 0.0
	while t < d: await tic(); t += get_process_delta_time()
func va_a(p: Vector3, r: float, dy := 999.0) -> void:
	while true:
		var q := N.D_.global_position - p; if Vector2(q.x, q.z).length() < r and absf(q.y) < dy and N._etat == "libre": return
		await tic()
func morts(L: Array) -> void:
	while N.vifs(L) > 0: await tic()
func parle(k: String, plus := .2) -> void: var d := N.dit(k); await s(d + plus)
func touche(p: Vector3, r: float, nom: String, ic := "main") -> void:
	# attend que le joueur vienne poser la main
	var e := {"v": false}; var c := N.ctx(p, r, nom, ic, func() -> void: e.v = true)
	while not e.v: await tic()
	N.ctxs.erase(c)
func place(p: Vector3) -> Vector3: return N.sol(p + Vector3(0, 3, 0), 9)
func rends(p: Vector3, yaw: float) -> void:
	p = place(p); N.D_.global_position = p + Vector3(0, .05, 0); N.D_.rotation.y = yaw; N.D_.cap = yaw; N.D_.reset_physics_interpolation(); N.scene_off(yaw); N.v.suit(p); await s(.15); G.ui.fondu(0, .7); N._musique()
func tiens(duree: float, nom: String, largeur := .30) -> float:
	# tenir : garder l'effort dans la zone ; hors zone, ça glisse
	G.ui.montre = true; G.ui.mode = "chaine"; G.ui.ctx = "main"; G.ui.ctx_nom = nom; tire = false; 
	var a := func() -> void: tire = true
	var b := func() -> void: tire = false
	G.ui.ctx_appui.connect(a); G.ui.ctx_relache.connect(b); var v := .2; var ok := 0.0; var hors := 0.0; var t := 0.0; var sn := 0.0
	while ok < duree:
		await tic(); var d := get_process_delta_time(); t += d; sn -= d; v = clampf(v + (.62 if tire else -.50) * d, 0, 1); var c := .56 + .20 * sin(t * .85) + .07 * sin(t * 2.1); var z0 := clampf(c - largeur / 2, 0, 1 - largeur); var dedans := v > z0 and v < z0 + largeur
		if dedans: ok += d
		elif t > 1.2: hors += d
		jt = {"v": v, "z0": z0, "z1": z0 + largeur}; G.ui.jauge = jt; N.D_.h.set_lueur(1.0 + v * 2.5); G.tremble(.06 + (.0 if dedans else .16), 0)
		if sn <= 0: sn = .8 if dedans else .35; G.son("chaine_tension" if dedans else "roche_craque", null, -8, .8 + v * .4); if not dedans and G.rg.vibration: Input.vibrate_handheld(20)
	G.ui.ctx_appui.disconnect(a); G.ui.ctx_relache.disconnect(b); G.ui.jauge = {}; G.ui.ctx = ""; G.ui.ctx_nom = ""; G.ui.mode = "film"; G.ui.montre = false; N.D_.h.set_lueur(1.0); return hors
func scene() -> void: N.scene_on(); G.ui.mode = "film"
func finscene(yaw := INF) -> void: N.foule.actif = true; N.scene_off(yaw)
func face(a: Vector3, b: Vector3) -> float: return F.yaw(a, b)
func regarde(p: Vector3) -> void: var D := N.D_; D.rotation.y = face(D.global_position, p); D.cap = D.rotation.y; D.reset_physics_interpolation()
# ------------------------------------------------ 0. le socle
func _m0() -> void:
	occupe = true; await F.g1(); await rends(Vector3(0, 0, 8), PI); G.ui.lieu("Le Dernier Foyer"); await s(1.0)
# ------------------------------------------------ 1. le froid derrière toi
func _m1() -> void:
	occupe = true; N.v.chaleur(0, 1.0, 230.0); N.suivi = 1.0; var bf: Vector3 = Mats.v(N.P.beffrois[0].p); var haut := bf + Vector3(0, 42, 0); await parle("m1_a", .3); N.marque(haut, "Beffroi du Marché", "Monte au sommet du beffroi"); N.dit("m1_b"); await s(2.5)
	G.ui.astuce_("Saute, puis garde le doigt sur Saut : tu tombes là où tu regardes.", 7.0); var t := 0.0; var n := 0
	while true:
		var q := N.D_.global_position - bf; if Vector2(q.x, q.z).length() < 9.5 and q.y > 38 and N.D_.is_on_floor() and N._etat == "libre": break
		await tic(); t += get_process_delta_time()
		if t > 11 and n == 0: n = 1; G.ui.astuce_("Glisse ce doigt pour viser. Vers le haut tu montes, vers le bas tu reprends de l'élan.", 7.0)
		if t > 24 and n == 1: n = 2; G.ui.astuce_("Touche une façade en tombant : tu cours dessus.", 6.0)
		if t > 60 and n == 2: n = 3; G.ui.astuce_("Un escalier fait aussi le tour du beffroi.", 6.0)
	N.suivi = -1.0; await F.fenetres(N.D_.global_position); cote_beffroi(0); var y := face(haut, Vector3.ZERO); N.scene_off(y); G.ui.fondu(0, .7); await s(.6)
	var fo: Vector3 = N.v.foyers[0].p; N.marque(fo + Vector3(0, 3, 0), "Le Cœur", "Rallume le foyer du Cœur"); N.dit("m1_e"); await touche(fo, 9.6, "Donner ta chaleur", "eteindre"); N.sans_marque(); await N.allume(0); await parle("m1_f", .6)
	# Liv, au pied du socle
	var p := place(N.D_.global_position + N.D_.global_basis.z * -5.5 + N.D_.global_basis.x * 1.5); var L := F.liv(p, face(p, N.D_.global_position)); N.marque(p, "Liv", "Va voir l'enfant"); await va_a(p, 4.2); scene(); N.sans_marque(); regarde(p); L.rotation.y = face(p, N.D_.global_position); var te := N.D_.global_position + Vector3(0, 2.6, 0); var u := (p - N.D_.global_position).normalized(); var c := u.cross(Vector3.UP)
	F.plan(te - u * .7 - c * 1.1 + Vector3(0, .2, 0), p + Vector3(0, .9, 0), 42, te - u * .4 - c * .9, p + Vector3(0, .95, 0), 36, 6.0); await parle("m1_g", 1.0); F.plan(p + u * 1.2 + c * .8 + Vector3(0, 1.0, 0), te, 40, p + u * .9 + c * .6 + Vector3(0, 1.0, 0), te, 35, 3.0); await s(2.4); F.marche(L, p + u * 14, 5.0, "Jog_Fwd_Loop"); finscene(); var wl := L.create_tween(); wl.tween_interval(4.6); wl.tween_callback(L.queue_free)
func cote_beffroi(i: int) -> void: N.cote.beffroi(i)
# ------------------------------------------------ 2. un seul bras
func _m2() -> void:
	var qv: Vector3 = Mats.v(N.P.quais[2]); var bout := qv + Vector3(18.0, 0, 0); N.marque(qv + Vector3(-8, 0, 0), "Le Port", "Rejoins le Port des Chaînes"); await s(1.0); N.dit("m2_a"); var A: Array = [N.figurants[1], N.figurants[2]]; var base := []; var yb := place(bout + Vector3(0, 1, 0)).y
	for i in 2: var d: Node3D = A[i]; N.figurants.erase(d); d.global_position = Vector3(bout.x + 23.0, yb - 4.4, bout.z + [-17.0, 17.0][i]); d.rotation = Vector3(0, PI * .5 + [-.16, .16][i], 0); base.append(d.global_position)
	var ch := []; for i in 2: ch.append(_chaine(bout + Vector3(-2.0, .9, [-4.2, 4.2][i]), base[i] + Vector3(-13, 5.0, 0)))
	await va_a(qv, 34.0); occupe = true; var ga := N.foule; var gens := []
	for i in 7: var p := place(qv + Vector3(randf_range(-9, 8), 0, randf_range(-4, 4))); gens.append(ga.acteur([0, 1, 0, 1, 3, 2, 0][i], p, randf() * TAU, "peur"))
	N.dit("u_attaque"); var L := N.ombres(qv + Vector3(-8, 0, 0), ["ombre", "ombre", "ombre", "ronce"], 6.0); N.marque(qv + Vector3(-8, 0, 0), "Le quai", "Repousse le Froid"); await morts(L); await s(.8)
	# les deux navires
	N.marque(bout, "Le bout du quai", "Les chaînes cèdent. Cours au bout du quai"); N.dit("m2_b"); G.son("chaine_fissure", bout, 4); await va_a(bout, 5.0); scene(); N.sans_marque(); var D := N.D_; D.global_position = place(bout); regarde(bout + Vector3(10, 0, 0)); D.h.joue("Push_Loop", .3, .2)
	F.plan(bout + Vector3(-7, 5.2, 0), bout + Vector3(16, 1.5, 0), 62, bout + Vector3(-5.4, 4.6, 0), bout + Vector3(16, 1.5, 0), 58, 9.0); G.tremble(.5, 120); G.son("chaine_fissure", null, 4); for i in 2: _penche(A[i], base[i], .16, 5.0)
	await parle("m2_c", .3); _res = -1; G.ui.choix_fin("Le navire des jardiniers", "Le navire des forgerons", func(i: int) -> void: _res = i); var t := 0.0
	while _res < 0:
		await tic(); t += get_process_delta_time(); if t > 14.0: G.ui.ferme(); _res = 0
		if int(t * 3) != int((t - get_process_delta_time()) * 3): G.son("chaine_tension", null, -6 + minf(t * .5, 8), .8 + t * .03)
	var g := _res; G.sv.tenu = ["jardiniers", "forgerons"][g]; G.sauve(); var tenu: Node3D = A[g]; var perdu: Node3D = A[1 - g]; ch[1 - g].queue_free(); G.son("chaine_rupture", null, 4); G.tremble(.8, 200); regarde(tenu.global_position); D.bras_libres = true; var m0: Vector3 = ch[g].global_position; D.h.ik.bras["r"] = {"cible": D.global_position + (m0 - D.global_position).normalized() * 1.0 + Vector3(0, 1.5, 0), "w": 1.0}; D.h.ik.bras["l"] = {"cible": D.global_position + (m0 - D.global_position).normalized() * 1.1 + Vector3(0, 1.4, 0), "w": 1.0}; D.h.joue("Push_Loop", .2, .25)
	var sg := -1.0 if g == 0 else 1.0; F.plan(bout + Vector3(-5.5, 3.6, -sg * 4.0), tenu.global_position + Vector3(-6, 4, 0), 56, bout + Vector3(-4.2, 3.2, -sg * 3.0), tenu.global_position + Vector3(-8, 4, 0), 50, 9.0); _penche(perdu, base[1 - g], .55, 9.0); G.ui.astuce_("Garde l'effort dans la partie dorée.", 4.0); await tiens(6.5, "Tenir la chaîne"); D.h.ik.bras.clear(); D.bras_libres = false; G.son("chaine_tension", null, 3); _penche(tenu, base[g], 0.0, 1.6)
	await F.g2(perdu, D.global_position); perdu.queue_free(); tenu.rotation.x = 0; tenu.set_meta("y", base[g].y); N.figurants.append(tenu); await rends(bout + Vector3(-9, 0, 0), PI * .5)
	var fo: Vector3 = N.v.foyers[1].p; N.marque(fo + Vector3(0, 3, 0), "Le Port", "Rallume le foyer du Port"); N.dit("m2_d"); await touche(fo, 9.6, "Donner ta chaleur", "eteindre"); N.sans_marque(); await N.allume(1); N.regard(4)
func _penche(d: Node3D, b: Vector3, k: float, t: float) -> void:
	var k0: float = d.get_meta("k", 0.0); d.set_meta("k", k); d.create_tween().tween_method(func(x: float) -> void: if is_instance_valid(d): d.rotation.x = -x * .8; d.global_position = b + Vector3(x * 9.0, -x * 9.0 + sin(Time.get_ticks_msec() * .003) * .12, 0), k0, k, t).set_trans(Tween.TRANS_SINE)
func _chaine(a: Vector3, b: Vector3) -> Node3D:
	var n := MultiMeshInstance3D.new(); n.multimesh = MultiMesh.new(); n.multimesh.transform_format = MultiMesh.TRANSFORM_3D; var t := TorusMesh.new(); t.inner_radius = .20; t.outer_radius = .38; t.rings = 14; t.ring_segments = 8; n.multimesh.mesh = t; var k := int(a.distance_to(b) / .72); n.multimesh.instance_count = k; n.material_override = Mats.m("or"); N.add_child(n); n.global_position = a; var d := (b - a).normalized(); var z := d.cross(Vector3.UP).normalized(); var y := d.cross(z)
	for i in k: var f := (i + .5) / k; var B := Basis(z, y, d * 1.25) if i % 2 == 0 else Basis(y, -z, d * 1.25); n.multimesh.set_instance_transform(i, Transform3D(B, (b - a) * f - Vector3(0, sin(f * PI) * 1.2, 0)))
	return n
# ------------------------------------------------ 3. le dernier arbre
func _m3() -> void:
	var se: Vector3 = Mats.v(N.P.serre); var u: Vector3 = (N.v.foyers[2].p - se); u.y = 0; u = u.normalized(); var pm := N.libre_pres(se + u * 19.0, 1.0); N.marque(pm, "Maud", "Rejoins les Toits de Verre"); var ma := F.perso("maud", pm, face(pm, pm + u), 1.0, "Idle_FoldArms_Loop"); await va_a(pm, 7.0); occupe = true; scene(); N.sans_marque(); var D := N.D_; var q := place(pm + u * 3.6); D.global_position = q; regarde(pm); ma.rotation.y = face(pm, q); var c := u.cross(Vector3.UP); var tm := pm + Vector3(0, 1.6, 0)
	F.plan(q + u * 1.2 - c * 1.5 + Vector3(0, 2.7, 0), tm, 44, q + u * .7 - c * 1.2 + Vector3(0, 2.5, 0), tm, 36, 8.0); await parle("m3_a", .5); F.plan(tm + u * 1.8 + c * .9 + Vector3(0, .1, 0), tm, 36, tm + u * 1.4 + c * .6 + Vector3(0, .1, 0), tm, 30, 7.0); await parle("m3_b", .4); await parle("m3_c", 1.0)
	F.plan(q - u * 1.6 + c * 1.0 + Vector3(0, 2.8, 0), q + Vector3(0, 2.7, 0), 36, q - u * 1.4 + c * .8 + Vector3(0, 2.8, 0), q + Vector3(0, 2.8, 0), 32, 4.5); await parle("m3_d", .2); finscene(face(q, q + u)); N.dit("m3_e"); ma.joue("Idle_Loop", .3)
	var ce := place(pm + u * 11.0); N.marque(ce, "La serre", "Tiens la porte de la serre"); boss = true; G.musique("mus_givre" if G.a_son("mus_givre") else "mus_combat", 1.0); await morts(N.ombres(ce, ["ombre", "ombre", "ombre", "ronce"], 10.0)); await s(1.6); await morts(N.ombres(ce, ["ombre", "ombre", "bloc", "ombre", "ronce"], 11.0)); await s(1.4)
	# le colosse
	scene(); N.sans_marque(); var pc := N.libre_pres(ce + u * 8.0, 2.4); regarde(pc); G.tremble(.8, 200); G.son("colosse_g_cri" if G.a_son("colosse_g_cri") else "faille", null, 4); var b := Boss3.cree("colosse", pc, N); b.centre = ce; b.R = 26.0; b.rotation.y = face(pc, D.global_position); b.reset_physics_interpolation(); _b = b; b.fige("Idle_Rail_Call"); Fx.fumee(N, pc + Vector3(0, 1, 0), 26, 3.4, Color(.75, .84, .92), 2.0, 7, 2, .3, .1, .6)
	F.plan(pc - u * 7.5 + c * 3 + Vector3(0, 1.4, 0), pc + Vector3(0, 3.6, 0), 52, pc - u * 6.0 + c * 2 + Vector3(0, 1.8, 0), pc + Vector3(0, 4.6, 0), 46, 3.2); await s(3.0); finscene(face(D.global_position, pc)); G.ui.boss = b; G.ui.boss_nom = "Le Froid"; var e := {"v": false}; b.vaincu.connect(func() -> void: e.v = true); b.commence()
	while not e.v: await tic()
	await _brise_colosse(b); boss = false
	# une feuille
	scene(); D.global_position = q; regarde(pm); ma.global_position = place(pm + u * 1.6); ma.rotation.y = face(pm, q); var mm := ma.global_position + Vector3(0, 1.55, 0); F.plan(q + u * .9 - c * 1.3 + Vector3(0, 2.6, 0), mm, 42, q + u * .5 - c * 1.1 + Vector3(0, 2.4, 0), mm, 34, 9.0); G.ui.fondu(0, .6); G.musique("mus_adieu", 1.0); ma.joue("Interact", .4, .5); await parle("m3_f", 1.6); G.ui.fondu(1, .5); await s(.6); ma.queue_free(); await rends(q, face(q, q + u))
	var fo: Vector3 = N.v.foyers[2].p; N.marque(fo + Vector3(0, 3, 0), "Les Toits de Verre", "Rallume le foyer des serres"); await touche(fo, 9.6, "Donner ta chaleur", "eteindre"); N.sans_marque(); await N.allume(2)
func _brise_colosse(b: Boss3) -> void:
	G.ui.boss = null; G.arret(.12); G.ralenti = .35; b.h.joue("Idle_Shield_Break", .1, .5, true); G.son("glace_casse" if G.a_son("glace_casse") else "verre_casse", null, 6, .6); G.tremble(1.0, 300); await s(.5); G.ralenti = 1.0; for i in 4: var p := b.global_position + Vector3(0, 1.2 + i * 1.2, 0); Fx.eclats(N, p, 22, "marbre", 11, .34); Fx.fumee(N, p, 12, 3.0, Color(.78, .86, .93), 1.8, 7, 1.2, .3, .1, .6)
	b.visible = false; G.son("colosse_g_mort" if G.a_son("colosse_g_mort") else "eboulement", null, 4); G.ui.eclair(Color(.9, .95, 1, .6), .5); N.braises(6); await s(1.8); b.queue_free(); G.ui.fondu(1, .6); await s(.7)
# ------------------------------------------------ 4. le marteau
func _tour_prepare() -> void:
	var p: Vector3 = Mats.v(N.P.tour); if int(G.sv.m3) <= 4: tour = Ville.module("v_tour_penchee", N, p, 2.2, 1.0)
	else: _ruine(p)
func _ruine(p: Vector3) -> void:
	var R := RandomNumberGenerator.new(); R.seed = 4; for i in 15: var q := p + Vector3(R.randf_range(-7, 7), 0, R.randf_range(-7, 7)); q = place(q); Ville.module(["v_roc_1", "v_roc_2"][i % 2], N, q - Vector3(0, .3, 0), R.randf() * TAU, R.randf_range(.5, 1.1))
func _m4() -> void:
	var tp: Vector3 = Mats.v(N.P.tour); var fo: Vector3 = N.v.foyers[3].p; var u := fo - tp; u.y = 0; u = u.normalized(); var c := u.cross(Vector3.UP); var pied := place(tp + u * 11.0); N.marque(pied, "La Forge", "Rejoins la Forge"); await va_a(pied, 46.0); occupe = true; N.dit("m4_a"); G.son("tour_craque" if G.a_son("tour_craque") else "eboulement", tp, 6); G.tremble(.5, 100); N.marque(pied, "La tour de coulée", "La tour penche. Cours la tenir"); var orm := F.perso("orm", N.libre_pres(pied + c * 7.0, .8), 0, 1.02); orm.rotation.y = face(orm.global_position, tp); await va_a(pied, 9.0, 8.0)
	scene(); N.sans_marque(); var D := N.D_; var q := place(tp + u * 8.6); D.global_position = q; regarde(tp); D.h.joue("Push_Loop", .3, .25); D.bras_libres = true; for k in ["l", "r"]: D.h.ik.bras[k] = {"cible": q - u * 1.05 + c * (.5 if k == "l" else -.5) + Vector3(0, 2.3, 0), "w": 1.0}
	var ax := c; var incl := {"v": 0.0, "but": .05}; var tf := tour.global_transform; var piv := tp; var pose_ := func(a: float) -> void: if is_instance_valid(tour): tour.global_transform = Transform3D(Basis(ax, a) * tf.basis, piv + Basis(ax, a) * (tf.origin - piv))
	create_tween().tween_method(pose_, 0.0, .07, 1.2).set_trans(Tween.TRANS_BOUNCE); F.plan(q + u * 7.5 + c * 5.0 + Vector3(0, 2.4, 0), tp + Vector3(0, 9, 0), 62, q + u * 6.0 + c * 4.0 + Vector3(0, 2.0, 0), tp + Vector3(0, 7, 0), 58, 12.0); G.son("eboulement", null, 3); Fx.fumee(N, tp + Vector3(0, 2, 0), 20, 2.6, N.c_poussiere, 1.8, 5, 4, .1, 0, .5); await s(1.2); N.dit("m4_b")
	var sort := {"n": 0, "on": true}; _sortie(tp - u * 2.0 + c * 7.6, tp + u * 26 + c * 22, sort); G.ui.astuce_("Garde l'effort dans la partie dorée.", 4.0); var hors := await tiens(9.5, "Tenir la tour", .27); sort.on = false; D.h.ik.bras.clear(); D.bras_libres = false; G.sv.tour = hors < 4.0; N.regard(6 if hors < 4.0 else 3)
	D.h.joue("Roll", .1, 1.0, true); G.son("tour_tombe" if G.a_son("tour_tombe") else "eboulement", null, 6, .8); var dl := place(q + c * 13.0 + u * 5.0); F.va(func(p: Vector3) -> void: D.global_position = p, D.global_position, dl, .7); F.plan(q + u * 17 + c * 14 + Vector3(0, 3, 0), tp + Vector3(0, 12, 0), 60, q + u * 19 + c * 16 + Vector3(0, 3, 0), tp + Vector3(0, 6, 0), 60, 3.4); create_tween().tween_method(pose_, .07, 1.35, 1.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); await s(1.6)
	G.tremble(1.3, 500); for i in 7: var p := tp + u * (4 + i * 4.0) + Vector3(0, 1.5, 0); Fx.fumee(N, p, 18, 4.2, N.c_poussiere, 3.2, 8, 3, .1, 0, .6); Fx.eclats(N, p, 16, "falaise", 11, .4)
	tour.queue_free(); tour = null; _ruine(tp); await s(2.2); orm.queue_free()
	# Halvar sort de la poussière
	var ce := place(Vector3(-324, 14, 52)); var a := place(ce + u * 5); D.global_position = a; var hb := place(ce - u * 6); var b := Boss3.cree("halvar", hb, N, 560.0); _b = b; b.centre = ce; b.R = 23.0; b.arret_a = .42; b.rotation.y = face(hb, a); b.reset_physics_interpolation(); regarde(hb); D.h.joue("Idle_Loop", .2); b.fige("Walk_Formal_Loop"); G.musique("mus_halvar" if G.a_son("mus_halvar") else "mus_boss", 1.5); Fx.fumee(N, hb, 22, 3.6, N.c_poussiere, 3.0, 4, 3, .1, 0, .5)
	var th := hb + Vector3(0, 2.6, 0); F.plan(hb + u * 6 + c * 1.6 + Vector3(0, 1.2, 0), th, 44, hb + u * 4.4 + c * 1.1 + Vector3(0, 1.6, 0), th, 36, 6.0); await s(1.2); b.fige("Sword_Idle"); await parle("m4_c", .5); F.plan(th + u * 2.0 - c * 1.0, th, 36, th + u * 1.6 - c * .8, th, 31, 5.5); await parle("m4_d", .5); await _duel(b, "Halvar, fils du Sonneur", a, hb)
	b.queue_free(); await F.g3(ce); await rends(a, face(a, fo)); boss = false
	N.marque(fo + Vector3(0, 3, 0), "La Forge", "Rallume le foyer de la Forge"); await touche(fo, 9.6, "Donner ta chaleur", "eteindre"); N.sans_marque(); await N.allume(3); await s(1.6)
	var bf: Vector3 = Mats.v(N.P.beffrois[4].p); N.marque(bf + Vector3(0, 42, 0), "L'Aube", "L'Aube t'attend en haut du beffroi des Cendres")
	while true:
		var w := N.D_.global_position - bf; if Vector2(w.x, w.z).length() < 9.5 and w.y > 38 and N.D_.is_on_floor() and N._etat == "libre": break
		await tic()
	N.sans_marque(); var pp := N.D_.global_position; await F.g4(pp); cote_beffroi(4); N.scene_off(face(pp, Vector3.ZERO)); N._musique(); G.ui.fondu(0, 1.0)
func _sortie(de: Vector3, vers: Vector3, e: Dictionary) -> void:
	# vingt personnes, une par une
	while e.on and e.n < 20 and N.vivant:
		var g := N.foule.acteur([0, 1, 0, 1, 2, 3][e.n % 6], place(de), 0, "court"); N.foule.va(g, vers + Vector3(randf_range(-5, 5), 0, randf_range(-5, 5)), true, "calme"); e.n += 1; await get_tree().create_timer(.48, false).timeout
func _duel(b: Boss3, nom: String, a: Vector3, hb: Vector3) -> void:
	finscene(face(a, hb)); boss = true; G.ui.boss = b; G.ui.boss_nom = nom; var e := {"v": false}; b.vaincu.connect(func() -> void: e.v = true); b.commence()
	while not e.v: await tic()
	b.fige("Idle_Shield_Break"); G.ui.boss = null; G.arret(.12); G.ralenti = .4; for m in N.get_children(): if m is Boss3.Marteau: m.queue_free()
	for g in N.gardes.duplicate(): if is_instance_valid(g): g.queue_free()
	N.gardes.clear(); N.scene_on(); await s(.6); G.ralenti = 1.0; await G.ui.fondu(1, .4); await tic()
# ------------------------------------------------ 5. les Hauts
func _m5() -> void:
	var cl: Vector3 = Mats.v(N.P.cloche); var pa: Vector3 = Mats.v(N.P.palais); var fo: Vector3 = N.v.foyers[4].p; var ce := place(cl + Vector3(0, 0, 14)); var e0 := N.libre_pres(ce + Vector3(6, 0, 72), 2.0); var e1 := N.libre_pres(ce + Vector3(-2, 0, 38), 2.0); N.marque(e0, "Les Hauts", "Monte aux Hauts. Halvar t'attend sous la grande cloche"); await va_a(e0, 40.0); occupe = true; N.dit("m5_a"); var L := N.gardes_or(e0, ["bouclier", "lance", "lanceur"], 5.0); N.marque(e0, "La garde", "Passe la garde d'Halvar"); await morts(L); N.marque(e1, "La garde", "Passe la garde d'Halvar"); await va_a(e1, 30.0); await morts(N.gardes_or(e1, ["colosse", "lance", "lanceur", "bouclier"], 6.0)); D_soin(.5)
	N.marque(ce, "Halvar", "Rejoins Halvar sous la cloche"); await va_a(ce, 13.0, 12.0); scene(); N.sans_marque(); var D := N.D_; var a := place(ce + Vector3(0, 0, 8)); D.global_position = a; var hb := place(ce + Vector3(0, 0, -5)); var b := Boss3.cree("halvar", hb, N, 950.0); _b = b; b.centre = ce; b.R = 25.0; b.rotation.y = PI; b.reset_physics_interpolation(); regarde(hb); b.fige("Idle_Loop"); G.musique("mus_halvar" if G.a_son("mus_halvar") else "mus_boss", 1.0); var th := hb + Vector3(0, 2.6, 0)
	F.plan(a + Vector3(2.0, 3.0, 4.2), hb + Vector3(0, 5, 0), 56, a + Vector3(1.4, 2.8, 3.0), hb + Vector3(0, 3, 0), 48, 4.5); await s(3.0); F.plan(th + Vector3(-1.2, -.3, 3.0), th, 38, th + Vector3(-.8, -.1, 2.2), th, 32, 4.0); b.h.joue("Sword_Idle", .6); await parle("m5_b", .4)
	b.phase_.connect(func(n: int) -> void: N.dit("m5_c" if n == 2 else "m5_d")); if n_pal(pa): await _duel(b, "Halvar, fils du Sonneur", a, hb)
	b.queue_free(); boss = false; await F.g5(ce); await rends(place(ce + Vector3(0, 0, 9)), face(ce, fo)); N.marque(fo + Vector3(0, 3, 0), "Les Hauts", "Rallume le dernier foyer"); await touche(fo, 9.6, "Donner ta chaleur", "eteindre"); N.sans_marque(); await N.allume(4); await s(1.5)
func n_pal(_p: Vector3) -> bool: return true
func D_soin(k: float) -> void: N.D_.pv = minf(float(G.sv.pv_max), N.D_.pv + float(G.sv.pv_max) * k)
# ------------------------------------------------ 6. le dernier pas
func _m6() -> void:
	N.marque(Vector3(0, 3, 0), "Le socle", "Rien ne presse. Quand tu seras prêt, retourne au socle"); await va_a(Vector3.ZERO, 58.0, 30.0); occupe = true; await G.ui.fondu(1, .6); scene(); N.sans_marque(); for g in N.foule.gens: N.foule.ote(g)
	N.foule.gens.clear(); N.foule.actif = false; var D := N.D_; var a := place(Vector3(0, 0, 92)); var al := []; var feux := []
	for i in 64:
		var c := -1.0 if i % 2 == 0 else 1.0; var z := 14.0 + (i / 2) * 2.45 + randf_range(-.5, .5); var p := Vector3(c * (4.4 + randf() * 2.8), 0, z); p.y = N.v.h(p.x, p.z); var g := N.foule.acteur([0, 1, 0, 1, 3, 2][randi() % 6], p, PI * .5 * c + randf_range(-.3, .3), "porte" if randf() < .6 else "incline"); al.append(g); if i % 3 == 0: feux.append(N.lanterne_feu(p + Vector3(-c * .42, 1.15, 0)))
	var ma := F.perso("maud", Vector3(3.6, 0, 40), PI * .5, 1.0); var orm := F.perso("orm", Vector3(-3.8, 0, 27), -PI * .5, 1.02, "Idle_FoldArms_Loop"); G.musique("mus_dernier_pas", 1.5); D.sans_pouvoir = true; D.lent = true; await rends(a, 0.0); G.musique("mus_dernier_pas", 1.0); G.ui.objectif_("Marche jusqu'au socle"); N.marque(Vector3(0, 1, 0), "Le socle", ""); var dits := [[80.0, "m6_a"], [62.0, "m6_b"], [45.0, "m6_c"], [31.0, "m6_d"]]
	while D.global_position.z > 11.5 or absf(D.global_position.x) > 9.0:
		await tic(); if not dits.is_empty() and D.global_position.z < dits[0][0] and not G._voix.playing: N.dit(dits.pop_front()[1])
		D.global_position.x = clampf(D.global_position.x, -3.6, 3.6) if D.global_position.z > 14 else D.global_position.x; if D.global_position.z > 96: D.global_position.z = 96
	await G.ui.fondu(1, .7); for f in feux: f.queue_free()
	ma.queue_free(); orm.queue_free(); N.sans_marque(); D.sans_pouvoir = false; D.lent = false; await F.g6(); G.sv.fini3 = true; N.eteint_feux(false); for i in 5: N.v.chaleur(i, 1.0)
	N.aube(true); N.aube_f = 1.0; D.pierre(N.pierre_()); await rends(Vector3(0, 0, 14), 0.0); G.sv.m3 = 7; G.sauve(); G.ui.lieu("Le dernier soir"); G.ui.astuce_("La ville reste ouverte. Tu peux finir ce que tu as commencé.", 6.0)
func _apres() -> void: occupe = false; N.sans_marque(); G.ui.objectif_("Le dernier soir : la ville est à toi"); N.titre_q = "La ville est à toi"
