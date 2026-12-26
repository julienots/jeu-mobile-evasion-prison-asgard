class_name Film3 extends Node
# Mini-films du chapitre III, joués dans la vraie ville. Un double toucher les passe ; tout arrive quand même à sa place.
signal jamais
var N: NivVille; var _p := {}; var T := 0.0; var saut := false; var en_cours := false; var _objs: Array[Node] = []; var _tw := []; var _lum := []
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
func _process(d: float) -> void:
	if _p.is_empty() or N.cam == null: return
	T += d; _p.t += d; var k0: float = _p.t / _p.d; var k := clampf(k0, 0, 1); k = lerpf(k, smoothstep(0, 1, k), .6)
	if k0 > 1: k += .28 * (1.0 - exp(-(k0 - 1.0) * .4 / .28))  # le plan continue de glisser tant qu'il dure
	var dist: float = (_p.p0 as Vector3).distance_to(_p.l0); var o := Vector3(sin(T * .9), sin(T * 1.23 + 1), sin(T * .7 + 2)) * .0022 * minf(dist, 60); var b := Vector3.ZERO
	if _p.s != null and is_instance_valid(_p.s): b = (_p.s as Node3D).global_position
	N.cam.plan(b + (_p.p0 as Vector3).lerp(_p.p1, k) + o, b + (_p.l0 as Vector3).lerp(_p.l1, k) + o * 1.3, lerpf(_p.f0, _p.f1, k), _p.r)
# ------------------------------------------------ outils
func plan(p0: Vector3, l0: Vector3, f0: float, p1: Vector3, l1: Vector3, f1: float, dur: float, roul := 0.0, suit: Node3D = null) -> void:
	_p = {"p0": p0, "l0": l0, "f0": f0, "p1": p1, "l1": l1, "f1": f1, "d": dur, "t": 0.0, "r": roul, "s": suit}; _process(0)
func s(d: float) -> void:
	var t := 0.0
	while true:
		await get_tree().process_frame
		if not N.vivant: await jamais
		if saut: return
		t += get_process_delta_time()
		if t >= d: return
func dit(k: String) -> float:
	if saut: return 0.0
	return N.dit(k)
func parle(k: String, apres := .25) -> void:
	# dit et attend la fin de la phrase
	var d := dit(k); await s(maxf(d - .4, .1) + apres)
func va(f: Callable, a: Variant, b: Variant, d: float, tr := Tween.TRANS_SINE, ea := Tween.EASE_IN_OUT, lien: Node = null) -> void:
	if saut: f.call(b); return
	var tw := create_tween()
	if lien: tw.bind_node(lien)
	tw.tween_method(f, a, b, d).set_trans(tr).set_ease(ea); _tw.append([tw, f, b])
func son(n: String, p: Variant = null, db := 0.0, ton := 1.0) -> void:
	if not saut: G.son(n, p, db, ton)
func noirci(d := .4) -> void:
	if not saut: G.ui.fondu(1, d)
func clair(d := .6) -> void:
	if not saut: G.ui.fondu(0, d)
func perso(nom: String, p: Vector3, yaw: float, ech := 1.0, anim := "Idle_Loop", au_sol := true) -> Humain:
	var h := Humain.new(nom, ech); N.add_child(h); if au_sol: p.y = N.sol(p + Vector3(0, 1.5, 0), 6).y
	h.global_position = p; h.rotation.y = yaw; h.joue(anim, 0); h.ap.seek(randf() * .6); h.set_p("lisere", .3); _objs.append(h); return h
func liv(p: Vector3, yaw: float, anim := "Idle_Loop", au_sol := true) -> Humain: return perso("hab_3", p, yaw, .64, anim, au_sol)
func garde_obj(o: Node) -> Node: _objs.append(o); return o
func lampe(p: Vector3, l: Vector3, c: Color, e: float, r: float, ang: float) -> SpotLight3D:
	var x := SpotLight3D.new(); x.light_color = c; x.light_energy = e; x.spot_range = r; x.spot_angle = ang; N.add_child(x); x.look_at_from_position(p, l, Vector3.UP if absf((l - p).normalized().y) < .98 else Vector3.FORWARD); _objs.append(x); return x
func lum(p: Vector3, c: Color, e: float, r: float) -> OmniLight3D: var l := N.omni(p, c, e, r); _objs.append(l); return l
func marche(h: Humain, but: Vector3, d: float, anim := "Walk_Loop", apres := "Idle_Loop") -> void:
	but.y = N.sol(but + Vector3(0, 1.5, 0), 6).y; var e := but - h.global_position; h.rotation.y = atan2(-e.x, -e.z); if saut: h.global_position = but; h.joue(apres, 0); return
	h.joue(anim, .2, clampf(e.length() / d / ((1.4 if anim == "Walk_Loop" else 3.5) * h.ech), .5, 1.6)); va(func(q: Vector3) -> void: if is_instance_valid(h): h.global_position = Vector3(q.x, N.v.h(q.x, q.z) if absf(but.y - N.v.h(but.x, but.z)) < .3 else q.y, q.z), h.global_position, but, d, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT, h); var w := h.create_tween(); w.tween_interval(d); w.tween_callback(h.joue.bind(apres, .3))
func debut(vide := true) -> void:
	en_cours = true; saut = false; N.scene_on(); G.ui.mode = "film"; G.ui.passer_ok = true; N.foule.actif = false
	if vide:
		for g in N.foule.gens: N.foule.ote(g)
		N.foule.gens.clear()
	if not G.ui.passe.is_connected(_passe): G.ui.passe.connect(_passe)
