class_name Garde extends CharacterBody3D
# Soldats d'or : lancier, bouclier, lanceur, colosse
signal tombe(g)
const T := {"lance": [46.0, 1.24, 4.2, 14.0, 25.0], "bouclier": [66.0, 1.28, 2.9, 12.0, 30.0], "lanceur": [34.0, 1.2, 15.0, 11.0, 18.0], "colosse": [125.0, 1.78, 4.4, 16.0, 80.0]}
var h: Humain; var type := "lance"; var etat := "garde"; var t := 0.0; var pv := 46.0; var pvm := 46.0; var portee := 4.2; var deg := 14.0; var lueur_v := 12.0; var rayon := .5; var niveau: Node; var ech := 1.24
var arme: Node3D; var ecu: Node3D; var poste := Vector3.ZERO; var ronde: Array = []; var _ri := 0; var _att := 0.0; var _porte := false; var _an := ""; var jeton := false; var _cote := 1.0; var _dc := 0.0; var posture := 0.0; var recul := Vector3.ZERO; var vue := 17.0; var eveille := false; var _navv := Vector3.ZERO; var cible_h: Heros; var vmul := 1.0; var mat_i := "or"; var son_i := "impact_armure"; var son_m := "garde_mort"; var son_a := "garde_alerte"; var c_ecl := Color(1, .8, .4); var _barre := 0.0
static func cree(ty: String, p: Vector3, yaw: float, niv: Node) -> Garde:
	var g := Garde.new(); g.type = ty; g.niveau = niv; var d: Array = T[ty]; g.pv = d[0]; g.pvm = d[0]; g.ech = d[1]; g.portee = d[2]; g.deg = d[3]; g.poste = p; niv.add_child(g); g.global_position = p; g.rotation.y = yaw; g.reset_physics_interpolation(); return g
func _ready() -> void:
	collision_layer = 4; collision_mask = 1 | 2 | 4; floor_snap_length = .5; floor_max_angle = deg_to_rad(52); add_to_group("frappable"); add_to_group("cible"); var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); rayon = .42 * ech; s.radius = rayon; s.height = 1.8 * ech; c.shape = s; c.position.y = .9 * ech; add_child(c)
	h = Humain.new("garde", ech); add_child(h); h.set_p("lisere", .25); _cote = [-1.0, 1.0].pick_random()
	var m := h.attache("hand_r"); var n := "lance" if type in ["lance", "lanceur"] else ("marteau" if type == "colosse" else "glaive"); arme = (load("res://assets/chars/%s.glb" % n) as PackedScene).instantiate(); m.add_child(arme); Mats.applique(arme); arme.rotation = Vector3(0, 0, 0); arme.position = Vector3(0, .09, .02); _tiens(n)
	if type == "bouclier": var b := h.attache("lowerarm_l"); ecu = (load("res://assets/chars/bouclier.glb") as PackedScene).instantiate(); b.add_child(ecu); Mats.applique(ecu); ecu.position = Vector3(0, .16, .02); ecu.rotation = Vector3(0, PI * .5, PI * .5); ecu.scale = Vector3.ONE * .92
	h.joue("Sword_Idle" if type != "lanceur" else "Idle_Loop", 0); h.ap.seek(randf() * 1.5); _dc = randf_range(.3, 1.4)
func _tiens(n: String) -> void:
	# axe de l'arme (Y du glb) couché dans le poing
	arme.rotation = Vector3(PI * .5, 0, 0); if n == "lance": arme.scale = Vector3.ONE * .95
	if n == "marteau": arme.scale = Vector3.ONE * .8
func change(e: String) -> void:
	etat = e; t = 0.0; _porte = false
	if e != "attaque" and jeton: jeton = false; niveau.jetons -= 1
func _tourne(v: Vector3, k: float, dt: float) -> void:
	if Vector2(v.x, v.z).length() > .05: rotation.y = lerp_angle(rotation.y, atan2(-v.x, -v.z), 1.0 - exp(-k * dt))
func reveille(son := true) -> void:
	if eveille or etat == "mort": return
	eveille = true; change("approche"); if son: G.son(son_a, global_position, -2)
	for g in get_tree().get_nodes_in_group("cible"):
		if g is Garde and not g.eveille and g.global_position.distance_to(global_position) < 13: g.reveille(false)
