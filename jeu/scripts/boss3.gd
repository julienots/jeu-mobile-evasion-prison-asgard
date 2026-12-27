class_name Boss3 extends CharacterBody3D
# Halvar et le Colosse de givre. Mêmes règles que le Sonneur : coups lisibles, posture, aide après chaque défaite.
signal vaincu; signal phase_(n)
var qui := "halvar"; var ech := 1.62; var h: Humain; var pv := 760.0; var pvm := 760.0; var aide := 0; var kd := 1.0; var posture := 0.0; var posture_max := 175.0; var etat := "scene"; var t := 0.0; var phase := 1; var niveau: Niveau; var rayon := .85; var arme: Node3D; var centre := Vector3.ZERO; var R := 28.0; var recul := Vector3.ZERO
var _an := ""; var _dc := 1.4; var _n := 0; var _prep := 1.0; var _im := .3; var _fait := false; var _dir := Vector3.FORWARD; var _der := ""; var _jet: Node3D; var _ps := 0.0; var arret_a := 0.0; var glace := false
static func cree(q: String, p: Vector3, niv: Niveau, vie := 0.0) -> Boss3:
	var b := Boss3.new(); b.qui = q; b.niveau = niv; b.glace = q == "colosse"; if b.glace: b.ech = 3.1; b.rayon = 1.6; b.pv = 600.0; b.posture_max = 150.0
	if vie > 0: b.pv = vie
	b.pvm = b.pv; niv.add_child(b); b.global_position = p; b.centre = p; b.reset_physics_interpolation(); return b
func _ready() -> void:
	aide = clampi(int(G.sv.get("aide_" + qui, 0)), 0, 4); kd = (1.55 if not glace else 1.3) * (1.0 - .15 * aide); pvm *= 1.0 - .09 * aide; pv = pvm; collision_layer = 4; collision_mask = 1 | 2; floor_snap_length = .6; add_to_group("frappable"); add_to_group("cible"); var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = rayon; s.height = 1.85 * ech; c.shape = s; c.position.y = .925 * ech; add_child(c)
	h = Humain.new("halvar" if not glace else "colosse_g", ech); add_child(h); h.set_p("lisere", .3); arme = Node3D.new()
	if not glace: arme = (load("res://assets/chars/marteau.glb") as PackedScene).instantiate(); Mats.applique(arme); arme.position = Vector3(0, .10, .02); arme.rotation = Vector3(PI / 2, 0, 0); arme.scale = Vector3.ONE * .98; h.attache("hand_r").add_child(arme)
	else: add_child(arme); h.set_p("c_lueur", Color(.55, .8, 1))
	h.joue("Idle_Loop", 0)
func change(e: String) -> void: etat = e; t = 0.0; _fait = false
func commence() -> void: change("approche"); _dc = 1.2
func fige(a := "Idle_Loop") -> void: change("scene"); h.sc.rotation.z = 0; h.joue(a, .25)
func _tourne(v: Vector3, k: float, dt: float) -> void: if Vector2(v.x, v.z).length() > .05: rotation.y = lerp_angle(rotation.y, atan2(-v.x, -v.z), 1 - exp(-k * dt))
func _son(n: String, db := 0.0, ton := 1.0) -> void: G.son(n, global_position, db, ton)
func _physics_process(dt: float) -> void:
	var H := G.heros as Heros; if H == null or not is_instance_valid(H): return
	t += dt; _dc -= dt; var av := H.global_position - global_position; av.y = 0; var l := av.length(); var u := av / maxf(l, .01); var v := Vector3.ZERO; var saut := false
	if etat not in ["brise", "mort"]: posture = maxf(0, posture - dt * 2.5)
	match etat:
		"scene", "mort": pass
		"approche":
			_tourne(av, 6.0 if not glace else 3.5, dt); if H.etat == "mort": h.joue("Idle_Loop", .3); return
			var bd := 3.4 if not glace else 5.2
			if l > bd: var vit := (4.6 + phase * .7 if l < 12 else 7.5) if not glace else 3.4; v = u * vit; var lo := "Walk_Loop" if vit < 5 or glace else "Jog_Fwd_Loop"; h.joue(lo, .25); h.ap.speed_scale = clampf(vit / ((1.05 if lo == "Walk_Loop" else 4.4) * ech), .6, 1.8); _pas(dt, l)
			else: h.joue("Sword_Idle" if not glace else "Idle_Loop", .3, .9); v = u.cross(Vector3.UP) * (1.3 if sin(t * .7) > 0 else -1.3) * float(not glace)
			if _dc <= 0: _choisit(l)
		"attaque": v = _joue(av, l, u, dt); saut = _an == "bond"
		"brise": posture = maxf(0, posture_max * (1 - t / 3.8)); if t > 3.8: posture = 0; change("approche"); _dc = .6; h.set_p("lisere", .3)
		"phase": if t > 2.4: change("approche"); _dc = .8
	recul = recul.move_toward(Vector3.ZERO, 30 * dt); velocity = Vector3(v.x + recul.x, (velocity.y - 34 * dt) if not is_on_floor() or saut and velocity.y > 0 else -1.0, v.z + recul.z)
	if etat != "scene" or not is_on_floor(): move_and_slide()
	var c := global_position - centre; c.y = 0; if c.length() > R - 1.5 and etat != "scene": var q := centre + c.normalized() * (R - 1.5); global_position.x = q.x; global_position.z = q.z