func _passe() -> void:
	if not en_cours or saut: return
	saut = true; G._voix.stop(); G.sous_titre.emit("", 0.0); G.ui.noir_net()
	for x in _tw: if x[0].is_valid(): x[0].kill(); (x[1] as Callable).call(x[2])
	_tw.clear()
func termine() -> void:
	# on rend la ville comme on l'a trouvée
	G.ui.noir_net(); G.ui.passer_ok = false; en_cours = false; saut = false; _tw.clear(); G.sous_titre.emit("", 0.0); for o in _objs: if is_instance_valid(o): o.queue_free()
	_objs.clear(); N.foule.ote_acteurs(); N.foule.actif = true; N.nuit_forcee = -1.0; N.D_.visible = true; N.D_.h.ik.w_regard = 0.0; _p = {}
func yaw(a: Vector3, b: Vector3) -> float: var v := b - a; return atan2(-v.x, -v.z)
func ronde(c: Vector3, n: int, r0: float, r1: float, clip: String, seed_ := 3, arc0 := 0.0, arc1 := TAU, vers := true) -> Array:
	var R := RandomNumberGenerator.new(); R.seed = seed_; var o := []; for i in n:
		var a := lerpf(arc0, arc1, (i + R.randf() * .7) / n); var r := R.randf_range(r0, r1); var p := c + Vector3(cos(a), 0, sin(a)) * r; p.y = N.v.h(p.x, p.z); var g := N.foule.acteur([0, 1, 0, 1, 3, 2][R.randi() % 6], p, yaw(p, c) + (0.0 if vers else PI) + R.randf_range(-.3, .3), clip); if not g.is_empty(): o.append(g)
	return o
func assis_socle(k := 0.0) -> void:
	# le rocher sur son socle : assis, tête basse
	var D := N.D_; D.global_position = Vector3(0, 1.52, .15); D.rotation.y = PI; D.cap = PI; D.reset_physics_interpolation(); D._fige_corps = true; D.fige("Sitting_Idle_Loop", 0.0); D.h.transform = Transform3D(); D.h.ap.speed_scale = .12; D.pierre(1.0); D.h.set_pierre(k)
# ------------------------------------------------ g1 : le socle
func g1() -> void:
	debut(); G.ui.noir_net(); var D := N.D_; var v := N.v; G.musique("mus_hiver", 1.2); G.ambiance("amb_vent_ile", -10); assis_socle(0.0); D.couronne.visible = false; v.chaleur(0, 1.0, 118.0); N._cyc = .44; N.nuit_forcee = .15
	var gens := ronde(Vector3.ZERO, 34, 9.8, 15.0, "froid", 5); await s(.6)
	# 1. la dernière étoile, la dernière ville
	plan(Vector3(150, 150, 560), Vector3(0, 60, 0), 46, Vector3(95, 96, 400), Vector3(0, 20, 0), 42, 11.0); clair(2.2); await s(1.4); await parle("g1_a", .5); await parle("g1_b", .4)
	# 2. les gens contre la pierre
	plan(Vector3(17, 2.0, 21), Vector3(0, 2.6, 0), 42, Vector3(11, 1.7, 17.5), Vector3(0, 3.0, 0), 38, 10.0); await s(.4); await parle("g1_c", .3)
	plan(Vector3(-13.6, 2.1, 3.0), Vector3(-9.6, 1.4, 7.0), 36, Vector3(-13.0, 2.0, 5.4), Vector3(-8.2, 1.4, 9.0), 34, 6.0); N.v.chaleur(0, 1.0, 118); await parle("g1_d", .8)
	# 3. la nuit, l'enfant
	noirci(.7); await s(.8); for g in gens: N.foule.renvoie(g)
	N.nuit_forcee = 1.0; N._cyc = .75; var L := liv(Vector3(1.5, 0, 9.6), 0.0, "Walk_Loop"); var li := lum(Vector3(2.6, 3.6, 5.4), Color(1, .66, .36), 2.2, 9.0); var lb := lampe(Vector3(-6, 9, 7), Vector3(0, 2.4, 0), Color(.55, .72, .95), 3.4, 22, 26)
	plan(Vector3(4.6, 1.9, 9.6), Vector3(.8, 1.7, 3.2), 40, Vector3(3.6, 1.8, 8.2), Vector3(.5, 1.9, 2.4), 36, 7.0); clair(.9); marche(L, Vector3(.95, 0, 3.4), 3.2, "Walk_Loop", "Idle_Loop"); await s(3.4)
	L.global_position = contre(.95); L.rotation.y = PI + .25; L.joue("Sitting_Enter", .4); await s(1.0); L.joue("Sitting_Idle_Loop", .4, .6); var lq := L.global_position; lum(lq + Vector3(1.6, 1.8, 1.6), Color(1, .70, .42), 1.5, 5.0); plan(lq + Vector3(2.3, 1.1, 3.2), lq + Vector3(-.2, .75, -.2), 36, lq + Vector3(1.7, .9, 2.5), lq + Vector3(-.15, .75, -.2), 32, 6.5); await s(.7); await parle("g1_e", 1.5)
	# 4. la lueur, la main
	son("coeur", null, 2, .7); var hd := D.h.os_monde("hand_r"); va(func(x: float) -> void: D.h.set_p("lueur", x), .2, 3.2, 3.0); plan(hd + Vector3(-.9, .5, 1.7), hd, 34, hd + Vector3(-.6, .35, 1.2), hd, 28, 3.4); await s(1.5); son("roche_craque", null, 2, .7); Fx.eclats(N, hd, 6, "falaise", 1.6, .05); G.tremble(.15); await s(1.4)
	var te := D.h.os_monde("Head"); plan(te + Vector3(.7, -.1, 2.7), te, 32, te + Vector3(.4, .0, 2.0), te + Vector3(0, .05, 0), 27, 3.0); son("coeur", null, 4, .7); va(func(x: float) -> void: D.h.set_pierre(x), 0.0, .55, 2.6); son("roche_craque", null, 4, .5); G.tremble(.4, 60); Fx.fumee(N, te, 14, 1.4, Color(.5, .47, .42), 1.6, 2, .7, .2, 0, .5); Fx.eclats(N, te, 18, "falaise", 4, .12); await s(2.5)
	# 5. il se lève, ils fuient
	N._cyc = .44; var fu := ronde(Vector3(0, 0, 4), 26, 12.0, 21.0, "peur", 9, .2, PI - .2); L.global_position = Vector3(3.4, N.v.h(3.4, 9.0), 9.0); L.rotation.y = yaw(L.global_position, Vector3.ZERO); L.joue("Idle_Loop", 0); D._fige_corps = false; D.global_position = Vector3(0, N.sol(Vector3(0, 4, 5.4), 5).y, 5.4); D.reset_physics_interpolation(); D.h.joue("LayToIdle" if false else "Sitting_Exit", 0.0, .55); D.couronne.visible = true; va(func(x: float) -> void: D.h.set_pierre(x), .55, .94, 2.4)
	plan(Vector3(7.5, 1.1, 15.5), Vector3(0, 2.4, 5), 46, Vector3(5.6, 1.0, 13.4), Vector3(0, 3.0, 5), 42, 4.2); son("eboulement", null, 2); G.tremble(.7, 180); Fx.fumee(N, Vector3(0, 1.5, 5), 26, 2.8, Color(.55, .52, .47), 2.0, 6, 1.6, .2, 0, .55); Fx.eclats(N, Vector3(0, 2.6, 5), 30, "falaise", 8, .2); son("foule_peur", null, -2)
	for g in fu: N.foule.va(g, g.p * 2.6 + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)), true)
	await s(1.6); D.h.joue("Idle_Loop", .8); G.musique("mus_ville", 2.0); await s(2.0)
	# 6. Halvar
	var ha := perso("halvar", Vector3(9, 0, 24), yaw(Vector3(9, 0, 24), Vector3(0, 0, 5)), 1.18, "Idle_Loop"); var ma := _marteau(ha); var g1_ := perso("garde", Vector3(12, 0, 26), .5, 1.1, "Idle_Loop"); var g2_ := perso("garde", Vector3(6.4, 0, 27), .3, 1.1, "Idle_Loop"); g1_.ap.seek(.5); g2_.ap.seek(1.0); lampe(Vector3(5.5, 4.4, 18.5), Vector3(9, 1.6, 24), Color(1, .82, .62), 7.0, 14, 30); lampe(Vector3(13, 5, 28), Vector3(9, 1.8, 24), Color(.55, .72, .95), 4.0, 12, 30)
	var hp := ha.global_position; plan(hp + Vector3(-1.6, 1.5, -5.2), hp + Vector3(.2, 1.5, 0), 42, hp + Vector3(-1.2, 1.7, -3.6), hp + Vector3(.1, 1.75, 0), 34, 5.2); await s(.5); await parle("g1_f", .3)
	plan(hp + Vector3(1.6, 2.5, 3.4), Vector3(0, 2.6, 5), 40, hp + Vector3(1.2, 2.4, 2.6), Vector3(0, 2.8, 5), 34, 4.6); await parle("g1_g", .9); if ma: pass
	noirci(.5); await s(.6); termine(); D.pierre(0.0); D.couronne.visible = true; N._cyc = .30
