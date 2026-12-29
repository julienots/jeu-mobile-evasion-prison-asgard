class_name Fin extends Heros
# La Fin : il ne vole pas, il choisit où est le bas. Chute, percute, Main Noire, Rayon, Pas, Ombre, Nom.
const PEAU := [[.60, .80, .35], [.70, .92, .45], [.80, 1.0, .60], [.87, 1.0, .75], [.92, 1.0, 1.0]]   # chute de pierre, armure, liseré
var N: Node; var taille_v := 1.0; var stade := 0; var vol: Vol; var vire := 0.0; var pouv: Array = []; var axe := Vector3.UP; var _q := Quaternion.IDENTITY; var plein := 0.0; var _lac := 0.0
var rocs: Array = []; var _prise := 0.0; var tient := {}; var faisceau: MeshInstance3D; var _fm: ShaderMaterial; var _lf: OmniLight3D; var _rt := 0.0; var recharge := {"ombre": 0.0, "pas": 0.0}; var rech_max := {"ombre": 13.0, "pas": 1.1}; var sil: CosFx.Sillage; var silm: Array = []; var orb: Array = []; var _vent: AudioStreamPlayer; var _ray: AudioStreamPlayer; var _perce := 0.0; var _touches_v := {}; var _boum := false; var couronne: Node3D; var epaules: Array = []; var anneau2: Node3D; var aura: CPUParticles3D; var _regen := 0.0; var _bond := {}; var chute_auto := false; var sans_sil := false; var pied := false; var _lache := false; var contour := 1.0
func _init() -> void:
	super(); collision_layer = 0; collision_mask = 0; motion_mode = CharacterBody3D.MOTION_MODE_FLOATING; vol = Vol.new(); h.sk.add_child(vol); h.ik.active = false; h.ik.pieds = false; h.joue("NinjaJump_Idle_Loop", 0)
	couronne = _piece("couronne_nuit", "Head"); for s in ["l", "r"]: var e := _piece("epaule_nuit", "clavicle_" + s); if s == "r": e.scale.x = -1.0
	anneau2 = Node3D.new(); h.attache("spine_03").add_child(anneau2); var a := h.anneau.get_child(0).duplicate(); a.scale = Vector3.ONE * 1.55; a.rotation.z = 2.4; anneau2.add_child(a); anneau2.position = Vector3(0, .12, -.42)
func _piece(n: String, os: String) -> Node3D:
	# pièces d'obsidienne : dessinées dans le repère du corps, posées sur l'os en gardant ce repère
	var b := h.attache(os); var o: Node3D = (load("res://assets/env/%s.glb" % n) as PackedScene).instantiate(); b.add_child(o); for mi: MeshInstance3D in Mats.maillages(o): mi.material_override = _nuit(); mi.cast_shadow = 0
	var i := h.sk.find_bone(os); o.basis = h.sk.get_bone_global_rest(i).basis.inverse() * Basis(Vector3.UP, PI); if n.begins_with("ep"): epaules.append(o)
	return o
static var _mn: ShaderMaterial
static func _nuit() -> ShaderMaterial:
	if _mn == null: _mn = ShaderMaterial.new(); var s := Shader.new(); s.code = "shader_type spatial; void fragment(){ ALBEDO = vec3(0.022,0.019,0.017)*(0.5+COLOR.r); METALLIC = 0.35; ROUGHNESS = 0.22; float f = pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.0); EMISSION = vec3(0.93,0.87,0.74)*f*0.55*COLOR.r; }"; _mn.shader = s
	return _mn
func _ready() -> void:
	super(); _vent = AudioStreamPlayer.new(); _ray = AudioStreamPlayer.new()
	for e in [[_vent, "vol_vent"], [_ray, "rayon_boucle"]]:
		var p: AudioStreamPlayer = e[0]; p.bus = "Effets"; add_child(p); if G._sons.has(e[1]): var s: AudioStreamWAV = load(G._sons[e[1]][0]).duplicate(); s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(s.get_length() * s.mix_rate); p.stream = s
	_vent.volume_db = -60; if _vent.stream: _vent.play()
	faisceau = MeshInstance3D.new(); faisceau.mesh = ImmediateMesh.new(); _fm = CosFx.mat("faisceau"); faisceau.material_override = _fm; faisceau.cast_shadow = 0; faisceau.top_level = true; faisceau.custom_aabb = AABB(Vector3.ONE * -9000, Vector3.ONE * 18000); faisceau.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(faisceau); _lf = OmniLight3D.new(); _lf.light_color = Color(1, .92, .78); _lf.light_energy = 0; _lf.omni_range = 40; _lf.top_level = true; add_child(_lf)
	sil = CosFx.Sillage.new(func() -> Vector3: return _os_i("spine_02"), .8, 22); add_child(sil)
	for o in ["hand_l", "hand_r", "foot_l", "foot_r"]: var s := CosFx.Sillage.new(func() -> Vector3: return _os_i(o), .09, 16); add_child(s); silm.append(s)
	for i in 9: var m := MeshInstance3D.new(); m.mesh = CosFx.Rocs.maille(i); m.material_override = CosFx.Rocs.matiere("basalte"); m.scale = Vector3.ONE * (.07 + .05 * fmod(i * .37, 1.0)); m.cast_shadow = 0; m.top_level = true; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(m); orb.append({"n": m, "a": i * TAU / 9, "r": 1.05 + .5 * fmod(i * .61, 1.0), "y": fmod(i * .43, 1.0) * 1.9 - .5, "v": .35 + .35 * fmod(i * .29, 1.0), "s": m.scale.x})
	aura = CPUParticles3D.new(); aura.amount = [14, 24, 34][int(G.rg.qualite)]; aura.lifetime = .9; aura.local_coords = false; aura.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; aura.emission_box_extents = Vector3(.45, 1.1, .35); var q := QuadMesh.new(); q.size = Vector2.ONE * 1.3; q.material = Fx.mat_part(); aura.mesh = q; aura.gravity = Vector3(0, 1.6, 0); aura.initial_velocity_max = .5; aura.scale_amount_min = .6; aura.scale_amount_max = 1.2; aura.angle_max = 360; var g := Gradient.new(); g.set_color(0, Color(.02, .017, .015, 0)); g.set_color(1, Color(.02, .017, .015, 0)); g.add_point(.25, Color(.02, .017, .015, .5)); aura.color_ramp = g; add_child(aura); aura.position.y = 1.6; aura.emitting = false
	_bord = OmniLight3D.new(); _bord.light_color = Color(1, .93, .80); _bord.light_energy = 7.0; _bord.omni_range = 9; _bord.omni_attenuation = 1.0; _bord.top_level = true; add_child(_bord); _bord2 = OmniLight3D.new(); _bord2.light_color = Color(.70, .82, .90); _bord2.light_energy = 4.5; _bord2.omni_range = 9; _bord2.top_level = true; add_child(_bord2)
	apparence(stade)