func _physics_process(dt: float) -> void:
	var H := G.heros as Heros; if H == null or not is_instance_valid(H): return
	var loin := global_position.distance_to(H.global_position); if loin > 85.0: h.ap.active = false; visible = loin < 140; return
	h.ap.active = true; visible = true; t += dt; _dc -= dt; posture = maxf(0, posture - dt * 9); _barre -= dt
	var av := H.global_position - global_position; var dy := av.y; av.y = 0; var l := av.length(); var u := av / maxf(l, .01); var v := Vector3.ZERO; var vivant := H.etat != "mort"
	if etat == "tenu": return
	if etat == "vol": _plane(dt); return
	match etat:
		"garde":
			v = _ronde(dt)
			if vivant and not niveau.calme and absf(dy) < 6 and (l < vue and (-global_basis.z).angle_to(u) < 1.35 or l < 6.0): reveille()
		"approche":
			_tourne(av, 8, dt); var bd := portee * .72 if type != "lanceur" else 12.0; var pris: bool = niveau.jetons >= niveau.jetons_max and not jeton
			if not vivant: eveille = false; change("garde"); return
			if l > 45 and type != "colosse": eveille = false; change("garde"); return
			if pris: bd += 3.2
			if type == "lanceur" and l < 7.0: v = -u * 3.0
			elif l > bd + rayon: v = u * (5.4 if l > 8 else 3.0)
			else: v = u.cross(Vector3.UP) * _cote * 1.5
			if type == "lanceur" and l > 10 and l < 18: v = u.cross(Vector3.UP) * _cote * 1.4
			if randf() < dt * .3: _cote = -_cote
			if _dc <= 0 and not pris and l < portee + rayon + (1.6 if type != "lanceur" else 4.0) and absf(dy) < 3.5: _attaque(); return
		"attaque": v = _coups(av, l, u, dt)
		"touche":
			if t > .38: change("approche"); _dc = maxf(_dc, .25)
		"brise":
			if t > 2.0: change("approche"); _dc = .4; h.set_p("lisere", .25)
		"terre":
			if t > 1.05 and not _releve: _releve = true; h.joue("LayToIdle", .15, 1.25, true)
			if t > 2.1: change("approche"); _dc = .3
		"mort":
			velocity = velocity.move_toward(Vector3(0, velocity.y, 0), 20 * dt); velocity.y -= 24 * dt; move_and_slide(); if _smash and is_on_floor(): _smash = false; _ecrase()
			if h.actuel == "Projete" and t > .12 and is_on_floor(): h.couche(.14); velocity *= .3; Fx.fumee(niveau, global_position, 6, 1.5, niveau.c_poussiere, .9, 3, .5, .15, 0, .4)
			var k := clampf((t - .9) / 1.3, 0, 1); h.set_p("dissol", k)
			if t > .9 and not _porte: _porte = true; _lueurs()
			if k > .55 and arme: arme.visible = false; if ecu: ecu.visible = false
			if t > 2.4: queue_free()
			return
	v *= vmul
	# écart entre soldats
	if eveille:
		for g in niveau.gardes:
			if is_instance_valid(g) and g != self and g.etat != "mort": var e: Vector3 = global_position - g.global_position; e.y = 0; if e.length() < 2.3: v += e.normalized() * (2.3 - e.length()) * 1.6
	recul = recul.move_toward(Vector3.ZERO, 26 * dt); var a := 24.0 if etat != "attaque" else 90.0; var hv := Vector3(velocity.x, 0, velocity.z).move_toward(v, a * dt)
	if v.length() > .3 and etat in ["approche", "garde"] and is_on_floor() and niveau.has_method("vide") and niveau.vide(global_position + v.normalized() * 1.4): hv = Vector3.ZERO; _cote = -_cote
	velocity = Vector3(hv.x + recul.x, velocity.y - 24 * dt if not is_on_floor() else -1.0, hv.z + recul.z); move_and_slide(); velocity.x = hv.x; velocity.z = hv.z
	if global_position.y < niveau.y_mort: pv = 0; change("mort"); tombe.emit(self); queue_free(); return
	if etat in ["garde", "approche"]: _anime(hv, u)
func _anime(hv: Vector3, u: Vector3) -> void:
	var s := hv.length(); var repos := "Sword_Idle"
	if type == "bouclier" and eveille: repos = "Idle_Shield_Loop"
	elif type == "lanceur" or not eveille: repos = "Idle_Loop"
	if s < .3: h.joue(repos, .25); return
	var a := "Walk_Loop" if s < 3.4 else "Jog_Fwd_Loop"; var ref := (1.05 if s < 3.4 else 4.4) * ech; var sens := 1.0 if hv.dot(-global_basis.z) > -.2 else -1.0; h.joue(a, .22, sens * clampf(s / ref, .6, 1.6))