func contre(x: float, h := .45) -> Vector3:
	# une place assise, le dos contre la pierre
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 1.9, 9), Vector3(x, 1.9, -2), 1); q.exclude = [N.D_.get_rid()]; var o := N.get_world_3d().direct_space_state.intersect_ray(q); var z: float = o.position.z + h if o else 3.0; return N.sol(Vector3(x, 2.6, z), 4)
func _marteau(h: Humain) -> Node3D:
	var m: Node3D = (load("res://assets/chars/marteau.glb") as PackedScene).instantiate(); Mats.applique(m); m.position = Vector3(0, .10, .02); m.rotation = Vector3(PI / 2, 0, 0); m.scale = Vector3.ONE * .98; h.attache("hand_r").add_child(m); return m
# ------------------------------------------------ les fenêtres s'éteignent (mission 1)
func fenetres(q: Vector3) -> void:
	debut(); N.nuit_forcee = .82; N.v.chaleur(0, 1.0, 230.0); var D := N.D_; D.global_position = q; D.rotation.y = yaw(q, Vector3.ZERO); D.reset_physics_interpolation(); D.h.joue("Idle_Loop", .3); var u := (Vector3(0, q.y, 0) - q).normalized(); var c := u.cross(Vector3.UP); G.ui.noir_net(); G.musique("mus_etoile", 1.5)
	plan(q - u * 4.2 + c * 1.5 + Vector3(0, 2.5, 0), u * 20, 52, q - u * 3.2 + c * 1.2 + Vector3(0, 2.6, 0), Vector3(0, 6, 0), 46, 7.0); clair(.8); await s(1.2); va(func(r: float) -> void: N.v.chaleur(0, 1.0, r), 230.0, 34.0, 8.5, Tween.TRANS_SINE, Tween.EASE_IN); await parle("m1_c", .5)
	var m := q.lerp(Vector3(0, 12, 0), .55); plan(m + Vector3(0, 6, 0), Vector3(0, 4, 0), 50, m + Vector3(0, 12, 0), Vector3(20, 2, -30), 50, 6.0); await s(3.4); va(func(f: float) -> void: N.v.chaleur(0, f, 34.0), 1.0, 0.0, 1.8); son("soleil_eteint", null, -4, .8); await s(1.2)
	var te := q + Vector3(0, 2.9, 0); plan(te + u * 2.7 + c * .5, te, 34, te + u * 2.2 + c * .3, te, 29, 5.5); await parle("m1_d", .8); noirci(.4); await s(.5); termine(); N.v.chaleur(0, 0.0)