var _bord: OmniLight3D; var _bord2: OmniLight3D
func _os_i(o: String) -> Vector3: return get_global_transform_interpolated() * (global_transform.affine_inverse() * h.os_monde(o))
func apparence(s: int, duree := 0.0) -> void:
	stade = clampi(s, 0, 4); var p: Array = PEAU[stade]; var c0 := h.chute; var maj := func(k: float) -> void: h.set_pierre(lerpf(c0, p[0], k)); h.set_armure(lerpf(maxf(.3, p[1] - .2), p[1], k)); h.m_corps.set_shader_parameter("lisere", p[2] * (1.0 + .9 * contour)); h.m_arm.set_shader_parameter("lisere", p[2] * (1.0 + .9 * contour)); h.m_voile.set_shader_parameter("contour", contour)
	h.set_p("lueur", .5 + stade * .5); couronne.visible = stade >= 3; for e in epaules: e.visible = stade >= 2
	anneau2.visible = stade >= 3; aura.emitting = stade >= 1; h.voile.scale = Vector3.ONE
	if duree > 0: create_tween().tween_method(maj, 0.0, 1.0, duree)
	else: maj.call(1.0)
func taille(k: float, duree := 0.0) -> void:
	if duree > 0: create_tween().tween_method(func(v: float) -> void: _taille(v), taille_v, k, duree).set_trans(Tween.TRANS_SINE)
	else: _taille(k)
func _taille(k: float) -> void: taille_v = k; h.sc.scale = Vector3.ONE * ECH * k; aura.scale = Vector3.ONE * k
func centre() -> Vector3: return global_position + Vector3(0, 1.75 * taille_v, 0)
func centre_() -> Vector3: return centre()
func a(p: String) -> bool: return p in pouv
# ------------------------------------------------ entrées
func appuie(b: String) -> void:
	if not actif: return
	tient[b] = true; if b == "frappe": appui = true
	_file = b; _file_t = .32
func relache(b: String) -> void:
	tient.erase(b); if b == "frappe": appui = false; _lache = true
	if b == "main" and actif and etat != "fige": _lance_rocs()
func dir_stick() -> Vector3:
	if not actif or G.ui == null: return Vector3.ZERO
	var s: Vector2 = G.ui.stick; if s.length() < .12: return Vector3.ZERO
	return (Basis.from_euler(Vector3(G.cam.tangage + (.10 if s.y < 0 else 0.0), G.cam.lacet, 0)) * Vector3(s.x, 0, s.y)).limit_length(1.0)
func regard_cam() -> Vector3: return -Basis.from_euler(Vector3(G.cam.tangage, G.cam.lacet, 0)).z
func vise(portee := 170.0) -> Node3D:
	# la cible : ce que l'on regarde d'abord, puis ce qui est près
	var o := centre(); var rg := regard_cam(); var best: Node3D = null; var bs := 1e9; portee *= sqrt(taille_v)
	for e in get_tree().get_nodes_in_group("cible"):
		if e.etat == "mort": continue
		var v: Vector3 = e.centre() - o; var l: float = v.length() - e.rayon; if l > portee: continue
		var g := rg.angle_to(v); if g > 1.0 and l > 18.0 * taille_v: continue
		var s: float = l * .5 + g * 70.0 + (14.0 if "genre" in e and e.genre == "ancre" else 0.0); if e == cible: s -= 12.0
		if s < bs and (l < 30 or not N.cache(o, e.centre())): bs = s; best = e
	return best
func vitesse_max() -> float: return (62.0 + 22.0 * float(a("pas"))) * lerpf(1.0, taille_v, .55)
# ------------------------------------------------ mouvement
func _physics_process(dt: float) -> void:
	t += dt; _file_t -= dt; invuln -= dt; dernier_combat += dt; if _file_t < 0: _file = ""
	for k in recharge: recharge[k] = maxf(0.0, recharge[k] - dt)
	var d := dir_stick(); var v := velocity; var v0 := v
	if etat == "fige":
		if not chute_auto: velocity = v.lerp(Vector3.ZERO, 1.0 - exp(-dt * 4)); global_position += velocity * dt
		_corps(dt, v0, Vector3.ZERO); return
	match etat:
		"libre", "saut", "charge", "parade", "terre", "atterri": v = _tombe_vers(d, v, dt)
		"attaque": v = _attaque_vol(d, v, dt)
		"bond": v = _bondit(v, dt)
		"perce": v = _percute(d, v, dt)
		"esquive": v = _pas_(v, dt)
		"rayon": v = _rayonne(d, v, dt)
		"ombre": v = _ombre(v, dt)
		"nom": v = _nom(v, dt)
		"ultime": v = U.pas(v, dt)
		"touche":
			v = v.lerp(Vector3.ZERO, 1 - exp(-dt * 3)); if t > .38 or (t > .15 and _file != ""): change("libre")
		"mort": v = v.lerp(Vector3(0, -6, 0), 1 - exp(-dt * .8))
	if recul != Vector3.ZERO: recul = recul.move_toward(Vector3.ZERO, 60 * dt)
	velocity = v; var p0 := global_position; global_position += (v + recul) * dt; N.collisions(self, p0, dt); _main(dt); _corps(dt, v0, d)
	if dernier_combat > 5.0 and etat != "mort": pv = minf(float(G.sv.pv_max), pv + dt * 7.0)
	souffle = minf(100.0, souffle + dt * (3.0 if etat != "rayon" else 0.0))
	if cible and (not is_instance_valid(cible) or cible.etat == "mort" or cible.centre().distance_to(centre()) > 260 * sqrt(taille_v)): cible = null
	if Engine.get_physics_frames() % 8 == 0 and etat in ["libre", "rayon", "charge"]: cible = vise()