func _ronde(dt: float) -> Vector3:
	if ronde.is_empty():
		var b := poste - global_position; b.y = 0; if b.length() > 1.2: _tourne(b, 6, dt); return b.normalized() * 1.9
		return Vector3.ZERO
	var c: Vector3 = ronde[_ri]; var e := c - global_position; e.y = 0
	if e.length() < 1.0:
		if t > 6.0 or _att > 0: _att += dt
		else: _att = .01; t = 0
		if _att > 2.4: _att = 0; _ri = (_ri + 1) % ronde.size(); t = 0
		return Vector3.ZERO
	_tourne(e, 5, dt); return e.normalized() * 1.9
func _attaque() -> void:
	jeton = true; niveau.jetons += 1; etat = "attaque"; t = 0.0; _porte = false
	match type:
		"lance": _an = ["Sword_Regular_B", "Sword_Regular_A", "Sword_Dash"].pick_random()
		"bouclier": _an = ["Sword_Regular_A", "Shield_Dash", "Sword_Regular_C"].pick_random()
		"lanceur": _an = "OverhandThrow"
		"colosse": _an = ["Sword_Attack", "Sword_Heavy_Combo", "Sword_Regular_C"].pick_random()
	_prep = {"Sword_Regular_A": .62, "Sword_Regular_B": .62, "Sword_Dash": .72, "Shield_Dash": .6, "Sword_Regular_C": .85, "OverhandThrow": .8, "Sword_Attack": .95, "Sword_Heavy_Combo": 1.05}[_an]; _im = {"Sword_Regular_A": .22, "Sword_Regular_B": .24, "Sword_Dash": .32, "Shield_Dash": .12, "Sword_Regular_C": .60, "OverhandThrow": .37, "Sword_Attack": .38, "Sword_Heavy_Combo": .37}[_an]
	h.joue(_an, .16, 1.0, true); _eclat()
var _jongle := 0; var _smash := false; var _releve := false; var _vol_t := 0.0; var _cog := 0.0
var _prep := .6; var _im := .2
func _eclat() -> void:
	# l'éclat d'or qui prévient
	var p := h.os_monde("hand_r") if _an != "Shield_Dash" else h.os_monde("hand_l"); Fx.etincelles(niveau, p, 6, c_ecl, 2.5); Fx.lumiere(niveau, p, c_ecl, 2.6, 5, .4); h.set_p("lisere", 1.1); G.son("lance_vent", global_position, -10, 1.5)
func _coups(av: Vector3, l: float, u: Vector3, dt: float) -> Vector3:
	# préparation étirée : l'animation ralentit avant l'impact pour qu'on puisse lire le coup
	var v := Vector3.ZERO; var pr := _im * .55
	if t < _prep:
		_tourne(av, 9 if t < _prep * .8 else 3, dt); h.ap.speed_scale = 1.0 if h.temps() < pr else .06
		if t > _prep - .15: v = u * 1.0
	else:
		h.ap.speed_scale = 1.15; var tt := t - _prep; var ti := (_im - pr) / 1.15
		if tt < ti and l > portee * .6 and type != "lanceur": v = -global_basis.z * (13.0 if _an in ["Sword_Dash", "Shield_Dash"] else 6.0)
		if tt >= ti and not _porte:
			_porte = true; h.set_p("lisere", .25); G.son("lance_vent", global_position, -2)
			if type == "lanceur": _lance(av, l)
			else: _touche(l, u)
		if _an in ["Sword_Dash", "Shield_Dash"] and tt < ti + .14: v = -global_basis.z * 10.0
		if tt > ti + (.55 if type != "colosse" else .9): _dc = randf_range(1.1, 2.4) if type != "colosse" else randf_range(1.0, 1.9); change("approche")
	return v