# ------------------------------------------------ g2 : ceux de l'autre navire
func g2(perdu: Node3D, q: Vector3) -> void:
	debut(); var D := N.D_; var base := perdu.global_position; G.musique("mus_adieu", 1.0); D.global_position = q; D.rotation.y = yaw(q, base); D.reset_physics_interpolation(); D.h.joue("Idle_Loop", .3); G.ui.noir.color.a = 0.0
	plan(q + Vector3(-5, 3.4, 2.4), base, 50, q + Vector3(-4, 3.2, 1.8), base + Vector3(6, -26, 0), 46, 5.0); son("drakkar_brise", null, 2, .7); son("chaine_rupture", null, 2, .7); G.tremble(.6, 160)
	va(func(k: float) -> void: if is_instance_valid(perdu): perdu.global_position = base + Vector3(10 * k, -95.0 * k * k, 0); perdu.rotation.x = -.8 * k; perdu.rotation.z = .5 * k, 0.0, 1.0, 5.0, Tween.TRANS_LINEAR); await s(1.6); plan(base + Vector3(-6, 14, 4), base + Vector3(4, -30, 0), 48, base + Vector3(-3, 11, 3), base + Vector3(9, -90, 0), 34, 3.8); await s(3.4); if is_instance_valid(perdu): perdu.visible = false
	plan(q + Vector3(3.4, 2.5, -1.4), q + Vector3(0, 2.7, 0), 38, q + Vector3(2.7, 2.6, -1.0), q + Vector3(0, 2.8, 0), 32, 6.5); lampe(q + Vector3(4.6, 4.4, -3.4), q + Vector3(0, 2.5, 0), Color(.62, .76, .92), 3.6, 12, 26); lum(q + Vector3(1.6, 1.2, 2.6), Color(1, .66, .36), 1.3, 6.0); await s(1.0); await parle("g2_a", .7)
	var f := perso("hab_1", q + Vector3(-7.4, 0, 1.2), yaw(q + Vector3(-7.4, 0, 1.2), q), 1.0, "Idle_Loop"); marche(f, q + Vector3(-2.5, 0, .5), 3.0); D.rotation.y = yaw(q, f.global_position); D.reset_physics_interpolation(); plan(q + Vector3(1.6, 2.7, 2.2), q + Vector3(-4, 1.7, .7), 42, q + Vector3(1.0, 2.6, 1.9), q + Vector3(-2.6, 1.6, .5), 34, 7.0); await s(2.6); await parle("g2_b", 1.2)
	D.h.ik.regard = q + Vector3(-1.6, .6, .3); D.h.ik.w_regard = .8; marche(f, q + Vector3(-9, 0, 2.0), 5.0); plan(q + Vector3(-3.0, 1.5, -2.3), q + Vector3(0, 2.5, 0), 40, q + Vector3(-3.6, 1.6, -2.9), q + Vector3(0, 2.5, 0), 42, 6.5); await parle("g2_c", 1.4); noirci(.6); await s(.7); termine()
# ------------------------------------------------ g3 : c'est ma pierre
func g3(c: Vector3) -> void:
	debut(); var D := N.D_; G.musique("mus_adieu", 1.0); var a := N.sol(c + Vector3(-2.4, 2, 0), 5); var b := N.sol(c + Vector3(2.8, 2, 0), 5); D.global_position = a; D.rotation.y = yaw(a, b); D.reset_physics_interpolation(); D.h.joue("Crouch_Idle_Loop", 0.0, .5); var ha := perso("halvar", b, yaw(b, a), 1.42, "Sword_Idle"); _marteau(ha); G.ui.noir_net()
	var L := liv(c + Vector3(-.5, 0, 7.0), 0.0, "Jog_Fwd_Loop"); lum(c + Vector3(0, 4.5, 3), Color(1, .66, .36), 2.6, 13); var mid := (a + b) * .5
	plan(mid + Vector3(-1.2, 1.4, 7.6), mid + Vector3(0, 1.8, 0), 44, mid + Vector3(-.6, 1.5, 6.4), mid + Vector3(.1, 1.7, 0), 40, 4.4); clair(.4); ha.joue("Sword_Attack", .2, .25); marche(L, c + Vector3(.05, 0, .15), 1.7, "Jog_Fwd_Loop"); await s(.5); await parle("g3_a", .3); L.rotation.y = yaw(L.global_position, b); ha.joue("Sword_Idle", .5, .8)
	var lt := L.global_position + Vector3(0, 1.0, 0); plan(lt + Vector3(-1.3, .5, 1.7), ha.global_position + Vector3(0, 2.0, 0), 42, lt + Vector3(-1.1, .45, 1.4), ha.global_position + Vector3(0, 2.1, 0), 37, 4.0); await parle("g3_b", .4)
	plan(lt + Vector3(2.3, .1, .9), lt, 34, lt + Vector3(1.9, .1, .7), lt, 30, 4.0); await parle("g3_c", .8)
	var th := ha.os_monde("Head"); plan(th + Vector3(-1.9, -.4, 1.3), th, 36, th + Vector3(-1.6, -.3, 1.0), th, 31, 7.0); await parle("g3_d", .7)
	L.rotation.y = yaw(L.global_position, a); plan(a + Vector3(-1.5, 2.6, 1.6), lt, 38, a + Vector3(-1.1, 2.3, 1.3), lt, 31, 7.5); await s(.6); await parle("g3_e", 1.4)
	ha.joue("Idle_Loop", .8, .7); plan(mid + Vector3(-4.4, 2.2, 5.8), mid + Vector3(.6, 1.5, 0), 42, mid + Vector3(-5.6, 2.7, 7.4), mid + Vector3(1.5, 1.5, 0), 44, 5.0); await s(1.0); marche(ha, b + Vector3(9, 0, -2), 5.5, "Walk_Formal_Loop"); await s(3.6); noirci(.6); await s(.7); termine()