func _tombe_vers(d: Vector3, v: Vector3, dt: float) -> Vector3:
	var m := d.length(); plein = plein + dt if m > .90 else maxf(0.0, plein - dt * 3); var vm := vitesse_max(); var tv := 0.0
	if m > .12: tv = lerpf(8.0, vm * .62, clampf((m - .12) / .7, 0, 1))
	var pousse := plein > .5; if pousse: tv = vm * lerpf(1.0, 2.15, clampf((plein - .5) / 1.4, 0, 1))
	if G.ui.boss and is_instance_valid(G.ui.boss): tv = minf(tv, vm * 1.25)
	v = v.lerp(d.normalized() * tv if m > .12 else Vector3.ZERO, 1.0 - exp(-dt * (2.1 if m > .12 else 1.7)))
	if pousse and v.length() > vm * 1.35 and not _boum: _boum = true; G.son("bang", null, -4); G.tremble(.35, 25); CosFx.disque(N, centre(), v, 13 * taille_v, .7, Color(.95, .88, .74), 1.1)
	if v.length() < vm: _boum = false
	if etat == "charge": return _bande(d, v, dt)
	if etat != "libre": return v
	if _file == "frappe": _file = ""; _coup_vol(); return v
	if _file == "esquive" and recharge.pas <= 0: _file = ""; _lance_pas(d); return velocity
	if tient.has("rayon") and a("rayon") and souffle > 8: _file = ""; change("rayon"); _rt = 0.0; G.son("rayon_debut", null, 0); G.tremble(.4, 40); if _ray.stream: _ray.play(); return v
	if tient.has("rayon") and a("rayon") and _file == "rayon": _file = ""; G.ui.astuce_("Le souffle manque. Détruis pour le remplir.", 2.0)
	if _file == "ombre" and a("ombre") and recharge.ombre <= 0: _file = ""; change("ombre"); vol.pose = "trou"; G.son("main_noire", null, 3, .7); return v
	if _file == "eruption" and souffle >= 100: _file = ""; U.lance(); return v
	return v
func _coup_vol() -> void:
	dernier_combat = 0.0; var e := vise(75.0); cible = e if e else cible
	if e and e.centre().distance_to(centre()) - e.rayon > 3.2 * taille_v: change("bond"); _bond = {"e": e}; vol.pose = "poing"; G.son("lancer", null, 0); invuln = maxf(invuln, .25); return
	_enchaine(0)
func _bondit(v: Vector3, dt: float) -> Vector3:
	# il se laisse tomber sur sa proie
	var e = _bond.e; if not is_instance_valid(e) or e.etat == "mort" or t > .9: change("libre"); return v * .4
	var w: Vector3 = e.centre() - centre(); var l: float = w.length() - e.rayon - 1.6 * taille_v; if l < maxf(1.5, v.length() * dt * 1.2): _enchaine(_bond.get("n", 0)); return v.limit_length(18)
	return v.lerp(w.normalized() * (190.0 * sqrt(taille_v)), 1.0 - exp(-dt * 13))
func _enchaine(n: int) -> void:
	combo = n; var c: Array = COUPS[n]; change("attaque"); _frappe = {"a": c}; h.joue(c[0], .05, c[1] * 1.12, true); G.son("coup_vide", null, 0, .9 - n * .1); vol.pose = "plane"; charge = 0.0; dernier_combat = 0.0
func _attaque_vol(d: Vector3, v: Vector3, dt: float) -> Vector3:
	var c: Array = _frappe.a; var tc: float = c[2] / (c[1] * 1.12); var e = cible if cible and is_instance_valid(cible) and cible.etat != "mort" else null; v = v.lerp(d * 14.0, 1 - exp(-dt * 6))
	if e and t < tc: var w: Vector3 = e.centre() - centre(); var l: float = w.length() - e.rayon - 1.3 * taille_v; if l < 26 * taille_v: v = w.normalized() * maxf(0.0, l) / maxf(tc - t, .05)
	if t >= tc and not _porte:
		_porte = true; var p := h.os_monde(c[9]); var u := regard_cam() if e == null else ((e.centre() - centre()) as Vector3).normalized(); var ok := false; var f := float(G.sv.force) * (1.0 + stade * .35)
		for g in get_tree().get_nodes_in_group("frappable"): if g.etat != "mort" and g.centre().distance_to(centre() + u * 2.0 * taille_v) < g.rayon + 5.2 * taille_v and g.frappe(c[3] * f * 1.5, centre(), "leger" if combo < 2 else "fort"): ok = true
		if N.frappe_monde(centre(), u, 7.0 * taille_v, 9.0 * f): ok = true
		if ok: souffle = minf(100, souffle + 5); G.arret(.05 if combo < 2 else .09); G.tremble(.35 if combo < 2 else .7, 25 + combo * 20); CosFx.disque(N, p + u * 1.5 * taille_v, u, (2.8 + combo * 2.0) * taille_v, .34, Color(1, .92, .78), .8); CosFx.eclair(N, p + u * 1.4 * taille_v, 4 * taille_v, Color(1, .9, .7), .16, 1.2)
		if combo == 2: # le Poing : l'onde continue droit devant
			CosFx.fumee_noire(N, p, 10, 2.6 * taille_v, .8, 14, .6); var o := Onde.new(); o.N = N; o.v = u * 170; o.deg = 26 * f; o.k = taille_v; N.add_child(o); o.global_position = p; G.son("onde_choc", null, -2, 1.2)
	if appui and combo == 0 and t > .30: change("charge"); charge = 0.0; _lache = false; G.son("coup_lourd_charge", null, -2); vol.pose = "serre"; return v
	if t > c[7] * .92:
		if _file == "frappe":
			_file = ""; var w2: Node3D = e if e else vise(60)
			if w2 and w2.centre().distance_to(centre()) - w2.rayon > 4.5 * taille_v: cible = w2; change("bond"); _bond = {"e": w2, "n": (combo + 1) % 3}; vol.pose = "poing"; G.son("lancer", null, -3)
			else: _enchaine((combo + 1) % 3)
		elif _file != "": change("libre")
	if etat == "attaque" and t > c[8]: change("libre")
	return v
