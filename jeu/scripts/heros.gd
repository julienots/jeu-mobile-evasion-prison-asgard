class_name Heros extends CharacterBody3D
# Le Rocher : déplacements, combat, lueur
signal mort
var _gauche := false
const ECH := 1.75
var h: Humain; var etat := "libre"; var t := 0.0; var pv := 100.0; var souffle := 0.0; var cap := 0.0; var actif := true; var niveau: Node
var combo := 0; var _file := ""; var _file_t := 0.0; var _touches := []; var _frappe := {}; var _porte := false; var _plein := 0.0; var _sol_t := 0.0; var _chute_v := 0.0; var invuln := 0.0; var charge := 0.0; var appui := false
var parade_t := 99.0; var tient_garde := false; var garde := false; var cible: Node3D = null; var _pas := 0.0; var sur := Vector3.ZERO; var _sur_t := 0.0; var recul := Vector3.ZERO; var dernier_combat := 99.0; var _loco := ""; var _bas_t := 0.0; var visc := 1.0; var stats := {"morts": 0}
# anim, vitesse, instant du coup, dégâts, portée, demi-arc, élan, enchaînement possible à, fin, main
const COUPS := [["Punch_Jab", 1.25, .15, 10.0, 3.6, 1.0, 5.5, .30, .55, "hand_l"], ["Punch_Cross", 1.25, .20, 12.0, 3.7, 1.0, 6.5, .40, .66, "hand_r"], ["Melee_Hook", 1.0, .24, 20.0, 3.9, 1.35, 7.5, .44, .85, "hand_r"], ["Uppercut", 1.05, .255, 18.0, 3.9, 1.35, 7.0, .36, .80, "hand_r"]]
const AIR := [["Air_pied", 1.05, .185, 14.0, .27, .50, "foot_r"], ["Air_poing", 1.0, .175, 16.0, .28, .48, "hand_r"], ["Air_marteau", 1.0, .335, 30.0, .52, .70, "hand_l"]]
const DEGRES := ["", "Roche", "Fissure", "Séisme", "Cataclysme", "Millionième"]
var U: Ultime; var gabarit := 1.0; var rage := 0.0; var _rage_t := 0.0; var _hist := []; var contre := 0.0; var _fente_t := 0.0; var a_achever: Garde = null; var _ach_t := 0.0; var _ach_der := ""; var _cap_ach := 0.0; var _sil: Array = []
func _init() -> void:
	collision_layer = 2; collision_mask = 1 | 4; floor_snap_length = .55; floor_max_angle = deg_to_rad(52); safe_margin = .02
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = .62; s.height = 3.0; c.shape = s; c.position.y = 1.5; add_child(c)
	h = Humain.new("heros", ECH); add_child(h); h.avec_ik(self); h.joue("Idle_Loop", 0); G.heros = self
func _ready() -> void:
	pv = float(G.sv.pv_max); sur = global_position; U = Ultime.new(self); add_child(U)
	for o in ["hand_l", "hand_r", "foot_r"]: var s := CosFx.Sillage.new(func() -> Vector3: return get_global_transform_interpolated() * (global_transform.affine_inverse() * h.os_monde(o)), .15, 12); add_child(s); _sil.append([o, s])
func centre_() -> Vector3: return global_position + Vector3(0, 1.75 * gabarit, 0)
func force() -> float: return float(G.sv.force) * (1.0 + .08 * floorf(rage)) * (2.0 if contre > 0 else 1.0) * (1.8 if U and U.geant() else 1.0)
func dir_stick() -> Vector3:
	if not actif or G.ui == null: return Vector3.ZERO
	var s: Vector2 = G.ui.stick; if s.length() < .12: return Vector3.ZERO
	var y: float = G.cam.lacet; return (Basis(Vector3.UP, y) * Vector3(s.x, 0, s.y)).limit_length(1.0)
func appuie(b: String) -> void:
	# mémoire d'appui : un coup demandé un peu tôt part quand même
	if not actif: return
	if b == "frappe": appui = true
	if b == "parade": tient_garde = true
	_file = b; _file_t = .32
func relache(b: String) -> void:
	if b == "frappe": appui = false
	if b == "parade": garde = false; tient_garde = false
func vise(portee := 9.0) -> Node3D:
	var d := dir_stick(); var best: Node3D = null; var bs := 1e9; if d.length() < .2: d = -global_basis.z
	for e in get_tree().get_nodes_in_group("cible"):
		if e.etat == "mort": continue
		var v: Vector3 = e.global_position - global_position; if absf(v.y) > 4.5: continue
		v.y = 0; var l: float = v.length() - e.rayon; if l > portee: continue
		var a := d.angle_to(v); if a > 2.3 and l > 3.0: continue
		var s: float = l + a * 2.6
		if s < bs: bs = s; best = e
	return best
func _tourne(v: Vector3, k: float, dt: float) -> void:
	if v.length() < .05: return
	cap = lerp_angle(cap, atan2(-v.x, -v.z), 1.0 - exp(-k * dt)); rotation.y = cap