# ------------------------------------------------ g4 : la dernière étoile
func g4(q: Vector3) -> void:
	debut(); var D := N.D_; G.ui.noir_net(); G.ambiance("amb_vent_ile", -10); G.musique("mus_etoile", 1.0); N._cyc = .455; N.etoile = 1.0; D.global_position = q; D.rotation.y = 1.2; D.reset_physics_interpolation(); D.h.joue("Idle_Loop", 0); var su := Vector3(cos(.455 * TAU), sin(.455 * TAU) * .62 + .10, -.55).normalized(); var fl := Vector3(su.x, 0, su.z).normalized(); var c := fl.cross(Vector3.UP); D.rotation.y = yaw(Vector3.ZERO, fl); D.reset_physics_interpolation()
	var ap := q + c * 1.9 + fl * .2; var A := perso("aube", ap, yaw(Vector3.ZERO, fl), 1.12, "Idle_Loop", false); var la := lum(ap + Vector3(0, 1.4, 0), Color(1, .80, .52), .8, 7.0); var dos := q + c * .9
	plan(dos - fl * 6.0 + Vector3(0, 2.6, 0), dos + fl * 30 + Vector3(0, 6, 0), 46, dos - fl * 4.8 + Vector3(0, 2.5, 0), dos + fl * 30 + Vector3(0, 7, 0), 42, 8.0); clair(1.4); await s(1.2); await parle("g4_a", .7)
	plan(ap + fl * 2.6 + c * 1.0 + Vector3(0, 1.8, 0), ap + Vector3(0, 1.65, 0), 36, ap + fl * 2.1 + c * .7 + Vector3(0, 1.8, 0), ap + Vector3(0, 1.75, 0), 31, 7.5); await parle("g4_b", .8)
	A.rotation.y = yaw(ap, q); await parle("g4_c", .6); D.rotation.y = yaw(q, ap); D.reset_physics_interpolation(); D.h.anneau.visible = false; plan(q - c * 1.5 + fl * 1.4 + Vector3(0, 3.0, 0), ap + Vector3(0, 1.7, 0), 38, q - c * 1.2 + fl * 1.1 + Vector3(0, 2.9, 0), ap + Vector3(0, 1.75, 0), 33, 8.0); await parle("g4_d", .6)
	D.h.anneau.visible = true
	# l'étoile s'éteint
	plan(q - fl * 3 + Vector3(0, 3, 0), q + su * 60, 40, q - fl * 3 + Vector3(0, 3, 0), q + su * 60, 34, 4.5); son("etoile_meurt" if G.a_son("etoile_meurt") else "soleil_eteint", null, 4); va(func(x: float) -> void: N.etoile = x, 1.0, 0.51, 2.6); await s(2.7); N.etoile = 0.0; G.musique("", .4); await s(1.6)
	# elle monte : elle passe la rambarde, puis file droit vers le haut, devant le toit
	var ce := q; for b in N.P.beffrois: if Vector2(b.p[0] - q.x, b.p[2] - q.z).length() < 12: ce = Vector3(b.p[0], q.y, b.p[2])
	var deh := (q - ce).normalized() if ce != q else -fl; var tg := deh.cross(Vector3.UP); if tg.dot(ap - q) < 0: tg = -tg
	var hl := MeshInstance3D.new(); var hq := QuadMesh.new(); hq.size = Vector2.ONE; hl.mesh = hq; hl.material_override = CosFx.mat("couronne"); hl.cast_shadow = 0; hl.position.y = 1.2; A.add_child(hl); hl.scale = Vector3.ONE * .01
	A.joue("Jump_Loop", .8, .4); var haut := Vector3(0, 235, 0); son("aube_brule" if G.a_son("aube_brule") else "lueur_absorption", null, 3); G.musique("mus_etoile", .8); va(func(k: float) -> void: if is_instance_valid(A): A.global_position = ap + deh * 7.0 * smoothstep(0.0, .45, k) + Vector3(0, 13.0 * k * k, 0); la.global_position = A.global_position + Vector3(0, 1.4, 0); hl.scale = Vector3.ONE * (.5 + 13.0 * k); la.light_energy = 2.0 + 14.0 * k; la.omni_range = 7.0 + 22.0 * k; A.set_p("lueur", 1.0 + 6.0 * k), 0.0, 1.0, 4.6)
	plan(q + deh * 9.0 - tg * 8.0 + Vector3(0, -1.0, 0), ap + deh * 2.0 + Vector3(0, 1.8, 0), 46, q + deh * 11.0 - tg * 9.0 + Vector3(0, -2.4, 0), ap + deh * 5.0 + Vector3(0, 10.4, 0), 56, 4.4); await s(4.4); CosFx.eclair(N, ap + deh * 7.0 + Vector3(0, 14, 0), 26, Color(1, .82, .5), .7, 1.6); A.visible = false; la.visible = false; N.aube(true); N.aube_f = 0.0; va(func(x: float) -> void: N.aube_f = x, 0.0, 1.0, 4.0); G.tremble(.4, 200)
	plan(Vector3(150, 60, 190), Vector3(0, 90, 0), 58, Vector3(120, 48, 150), Vector3(0, 110, 0), 56, 6.0); await s(4.6)
	var et: Vector3 = N._aube.position.normalized(); var ho := Vector3(et.x, 0, et.z).normalized(); var gc := Vector3(0, 0, 26)
	var gens := ronde(gc, 22, 2.0, 9.0, "calme", 8, 0, TAU); for g in gens: g.y = randf_range(-.3, .3) + yaw(Vector3.ZERO, ho); N.foule.pose(g)
	plan(gc - ho * 13.5 + Vector3(0, 1.1, 0), gc + Vector3(0, 6.0, 0), 62, gc - ho * 12.0 + Vector3(0, 1.0, 0), gc + Vector3(0, 9.2, 0), 66, 7.5); await parle("g4_e", 1.8); plan(q + fl * 2.8 + c * .4 + Vector3(0, 2.7, 0), q + Vector3(0, 2.9, 0), 34, q + fl * 2.2 + c * .3 + Vector3(0, 2.8, 0), q + Vector3(0, 3.0, 0), 28, 4.0); if haut: await s(3.2)
	noirci(.8); await s(.9); termine(); N.etoile = 0.0; N.aube(true); N.aube_f = 1.0