func _bande(d: Vector3, v: Vector3, dt: float) -> Vector3:
	# il se ramasse, puis se lâche comme une étoile morte
	charge = minf(1.0, charge + dt / .8); h.set_lueur(1.0 + charge * 2.5); dernier_combat = 0.0; G.tremble(charge * .16)
	if Engine.get_physics_frames() % 4 == 0: CosFx.fumee_noire(N, centre(), 2, (1.0 + charge) * taille_v, .5, 3 * taille_v, 1.2 * taille_v)
	if _file == "esquive" and recharge.pas <= 0: _file = ""; h.set_lueur(1.0); _lance_pas(d); return velocity
	if not appui or _lache: _lache = false; h.set_lueur(1.0); change("perce"); _perce = .35 + .55 * charge; _touches_v = {}; vol.pose = "poing"; var u := _but_perce(); velocity = u * 240.0 * sqrt(taille_v); G.son("bang", null, 2); G.tremble(.8, 90); CosFx.disque(N, centre(), u, 20 * taille_v, .8, Color(.95, .88, .74), 1.8); CosFx.choc(N, centre(), 9 * taille_v, .4, Color(1, .92, .8)); return velocity
	return v.lerp(Vector3.ZERO, 1 - exp(-dt * 3))
func _but_perce() -> Vector3:
	var r := regard_cam(); if cible and is_instance_valid(cible) and cible.etat != "mort": var w: Vector3 = cible.centre() - centre(); if r.angle_to(w) < .5 and w.length() < 220: return w.normalized()
	var m = N.monde_vise(centre(), r, 700.0); if m and m.etat == "fendu": return (m.centre() - centre()).normalized()
	return r
func _percute(d: Vector3, v: Vector3, dt: float) -> Vector3:
	_perce -= dt; invuln = maxf(invuln, .1); var u := v.normalized(); if d.length() > .3 and u.angle_to(d) < 1.6: u = u.slerp(d.normalized(), dt * 1.8).normalized()
	for g in get_tree().get_nodes_in_group("frappable"):
		if g.etat != "mort" and not _touches_v.has(g) and Geometry3D.get_closest_point_to_segment(g.centre(), centre(), centre() + v * dt).distance_to(g.centre()) < g.rayon + 3.4 * taille_v:
			_touches_v[g] = 1; if g.frappe((48 + 44 * charge) * float(G.sv.force) * (1.0 + stade * .35), centre() - u * 3, "lourd"): G.arret(.07); G.tremble(.8, 70); souffle = minf(100, souffle + 7); CosFx.choc(N, centre(), 12 * taille_v, .45, Color(1, .86, .6)); if "massif" in g: change("libre"); return -u * 26
	if Engine.get_physics_frames() % 3 == 0: CosFx.disque(N, centre(), u, 7 * taille_v, .35, Color(.95, .88, .74), .9)
	if _perce <= 0: change("libre"); plein = 1.2 if d.length() > .8 else 0.0; return u * (vitesse_max() * 1.6 if d.length() > .3 else 40.0)
	return u * 250.0 * sqrt(taille_v)
# ------------------------------------------------ le Pas
func _lance_pas(d: Vector3) -> void:
	var fort := a("pas"); recharge.pas = rech_max.pas if fort else .75; change("esquive"); invuln = .42; var u := d.normalized() if d.length() > .15 else -global_basis.z; if d.length() < .15 and cible and is_instance_valid(cible): u = regard_cam().cross(Vector3.UP).normalized() * [-1.0, 1.0].pick_random()
	_bond = {"u": u, "f": fort}; _touches_v = {}; velocity = u * (430.0 if fort else 150.0) * sqrt(taille_v); vol.pose = "file"; G.son("ruee", null, 2, .8 if fort else 1.1); CosFx.fumee_noire(N, centre(), 10, 2.4 * taille_v, .8, 5, .8)
	if fort: G.tremble(.4, 30); CosFx.disque(N, centre(), u, 11 * taille_v, .5, Color(.95, .88, .74), 1.4); G.son("bang", null, -6, 1.3); h.visible = false; N.traits.vide_autour(centre(), 14 * taille_v)