func change(e: String) -> void: etat = e; t = 0.0; _porte = false; _touches.clear()
var _vh := Vector3.ZERO   # vitesse voulue, sans le recul (sinon le recul s'ajoute à lui-même)
func _physics_process(dt: float) -> void:
	t += dt; _file_t -= dt; invuln -= dt; parade_t += dt; dernier_combat += dt; if _file_t < 0: _file = ""
	if etat == "fige": velocity.x = 0; velocity.z = 0; if not is_on_floor() and not freeze_y: velocity.y -= 24 * dt; move_and_slide()
	if etat == "fige": return
	var d := dir_stick(); var au_sol := is_on_floor(); _sol_t = 0.0 if au_sol else _sol_t + dt; var v := _vh if recul != Vector3.ZERO else Vector3(velocity.x, 0, velocity.z)
	match etat:
		"libre": v = _libre(d, v, au_sol, dt)
		"attaque": v = _attaque(d, v, dt)
		"charge": v = _charge(d, v, dt)
		"aerien": v = _aerien(v, dt)
		"acheve": v = _acheve(v, dt)
		"ultime": v = U.pas(v, dt)
		"eruption": v = _eruption(v, dt)
		"esquive":
			var k := t / .74; v = -global_basis.z * lerpf(15.5, 5.5, clampf(k * 1.15, 0, 1))
			if k > .84: change("libre")
		"parade": v = _parade(d, v, dt)
		"touche":
			v = v.move_toward(Vector3.ZERO, 26 * dt)
			if t > .42 or (t > .22 and _file == "esquive"): change("libre")
		"terre":
			v = v.move_toward(Vector3.ZERO, 14 * dt)
			if t > 1.0: change("libre")
		"atterri":
			v = v.move_toward(d * 4, 30 * dt)
			if t > .28 or d.length() > .3 and t > .10: change("libre")
		"action", "mort": v = v.move_toward(Vector3.ZERO, 40 * dt)
	_rager(dt); _vh = v; recul = recul.move_toward(Vector3.ZERO, 30 * dt); velocity.x = v.x + recul.x; velocity.z = v.z + recul.z
	if not au_sol and etat != "aerien": velocity.y -= (30.0 if velocity.y < 0 else 24.0) * dt; velocity.y = maxf(velocity.y, -46.0); _chute_v = velocity.y
	var avant := _chute_v; var etait := au_sol; var p0 := global_position; move_and_slide(); _degage(d, p0, dt)
	if is_on_floor() and not etait and etat in ["libre", "saut"]: _pose(avant)
	_apres(dt)
var freeze_y := false; var _coince := 0.0
func _degage(d: Vector3, p0: Vector3, dt: float) -> void:
	# secours : pris dans un décor, on le repose sur son dernier appui sûr
	_coince = _coince + dt if d.length() > .5 and etat == "libre" and p0.distance_to(global_position) < .3 * dt else 0.0
	if _coince < 1.4: return
	_coince = 0.0; var tf := global_transform; tf.origin.y += .35
	var libre := 0
	for i in 8: var a := i * TAU / 8; if not test_move(tf, Vector3(sin(a), 0, cos(a)) * .7): libre += 1
	if libre > 0 and test_move(global_transform, Vector3(0, .3, 0)) == false and velocity.length() < 3: return
	if libre > 0: global_position.y += .35; reset_physics_interpolation(); return
	global_position = sur + Vector3(0, .3, 0); reset_physics_interpolation()
func _pose(v: float) -> void:
	_chute_v = 0.0; if v < -3.0: h.ik.tasse(-v)
	if v < -9.0: G.son("atterrissage", global_position, 0.0 if v < -16 else -6.0); Fx.fumee(niveau, global_position, 7, 1.5, Color(.5, .46, .40), .9, 3.2, .5, .15, 0, .38)
	if v < -15.0: G.tremble(.35 if v > -24 else .6, 40)
	if v < -11.0 and etat == "libre": change("atterri"); h.joue("NinjaJump_Land" if v < -22 else "Jump_Land", .06, 1.6, true)
func _apres(dt: float) -> void:
	if is_on_floor() and etat == "libre":
		_sur_t += dt
		if _sur_t > .5 and niveau and niveau.has_method("sol_sur") and niveau.sol_sur(global_position): sur = global_position; _sur_t = 0.0
	if niveau and not _chute and global_position.y < niveau.y_mort: _tombe()
	var hv := Vector2(velocity.x, velocity.z).length(); h.ik.pieds = is_on_floor() and hv < 11.5 and etat in ["libre", "parade", "charge", "atterri"]; h.ik.vitesse = hv
	var ds := dir_stick(); h.vie.w_vise = move_toward(h.vie.w_vise, 1.0 if ds.length() > .2 and etat == "libre" else 0.0, dt * 5); if ds.length() > .2: h.vie.vise = clampf(wrapf(atan2(-ds.x, -ds.z) - cap, -PI, PI) * .8, -.95, .95)
	var vent := global_basis.inverse() * Vector3(velocity.x, velocity.y * .6, velocity.z) * -.030; vent = Vector3(-vent.x, vent.y, -vent.z).limit_length(.42); h.m_voile.set_shader_parameter("vent", vent)
	h.m_voile.set_shader_parameter("force", 1.0 + souffle * .012)
	h.ik.w_regard = move_toward(h.ik.w_regard, 1.0 if cible and is_instance_valid(cible) and etat in ["libre", "parade"] and cible.global_position.distance_to(global_position) < 14 else 0.0, dt * 3); if cible and is_instance_valid(cible): h.ik.regard = cible.global_position + Vector3(0, 2, 0)
	if cible and (not is_instance_valid(cible) or cible.etat == "mort" or cible.global_position.distance_to(global_position) > 22): cible = null
	if cible == null and Engine.get_physics_frames() % 12 == 0: cible = vise(12.0)
var _chute := false
func _tombe() -> void:
	_chute = true; pv = maxf(1.0, pv - 15.0); velocity = Vector3.ZERO; recul = Vector3.ZERO; if G.ui: G.ui.voile_noir(.25, .35)
	await get_tree().create_timer(.25).timeout
	if not is_inside_tree(): return
	global_position = sur + Vector3(0, .4, 0); reset_physics_interpolation(); velocity = Vector3.ZERO; _chute = false; if etat != "mort": change("libre")