# ------------------------------------------------ g5 : le marteau rendu
func g5(c: Vector3) -> void:
	debut(); var D := N.D_; G.ui.noir_net(); G.musique("mus_adieu", 1.0); var a := N.sol(c + Vector3(-2.2, 2, 0), 5); var b := N.sol(c + Vector3(1.9, 2, 0), 5); D.global_position = a; D.rotation.y = yaw(a, b); D.reset_physics_interpolation(); D.h.joue("Idle_Loop", 0); var ha := perso("halvar", b, yaw(b, a), 1.42, "Fixing_Kneeling"); ha.ap.seek(2.0); ha.ap.speed_scale = .15
	var m: Node3D = (load("res://assets/chars/marteau.glb") as PackedScene).instantiate(); Mats.applique(m); N.add_child(m); garde_obj(m); var ms := N.sol(c + Vector3(.2, 2, 1.5), 5) + Vector3(0, .22, 0); m.global_position = ms; m.rotation = Vector3(PI / 2, .8, 0); m.scale = Vector3.ONE * 1.4; lum(c + Vector3(-1, 4.4, 3), Color(1, .82, .64), 3.0, 14); lampe(c + Vector3(-5, 6, -5), c + Vector3(0, 1.4, 0), Color(.52, .70, .95), 3.2, 16, 34); var mid := (a + b) * .5
	plan(mid + Vector3(1.0, 1.0, 6.4), mid + Vector3(0, 1.4, 0), 44, mid + Vector3(.6, 1.1, 5.2), mid + Vector3(0, 1.5, 0), 40, 5.0); clair(.5); await s(.8); await parle("g5_a", .8)
	var th := ha.os_monde("Head"); plan(th + Vector3(-2.0, .5, 1.0), th, 36, th + Vector3(-1.7, .4, .8), th, 32, 3.0); await s(1.6)
	plan(Vector3(2.3, .7, 2.9), Vector3(-.3, .25, 0), 42, Vector3(1.7, .55, 3.3), Vector3(-.3, .2, 0), 40, 4.0, 0.0, m); D.rotation.y = yaw(a, ms); D.reset_physics_interpolation(); D.h.joue("PickUp_Table", .3, .6); son("lancer", null, -4, .6); var dl := D.h.attache("hand_r"); await s(1.0); var pr := (a + b) * .5 + Vector3(-.3, 1.75, .25)
	va(func(k: float) -> void: if is_instance_valid(m): m.global_position = ms.lerp(pr, k) + Vector3(0, sin(k * PI) * .5, 0); m.rotation = Vector3(PI / 2, .8, 0).lerp(Vector3(PI / 2, PI / 2, 0), k), 0.0, 1.0, 1.7); await s(1.2); D.rotation.y = yaw(a, b); D.reset_physics_interpolation(); D.h.joue("Idle_Loop", .5); D.bras_libres = true; D.h.ik.bras["r"] = {"cible": pr + Vector3(-.92, .02, .10), "w": 1.0}; D.h.ik.bras["l"] = {"cible": pr + Vector3(-.62, .02, -.10), "w": 1.0}; await s(.8)
	plan(mid + Vector3(.2, 1.7, 5.2), mid + Vector3(.2, 1.65, 0), 40, mid + Vector3(.3, 1.9, 4.6), mid + Vector3(.35, 1.85, 0), 38, 5.5); await s(.8); ha.joue("Idle_Loop", 1.4, .7); await parle("g5_b", 1.0)
	va(func(k: float) -> void: if is_instance_valid(m): m.global_position = pr.lerp(pr + Vector3(.55, -.06, .06), k), 0.0, 1.0, 1.4); await s(1.4); D.h.ik.bras.clear(); D.bras_libres = false; if dl: dl.queue_free()
	th = b + Vector3(0, 2.45, 0); ha.rotation.y = yaw(b, b + Vector3(0, 0, 4)); plan(th + Vector3(-.9, .1, 2.6), th, 36, th + Vector3(-.6, .1, 2.1), th, 30, 9.0); await parle("g5_c", .9)
	ha.rotation.y = yaw(b, a); var tf := a + Vector3(0, 2.95, 0); plan(tf + Vector3(2.4, -.1, 1.2), tf, 36, tf + Vector3(1.9, 0, .9), tf, 29, 8.0); await parle("g5_d", 1.6); noirci(.7); await s(.8); termine()