func _pas_(v: Vector3, dt: float) -> Vector3:
	var D := .26 if _bond.f else .32
	if _bond.f:
		for g in get_tree().get_nodes_in_group("frappable"):
			if g.etat != "mort" and not _touches_v.has(g) and Geometry3D.get_closest_point_to_segment(g.centre(), centre() - v * dt, centre()).distance_to(g.centre()) < g.rayon + 4.0 * taille_v: _touches_v[g] = 1; g.frappe(30 * float(G.sv.force) * (1.0 + stade * .35), centre() - v * .02, "lourd"); souffle = minf(100, souffle + 5)
	if t > D: h.visible = true; if _bond.f: CosFx.fumee_noire(N, centre(), 12, 2.6 * taille_v, .7, 7, .8); CosFx.choc(N, centre(), 7 * taille_v, .35, Color(.95, .88, .74))
	if t > D: change("libre"); return v.normalized() * vitesse_max() * .9
	return v
# ------------------------------------------------ la Main Noire
func _main(dt: float) -> void:
	var maxr := 3 + stade; var F := h.global_basis.orthonormalized()
	if tient.has("main") and a("main") and etat in ["libre", "esquive"]:
		vol.pose = "tire" if etat == "libre" else vol.pose; _prise -= dt
		if _prise <= 0 and rocs.size() < maxr: _prise = .17; _arrache()
	var i := 0
	for r in rocs.duplicate():
		if not is_instance_valid(r.n): rocs.erase(r); continue
		r.t += dt; var g: float = r.t * 1.9 + i * TAU / maxf(rocs.size(), 1); var R := (2.9 + .25 * i) * taille_v; var but := centre() + Basis(Vector3(.3, 1, .15).normalized(), g) * Vector3(R, 0, 0) + Vector3(0, sin(r.t * 2 + i) * .4, 0) * taille_v; var k := 1.0 - exp(-dt * lerpf(3.0, 16.0, clampf(r.t * 1.2, 0, 1))); r.n.global_position = (r.n.global_position as Vector3).lerp(but, k) + velocity * dt * (1.0 - k) * clampf(r.t, 0, 1); r.n.rotate(Vector3(.4, .8, .2).normalized(), dt * 2.4); i += 1
		# les rochers arrêtent les traits
		if r.t > .4 and N.traits.vide_autour(r.n.global_position, r.r * 1.9) > 0: r.pv -= 1; Fx.eclats(N, r.n.global_position, 5, "falaise", 7, .16); if r.pv <= 0: Fx.eclats(N, r.n.global_position, 12, "falaise", 10, .3); r.n.queue_free(); rocs.erase(r)
func _arrache() -> void:
	var s: Dictionary = N.source_roc(centre(), 190.0 * sqrt(taille_v)); var m := MeshInstance3D.new(); m.mesh = CosFx.Rocs.maille(randi()); m.material_override = CosFx.Rocs.matiere(s.mat); m.cast_shadow = 0; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; N.add_child(m); m.global_position = s.p; var r := randf_range(.75, 1.15) * taille_v; m.scale = Vector3.ONE * .1; m.create_tween().tween_property(m, "scale", Vector3.ONE * r, .35); m.rotation = Vector3(randf() * 6, randf() * 6, 0)
	rocs.append({"n": m, "t": 0.0, "r": r, "pv": 2, "mat": s.mat}); G.son("main_noire", null, -6, 1.1); G.tremble(.14, 14); N.trait_noir(s.p, centre())
func _lance_rocs() -> void:
	if rocs.is_empty(): return
	dernier_combat = 0.0; vol.pose = "rayon"; var L := rocs; rocs = []; var C := N.cibles_devant(centre(), regard_cam(), 260.0 * sqrt(taille_v)) as Array; var i := 0
	for r in L:
		if not is_instance_valid(r.n): continue
		var o := Lance.new(); o.N = N; o.k = taille_v; o.deg = 24.0 * float(G.sv.force) * (1.0 + stade * .35); o.but = C[i % C.size()] if not C.is_empty() else null; o.dirn = regard_cam(); o.ret = i * .07; o.r = r.r; o.mat = r.mat; N.add_child(o); o.prend(r.n); i += 1
	get_tree().create_timer(.35, false).timeout.connect(func() -> void: if etat == "libre": vol.pose = "plane")
# ------------------------------------------------ le Rayon noir
func _rayonne(d: Vector3, v: Vector3, dt: float) -> Vector3:
	_rt += dt; dernier_combat = 0.0; vol.pose = "rayon"; if not N.gratuit: souffle -= dt * 21.0
	var o := (h.os_monde("hand_l") + h.os_monde("hand_r")) * .5 + regard_cam() * .3 * taille_v; var L := 340.0 * sqrt(taille_v); var u := regard_cam(); if cible and is_instance_valid(cible) and cible.etat != "mort": var w: Vector3 = cible.centre() - o; if u.angle_to(w) < .26: u = u.slerp(w.normalized(), .85)
	var k := clampf(_rt * 5, 0, 1); var hit: Dictionary = N.lance_rayon(o, u, L * k, (1.6 + stade * .35) * taille_v); var fin: Vector3 = hit.p; _dessine_rayon(o, fin, (2.3 + .3 * sin(t * 47) + .25 * stade) * taille_v * k)
	if hit.has("o"):
		if Engine.get_physics_frames() % 6 == 0:
			var f := (8.5 + 2.0 * stade) * float(G.sv.force); if hit.o is Monde: N.brule_monde(hit.o, fin, u, f, dt * 6)
			else: hit.o.frappe(f, o, "rayon")
			Fx.eclats(N, fin, 7, "basalte" if hit.o is Monde else "or", 20, .4 * taille_v, -u); CosFx.gerbe(N, fin, -u, Color(1, .85, .6), 10, 34, .6 * taille_v, .6); CosFx.eclair(N, fin, 4.5 * taille_v, Color(1, .9, .72), .14, .6); G.tremble(.22, 10)
		_lf.global_position = fin - u * 2; _lf.light_energy = 5.0
	else: _lf.light_energy = 0.0
	N.rase_segment(o, fin, 3.0 * taille_v)
	if not tient.has("rayon") or souffle <= 0 or _file == "esquive": change("libre")
	return v.lerp(d * 20.0 * sqrt(taille_v), 1 - exp(-dt * 2.5))