func _touche(l: float, u: Vector3) -> void:
	var H := G.heros as Heros; var fort := type == "colosse" or _an in ["Shield_Dash", "Sword_Regular_C"]
	if type == "colosse":
		var p := global_position - global_basis.z * 2.6; Fx.onde(niveau, p, 5, Color(1, .76, .4), .45); Fx.fumee(niveau, p, 10, 1.8, niveau.c_poussiere, 1.1, 4, .7, .2, 0, .5); G.son("impact_pierre", p, 1, .7); G.tremble(.35 * clampf(1.4 - l / 14, 0, 1), 20)
	if l < portee + .55 + (.6 if _an in ["Sword_Dash", "Shield_Dash"] else 0.0) and (-global_basis.z).angle_to(u) < 1.0 and absf(H.global_position.y - global_position.y) < 2.4: H.recoit(deg * (1.25 if fort else 1.0), global_position, "fort" if fort else "leger", self)
func _lance(av: Vector3, l: float) -> void:
	var j := Javelot.new(); j.niveau = niveau; j.source = self; j.deg = deg; niveau.add_child(j); var p := h.os_monde("hand_r"); j.global_position = p; var H := G.heros as Heros; var but := H.global_position + Vector3(0, 1.7, 0) + H.velocity * clampf(l / 26.0, 0, .6) * .6; var d := but - p; var tv := d.length() / 26.0; j.v = d / tv + Vector3(0, 9.0 * tv * .5, 0); G.son("fleche", p, 0)
	arme.visible = false; get_tree().create_timer(.9).timeout.connect(func() -> void: if is_instance_valid(self) and arme and etat != "mort": arme.visible = true)
func pare() -> void:
	posture = 0; change("brise"); h.joue("Idle_Shield_Break", .06, .8, true); h.set_p("lisere", 1.4); recul = global_basis.z * 5
func frappe(d: float, de: Vector3, ty: String) -> bool:
	if etat in ["mort", "tenu"]: return false
	if Ultime.retient(self, d, ty): return true
	var v := global_position - de; v.y = 0; var u := v.normalized(); var p := global_position + Vector3(0, 1.25 * ech, 0) - u * rayon
	if not eveille: d *= 1.6; reveille()
	if type == "bouclier" and etat not in ["brise", "terre", "touche", "vol"] and ty not in ["lourd", "envol", "air", "ecrase"] and (-global_basis.z).dot(-u) > .25 and etat != "attaque":
		posture += 16 if ty == "leger" else 34; recul = u * 5; G.son("impact_armure", p, 0, 1.25); Fx.etincelles(niveau, p, 10, Color(1, .85, .5), 7, -u); h.joue("Shield_OneShot", .05, 1.0, true)
		if posture >= 48: pare(); G.son("parade", p, 0, .7)
		return true
	if etat == "brise": d *= 1.5
	pv -= d; _barre = 3.0; h.flash = 1.0; Fx.impact(niveau, p, -u, mat_i, 1.0 if ty == "leger" else 1.7); G.son(son_i, p, 0 if ty == "leger" else 3, 1.0 if ty == "leger" else .8); posture += d
	if pv <= 0:
		# touché à mort en plein vol : il ne tombe qu'une fois au sol, on peut encore le suivre
		if ty in ["envol", "air"] and type != "colosse" and _jongle < 4 and G.heros is Heros and not (G.heros is Fin) and G.heros.etat in ["attaque", "aerien"]: _jongle += 1; pv = -.5; _envole(u, ty); return true
		_meurt(u, ty); return true
	if type == "colosse" and ty not in ["lourd", "envol", "air", "ecrase"] and posture < 42: return true
	if etat == "vol" and ty in ["leger", "fort", "rayon"]: ty = "air"
	if ty in ["lourd", "envol", "air", "ecrase"]: _envole(u, ty); h.set_p("lisere", .25); return true
	else: posture = 0.0 if type == "colosse" else posture; change("touche"); recul = u * (4.5 if ty == "leger" else 9.0); h.joue(["Hit_Chest", "Hit_Head"].pick_random(), .04, .85, true)
	h.set_p("lisere", .25); return true
func _envole(u: Vector3, ty: String) -> void:
	# arraché du sol : il part, il tourne, il cogne ce qu'il rencontre
	if etat != "vol": _vol_t = 0.0; h.joue("Projete", .06, 1.1, true)
	if jeton: jeton = false; niveau.jetons -= 1
	var lourd := .62 if type == "colosse" else 1.0; etat = "vol"; t = 0.0; _porte = false; _releve = false; _smash = ty == "ecrase"; recul = Vector3.ZERO; floor_snap_length = 0.0; collision_mask = 1
	match ty:
		"envol": velocity = u * 2.6 + Vector3(0, 13.4 * lourd, 0)
		"lourd": velocity = u * 17.0 * lourd + Vector3(0, 8.0 * lourd, 0)
		"air": velocity = u * 1.6 + Vector3(0, 5.6, 0)
		"ecrase": velocity = u * 5.0 + Vector3(0, -40.0, 0)