# ------------------------------------------------ g6 : la dernière chaîne
func g6() -> void:
	debut(false); var D := N.D_; var v := N.v; G.ui.noir_net(); G.musique("mus_dernier_pas", .8); N.foule.ote_acteurs(); var gens := ronde(Vector3.ZERO, 58, 10.2, 21.0, "porte", 12); var lu := []
	for g in gens: if lu.size() < 26: lu.append(garde_obj(N.lanterne_feu(g.p + Vector3(0, 1.15, 0) + Vector3(sin(g.y), 0, cos(g.y)) * -.4)))
	lum(Vector3(0, 5, 9), Color(1, .66, .36), 3.0, 17); var a := N.sol(Vector3(0, 3, 9.4), 6); D.global_position = a; D.rotation.y = PI; D.reset_physics_interpolation(); D.h.joue("Idle_Loop", 0); var lp := N.sol(Vector3(.9, 3, 11.9), 6); var L := liv(lp, yaw(lp, a)); var ha := perso("halvar", Vector3(-4.6, 0, 8.6), yaw(Vector3(-4.6, 0, 8.6), a), 1.18, "Idle_Loop"); perso("maud", Vector3(4.4, 0, 9.6), yaw(Vector3(4.4, 0, 9.6), a), 1.0); perso("orm", Vector3(5.6, 0, 8.0), yaw(Vector3(5.6, 0, 8.0), a), 1.02, "Idle_FoldArms_Loop"); await s(.4)
	plan(Vector3(0, 13, 33), Vector3(0, 3, 0), 50, Vector3(0, 7, 25), Vector3(0, 3, 2), 44, 6.0); clair(1.2); await s(4.2)
	plan(a + Vector3(-1.7, 1.8, .5), lp + Vector3(-.1, .75, 0), 42, a + Vector3(-1.2, 1.5, .9), lp + Vector3(0, .8, 0), 33, 5.5); await s(.6); await parle("g6_a", 1.1); await parle("g6_b", 1.3)
	lampe(lp + Vector3(1.6, 1.0, .2), a + Vector3(0, 1.9, 0), Color(1, .74, .46), 6.0, 7, 34); lampe(a + Vector3(-3.2, 3.6, -2.2), a + Vector3(0, 2.0, 0), Color(.55, .72, .95), 5.0, 8, 32); D.h.joue("Crouch_Idle_Loop", 1.0, .4); D.h.ik.regard = lp + Vector3(0, 1.0, 0); D.h.ik.w_regard = .8; plan(lp + Vector3(1.4, 1.1, .8), a + Vector3(0, 1.9, 0), 38, lp + Vector3(1.1, 1.1, .6), a + Vector3(0, 2.0, 0), 31, 5.0); await s(1.4); await parle("g6_c", 1.6); D.h.ik.w_regard = 0.0
	noirci(.6); await s(.7); assis_socle(.45); D.h.ap.speed_scale = .5; D.couronne.visible = false; var ch := _chaines_socle(3); plan(Vector3(2.4, 3.4, 11.5), Vector3(0, 2.8, 0), 44, Vector3(1.5, 3.2, 9.4), Vector3(0, 2.8, 0), 40, 7.0); clair(.8); for i in 3: await s(.9); ch[i].visible = true; son("chaine_ferme" if G.a_son("chaine_ferme") else "chaine_tension", null, 2, .9 - .06 * i); G.tremble(.18, 40)
	await s(.6); var hh := Vector3(-3.0, 0, 5.2); hh.y = N.sol(hh + Vector3(0, 4, 0), 6).y; ha.global_position = hh; ha.rotation.y = yaw(hh, Vector3.ZERO); plan(Vector3(1.8, 3.6, 2.6), hh + Vector3(0, 1.8, 0), 40, Vector3(1.5, 3.5, 2.2), hh + Vector3(0, 1.9, 0), 34, 5.0); await parle("g6_d", 1.0)
	var te := D.h.os_monde("Head"); plan(te + Vector3(.9, .1, 2.6), te, 34, te + Vector3(.6, .1, 2.0), te, 28, 4.6); await s(.6); await parle("g6_e", .8); var d4: Node3D = _chaines_socle(4)[3]; d4.visible = true; for x in ch: x.visible = true
	son("chaine_ferme" if G.a_son("chaine_ferme") else "chaine_tension", null, 5, .7); son("cloche_grave", null, 0, .7); G.tremble(.5, 180); G.musique("", 1.6); await s(1.8)
	# la pierre revient ; l'Aube s'éteint ; le noir ; puis les fenêtres
	va(func(x: float) -> void: D.h.set_pierre(x), .45, 0.0, 5.0); son("roche_craque", null, 1, .5); plan(te + Vector3(-1.6, .4, 6.4), te + Vector3(0, -.3, 0), 38, te + Vector3(-2.2, .7, 9.0), te + Vector3(0, -.3, 0), 40, 5.6); await s(2.2); son("roche_craque", null, 1, .42); await s(2.8)
	for i in 5: v.chaleur(i, 0.0)
	N.eteint_feux(true); plan(Vector3(40, 26, 84), Vector3(0, 40, 0), 54, Vector3(40, 26, 84), Vector3(0, 30, 0), 54, 5.0); va(func(x: float) -> void: N.aube_f = x, 1.0, 0.0, 3.0); son("etoile_meurt" if G.a_son("etoile_meurt") else "soleil_eteint", null, 0, .9); await s(4.6)
	son("coeur", null, 5, .7); await s(1.2); son("coeur", null, 5, .7); G.musique("mus_ville_chaude", 3.0); plan(Vector3(24, 16, 60), Vector3(0, 4, 0), 50, Vector3(110, 150, 330), Vector3(0, 10, -40), 54, 15.0); va(func(r: float) -> void: v.chaleur(0, 1.0, r), 4.0, 470.0, 12.0, Tween.TRANS_SINE); await s(12.6)
	L.global_position = contre(.95); L.rotation.y = PI + .25; L.joue("Sitting_Idle_Loop", 0, .4); var lq := L.global_position; lum(lq + Vector3(1.6, 1.8, 1.6), Color(1, .70, .42), 1.8, 6.0); plan(lq + Vector3(1.9, 1.0, 2.8), lq + Vector3(-.1, .75, -.2), 34, Vector3(4.2, 3.2, 12.4), Vector3(.2, 2.6, .8), 40, 7.5); await s(6.4); noirci(1.8); await s(2.2)
	await _generique()
	# scène cachée : le millionième hiver
	saut = false; for g in N.foule.acteurs: N.foule.ote(g)
	N.foule.acteurs.clear(); for x in lu: if is_instance_valid(x): x.visible = false
	for h in _objs: if is_instance_valid(h) and h is Humain: h.visible = false
	G.musique("mus_hiver", 2.0); G.ambiance("amb_vent_ile", -12); v.chaleur(0, 1.0, 60.0); var vi := perso("hab_4", contre(.95), PI + .25, .95, "Sitting_Idle_Loop", false); vi.ap.speed_scale = .5; lum(Vector3(2.4, 3.4, 4.4), Color(1, .68, .40), 1.8, 8)
	plan(Vector3(9, 3.0, 17), Vector3(0, 2.8, 0), 40, Vector3(4.6, 2.4, 9), Vector3(.4, 2.3, .8), 36, 8.0); G.ui.fondu(0, 2.0); await s(3.0); await parle("g6_f", 1.4); var tv := vi.global_position + Vector3(0, 1.0, 0); plan(tv + Vector3(1.6, .4, 2.4), tv, 36, tv + Vector3(1.2, .4, 1.9), tv, 30, 6.0); await parle("g6_g", 1.6)
	plan(Vector3(3.4, 1.7, 7.0), Vector3(-3, 16, -20), 52, Vector3(2.8, 1.5, 6.0), Vector3(-4, 24, -20), 56, 7.0); var et := garde_obj(N.lueur(Vector3(-40, 150, -260), 1.0)); et.visible = false; var no := N.etoile_neuve(Vector3(-46, 175, -300)); garde_obj(no); va(func(k: float) -> void: if is_instance_valid(no): no.scale = Vector3.ONE * maxf(.001, k), 0.0, 1.0, 3.5); son("souvenir", null, 0); await s(4.8); G.ui.fondu(1, 1.8); await s(2.0); saut = false; termine(); D._fige_corps = false; D.couronne.visible = true