func _dessine_rayon(a_: Vector3, b: Vector3, l: float) -> void:
	var im: ImmediateMesh = faisceau.mesh; im.clear_surfaces(); faisceau.global_transform = Transform3D(Basis(), a_); var L := a_.distance_to(b); if L < .5: return
	_fm.set_shader_parameter("longueur", L); var c: Vector3 = G.cam.c3.global_position; im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var n := 14
	for i in n + 1: var u := i / float(n); var p := a_.lerp(b, u); var x := (b - a_).cross(p - c).normalized() * l * (.45 + .55 * smoothstep(0, .06, u)); im.surface_set_uv(Vector2(u, 0)); im.surface_add_vertex(p - x - a_); im.surface_set_uv(Vector2(u, 1)); im.surface_add_vertex(p + x - a_)
	im.surface_end()
# ------------------------------------------------ l'Ombre : un trou noir
func _ombre(v: Vector3, dt: float) -> Vector3:
	dernier_combat = 0.0; if not _porte and t > .42:
		_porte = true; recharge.ombre = rech_max.ombre; vol.pose = "rayon"; var u := regard_cam(); var p := centre() + u * 85.0 * sqrt(taille_v); if cible and is_instance_valid(cible): p = cible.centre()
		var o := Trou.new(); o.N = N; o.R = (26.0 + 5.0 * stade) * sqrt(taille_v); o.deg = 26.0 * float(G.sv.force) * (1.0 + stade * .35); N.add_child(o); o.part(centre() + u * 2, p); G.son("lancer", null, 2, .6)
	if t > .75: change("libre")
	return v.lerp(Vector3.ZERO, 1 - exp(-dt * 3))
# ------------------------------------------------ l'Éruption, puis le Nom
func _lance_nom() -> void: change("nom"); souffle = 0.0; invuln = 3.2; dernier_combat = 0.0; vol.pose = "serre"; G.son("la_fin" if a("nom") else "trou_noir", null, 2); G.ralenti = .45
func _nom(v: Vector3, dt: float) -> Vector3:
	var gr := a("nom"); var T := .85 if gr else .5
	if not _porte: h.set_lueur(1.0 + t * 5); G.tremble(.3); if Engine.get_physics_frames() % 2 == 0: CosFx.fumee_noire(N, centre(), 3, 2.4 * taille_v, .5, 3, 3.0 * taille_v)
	if not _porte and t > T:
		_porte = true; G.ralenti = 1.0; vol.pose = "ouvre"; h.set_lueur(1.0); var R := (300.0 if gr else 75.0) * sqrt(taille_v); G.tremble(1.4, 400); G.arret(.10); CosFx.choc(N, centre(), R, 1.25 if gr else .7, Color(1, .92, .78), .9, 1.2, 2.4); CosFx.disque(N, centre(), Vector3(.2, 1, .1), R * 1.3, 1.8, Color(.95, .88, .74), 2.4); CosFx.disque(N, centre(), Vector3(1, .1, .4), R, 1.5, Color(.95, .88, .74), 1.6)
		if not gr: G.son("mur_explosion", null, 2, .8)
		N.efface(centre(), R, (150.0 if gr else 70.0) * float(G.sv.force) * (1.0 + stade * .3), gr)
	if t > T + .8: change("libre")
	return v.lerp(Vector3.ZERO, 1 - exp(-dt * 4))
# ------------------------------------------------ le corps suit la chute
func _corps(dt: float, v0: Vector3, d: Vector3) -> void:
	var v := velocity; var sp := v.length(); var vm := vitesse_max(); var acc := (v - v0) / maxf(dt, .001); var f := Vector3.ZERO
	if etat in ["attaque", "rayon", "ombre", "charge", "bond"] and cible and is_instance_valid(cible): f = cible.centre() - centre()
	elif etat in ["rayon", "ombre", "charge"]: f = regard_cam()
	elif sp > 5: f = v
	if etat != "fige" and Vector2(f.x, f.z).length() > .2 * f.length() and f.length() > .1: var c0 := cap; cap = lerp_angle(cap, atan2(-f.x, -f.z), 1 - exp(-dt * (14.0 if etat in ["attaque", "rayon", "bond", "perce"] else 5.5))); vire = lerpf(vire, clampf(angle_difference(c0, cap) / dt, -3, 3), 1 - exp(-dt * 5)); rotation.y = cap
	else: vire = lerpf(vire, 0.0, 1 - exp(-dt * 5))
	var w := smoothstep(vm * .22, vm * .85, sp) if etat not in ["attaque", "rayon", "ombre", "nom", "ultime", "charge", "touche", "fige"] else (0.0 if etat != "fige" or not chute_auto else 1.0); var l := (Basis(Vector3.UP, -cap) * v).normalized() if sp > .5 else Vector3.UP; var an := atan2(-l.z, l.y) * w; an = clampf(an, -2.7, 2.7); var bq := Quaternion(Vector3.RIGHT, -an) * Quaternion(Vector3.UP, vire * .42 * w) * Quaternion(Vector3.BACK, vire * .10 * (1 - w))
	_q = _q.slerp(bq, 1.0 - exp(-dt * 7.5)).normalized(); var pi := Vector3(0, 1.72 * taille_v, 0); h.transform = Transform3D(Basis(_q), pi - Basis(_q) * pi + Vector3(0, sin(t * 1.35) * .07 * taille_v * (1 - w) * float(not pied), 0) if etat != "mort" else pi - Basis(_q) * pi)
	if etat in ["libre", "esquive", "fige", "touche"] and not tient.has("main") and etat != "fige":
		var fr := acc.dot(v) < -20.0 and sp > 14 and d.length() < .2
		if vol.pose in ["plane", "file", "poing", "freine", "serre", "ouvre", "trou", "tire", "rayon"] and etat == "libre" and not (vol.pose in ["rayon", "trou", "ouvre"] and t < .4): vol.pose = "freine" if fr else ("poing" if sp > vm * 1.30 else ("file" if sp > vm * .38 else ("porte" if not rocs.is_empty() else "plane")))
	vol.bras = lerpf(vol.bras, 0.0 if etat == "attaque" else 1.0, 1 - exp(-dt * 22)); vol.vite = 9.0 if etat != "libre" else 5.5; vol.agit = 1.0 + clampf(sp / vm, 0, 2) * .5; var ai := h.sk.global_basis.orthonormalized().inverse() * (acc * -.011); vol.inertie = ai.limit_length(1.0)
	if not pied and etat not in ["attaque", "ultime"] and h.actuel != "NinjaJump_Idle_Loop" and etat != "mort": h.joue("NinjaJump_Idle_Loop", .18)
	var ve := h.global_basis.orthonormalized().inverse() * v * -.012; ve = Vector3(-ve.x, ve.y, -ve.z) + Vector3(sin(t * 1.1) * .05, .06, .10); h.m_voile.set_shader_parameter("vent", ve.limit_length(1.05)); h.m_voile.set_shader_parameter("force", 1.0 + stade * .5 + souffle * .006)
	anneau2.rotation.z -= dt * .35; if N and N.vitesse: N.vitesse.m.set_shader_parameter("vel", v)
	sil.on = not sans_sil and (sp > vm * 1.2 or etat in ["perce", "esquive"]); sil.larg = .55 * taille_v; for s in silm: s.on = sp > vm * .6 or etat in ["perce", "bond", "attaque"]; s.larg = .10 * taille_v
	if etat != "rayon" and faisceau.mesh.get_surface_count() > 0: (faisceau.mesh as ImmediateMesh).clear_surfaces(); _lf.light_energy = 0; _ray.stop()
	_vent.volume_db = lerpf(_vent.volume_db, linear_to_db(clampf(sp / (vm * 2.0), .001, 1.0) * .8), 1 - exp(-dt * 6)); _vent.pitch_scale = clampf(.7 + sp / vm * .45, .7, 1.9)