func _pas(dt: float, l: float) -> void:
	_ps -= dt; if _ps > 0: return
	_ps = .42 if not glace else .8; _son(("colosse_g_pas" if G.a_son("colosse_g_pas") else "pas_pierre") if glace else "pas_or", 0, 1.0 if glace else .8); G.tremble((.24 if glace else .05) * clampf(1.6 - l / 22, 0, 1)); Fx.fumee(niveau, global_position, 3, 1.1, niveau.c_poussiere, .8, 2, .5, .1, 0, .3)
func _choisit(l: float) -> void:
	var L := []
	if glace:
		L = ["ecrase", "balaye"] if l < 9 else ["pics", "charge"]
		if phase >= 2: L += ["pics", "souffle"]
	else:
		if l < 7: L += ["trois", "balaye", "trois"]
		if l > 5: L += ["bond", "ruee"]
		if l > 9: L += ["jet"]
		if phase >= 2: L += ["jet", "cloche"]
		if phase >= 3: L += ["pluie", "bond"]
	while L.size() > 1 and L.has(_der): L.erase(_der)
	_der = L.pick_random() if not L.is_empty() else "balaye"; _lance_(_der)
const A := {"ecrase": ["Sword_Attack", 1.15, .38], "balaye": ["Sword_Regular_C", 1.0, .60], "charge": ["Shield_Dash", 1.1, .10], "pics": ["Sword_Attack", 1.2, .38], "souffle": ["Idle_Rail_Call", 1.2, .40], "trois": ["Sword_Regular_A", .74, .22], "bond": ["NinjaJump_Start", .62, .20], "ruee": ["Sword_Dash", .85, .32], "jet": ["OverhandThrow", .9, .37], "cloche": ["Sword_Attack", 1.05, .38], "pluie": ["Idle_Rail_Call", 1.1, .40]}
func _lance_(a: String) -> void: change("attaque"); _an = a; _n = 0; var x: Array = A[a]; _prep = x[1] * [1.18, 1.05, .95][phase - 1] * (1.0 + .05 * aide); _im = x[2]; h.joue(x[0], .18, 1.0, true); _eclat()
func _eclat() -> void: var c := Color(1, .8, .4) if not glace else Color(.62, .86, 1); var p := h.os_monde("hand_r"); Fx.etincelles(niveau, p, 9, c, 3.5); Fx.lumiere(niveau, p, c, 4, 8, .45); h.set_p("lisere", 1.2); _son("lance_vent", -5, 1.3)
func _fin(d: float) -> void: change("approche"); h.set_p("lisere", .3); h.sc.rotation.z = 0; _dc = d * [1.35, 1.0, .7][phase - 1] * (1.0 + .12 * aide) + randf_range(0, .45)
func _bout() -> Vector3: var p := arme.global_transform * Vector3(0, 1.0, 0) if not glace else h.os_monde("hand_r"); return p
func _touche(H: Heros, l: float, u: Vector3, portee: float, arc: float, d: float, ty: String) -> void:
	if l < portee + rayon and (-global_basis.z).angle_to(u) < arc and absf(H.global_position.y - global_position.y) < 2.6 + ech * .4: H.recoit(d * kd, global_position, ty, self)