func _libre(d: Vector3, v: Vector3, au_sol: bool, dt: float) -> Vector3:
	var m := d.length(); _plein = _plein + dt if m > .93 else 0.0
	var vm := 0.0
	if m > .12: vm = lerpf(1.8, 6.4, clampf((m - .15) / .6, 0, 1))
	if _plein > .55 and dernier_combat > 1.5: vm = 10.8
	vm *= visc * lerpf(1.0, 1.35, clampf((gabarit - 1.0) / 1.4, 0, 1)) * (1.15 if Ultime.arrete else 1.0)
	var but := d.normalized() * vm; v = v.move_toward(but, (46.0 if au_sol else 15.0) * dt)
	if m > .12: _tourne(d, 11.0 if au_sol else 5.0, dt)
	# actions
	if _file == "saut" and (_sol_t < .13): _file = ""; velocity.y = 10.6 * lerpf(1.0, 1.3, clampf((gabarit - 1.0) / 1.4, 0, 1)); _sol_t = 9; h.joue("Jump_Start", .06, 1.5, true); G.son("saut", global_position, -4); floor_snap_length = 0.0; _saut_t = .15; return v
	_saut_t -= dt; if _saut_t < 0: floor_snap_length = .55
	if au_sol or _sol_t < .1:
		if _file == "frappe":
			_file = ""
			if a_achever and is_instance_valid(a_achever): _achever(a_achever)
			else: _lance_coup(0)
			return v
		if _file == "esquive": _file = ""; _esquive(d); return v
		if _file == "parade": _file = ""; garde = tient_garde; parade_t = 0.0; change("parade"); h.joue("Sword_Block", .07, 1.4, true); return v
		if _file == "eruption" and souffle >= 100.0: _file = ""; U.lance(); return v
	elif _file == "frappe" and _sol_t > .1:
		_file = ""; var e := _en_vol(9.0)
		if e: cible = e; _lance_air(0)
		else: _plonge()
		return v
	_anime(Vector2(v.x, v.z).length(), au_sol, dt); return v
var _saut_t := 0.0
func _anime(hv: float, au_sol: bool, dt: float) -> void:
	if not au_sol and _sol_t > .12:
		if velocity.y < 2.0 and h.actuel != "Jump_Loop": h.joue("Jump_Loop", .25)
		return
	if not au_sol: return
	var a := "Idle_Loop"; var ref := 1.0
	if hv > 8.2: a = "Sprint_Loop"; ref = 7.3 * ECH
	elif hv > 3.3: a = "Jog_Fwd_Loop"; ref = 4.4 * ECH
	elif hv > .35: a = "Walk_Loop"; ref = 1.05 * ECH
	if a != h.actuel:
		var ph := h.prog() if _loco != "" and h.actuel == _loco else 0.0; h.joue(a, .2 if a != "Idle_Loop" else .26, 1.0)
		if a != "Idle_Loop" and ph > 0: h.ap.seek(ph * h.ap.current_animation_length)
		_loco = a if a != "Idle_Loop" else ""
	h.ap.speed_scale = clampf(hv / (ref * gabarit), .4, 1.8) if a != "Idle_Loop" else 1.0
	if a != "Idle_Loop":
		var p := h.prog(); var av := fposmod(p - .08, 1.0); var ap_ := fposmod(_pas - .08, 1.0)
		if (av >= .5 and ap_ < .5) or (av < .5 and ap_ >= .5): _pied(hv)
		_pas = p
func _pied(hv: float) -> void:
	if U and U.geant(): U.pas_geant(); return
	if niveau and niveau.has_method("trace"): _gauche = not _gauche; niveau.trace(global_position + global_basis.x * (-.24 if _gauche else .24), cap, _gauche, hv)
	var s := "pierre"; if niveau and niveau.has_method("matiere"): s = niveau.matiere(global_position)
	G.son("pas_" + (s if G.a_son("pas_" + s) else "pierre"), global_position, -9.0 if hv < 3.3 else (-5.0 if hv < 8 else -1.5), .92)
	if s == "eau": Fx.gerbe(niveau, global_position + global_basis.x * (-.24 if _gauche else .24), .7 if hv < 5 else 1.25)
	elif s == "neige" and hv > 3.0: Fx.poudre(niveau, global_position, -global_basis.z, .6 if hv < 8 else 1.2)
	elif hv > 5: Fx.fumee(niveau, global_position, 2 if hv < 8 else 4, .9, niveau.c_poussiere, .7, 1.4, .3, .25, 0, .28)
	if hv > 8.2: G.tremble(.10)
func _esquive(d: Vector3) -> void:
	if d.length() > .15: cap = atan2(-d.x, -d.z); rotation.y = cap
	change("esquive"); invuln = .46; h.joue("Roll", .06, 2.0, true); G.son("ruee", global_position, -3); Fx.fumee(niveau, global_position + Vector3(0, .4, 0), 6, 1.3, Color(.10, .09, .08), .7, 1.6, .5, .3, 0, .5)
func _lance_coup(n: int) -> void:
	combo = n; var c: Array = COUPS[n]; change("attaque"); _frappe = {"a": c}; var e := vise(6.5); if e: cible = e
	h.joue(c[0], .07, c[1], true); G.son("coup_vide", global_position, -3, 1.0 - n * .08); charge = 0.0; dernier_combat = 0.0