func _process(dt: float) -> void:
	var c := get_global_transform_interpolated().origin; var cb: Basis = G.cam.c3.global_basis if G.cam else Basis(); var ce := c + Vector3(0, 1.9 * taille_v, 0); _bord.global_position = ce + (cb.y * 2.5 - cb.x * 2.7 + cb.z * (1.7 if not G.cam or not G.cam.cine else -.6)) * taille_v; _bord2.global_position = ce + (cb.x * 3.0 - cb.z * 2.4 - cb.y * .8) * taille_v; _bord.omni_range = 9 * taille_v; _bord2.omni_range = 9 * taille_v
	if G.cam and G.cam.cine: _bord.global_position = ce + (cb.z * 3.6 - cb.x * 2.2 + cb.y * 2.0) * taille_v; _bord2.global_position = ce + (cb.x * 2.8 - cb.z * 2.2 + cb.y * 1.2) * taille_v
	for o in orb: o.a += o.v * dt; var y: float = (o.y + .85 + .12 * sin(t * 1.3 + o.a * 3)) * taille_v; o.n.global_position = c + Vector3(cos(o.a) * o.r, 0, sin(o.a) * o.r) * taille_v + Vector3(0, y, 0) - velocity * .012 * o.r; o.n.scale = Vector3.ONE * o.s * taille_v * (1.0 if h.visible and visible else .001); o.n.rotation += Vector3(.7, .9, .3) * dt
# ------------------------------------------------ coups reçus
func recoit(deg: float, de: Vector3, type := "leger", src: Node = null) -> String:
	if etat in ["mort", "fige", "ultime"] or not actif: return "esquive"
	if invuln > 0: return "esquive"
	dernier_combat = 0.0; deg *= (1.0 - .05 * stade) * [1.0, 1.35, 1.5, 1.7, 1.9][clampi(N.u, 0, 4)]; pv -= deg; h.flash = 1.0; var u := (centre() - de).normalized(); G.son("impact_chair_pierre", null, -2); G.tremble(.35 if type == "leger" else .8, 40); invuln = .22 if type == "leger" else .8; G.ralenti = 1.0; Fx.eclats(N, centre(), 5, "basalte", 8, .12, u); G.ui.coup_recu(de)
	if pv <= 0: _meurt(); return "touche"
	if type != "leger": recul = u * 55; if etat not in ["nom", "perce"]: h.set_lueur(1.0); change("touche"); h.joue("Hit_Knockback", .05, .8, true); vol.pose = "freine"
	return "touche"
func _meurt() -> void:
	if U: U.coupe()
	pv = 0; h.visible = true; change("mort"); vol.poids = .35; h.joue("Death01", .2, .6, true); actif = false; tient.clear(); for r in rocs: if is_instance_valid(r.n): r.n.queue_free()
	rocs.clear(); G.ralenti = .4; get_tree().create_timer(1.0, true, false, true).timeout.connect(func() -> void: G.ralenti = 1.0); mort.emit()
func fige(_a := "", _f := .3) -> void:
	if U: U.coupe()
	etat = "fige"; h.visible = true; tient.clear(); appui = false; h.set_lueur(1.0); G.ralenti = 1.0