func _joue(av: Vector3, l: float, u: Vector3, dt: float) -> Vector3:
	var v := Vector3.ZERO; var pr := _im * .5; var H := G.heros as Heros
	if t < _prep:
		_tourne(av, 7 if t < _prep * .75 else 2.0, dt); h.ap.speed_scale = .95 if h.temps() < pr else .05; _dir = u if t < _prep * .85 else _dir
		return v
	var tt := t - _prep; h.ap.speed_scale = 1.1; var ti := (_im - pr) / 1.1
	match _an:
		"trois":
			# trois coups, le dernier repousse
			if tt < ti: v = _dir * clampf((l - 2.2) / maxf(ti, .08), 0, 13)
			elif not _fait: _fait = true; _son("coup_vide", 2, .7); _touche(H, l, u, 3.0, 1.25, [11.0, 11.0, 15.0][_n], "leger" if _n < 2 else "fort")
			if tt > ti + (.34 if _n < 2 else .9):
				if _n < 2: _n += 1; var x: Array = [["Sword_Regular_B", .24], ["Sword_Regular_C", .60]][_n - 1]; h.joue(x[0], .1, 1, true); _im = x[1]; t = _prep * .45; _fait = false; h.set_p("lisere", 1.1)
				else: _fin(1.0)
		"balaye":
			if tt < ti: v = _dir * 4.0
			elif not _fait: _fait = true; _son("coup_vide", 4, .55); G.tremble(.25); _touche(H, l, u, 3.4 if not glace else 6.0, 1.4, 13.0 if not glace else 16.0, "fort")
			if tt > ti + .85: _fin(.9)
		"ecrase":
			if tt >= ti and not _fait: _fait = true; var p := global_position + _dir * (4.4 if glace else 2.8); _sol(p, 4.4 if glace else 3.2, 17); _onde(p, 16, 11.5, 8)
			if tt > ti + 1.2: _fin(1.1)
		"ruee":
			if tt < ti:
				v = _dir * clampf((l - 2.0) / maxf(ti, .1), 0, 40)
				if Engine.get_physics_frames() % 3 == 0: Fx.fumee(niveau, global_position, 3, 1.2, niveau.c_poussiere, .8, 2, .4, .1, 0, .4)
			elif not _fait: _fait = true; _son("coup_vide", 3, .6); _touche(H, l, u, 3.6, 1.2, 15, "fort")
			if tt > ti + 1.0: _fin(.9)
		"charge":
			h.joue("Jog_Fwd_Loop", .15, 1.1); v = _dir * 13.0; _dir = _dir.slerp(u, dt * .6).normalized(); _tourne(_dir, 10, dt); _pas(dt * 2, l); G.tremble(.2)
			if not _fait and l < 3.8: _fait = true; H.recoit(16 * kd, global_position, "fort", null)
			if tt > 1.9: _fin(1.2)
		"bond":
			# saut haut, écrase là où tu étais
			if _n == 0: _n = 1; velocity.y = 15.5; h.joue("NinjaJump_Idle_Loop", .1); _dir = av.limit_length(20) / .92; _son("saut", 2, .7); _marque = Vector3(H.global_position.x, niveau.sol(H.global_position + Vector3(0, 1, 0), 8).y, H.global_position.z); Fx.onde(niveau, _marque, 4.5, Color(1, .76, .4), .95)
			if tt < .92: v = _dir if tt > .02 else Vector3.ZERO
			if tt > .4 and not _fait and is_on_floor(): _fait = true; h.joue("NinjaJump_Land", .04, 1.2, true); _sol(global_position, 4.2, 17); _onde(global_position, 15 + phase * 2, 12, 8); if phase >= 3: _apres_(.4, func() -> void: _onde(global_position, 19, 13, 8))
			if tt > 2.1: _fin(1.0)
		"jet":
			if tt >= ti and not _fait: _fait = true; _jette(H)
			if tt > ti + 1.9: arme.visible = true; _fin(.8)
		"cloche":
			var k := int(tt / .60); if k >= _n and _n < 1 + phase: _n += 1; h.joue("Sword_Attack", .06, 1.6, true); h.ap.seek(.30); _son("cloche_boss_onde", 5, 1.15); G.tremble(.45, 40); _onde(global_position - global_basis.z * 2, 24, 13, 8)
			if tt > .60 * (1 + phase) + .8: _fin(1.0)
		"pluie":
			if not _fait: _fait = true; _son("cloche_grave", 5, .8); for i in 7: _cloche(H.global_position + H.velocity * .4 if i % 3 == 0 else centre + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).limit_length(1) * (R - 6), i * .26)
			if tt > 2.0: _fin(.6)
		"pics":
			if tt >= ti and not _fait: _fait = true; G.tremble(.6, 70); _son("impact_pierre", 4, .6); for k in (1 if phase == 1 else 3): _ligne(global_position + _dir * 3, _dir.rotated(Vector3.UP, (k - (0 if phase == 1 else 1)) * .5))
			if tt > ti + 1.3: _fin(1.0)
		"souffle":
			if Engine.get_physics_frames() % 5 == 0 and tt < 1.6: var p := h.os_monde("Head"); Fx.fumee(niveau, p + _dir * 3, 5, 2.6, Color(.78, .88, .95), .9, 13, .8, .02, .15, .5); if l < 13 and (-global_basis.z).angle_to(u) < .5: H.recoit(6 * kd, global_position, "leger", null); H.visc = .55; _apres_(1.4, func() -> void: if is_instance_valid(G.heros): G.heros.visc = 1.0)
			_tourne(av, 1.1, dt); if tt > 2.3: _fin(1.0)
	return v