func _plane(dt: float) -> void:
	_vol_t += dt; _cog -= dt; var g := 21.0 if velocity.y > 0 else 25.0; if _smash: g = 40.0
	velocity.y -= g * dt; velocity.x = move_toward(velocity.x, 0, dt * 2.5); velocity.z = move_toward(velocity.z, 0, dt * 2.5); var v0 := velocity; move_and_slide(); var hv := Vector2(v0.x, v0.z).length()
	if Engine.get_physics_frames() % 5 == 0 and v0.length() > 9: Fx.fumee(niveau, global_position + Vector3(0, 1, 0), 1, 1.1, niveau.c_poussiere, .6, .5, .2, .2, 0, .3)
	if is_on_wall() and hv > 8.5 and _cog <= 0:
		# contre un mur : la pierre garde la marque
		_cog = .5; var n := get_wall_normal(); var p := global_position + Vector3(0, 1.1, 0) - n * rayon; G.son("impact_pierre", p, 4, .8); G.son(son_i, p, 1, .8); G.tremble(.4, 30); Fx.eclats(niveau, p, 12, "falaise", 8, .18, n); Fx.fumee(niveau, p, 8, 1.7, niveau.c_poussiere, 1.1, 3, .5, .2, 0, .5); CosFx.disque(niveau, p, n, 3.4, .35, Color(.95, .88, .74), 1.2); velocity = n * 4.0 + Vector3(0, 3.0, 0); pv -= 16.0; h.flash = 1.0
		if pv <= 0: _meurt(n, "lourd"); return
	if hv > 9.0 and _cog <= 0:
		for x in niveau.gardes: if is_instance_valid(x) and x != self and x.etat not in ["mort", "tenu", "vol"] and x.global_position.distance_to(global_position) < 2.0: _cog = .4; x.frappe(18.0, global_position - v0 * .1, "envol"); G.arret(.04); break
	if global_position.y < niveau.y_mort: pv = 0; change("mort"); tombe.emit(self); queue_free(); return
	if is_on_floor() and t > .10 or _vol_t > 6.0:
		floor_snap_length = .5; collision_mask = 1 | 2 | 4; if _smash: _smash = false; _ecrase(); pv -= 14.0
		else: G.son("atterrissage", global_position, -2, 1.1); Fx.fumee(niveau, global_position, 7, 1.6, niveau.c_poussiere, .9, 3, .5, .15, 0, .42)
		if pv <= 0: _meurt(Vector3.ZERO, "leger"); return
		change("terre"); t = .45; _releve = false; velocity = Vector3.ZERO; h.couche(.10)
func _ecrase() -> void:
	var p := global_position; G.son("onde_choc", p, 2, .9); G.son("impact_pierre", p, 3, .7); G.tremble(.7, 80); Fx.onde(niveau, p, 6, Color(.95, .88, .74), .45); Fx.fumee(niveau, p, 13, 2.4, niveau.c_poussiere, 1.4, 6, .9, .2, 0, .5); Fx.eclats(niveau, p, 14, "falaise", 9, .24); FxU.rose(niveau, p, 4.4, 5, 3.5)
	for x in niveau.gardes: if is_instance_valid(x) and x != self and x.etat not in ["mort", "tenu", "vol"] and x.global_position.distance_to(p) < 4.6: x.frappe(20.0, p, "envol")
func tiens() -> void:
	# pris par le Rocher : plus rien ne lui appartient
	if not eveille: eveille = true
	change("tenu"); collision_layer = 0; collision_mask = 0; velocity = Vector3.ZERO; recul = Vector3.ZERO; h.set_p("lisere", .9); if arme: arme.visible = type == "colosse"
func fini(v: Vector3) -> void:
	if etat == "mort": return
	if h.actuel in ["Transperce", "Pris"]: h.joue("Death01", .22, 1.3, true)
	pv = 0; change("mort"); t = .55; collision_layer = 0; collision_mask = 1; velocity = v; h.set_p("c_lueur", Color(1, .72, .3) if not (self is Givre) else Color(.55, .80, 1.0)); G.son(son_m, global_position, 0); G.sv.morts = int(G.sv.get("morts", 0)) + 1; tombe.emit(self)