func _chaines_socle(n: int) -> Array:
	# les vieilles chaînes, du socle aux membres
	var A := [[Vector3(3.87, 4.55, -3.4), "hand_l"], [Vector3(-3.87, 4.55, -3.4), "hand_r"], [Vector3(-3.87, 4.55, 3.4), "foot_r"], [Vector3(3.87, 4.55, 3.4), "foot_l"]]; var o := []
	for i in n:
		var r := Node3D.new(); N.add_child(r); garde_obj(r); r.visible = false; o.append(r); var a: Vector3 = A[i][0]; var b := N.D_.h.os_monde(A[i][1]); var k := int(a.distance_to(b) / .30); var mm := MultiMeshInstance3D.new(); mm.multimesh = MultiMesh.new(); mm.multimesh.transform_format = MultiMesh.TRANSFORM_3D; var t := TorusMesh.new(); t.inner_radius = .085; t.outer_radius = .16; t.rings = 14; t.ring_segments = 8; mm.multimesh.mesh = t; mm.multimesh.instance_count = k; mm.material_override = Mats.m("or"); var pv := a
		for j in k: var f := (j + .5) / k; var p := a.lerp(b, f) - Vector3(0, sin(f * PI) * .55, 0); var d := (p - pv).normalized() if j > 0 else (b - a).normalized(); pv = p; var z := d.cross(Vector3.UP).normalized(); var B := Basis(z, d.cross(z), d) if j % 2 == 0 else Basis(d.cross(z), -z, d); mm.multimesh.set_instance_transform(j, Transform3D(Basis(B.x, B.y, B.z * 1.25), p))
		r.add_child(mm)
	return o
func _generique() -> void:
	G.musique("mus_dernier_pas", 1.0); var CL := CanvasLayer.new(); CL.layer = 50; N.add_child(CL); var S: Vector2 = G.ui.hud.size; var lignes := [["Le Millionième Hiver", 60], ["Chapitre III : Le Dernier Foyer", 36], ["", 30], ["Un jeu Super Essence Studio", 32], ["", 20], ["La Fin   ·   L'Aube   ·   Liv", 28], ["Halvar   ·   Maud   ·   Orm", 28], ["", 20], ["Animations et corps de base : Quaternius, CC0", 24], ["Matières numérisées : Poly Haven, CC0", 24], ["Moteur : Godot Engine, MIT", 24], ["Polices : Uncial Antiqua, Alegreya Sans, OFL", 24], ["Voix de synthèse : Supertonic 3", 24], ["", 40], ["Pour ceux qui gardent la lampe allumée.", 34]]
	var y: float = S.y; var Q: Array = []
	for l in lignes:
		if l[0] != "": var b: Label = G.ui._lab(l[0], l[1]); b.position = Vector2(0, y); b.size.x = S.x; b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; CL.add_child(b); Q.append([b, y])
		y += l[1] * 1.7
	var t := 0.0; saut = false; var haut: float = y - S.y * .5
	while t * 62.0 < haut and not saut:
		await get_tree().process_frame
		if not N.vivant: await jamais
		t += get_process_delta_time()
		for n in Q: n[0].position.y = n[1] - t * 62.0
	if not saut: await s(2.0)
	CL.queue_free(); saut = false; G.ui.noir_net()