var _marque := Vector3.ZERO
func _apres_(s: float, f: Callable) -> void: get_tree().create_timer(s, false).timeout.connect(func() -> void: if is_instance_valid(self) and etat not in ["mort", "scene"]: f.call())
func _sol(p: Vector3, r: float, d: float) -> void:
	_son("onde_choc", 4, .85); _son("marteau_h" if G.a_son("marteau_h") and not glace else "impact_pierre", 4, .8); G.tremble(.75, 80); Fx.fumee(niveau, p, 18, 2.4, niveau.c_poussiere, 1.5, 7, 1.1, .25, 0, .5); Fx.eclats(niveau, p, 22, "marbre" if glace else "falaise", 10, .26); if niveau.has_method("cratere"): niveau.cratere(p, r * .8)
	var H := G.heros as Heros; var w := H.global_position - p; var dy := w.y; w.y = 0; if w.length() < r and dy < 2.2: H.recoit(d * kd, p, "lourd", null)
func _onde(p: Vector3, r: float, vit: float, d: float) -> void: var o := Sonneur.Onde.new(); o.R = r; o.vit = vit; o.deg = d * kd; o.niveau = niveau; niveau.add_child(o); o.global_position = Vector3(p.x, centre.y + .14, p.z)
func _cloche(p: Vector3, ret: float) -> void: var c := Sonneur.ClocheChute.new(); c.niveau = niveau; c.ret = ret; c.deg = 12.0 * kd; niveau.add_child(c); c.global_position = Vector3(p.x, centre.y, p.z)
func _ligne(p: Vector3, d: Vector3) -> void:
	for i in 7: var q := p + d * i * 2.6; get_tree().create_timer(i * .10, false).timeout.connect(func() -> void: if is_instance_valid(niveau): _pic(q))
func _pic(p: Vector3) -> void:
	p = niveau.sol(p, 6); var n := Node3D.new(); niveau.add_child(n); n.global_position = p; var m := Ville.module("v_glacon", n, Vector3(0, 0, 0), randf() * TAU, 1.0, false) if Mats.a("v_glacon") else n; m.rotation.x = PI; m.scale = Vector3(1, 1.3, 1); n.scale = Vector3.ONE * .05; var tw := n.create_tween(); tw.tween_property(n, "scale", Vector3.ONE * 1.5, .12).set_ease(Tween.EASE_OUT); tw.tween_interval(.9); tw.tween_property(n, "scale", Vector3(.8, .01, .8), .3); tw.tween_callback(n.queue_free); Fx.eclats(niveau, p, 6, "marbre", 5, .12); G.son("verre_casse", p, -5, .8); var H := G.heros as Heros
	if H and is_instance_valid(H) and H.global_position.distance_to(p) < 2.2: H.recoit(12 * kd, p, "fort", null)
func _jette(H: Heros) -> void:
	# le marteau du père part et revient
	arme.visible = false; var j := Marteau.new(); j.b = self; j.niveau = niveau; niveau.add_child(j); j.global_position = _bout(); var but := H.global_position + Vector3(0, 1.3, 0); j.v = (but - j.global_position).normalized() * 25; j.loin = global_position.distance_to(but) + 6; _son("lancer", 4, .6)