func _attaque(d: Vector3, v: Vector3, dt: float) -> Vector3:
	var c: Array = _frappe.a; var tc: float = c[2] / c[1]; var but := d; _traine(c[9], t > tc * .4 and t < tc + .10)
	if cible and is_instance_valid(cible) and cible.etat != "mort":
		var e := cible.global_position - global_position; e.y = 0; var l: float = e.length() - cible.rayon
		if l < 7.5: but = e.normalized()
		if t < tc: _tourne(but, 22, dt); v = but * (minf(c[6] * 1.6, maxf(0.0, l - 1.15 * gabarit) / maxf(tc - t, .04)) if l < 7.5 else c[6] * .7)
		else: v = v.move_toward(Vector3.ZERO, 70 * dt)
	else:
		if t < tc: _tourne(but, 14, dt); v = -global_basis.z * c[6] * (.9 if d.length() > .2 else .35)
		else: v = v.move_toward(Vector3.ZERO, 70 * dt)
	# maintien : coup lourd
	if appui and combo == 0 and t > .20 and not _porte and charge >= 0: 
		charge += dt
		if t > .24 and _porte == false and tc > 9: pass
	if t >= tc and not _porte:
		_porte = true; var ok := _coup(c[3] * force(), c[4] * (1.5 if Ultime.arrete else 1.0) * lerpf(1.0, 2.1, clampf((gabarit - 1.0) / 1.4, 0, 1)), c[5] if not Ultime.arrete else PI, (["leger", "leger", "fort", "envol"][combo] if not U.geant() else "envol"), h.os_monde(c[9])); if combo == 3 and ok: G.lent(.45, .16); FxU.gerbe_arcs(niveau, global_position - global_basis.z * 1.6, 3.4, 5, .10, .26)
		if U.geant(): var pg := global_position - global_basis.z * 3.6; Fx.onde(niveau, pg, 7, Color(.95, .88, .74), .4); Fx.fumee(niveau, pg, 9, 2.8, niveau.c_poussiere, 1.3, 6, 1.4, .3, 0, .45); Fx.eclats(niveau, pg, 9, "falaise", 9, .26); G.son("onde_choc", pg, 1, .8); G.tremble(.55, 40)
		if combo == 2 and bool(G.sv.boss): var pz := global_position - global_basis.z * 3.4; _zone(pz, 4.6, 14 * force(), "fort"); Fx.onde(niveau, pz, 6, Color(.95, .88, .74), .45); Fx.fumee(niveau, pz + Vector3(0, 1.5, 0), 10, 1.8, Color(.04, .035, .03), .8, 7, .5, .2, 0, .8); G.son("onde_choc", pz, -3, 1.3)
	if appui and t > .34 and combo == 0: change("charge"); h.joue("Sword_Attack", .16, .55, true); charge = 0.0; G.son("coup_lourd_charge", global_position, -4); return v
	if combo == 2 and t > .47 / c[1] and h.actuel == "Melee_Hook": h.joue("Melee_Hook_Rec", .08, 1.15)
	if t > c[7]:
		if _file == "frappe":
			_file = ""; var e := _en_vol(9.0)
			if a_achever and is_instance_valid(a_achever): _achever(a_achever)
			elif combo == 3 and e: cible = e; _lance_air(0)
			else: _lance_coup((combo + 1) % 4)
			return v
		if _file == "esquive": _file = ""; _esquive(d); return v
		if _file == "parade": _file = ""; garde = tient_garde; parade_t = 0; change("parade"); h.joue("Sword_Block", .07, 1.4, true); return v
		if _file == "saut": change("libre"); return v
	if t > c[8] or (t > c[7] + .08 and d.length() > .4): change("libre")
	return v
func _charge(d: Vector3, v: Vector3, dt: float) -> Vector3:
	# bras armé : on tient, on relâche, le sol s'ouvre
	charge = minf(1.0, charge + dt / .75); _tourne(d if d.length() > .2 else (cible.global_position - global_position if cible and is_instance_valid(cible) else -global_basis.z), 7, dt)
	if h.temps() > .30: h.ap.speed_scale = 0.02
	h.set_lueur(1.0 + charge * 2.5)
	if Engine.get_physics_frames() % 5 == 0: Fx.fumee(niveau, h.os_monde("hand_r"), 1, .55 + charge * .5, Color(.05, .045, .04), .5, 1.2, .1, .6, 0, .8)
	if _file == "esquive": _file = ""; h.set_lueur(1.0); _esquive(d); return v
	if not appui: _plonge(); return v
	return v.move_toward(d * 1.8, 30 * dt)
func _plonge() -> void:
	# frappe au sol, à pied ou depuis un saut
	change("eruption"); _frappe = {"type": "sol", "c": clampf(charge, .25 if is_on_floor() else .7, 1.0), "air": not is_on_floor()}; if is_on_floor(): velocity.y = 8.2; floor_snap_length = 0; h.joue("NinjaJump_Start", .08, 1.9, true)
	else: velocity.y = -26; h.joue("NinjaJump_Idle_Loop", .1)
	_saut_t = .2; dernier_combat = 0.0; G.son("saut", global_position, -2, .8)
func _lance_eruption() -> void:
	change("eruption"); _frappe = {"type": "eruption"}; souffle = 0.0; invuln = 1.4; h.joue("Spell_Simple_Enter", .1, .8, true); G.son("lueur_absorption", global_position, 2, .7); G.ralenti = .7; G.cam.serre = .8; dernier_combat = 0.0