func _meurt(u: Vector3, ty: String) -> void:
	change("mort"); collision_layer = 0; collision_mask = 1; var enl := ty in ["lourd", "envol", "air", "ecrase"]; velocity = u * (6 if ty == "leger" else 14) + Vector3(0, 3 if ty != "leger" else 0, 0)
	if enl: velocity = u * (13.0 if ty == "lourd" else 5.0) + Vector3(0, {"lourd": 7.0, "envol": 11.0, "air": 5.0, "ecrase": -34.0}[ty], 0)
	if ty == "ecrase": _smash = true
	h.set_p("c_lueur", Color(1, .72, .3)); h.joue("Projete" if enl else "Death01", .06, 1.35 if not enl else 1.0, true); G.son(son_m, global_position, 0); G.sv.morts = int(G.sv.get("morts", 0)) + 1; tombe.emit(self)
func _lueurs() -> void:
	var o := Orbe.new(); o.v = lueur_v * (2.5 if type == "colosse" else 1.0); niveau.add_child(o); o.global_position = global_position + Vector3(0, .8, 0); Fx.etincelles(niveau, global_position + Vector3(0, .6, 0), 26, Color(1, .75, .35), 5); Fx.lumiere(niveau, global_position + Vector3(0, 1, 0), Color(1, .75, .35), 3, 7, .8)
class Javelot extends Node3D:
	func _enter_tree() -> void: add_to_group("arretable")
	var v := Vector3.ZERO; var niveau: Node; var source: Node; var deg := 11.0; var t := 0.0; var plante := false; var renvoye := false
	func _ready() -> void: var m: Node3D = (load("res://assets/chars/lance.glb") as PackedScene).instantiate(); add_child(m); Mats.applique(m); m.rotation.x = -PI / 2; m.scale = Vector3.ONE * .95; top_level = true; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	func _physics_process(dt: float) -> void:
		t += dt
		if plante:
			if t > 5: queue_free()
			return
		v.y -= 9.0 * dt; var a := global_position; var b := a + v * dt; look_at(b + v * .01, Vector3.UP if absf(v.normalized().y) < .98 else Vector3.RIGHT); var H := G.heros as Heros
		if renvoye:
			for g in get_tree().get_nodes_in_group("cible"):
				if g.global_position.distance_to(b - Vector3(0, 1, 0)) < 1.6 + g.rayon: g.frappe(35, a, "lourd"); queue_free(); return
		elif H and is_instance_valid(H) and (b - (H.global_position + Vector3(0, 1.6, 0))).length() < 1.35:
			var r := H.recoit(deg, a, "leger", null)
			if r == "pare": renvoye = true; var c: Vector3 = source.global_position + Vector3(0, 1.4, 0) if is_instance_valid(source) else a - v; v = (c - a).normalized() * 40; t = 0; return
			if r != "esquive": queue_free(); return
		var q := PhysicsRayQueryParameters3D.create(a, b, 1); var hit := get_world_3d().direct_space_state.intersect_ray(q)
		if hit: global_position = hit.position - v.normalized() * .5; plante = true; t = 0; G.son("impact_pierre", hit.position, -8, 1.3); Fx.fumee(niveau, hit.position, 3, .6, niveau.c_poussiere, .5, 1, .1, .3, 0, .4); return
		global_position = b
		if t > 5: queue_free()
class Orbe extends Node3D:
	# lueur arrachée : file vers le Rocher
	var v := 10.0; var t := 0.0; var vel := Vector3.ZERO; var m: MeshInstance3D
	func _ready() -> void:
		m = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.1, 1.3); m.mesh = q; var s := ShaderMaterial.new(); s.shader = load("res://shaders/lueur.gdshader"); s.set_shader_parameter("bruit", Fx.bruit()); m.material_override = s; add_child(m); vel = Vector3(randf_range(-2, 2), 5, randf_range(-2, 2)); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	func _process(dt: float) -> void:
		t += dt; var H := G.heros as Heros; if H == null or not is_instance_valid(H): return
		var b := H.global_position + Vector3(0, 2.0, 0); var d := b - global_position
		if t < .55: vel = vel.move_toward(Vector3(0, .6, 0), dt * 9)
		else: vel = vel.lerp(d.normalized() * minf(30, 8 + t * 14), 1 - exp(-dt * 7))
		global_position += vel * dt
		if t > .5 and d.length() < 1.0 or t > 6: H.absorbe(v, global_position); queue_free()