class Marteau extends Node3D:
	func _enter_tree() -> void: add_to_group("arretable")
	var b: Boss3; var v := Vector3.ZERO; var niveau: Node; var t := 0.0; var loin := 15.0; var par := 0.0; var retour := false; var fait := 0.0; var renv := false
	func _ready() -> void: var m: Node3D = (load("res://assets/chars/marteau.glb") as PackedScene).instantiate(); add_child(m); Mats.applique(m); m.scale = Vector3.ONE * 1.6; m.position.y = -.9; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	func _physics_process(dt: float) -> void:
		t += dt; fait -= dt; if not is_instance_valid(b) or b.etat == "mort" or t > 5: queue_free(); return
		var bc := b.h.os_monde("hand_r"); if retour: v = v.lerp((bc - global_position).normalized() * (30 if not renv else 44), 1 - exp(-dt * 5))
		global_position += v * dt; par += v.length() * dt; rotation += Vector3(16, 3, 0) * dt; if par > loin: retour = true
		if Engine.get_physics_frames() % 3 == 0: Fx.etincelles(niveau, global_position, 2, Color(1, .8, .4), 3)
		var H := G.heros as Heros
		if fait <= 0 and not renv and (H.global_position + Vector3(0, 1.6, 0)).distance_to(global_position) < 1.7:
			fait = .8; var r := H.recoit(14 * b.kd, global_position - v, "fort", null); if r == "pare": renv = true; retour = true; v = -v * 1.4
		if retour and bc.distance_to(global_position) < 1.7:
			b.arme.visible = true; queue_free()
			if renv: b.posture = b.posture_max; b._brise()
func pare() -> void: posture = minf(posture_max, posture + 42); recul = global_basis.z * 7; if posture >= posture_max: _brise()
func _brise() -> void:
	if etat in ["mort", "scene"]: return
	change("brise"); h.sc.rotation.z = 0; arme.visible = true; h.joue("Idle_Shield_Break", .1, .55, true); h.set_p("lisere", 1.5); _son("cloche_grave" if not glace else "glace_casse", 4, .8); G.tremble(.5, 90); Fx.onde(niveau, global_position, 6, Color(.95, .88, .74), .6); G.ui.astuce_("Il est ouvert. Frappe.", 2.2)
func frappe(d: float, de: Vector3, ty: String) -> bool:
	if etat in ["mort", "scene", "phase"]: return false
	if Ultime.retient(self, d, ty): return true
	var u := global_position - de; u.y = 0; u = u.normalized(); var p := global_position + Vector3(0, 1.2 * ech, 0) - u * rayon; if etat == "brise": d *= 1.7
	else: posture += d * (.42 if ty != "lourd" else .8)
	pv -= d; h.flash = .7; Fx.impact(niveau, p, -u, "or" if not glace else "marbre", 1.2 if ty == "leger" else 1.9); _son("impact_armure" if not glace else ("glace_casse" if G.a_son("glace_casse") else "verre_casse"), 1, .85)
	if arret_a > 0 and pv <= pvm * arret_a: pv = pvm * arret_a; vaincu.emit(); return true
	if pv <= 0: pv = 0; change("mort"); collision_layer = 0; remove_from_group("frappable"); remove_from_group("cible"); h.set_p("lisere", .8); arme.visible = true; vaincu.emit(); return true
	var ph := 1 if pv > pvm * .66 else (2 if pv > pvm * .33 else 3); if ph > phase and arret_a == 0: phase = ph; _phase()
	elif posture >= posture_max and etat != "brise": _brise()
	elif not glace and etat == "approche" and ty != "leger": recul = u * 4
	return true
func _phase() -> void:
	kd *= 1.14; change("phase"); posture = 0; arme.visible = true; h.sc.rotation.z = 0; h.set_p("lisere", .5); h.joue("Idle_Rail_Call", .2, 1.2, true); _son("cloche_boss_onde" if not glace else ("colosse_g_cri" if G.a_son("colosse_g_cri") else "faille"), 5, .9); G.tremble(.9, 180); Fx.onde(niveau, global_position, 14, Color(1, .76, .4) if not glace else Color(.7, .9, 1), .8); for i in 3: var o := Garde.Orbe.new(); o.v = 13.0; niveau.add_child(o); o.global_position = global_position + Vector3(i - 1, 2.6, 0)
	phase_.emit(phase)