func _eruption(v: Vector3, dt: float) -> Vector3:
	if _frappe.type == "sol":
		if not _porte:
			velocity.y -= 34 * dt if t > .12 else 0.0
			if t > .14 and is_on_floor() or t > 1.6:
				_porte = true; t = 0.0; h.set_lueur(1.0); h.joue("NinjaJump_Land", .04, 1.35, true); h.ap.seek(.12); var c: float = _frappe.c; var p := global_position - global_basis.z * 1.0
				_zone(p, (4.2 + 3.2 * c) * lerpf(1.0, 1.8, clampf((gabarit - 1.0) / 1.4, 0, 1)), (22 + 26 * c) * force(), "envol"); FxU.rose(niveau, p, 3.0 + 4.0 * c, 2 + int(3 * c), 3.5); G.son("onde_choc", p, 1); G.son("impact_pierre", p, 0, .8); G.tremble(.45 + .4 * c, 60 + int(50 * c)); G.arret(.05)
				Fx.onde(niveau, p, 5.0 + 3.5 * c, Color(.95, .88, .74), .5); Fx.fumee(niveau, p, 16, 2.2, niveau.c_poussiere, 1.5, 6.0, 1.0, .25, 0, .5); Fx.eclats(niveau, p, 18, "falaise", 8.0, .24); return Vector3.ZERO
			return v.move_toward(-global_basis.z * 5.0, 30 * dt)
		if t > .55 or (t > .3 and (_file != "" or dir_stick().length() > .5)): change("libre")
		return Vector3.ZERO
	# éruption de lueur noire : la jauge pleine
	if not _porte and t > .5:
		_porte = true; G.ralenti = 1.0; G.cam.serre = 0.0; h.joue("Spell_Simple_Shoot", .06, .7, true); var p := global_position; _zone(p, 13.0, 66 * force(), "envol"); FxU.encre(niveau, p + Vector3(0, 1.6, 0), .13); FxU.gerbe_arcs(niveau, p, 13.0, 10, .24, .5); FxU.rose(niveau, p, 11.0, 6, 5.0); CosFx.choc(niveau, p + Vector3(0, 1.6, 0), 13, .6, Color(1, .92, .78), .3, 1.3, 2.4); Fx.eclats(niveau, p, 22, "falaise", 15, .32); G.cam.pousse = 16; G.son("mur_explosion", p, -2, 1.1); G.tremble(1.0, 180); G.arret(.08)
		for i in 3: Fx.onde(niveau, p + Vector3(0, i * .5, 0), 8.0 + i * 3.0, Color(.95, .88, .74), .5 + i * .18)
		Fx.fumee(niveau, p + Vector3(0, 1, 0), 30, 3.4, Color(.03, .027, .024), 1.5, 13.0, 1.4, .2, 0, .9); Fx.lumiere(niveau, p + Vector3(0, 2, 0), Color(1, .95, .85), 9, 18, .5)
	if t > 1.05: G.ralenti = 1.0; change("libre")
	return Vector3.ZERO
func _parade(d: Vector3, v: Vector3, dt: float) -> Vector3:
	if cible and is_instance_valid(cible): _tourne(cible.global_position - global_position, 14, dt)
	elif d.length() > .3: _tourne(d, 8, dt)
	if h.actuel == "Sword_Block" and h.temps() > .5: h.ap.speed_scale = .03
	if _file == "esquive": _file = ""; garde = false; _esquive(d); return v
	if _file == "frappe" and t > .1: _file = ""; garde = false; _lance_coup(0); return v
	if not garde and t > .28: change("libre")
	return v.move_toward(d * 1.6, 40 * dt)
func _coup(deg: float, portee: float, arc: float, type: String, p: Vector3) -> bool:
	var av := -global_basis.z; var ok := false
	for e in get_tree().get_nodes_in_group("frappable"):
		var v: Vector3 = e.global_position - global_position; if absf(v.y) > 3.6 * gabarit: continue
		v.y = 0; if v.length() - e.rayon > portee or (av.angle_to(v) > arc and v.length() - e.rayon > .6): continue
		if e.frappe(deg / (1.8 if U.geant() and Ultime.est_boss(e) else 1.0), global_position, type): ok = true
	if ok: _touche_bien(type, p); if not U.geant(): souffle = minf(100, souffle + (5 if type == "leger" else 9))
	if ok: G.arret(.045 if type == "leger" else .085); G.tremble(.22 if type == "leger" else .42, 18 if type == "leger" else 35)
	else:
		var q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 1.8, 0), global_position + Vector3(0, 1.8, 0) + av * 2.6, 1); var r := get_world_3d().direct_space_state.intersect_ray(q)
		if r: G.son("impact_pierre", r.position, -4); Fx.eclats(niveau, r.position, 6, "basalte", 4, .1, r.normal); Fx.fumee(niveau, r.position, 4, .8, niveau.c_poussiere, .7, 1.5, .2, .3, 0, .4); G.tremble(.15, 12)
	return ok
func _zone(p: Vector3, r: float, deg: float, type: String) -> void:
	for e in get_tree().get_nodes_in_group("frappable"):
		var v: Vector3 = e.global_position - p; if absf(v.y) < 5.0 and Vector2(v.x, v.z).length() - e.rayon < r: e.frappe(deg / (1.8 if U.geant() and Ultime.est_boss(e) else 1.0) * (1.0 - .4 * clampf(v.length() / r, 0, 1)), p, type)