func libere() -> void: change("libre"); actif = true; chute_auto = false; vol.poids = 1.0; vol.pose = "plane"
# ================================================ projectiles
class Onde extends Node3D:
	# le Poing qui continue sans lui
	var N: Node; var v := Vector3.ZERO; var deg := 20.0; var k := 1.0; var t := 0.0; var vus := {}
	func _ready() -> void: physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	func centre() -> Vector3: return global_position
	func _process(dt: float) -> void:
		t += dt; global_position += v * dt; if Engine.get_process_frames() % 2 == 0: CosFx.disque(N, global_position, v, (6 + t * 14) * k, .4, Color(1, .92, .78), 1.4 * (1 - t)); CosFx.fumee_noire(N, global_position, 2, 2.2 * k, .5, 4, .5)
		for g in get_tree().get_nodes_in_group("frappable"): if g.etat != "mort" and not vus.has(g) and g.centre().distance_to(global_position) < g.rayon + (5 + t * 8) * k: vus[g] = 1; g.frappe(deg, global_position - v * .05, "fort")
		if N.frappe_monde(global_position, v.normalized(), 6 * k, deg * .5) or t > .8: queue_free()
class Lance extends Node3D:
	var N: Node; var n: Node3D; var but = null; var dirn := Vector3.FORWARD; var ret := 0.0; var t := 0.0; var v := Vector3.ZERO; var deg := 20.0; var r := 1.0; var k := 1.0; var mat := "falaise"
	func prend(x: Node3D) -> void: n = x; global_position = x.global_position; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	func _process(dt: float) -> void:
		t += dt; if not is_instance_valid(n): queue_free(); return
		if t < ret: n.global_position += G.heros.velocity * dt if is_instance_valid(G.heros) else Vector3.ZERO; return
		if v == Vector3.ZERO: G.son("lancer", null, -5, randf_range(.9, 1.2)); v = dirn * 90; CosFx.disque(N, n.global_position, dirn, 3 * k, .3, Color(.95, .88, .74), 1.2)
		var ok: bool = but != null and is_instance_valid(but) and but.etat != "mort"; if ok: var w: Vector3 = but.centre() - n.global_position; v = v.lerp(w.normalized() * 260, 1 - exp(-dt * (4 + t * 7)))
		else: v = v.lerp(v.normalized() * 260, 1 - exp(-dt * 4))
		var a := n.global_position; var b := a + v * dt; n.global_position = b; n.rotate(Vector3(.6, .5, .3).normalized(), dt * 9); if Engine.get_process_frames() % 3 == 0: CosFx.fumee_noire(N, b, 1, 1.4 * k, .5, .5, .1)
		for g in get_tree().get_nodes_in_group("frappable"):
			if g.etat != "mort" and Geometry3D.get_closest_point_to_segment(g.centre(), a, b).distance_to(g.centre()) < g.rayon + r: g.frappe(deg, a, "lourd"); _eclate(b); return
		var m = N.dans_monde(b, r); if m: N.frappe_monde(b, v.normalized(), 8 * k, deg * .8); _eclate(b); return
		if t > 4: n.queue_free(); queue_free()
	func _eclate(p: Vector3) -> void:
		Fx.eclats(N, p, 16, mat, 18, .34 * k, -v.normalized()); Fx.fumee(N, p, 8, 2.6 * k, Color(.32, .29, .25), 1.1, 6, .8, .02, 0, .5); CosFx.eclair(N, p, 6 * k, Color(1, .86, .6), .2, 1.0); G.son("impact_pierre", p, 5, .6); G.tremble(.3, 16); if is_instance_valid(n): n.queue_free()
		queue_free()
class Trou extends Node3D:
	var N: Node; var R := 30.0; var deg := 26.0; var t := -.45; var a := Vector3.ZERO; var b := Vector3.ZERO; var m: ShaderMaterial; var q: MeshInstance3D; var _n := 0.0; var aval := 0; var etat := "vif"
	func part(p0: Vector3, p1: Vector3) -> void: a = p0; b = p1; global_position = a; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; q = MeshInstance3D.new(); var g := QuadMesh.new(); g.size = Vector2.ONE * 2; q.mesh = g; m = CosFx.mat("trou", {"ciel": N.tex_ciel, "lum": N.lum_ciel}); q.material_override = m; q.cast_shadow = 0; q.custom_aabb = AABB(Vector3.ONE * -200, Vector3.ONE * 400); add_child(q); q.scale = Vector3.ONE * 2.0
	func _process(dt: float) -> void:
		t += dt; if t < 0: global_position = a.lerp(b, 1.0 - pow(-t / .45, 2.0)); return
		if _n == 0.0: _n = .01; G.son("trou_noir", null, 3); N.ombre_active = self
		var k := smoothstep(0, .5, t) * (1.0 - smoothstep(3.25, 3.45, t)); q.scale = Vector3.ONE * maxf(.01, R * 1.15 * k); m.set_shader_parameter("force", 1.0); G.tremble(.22 * k); _n += dt; N.aspire(global_position, R * 5.0, dt, k)
		if _n > .22: _n = .01; for g in get_tree().get_nodes_in_group("frappable"): if g.etat != "mort" and g.centre().distance_to(global_position) < R * 1.1 + g.rayon: g.frappe(deg * .42, global_position + Vector3(0, .1, 0), "rayon")
		if t > 3.45:
			N.ombre_active = null; CosFx.choc(N, global_position, R * 3.2, 1.1, Color(1, .9, .74), .8, 1.3, 2.4); CosFx.disque(N, global_position, Vector3(.1, 1, .2), R * 4.5, 1.4, Color(1, .86, .6), 2.2); CosFx.eclair(N, global_position, R * 3, Color(1, .92, .8), .5, 1.3); CosFx.gerbe(N, global_position, Vector3.ZERO, Color(1, .84, .56), 60, R * 3, R * .06, 1.4); G.tremble(1.2, 200)
			for g in get_tree().get_nodes_in_group("frappable"): if g.etat != "mort" and g.centre().distance_to(global_position) < R * 2.2 + g.rayon: g.frappe(deg * 3.2, global_position, "lourd")
			N.frappe_monde(global_position, (b - a).normalized(), R * 1.4, deg * 2.4); queue_free()