func recoit(deg: float, de: Vector3, type := "leger", src: Node = null) -> String:
	# renvoie "pare", "bloque", "esquive" ou "touche"
	if etat in ["mort", "fige", "ultime", "acheve"]: return "esquive"
	if invuln > 0: 
		if etat == "esquive" and t < .24 and _fente_t <= 0: _fente()
		elif etat == "esquive" and t < .3: souffle = minf(100, souffle + 6)
		return "esquive"
	dernier_combat = 0.0; var v := de - global_position; v.y = 0; var face := -global_basis.z.dot(v.normalized()) > -.1
	if U and U.geant(): pv = maxf(1.0, pv - deg * .3); h.flash = .5; G.son("impact_pierre", global_position, 0, .7); Fx.eclats(niveau, centre_(), 5, "falaise", 6, .2, v.normalized()); invuln = .25; return "bloque"
	if etat == "parade" and face:
		if parade_t < .30 and type != "imparable":
			G.son("parade", global_position, 3); G.arret(.10); G.lent(.35, .35); G.tremble(.35, 45); monte(.45); contre = 1.6; souffle = minf(100, souffle + 18); var p := global_position + v.normalized() * 1.2 + Vector3(0, 2.1, 0)
			Fx.etincelles(niveau, p, 30, Color(1, .95, .85), 11, v.normalized()); Fx.onde(niveau, global_position + Vector3(0, 1.6, 0), 3.0, Color(1, .95, .85), .3); Fx.lumiere(niveau, p, Color(1, .95, .85), 6, 8, .25)
			if src and src.has_method("pare"): src.pare()
			return "pare"
		if type in ["leger", "fort"]:
			pv = maxf(1.0, pv - deg * .18); recul = -v.normalized() * 6; G.son("impact_pierre", global_position, 0, 1.2); G.tremble(.25, 25); Fx.etincelles(niveau, global_position + v.normalized() + Vector3(0, 2, 0), 8); return "bloque"
	rage = maxf(0.0, rage - .8); contre = 0.0; pv -= deg; h.flash = 1.0; G.son("impact_chair_pierre", global_position, 0); G.tremble(.4 if type == "leger" else .7, 60); G.arret(.05); invuln = .5; h.set_lueur(1.0); G.ralenti = 1.0
	Fx.fumee(niveau, global_position + Vector3(0, 2, 0), 8, 1.1, Color(.04, .035, .03), .9, 3.4, .3, .4, 0, .8); if G.ui: G.ui.coup_recu(de)
	if pv <= 0: _meurt(); return "touche"
	recul = -v.normalized() * (7 if type == "leger" else 15)
	if etat == "eruption": return "touche"
	if type == "leger": change("touche"); h.joue(["Hit_Chest", "Hit_Head"].pick_random(), .05, .9, true)
	else: change("terre"); h.joue("Hit_Knockback", .05, .8, true); invuln = 1.2
	return "touche"
func _meurt() -> void:
	rage = 0.0; if U: U.coupe()
	pv = 0; change("mort"); h.joue("Death01", .1, 1.0, true); actif = false; G.ralenti = .4; get_tree().create_timer(1.0, true, false, true).timeout.connect(func() -> void: G.ralenti = 1.0); mort.emit()
func absorbe(n: float, p: Vector3) -> void:
	pv = minf(float(G.sv.pv_max), pv + n); souffle = minf(100, souffle + 10); G.son("lueur_absorption", global_position, -3); h.set_lueur(2.6); get_tree().create_timer(.4).timeout.connect(func() -> void: h.set_lueur(1.0))
func fige(a := "Idle_Loop", fondu := .3) -> void:
	if U: U.coupe()
	if etat == "acheve" and _frappe.get("film", false): G.cam.rends(.05)
	if etat == "acheve" and _frappe.has("e") and is_instance_valid(_frappe.e): (_frappe.e as Garde).fini(Vector3.ZERO)
	if G.cam and is_instance_valid(G.cam): G.cam.serre = 0.0
	for s in _sil: s[1].on = false
	etat = "fige"; velocity = Vector3.ZERO; recul = Vector3.ZERO; h.joue(a, fondu); h.ik.pieds = false
func libere() -> void: change("libre"); actif = true; cap = rotation.y

# ------------------------------------------------ rage : on monte en variant, on redescend en traînant
func monte(k: float) -> void:
	var a := int(rage); rage = minf(5.0, rage + k); _rage_t = 0.0
	if int(rage) > a: G.son("rage", null, -4 + int(rage), .8 + .1 * int(rage), 0); h.set_lueur(2.4); var tw := create_tween(); tw.tween_method(h.set_lueur, 2.4, 1.0, .5); if int(rage) >= 3: FxU.gerbe_arcs(niveau, global_position, 2.6 + rage * .3, 5, .09, .3); CosFx.disque(niveau, centre_(), Vector3.UP, 3.6, .4, Color(.95, .88, .74), 1.0)
func _rager(dt: float) -> void:
	contre = maxf(0.0, contre - dt); _fente_t -= dt; _ach_t -= dt; _rage_t += dt; if _rage_t > 4.0 and rage > 0: rage = maxf(0.0, rage - dt * .30)
	if etat not in ["attaque", "aerien"]: _traine("", false)
	if rage >= 3.0 and etat != "fige" and randf() < dt * (rage - 1.5): var o: String = ["hand_l", "hand_r", "Head", "spine_03"].pick_random(); var a := h.os_monde(o); FxU.arc(niveau, a, a + Vector3(randf_range(-.8, .8), randf_range(-1.2, .5), randf_range(-.8, .8)), .035 + .012 * rage, .16, 1)
	if Engine.get_physics_frames() % 6 == 0: a_achever = _cherche_achever() if etat in ["libre", "attaque", "parade", "charge"] and is_on_floor() and actif and not Ultime.arrete and not U.geant() else null
func _touche_bien(type: String, p: Vector3) -> void:
	var cle := type + str(combo); var neuf: bool = not cle in _hist; _hist.push_front(cle); if _hist.size() > 3: _hist.resize(3)
	monte(.13 if neuf else .05); G.cam.pousse = {"leger": -1.5, "fort": -3.0, "envol": 6.0, "ecrase": 8.0}.get(type, -1.5)
	if contre > 0: contre = 0.0; G.son("bang", null, -4, .9); CosFx.disque(niveau, p, -global_basis.z, 5, .4, Color(1, .92, .78), 1.8); FxU.gerbe_arcs(niveau, global_position - global_basis.z * 2, 3.6, 6, .10, .3); G.arret(.08)
func _traine(os: String, on: bool) -> void:
	for s in _sil: s[1].on = on and s[0] == os
# ------------------------------------------------ esquive parfaite : le temps se fend
func _fente() -> void:
	_fente_t = 1.4; invuln = maxf(invuln, .7); contre = 1.8; souffle = minf(100, souffle + 14); monte(.35); G.lent(.30, .55); G.son("esquive_parfaite", null, 2); FxU.fantome(niveau, h); G.tremble(.2, 35); G.cam.pousse = 7.0
# ------------------------------------------------ combat aérien
func _en_vol(r: float) -> Garde:
	var b: Garde = null; var bd := r
	for g in get_tree().get_nodes_in_group("cible"): if g is Garde and g.etat == "vol" and g.global_position.distance_to(global_position) < bd: bd = g.global_position.distance_to(global_position); b = g
	return b
func _lance_air(n: int) -> void:
	combo = n; change("aerien"); _frappe = {"air": AIR[n]}; h.joue(AIR[n][0], .06, AIR[n][1], true); G.son("coup_vide", global_position, -2, 1.05 - n * .1); invuln = maxf(invuln, .45); dernier_combat = 0.0; floor_snap_length = 0.0; _saut_t = .3
	if n == 0: Fx.fumee(niveau, global_position, 9, 1.7, niveau.c_poussiere, .9, 4, .5, .2, 0, .45); G.son("saut", global_position, -2, .9)
func _aerien(v: Vector3, dt: float) -> Vector3:
	var c: Array = _frappe.air; var tc: float = c[2] / c[1]; _traine(c[6], t > tc * .35 and t < tc + .10); var ok: bool = cible != null and is_instance_valid(cible) and cible.etat != "mort"
	if ok:
		var e := cible.global_position - global_position; var pl := Vector3(e.x, 0, e.z); _tourne(pl, 26, dt)
		if t < tc:
			var but := cible.global_position - pl.normalized() * 1.75 + Vector3(0, -.15 if combo < 2 else 1.0, 0); var w := ((but - global_position) / maxf(tc - t, .05)).limit_length(30); velocity.y = w.y; v = Vector3(w.x, 0, w.z)
		else: v = v.move_toward(Vector3.ZERO, 90 * dt); velocity.y = move_toward(velocity.y, -1.2, 60 * dt)
	else: v = v.move_toward(Vector3.ZERO, 40 * dt); velocity.y = move_toward(velocity.y, -4.0, 40 * dt)
	if t >= tc and not _porte:
		_porte = true; var p := h.os_monde(c[6]); var ty := "air" if combo < 2 else "ecrase"; var fait := false
		for e in get_tree().get_nodes_in_group("frappable"):
			if e.etat != "mort" and e.global_position.distance_to(global_position) < 3.4 + e.rayon and e.frappe(c[3] * force(), global_position, ty): fait = true
		if fait: _touche_bien(ty, p); souffle = minf(100, souffle + 7); G.arret(.07 if combo < 2 else .12); G.tremble(.34 if combo < 2 else .6, 30); FxU.gerbe_arcs(niveau, p, 2.2, 4, .08, .22, false)
		if combo == 2: G.lent(.4, .16); CosFx.disque(niveau, p, Vector3.UP, 5, .35, Color(.95, .88, .74), 1.6)
	if t > c[4]:
		if _file == "frappe" and combo < 2 and ok: _file = ""; _lance_air(combo + 1); return v
		if _file == "esquive": _file = ""; change("libre"); _sol_t = .3; return v
	if t > c[5] or (is_on_floor() and t > .25): change("libre"); _sol_t = .3; velocity.y = minf(velocity.y, 1.0); h.joue("Jump_Loop", .2)
	return v
# ------------------------------------------------ mises à mort
func _cherche_achever() -> Garde:
	var b: Garde = null; var bd := 99.0
	for g in get_tree().get_nodes_in_group("cible"):
		if not (g is Garde) or g.etat in ["mort", "vol", "tenu", "garde"]: continue
		if g.etat != "brise" and (g.pv > g.pvm * .28 or _ach_t > 0): continue
		var v: Vector3 = g.global_position - global_position; if absf(v.y) > 1.6: continue
		v.y = 0; var l: float = v.length() - g.rayon; if l < 4.2 and l < bd: bd = l; b = g
	return b
func _achever(e: Garde) -> void:
	var L := ["traverse", "ecrase", "souleve"]; L.erase(_ach_der); if e.type == "colosse": L.erase("ecrase")
	var ty: String = L.pick_random(); if has_meta("ach"): ty = get_meta("ach")
	_ach_der = ty; a_achever = null; cible = e; change("acheve"); invuln = 3.0; dernier_combat = 0.0; var der := true
	for g in niveau.gardes: if is_instance_valid(g) and g != e and g.etat not in ["mort", "garde"] and g.global_position.distance_to(global_position) < 26: der = false
	var u := e.global_position - global_position; u.y = 0; u = u.normalized() if u.length() > .1 else -global_basis.z; _cap_ach = atan2(-u.x, -u.z); _frappe = {"e": e, "ty": ty, "u": u, "p": e.global_position, "ev": 0, "film": der and not G.cam.cine, "cote": [-1.0, 1.0].pick_random()}; e.tiens(); h.joue({"traverse": "Ach_traverse", "ecrase": "Ach_ecrase", "souleve": "Ach_souleve"}[ty], .07, 1.0, true); G.son("ruee", global_position, -2, .8); G.cam.serre = 1.0
	if ty == "ecrase": e.h.couche(.16); G.son("impact_chair_pierre", e.global_position, 0); Fx.impact(niveau, e.global_position + Vector3(0, 1.4, 0), u, e.mat_i, 1.0)
	elif ty == "souleve": e.h.joue("Pris", .16, 1.0, true)
func _acheve(v: Vector3, dt: float) -> Vector3:
	var e = _frappe.e; var u: Vector3 = _frappe.u; cap = lerp_angle(cap, _cap_ach, 1 - exp(-dt * 24)); rotation.y = cap; dernier_combat = 0.0
	if e == null or not is_instance_valid(e): _fin_acheve(); return Vector3.ZERO
	var g: Garde = e; var fin := {"traverse": 1.30, "ecrase": 1.10, "souleve": 1.72}[_frappe.ty] as float; g.rotation.y = lerp_angle(g.rotation.y, atan2(u.x, u.z), 1 - exp(-dt * 20))
	if _frappe.film: _plan_acheve(u)
	if _frappe.ev < 2:
		match _frappe.ty:
			"traverse":
				g.global_position = g.global_position.lerp(global_position + u * (1.55 + g.rayon * .3) + Vector3(0, .02, 0), 1 - exp(-dt * 18))
				if _frappe.ev == 0 and t >= .345: _frappe.ev = 1; g.h.joue("Transperce", .05, 1.0, true); var p := g.global_position + Vector3(0, 1.25 * g.ech, 0); _choc_acheve(p, u, g); FxU.gerbe_arcs(niveau, p + u, 3.2, 6, .10, .4, false); Fx.eclats(niveau, p + u * .6, 16, g.mat_i, 13, .13, u); CosFx.gerbe(niveau, p + u * .5, u, g.c_ecl, 26, 16, .5, .7, 6)
				if _frappe.ev == 1 and t > 1.02: _frappe.ev = 2; g.fini(u * 5)
			"ecrase":
				g.global_position = g.global_position.lerp(global_position + u * 1.05, 1 - exp(-dt * 16))
				if _frappe.ev == 0 and t >= .43: _frappe.ev = 1; var p := global_position + u * 1.0; _choc_acheve(p + Vector3(0, .4, 0), Vector3.UP, g); FxU.rose(niveau, p, 4.6, 5, 4.0); Fx.onde(niveau, p, 6, Color(.95, .88, .74), .45); Fx.fumee(niveau, p, 12, 2.2, niveau.c_poussiere, 1.3, 5, .8, .2, 0, .5); _souffle_autour(p, 5.0, 16.0, g)
				if _frappe.ev == 1 and t > .80: _frappe.ev = 2; g.fini(Vector3.ZERO)
			"souleve":
				var m := h.os_monde("hand_r"); var q := m - Vector3(0, 1.44 * g.ech, 0) + u * .10
				if t < 1.19: g.global_position = g.global_position.lerp(q if t > .16 else g.global_position, 1 - exp(-dt * 22))
				elif _frappe.ev == 0: g.global_position = g.global_position.lerp(global_position + u * 1.5 + Vector3(0, .05, 0), 1 - exp(-dt * 26)); if g.h.actuel != "Couche": g.h.couche(.08)
				if t > .55 and t < 1.1 and Engine.get_physics_frames() % 7 == 0: FxU.arc(niveau, m, g.h.os_monde("spine_02"), .05, .14, 1)
				if _frappe.ev == 0 and t >= 1.29: _frappe.ev = 1; var p := global_position + u * 1.7; _choc_acheve(p + Vector3(0, .5, 0), Vector3.UP, g); FxU.rose(niveau, p, 6.0, 6, 4.5); Fx.onde(niveau, p, 8, Color(.95, .88, .74), .5); Fx.fumee(niveau, p, 14, 2.6, niveau.c_poussiere, 1.5, 7, 1.0, .2, 0, .5); Fx.eclats(niveau, p, 16, "falaise", 10, .26); _souffle_autour(p, 6.5, 26.0, g)
				if _frappe.ev == 1 and t > 1.55: _frappe.ev = 2; g.fini(Vector3.ZERO)
	if t > fin: _fin_acheve()
	return Vector3.ZERO
func _choc_acheve(p: Vector3, u: Vector3, g: Garde) -> void:
	G.son("acheve", p, 5); G.son(g.son_i, p, 2, .7); G.arret(.13); G.tremble(.8, 120); Fx.lumiere(niveau, p, Color(1, .88, .66), 7, 10, .3); CosFx.disque(niveau, p, u, 4.6, .4, Color(.95, .88, .74), 1.8); G.cam.pousse = 9.0; if _frappe.film: FxU.encre(niveau, p, .12)
	pv = minf(float(G.sv.pv_max), pv + 8 + float(G.sv.pv_max) * .04); souffle = minf(100, souffle + 22); monte(.7); _ach_t = 5.0
func _souffle_autour(p: Vector3, r: float, d: float, sauf: Node) -> void:
	for e in get_tree().get_nodes_in_group("frappable"): if e != sauf and e.etat != "mort" and Vector2(e.global_position.x - p.x, e.global_position.z - p.z).length() < r and absf(e.global_position.y - p.y) < 3: e.frappe(d * force(), p, "envol")
func _plan_acheve(u: Vector3) -> void:
	var lat := Vector3.UP.cross(u) * float(_frappe.cote); var m := global_position + u * .8 + Vector3(0, 1.75, 0); G.cam.plan(U._oeil_(m, lat * .92 - u * .28 + Vector3(0, -.10 if _frappe.ty != "ecrase" else .12, 0), 5.4 - t * .5, lat), m + Vector3(0, .35 if _frappe.ty == "souleve" and t < 1.2 else -.1, 0), 46, .035 * float(_frappe.cote))
func _fin_acheve() -> void:
	if _frappe.get("film", false): G.cam.rends(.5)
	G.cam.serre = 0.0; invuln = .45; change("libre")
