class_name Dernier extends Heros
# La Fin, au dernier foyer : marche, choisit où est le bas, court sur les murs, tombe en cratère. La pierre lui revient.
const COUPS_AIR := 26.0
var elan := 1.0; var vol: Vol; var tient := {}; var _mur_n := Vector3.UP; var _mur_t := 0.0; var _mur_v := Vector3.ZERO; var _q := Quaternion.IDENTITY; var _ph := 0.0; var chutes := 0
var rocs := []; var _pris := 0.0; var _rt := 0.0; var fais: MeshInstance3D; var _fm: ShaderMaterial; var _lf: OmniLight3D; var _ray: AudioStreamPlayer; var _vent: AudioStreamPlayer; var sil: CosFx.Sillage; var silm := []; var pas_air := 0.0; var lent := false; var sans_pouvoir := false; var _libre_t := 0.0; var pierre_k := 0.0; var couronne: Node3D; var porte: Node3D; var _bord: OmniLight3D; var _prise := true; var _portee: Node3D
func _init() -> void:
	super(); h.queue_free(); h = Humain.new("heros", ECH); add_child(h); h.avec_ik(self); h.joue("Idle_Loop", 0); G.heros = self
	vol = Vol.new(); h.sk.add_child(vol); vol.poids = 0.0; h.set_armure(1.0); collision_mask = 1 | 4
	var b := h.attache("Head"); couronne = (load("res://assets/env/couronne_nuit.glb") as PackedScene).instantiate(); b.add_child(couronne); for m: MeshInstance3D in Mats.maillages(couronne): m.material_override = Fin._nuit(); m.cast_shadow = 0
	couronne.basis = h.sk.get_bone_global_rest(h.sk.find_bone("Head")).basis.inverse() * Basis(Vector3.UP, PI)
func _ready() -> void:
	super(); _vent = _boucle("chute_vent" if G.a_son("chute_vent") else "vol_vent"); _ray = _boucle("rayon_boucle"); _vent.volume_db = -60; if _vent.stream: _vent.play()
	fais = MeshInstance3D.new(); fais.mesh = ImmediateMesh.new(); _fm = CosFx.mat("faisceau"); fais.material_override = _fm; fais.cast_shadow = 0; fais.top_level = true; fais.custom_aabb = AABB(Vector3.ONE * -900, Vector3.ONE * 1800); fais.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(fais); _lf = OmniLight3D.new(); _lf.light_color = Color(1, .92, .78); _lf.light_energy = 0; _lf.omni_range = 14; _lf.top_level = true; add_child(_lf)
	sil = CosFx.Sillage.new(func() -> Vector3: return _os_i("spine_02"), .42, 20); add_child(sil); for o in ["hand_l", "hand_r"]: var s := CosFx.Sillage.new(func() -> Vector3: return _os_i(o), .08, 14); add_child(s); silm.append(s)
	_bord = OmniLight3D.new(); _bord.light_color = Color(1, .90, .74); _bord.light_energy = 1.6; _bord.omni_range = 7; _bord.top_level = true; add_child(_bord)
func _boucle(n: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new(); p.bus = "Effets"; add_child(p)
	if G._sons.has(n):
		var s = load(G._sons[n][0]).duplicate(); if s is AudioStreamWAV: s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(s.get_length() * s.mix_rate)
		elif s is AudioStreamOggVorbis: s.loop = true
		p.stream = s
	return p
func _os_i(o: String) -> Vector3: return get_global_transform_interpolated() * (global_transform.affine_inverse() * h.os_monde(o))
func centre() -> Vector3: return global_position + Vector3(0, 1.75, 0)
func rang(p: String) -> int: return int((G.sv.get("rangs", {}) as Dictionary).get(p, 0))
func pierre(k: float, d := 0.0) -> void:
	# 0 : nu, or et os ; 1 : presque rocher
	var maj := func(x: float) -> void: pierre_k = x; h.set_pierre(lerpf(.94, .30, x)); h.set_p("lueur", 1.4 + x)
	if d > 0: create_tween().tween_method(maj, pierre_k, k, d)
	else: maj.call(k)
# ------------------------------------------------ entrées
func appuie(b: String) -> void:
	if not actif: return
	if sans_pouvoir and b != "ctx": return
	tient[b] = true; super(b)
func relache(b: String) -> void:
	var avait: bool = tient.has(b); tient.erase(b); super(b)
	if b == "main" and avait and actif and etat != "fige": _lance_rocs()
func regard_cam() -> Vector3: return -Basis.from_euler(Vector3(G.cam.tangage, G.cam.lacet, 0)).z
func elan_max() -> float: return 3.6 + .8 * rang("elan")
# ------------------------------------------------ mouvement
func _physics_process(dt: float) -> void:
	pas_air = maxf(0.0, pas_air - dt); _libre_t += dt
	if etat not in ["chute", "mur", "rayon"]:
		if is_on_floor(): elan = minf(1.0, elan + dt * 2.2); _prise = true
		else: elan = minf(1.0, elan + dt * .10)
		var av := etat; super(dt); _main(dt)
		if etat == "libre" and actif:
			if lent: velocity.x = clampf(velocity.x, -2.2, 2.2); velocity.z = clampf(velocity.z, -2.2, 2.2)
			if not sans_pouvoir: _extra(dt)
		_corps_sol(dt); if av == "esquive" and etat == "libre": _libre_t = 0.0
		return
	t += dt; _file_t -= dt; invuln -= dt; parade_t += dt; dernier_combat += dt; if _file_t < 0: _file = ""
	match etat:
		"chute": _chute_dir(dt)
		"mur": _mur(dt)
		"rayon": _rayonne(dt)
	_main(dt); _apres(dt); if etat in ["chute", "mur"]: h.ik.pieds = false; h.ik.w_regard = 0.0
func _extra(dt: float) -> void:
	var air := not is_on_floor() and _sol_t > .12; if U.geant(): return
	if air and tient.has("saut") and elan > .06 and _libre_t > 0 and (velocity.y < 7.5 or _sol_t > .22): _debut_chute(); return
	if air and _file == "esquive" and pas_air <= 0: _file = ""; _pas_air(); return
	if _file == "rayon":
		_file = ""
		if souffle > 12:
			change("rayon"); _rt = 0.0; G.son("rayon_debut", null, -2)
			if _ray.stream: _ray.play()
		else: G.ui.astuce_("Le souffle manque. Frappe pour le remplir.", 2.0)
func _debut_chute() -> void:
	_file = ""; change("chute"); chutes += 1; h.joue("NinjaJump_Idle_Loop", .2); vol.pose = "plane"; G.son("chute_debut" if G.a_son("chute_debut") else "ruee", null, -4); CosFx.disque(niveau, centre(), regard_cam(), 5, .4, Color(.95, .88, .74), .9); Fx.fumee(niveau, centre(), 7, 1.5, Color(.03, .027, .024), .7, 3, .6, .1, 0, .7); G.tremble(.16, 14); var u := _but_chute(); velocity = velocity * .7 + u * 9.0
func _but_chute() -> Vector3:
	# le bas : là où l'on regarde, un peu plus haut que l'horizon caméra ; le pouce incline
	var s: Vector2 = G.ui.stick if actif else Vector2.ZERO; var b := Basis.from_euler(Vector3(G.cam.tangage + .20, G.cam.lacet, 0)); return (b * Vector3(s.x * .85, 0, -1.0)).normalized()
func _chute_dir(dt: float) -> void:
	var u := _but_chute(); var frein: bool = G.ui.stick.y > .55; var vm := 31.0 + 3.0 * rang("elan") + clampf(-u.y, 0, 1) * 17.0; var v := velocity
	# monter coûte, descendre rend
	elan -= dt / elan_max() * lerpf(.25, 1.35, clampf(u.y * 1.4 + .35, 0, 1)); if u.y < -.35: elan = minf(1.0, elan + dt * .30 * -u.y)
	v = v.lerp(u * (vm if not frein else 9.0), 1.0 - exp(-dt * (2.6 if not frein else 3.4))); velocity = v; floor_snap_length = 0.0; var av := v; move_and_slide(); _chute_v = av.y
	if niveau and niveau.has_method("borne"): niveau.borne(self)
	_oriente(v, Vector3.UP, dt, 7.0); vol.poids = move_toward(vol.poids, 1.0, dt * 6); var sp := v.length(); vol.pose = "freine" if frein else ("poing" if u.y < -.5 and sp > 34 else ("file" if sp > 21 else "plane"))
	_vent_(sp); cap = lerp_angle(cap, atan2(-v.x, -v.z), 1 - exp(-dt * 8)); rotation.y = cap; G.cam.dist = lerpf(G.cam.dist, 8.2, dt * 3); G.cam.fov = lerpf(G.cam.fov, 62.0 + clampf(sp - 14, 0, 34) * .55, dt * 4)
	sil.on = sp > 24; for s in silm: s.on = sp > 16
	if is_on_floor(): _atterrit(av); return
	if is_on_wall() and t > .05:
		var n := get_wall_normal(); if absf(n.y) < .55 and av.dot(n) < 2.0: _prend_mur(n, av); return
	if _file == "frappe": _file = ""; _fin_chute(); velocity = Vector3(v.x * .3, -30, v.z * .3); charge = clampf(sp / 40, .4, 1); _plonge(); return
	if _file == "esquive" and pas_air <= 0: _file = ""; _pas_air(); return
	if not tient.has("saut") or elan <= 0.0:
		if elan <= 0.0 and chutes < 14: G.ui.astuce_("Regarde vers le bas pour reprendre de l'élan.", 2.0)
		_fin_chute(); velocity = v * .82 + Vector3(0, 3.0 if v.y > -4 else 0.0, 0); _vh = Vector3(velocity.x, 0, velocity.z)
func _fin_chute() -> void: change("libre"); _sol_t = .3; h.joue("Jump_Loop", .25); sil.on = false; for s in silm: s.on = false
func _pas_air() -> void:
	# le Pas : un bond noir, tout droit
	pas_air = 1.0 - .15 * rang("elan"); var u := _but_chute(); if G.ui.stick.length() > .3: u = (Basis.from_euler(Vector3(G.cam.tangage + .1, G.cam.lacet, 0)) * Vector3(G.ui.stick.x, 0, G.ui.stick.y)).normalized()
	CosFx.fumee_noire(niveau, centre(), 9, 1.8, .7, 4, .7); G.son("ruee", null, 0, .85); G.son("bang", null, -12, 1.4); G.tremble(.25, 25); invuln = .35; velocity = u * 46.0; _vh = Vector3(velocity.x, 0, velocity.z); if etat != "chute" and tient.has("saut"): _debut_chute()
	velocity = u * 46.0; CosFx.disque(niveau, centre(), u, 7, .4, Color(.95, .88, .74), 1.2)
	for g in get_tree().get_nodes_in_group("frappable"): if g.etat != "mort" and Geometry3D.get_closest_point_to_segment(g.global_position + Vector3(0, 1.4, 0), centre(), centre() + u * 12).distance_to(g.global_position + Vector3(0, 1.4, 0)) < g.rayon + 2.4: g.frappe(COUPS_AIR * force(), centre() - u * 2, "fort"); souffle = minf(100, souffle + 5)
func _atterrit(v: Vector3) -> void:
	var f := clampf((-v.y - 9.0) / 28.0, 0, 1); _fin_chute(); _sol_t = 0; vol.poids = .4; floor_snap_length = .55; _vh = Vector3(v.x, 0, v.z).limit_length(12); velocity = _vh
	if f < .22: G.son("atterrissage", global_position, -3); Fx.fumee(niveau, global_position, 8, 1.6, niveau.c_poussiere, .9, 3, .6, .15, 0, .4); h.joue("Jump_Land", .06, 1.5, true); change("atterri"); return
	# cratère
	var r := 3.4 + 4.2 * f + .8 * rang("cratere"); var p := global_position; change("eruption"); _frappe = {"type": "sol", "c": f, "air": true}; _porte = true; t = 0.05; h.joue("NinjaJump_Land", .04, 1.25, true); h.ap.seek(.12)
	_zone(p, r, (18 + 30 * f) * force() * (1.0 + .25 * rang("cratere")), "envol"); if f > .6: FxU.rose(niveau, p, r * 1.3, 5, 4.0)
	if f > .6: FxU.gerbe_arcs(niveau, p, r * 1.4, 7, .16, .36); G.cam.pousse = 10.0
	G.son("cratere" if G.a_son("cratere") else "onde_choc", p, 2); G.tremble(.4 + .55 * f, 60 + int(80 * f)); G.arret(.05); Fx.onde(niveau, p, r * 1.6, Color(.95, .88, .74), .5); Fx.fumee(niveau, p, 16, 2.6, niveau.c_poussiere, 1.6, 8, 1.2, .2, 0, .5); Fx.eclats(niveau, p, 18, "falaise", 9, .26); if niveau.has_method("cratere"): niveau.cratere(p, r)
# ------------------------------------------------ course sur les murs
func _prend_mur(n: Vector3, v: Vector3) -> void:
	change("mur"); _mur_n = n; _mur_t = 0.0; elan = maxf(elan, .30 if _prise else elan); _prise = false; var w := v - n * v.dot(n); if w.length() < 6: w = (Vector3.UP - n * n.y) * 10; _mur_v = w.limit_length(24); h.joue("Sprint_Loop", .12, 1.2); G.son("atterrissage", global_position, -5, 1.2); G.tremble(.2, 20); Fx.fumee(niveau, centre() - n * .6, 5, 1.1, niveau.c_poussiere, .7, 2, .4, .1, 0, .4)
func _mur(dt: float) -> void:
	var n := _mur_n; var hx := Vector3.UP.cross(n).normalized(); var up := n.cross(hx).normalized(); var s: Vector2 = G.ui.stick if actif else Vector2.ZERO; var u := regard_cam(); var but: Vector3
	# avant du pouce : vers où la caméra regarde, ramené sur la façade ; sans pouce, on garde sa course
	if s.length() > .2: var c := (Basis(Vector3.UP, G.cam.lacet) * Vector3(s.x, 0, s.y)); var lat := c.dot(hx); var fr := -c.dot(n); but = (hx * lat + up * (fr if absf(fr) > .12 or absf(lat) < .3 else 0.0)).normalized() * 15.5 * s.length()
	else: but = _mur_v.normalized() * 14.0; if u.y > .1: but = but.lerp(up * 14.0, .4)
	_mur_v = _mur_v.lerp(but, 1.0 - exp(-dt * 3.4)); elan -= dt / (elan_max() * 2.6) * (1.0 if _mur_v.y > 2 else .30); velocity = _mur_v - n * 5.0; floor_snap_length = 0; motion_mode = MOTION_MODE_FLOATING; move_and_slide(); motion_mode = MOTION_MODE_GROUNDED
	var touche := false; var sol_ := false; var plafond := false
	for i in get_slide_collision_count():
		var k := get_slide_collision(i)
		for j in k.get_collision_count():
			var nn := k.get_normal(j)
			if absf(nn.y) < .62 and nn.dot(n) > -.35: touche = true; _mur_n = _mur_n.lerp(nn, .5).normalized()
			elif nn.y > .62: sol_ = true
			elif nn.y < -.55 and _mur_v.y > 3 and t > .12: plafond = true
	_mur_t = 0.0 if touche else _mur_t + dt; var d := _mur_v.normalized(); vol.poids = move_toward(vol.poids, 0.0, dt * 6); _oriente(d, _mur_n, dt, 14.0, true); h.ap.speed_scale = clampf(_mur_v.length() / 10.3, .6, 1.7); cap = lerp_angle(cap, atan2(-_mur_v.x, -_mur_v.z), 1 - exp(-dt * 5)) if Vector2(_mur_v.x, _mur_v.z).length() > 3 else cap; rotation.y = cap
	_ph += _mur_v.length() * dt; if _ph > 2.6: _ph = 0.0; G.son("mur_pas" if G.a_son("mur_pas") else "pas_pierre", global_position, -3); Fx.eclats(niveau, centre() - n * .7, 3, "basalte", 3, .07, n); Fx.fumee(niveau, centre() - n * .7, 2, .8, niveau.c_poussiere, .6, 1.4, .2, .1, 0, .35)
	_vent_(_mur_v.length()); G.cam.dist = lerpf(G.cam.dist, 8.4, dt * 3); G.cam.fov = lerpf(G.cam.fov, 68, dt * 3); sil.on = false
	if plafond:
		# un surplomb : on s'écarte et on passe devant
		_fin_chute(); velocity = _mur_n * 9.0 + Vector3(0, 12.0, 0); _vh = Vector3(velocity.x, 0, velocity.z); _libre_t = -.12; return
	if sol_ and _mur_v.y < 1 and t > .2: _fin_chute(); _vh = Vector3(_mur_v.x, 0, _mur_v.z).limit_length(9); velocity = _vh; return
	if _mur_t > .10:
		# le mur s'arrête : on bascule par-dessus
		_fin_chute(); velocity = _mur_v * .55 + Vector3(0, 7.5 if _mur_v.y > 3 else 2.0, 0) - _mur_n * 6.5; _vh = Vector3(velocity.x, 0, velocity.z); _libre_t = 0; return
	if not tient.has("saut") or elan <= 0 or _file == "esquive":
		_file = ""; _fin_chute(); velocity = _mur_n * 10.0 + _mur_v * .45 + Vector3(0, 8.0, 0); _vh = Vector3(velocity.x, 0, velocity.z); h.joue("NinjaJump_Start", .08, 1.6, true); G.son("saut", global_position, -2)
func _oriente(v: Vector3, haut: Vector3, dt: float, k: float, mur := false) -> void:
	# le corps entier pivote autour du bassin ; repère local sans le lacet du CharacterBody
	var inv := Basis(Vector3.UP, rotation.y).inverse(); var q: Quaternion
	if mur:
		var z := -v; var y := haut; var x := y.cross(z).normalized()
		if x.length() < .5: return
		z = x.cross(y).normalized(); q = (inv * Basis(x, y, z)).get_rotation_quaternion()
	else: var sp := v.length(); var w := smoothstep(5.0, 22.0, sp); var l := (inv * v).normalized() if sp > .5 else Vector3.UP; q = Quaternion(Vector3.RIGHT, -clampf(atan2(-l.z, l.y) * w, -2.6, 2.6))
	_q = _q.slerp(q, 1.0 - exp(-dt * k)).normalized(); var pi := Vector3(0, 1.72, 0); var dec := inv * (-haut * .55) if mur else Vector3.ZERO; h.transform = Transform3D(Basis(_q), pi - Basis(_q) * (pi if not mur else Vector3(0, 1.10, 0)) + dec)
func _corps_sol(dt: float) -> void:
	if etat == "fige" and _fige_corps: return
	_q = _q.slerp(Quaternion.IDENTITY, 1.0 - exp(-dt * 9.0)).normalized(); var pi := Vector3(0, 1.72, 0); h.transform = Transform3D(Basis(_q), pi - Basis(_q) * pi) if _q.get_angle() > .004 else Transform3D()
	vol.poids = move_toward(vol.poids, 0.0, dt * 5.0); _vent_(velocity.length() if not is_on_floor() else 0.0); _melee(dt); G.cam.dist = lerpf(G.cam.dist, 7.6 if G.cam.melee else 6.4, dt * 2); G.cam.fov = lerpf(G.cam.fov, 62, dt * 2.5)
	if etat != "rayon" and fais and fais.mesh.get_surface_count() > 0: _eteint_rayon()
var _fige_corps := false
func _vent_(sp: float) -> void: _vent.volume_db = lerpf(_vent.volume_db, linear_to_db(clampf(sp / 48.0, .0005, .9)) - 2.0 if sp > 9 else -60.0, .12); _vent.pitch_scale = clampf(.7 + sp / 70.0, .7, 1.5)
# ------------------------------------------------ Rayon noir
func _eteint_rayon() -> void: (fais.mesh as ImmediateMesh).clear_surfaces(); _lf.light_energy = 0; _ray.stop()
func _rayonne(dt: float) -> void:
	_rt += dt; dernier_combat = 0; souffle -= dt * (24.0 - 3.0 * rang("rayon")); var u := regard_cam(); var au_sol := is_on_floor(); cap = lerp_angle(cap, G.cam.lacet, 1 - exp(-dt * 14)); rotation.y = cap; h.joue("Idle_Loop", .2); vol.pose = "rayon"; vol.poids = move_toward(vol.poids, .85, dt * 7)
	var d := dir_stick() * 3.2; velocity = Vector3(d.x, velocity.y - 24 * dt if not au_sol else -1.0, d.z); if not au_sol: velocity.y = maxf(velocity.y, -3.0)
	move_and_slide(); var o := (h.os_monde("hand_l") + h.os_monde("hand_r")) * .5; var L := 46.0 * clampf(_rt * 5, 0, 1); var c: Vector3 = G.cam.c3.global_position; var sp := get_world_3d().direct_space_state; var r0 := sp.intersect_ray(PhysicsRayQueryParameters3D.create(c + u * 5.0, c + u * 60.0, 1 | 4)); var but: Vector3 = r0.position if r0 else c + u * 60.0
	if cible and is_instance_valid(cible) and cible.etat != "mort": var w := cible.global_position + Vector3(0, 1.7, 0); if u.angle_to(w - c) < .2: but = w
	var a := (but - o).normalized(); var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + a * L, 1)); var fin: Vector3 = r.position if r else o + a * L
	_dessine(o, fin, 1.0 + .15 * sin(t * 47) + .15 * rang("rayon")); _lf.global_position = fin - a; _lf.light_energy = 4.0; G.tremble(.14)
	if Engine.get_physics_frames() % 6 == 0:
		for g in get_tree().get_nodes_in_group("frappable"): var q: Vector3 = g.global_position + Vector3(0, 1.5, 0); if g.etat != "mort" and Geometry3D.get_closest_point_to_segment(q, o, fin).distance_to(q) < g.rayon + 1.2: g.frappe((7.0 + 2.5 * rang("rayon")) * force(), o, "leger")
		if r: Fx.eclats(niveau, fin, 4, "basalte", 8, .14, r.normal); Fx.etincelles(niveau, fin, 5, Color(1, .85, .6), 8, r.normal); Fx.fumee(niveau, fin, 2, 1.0, Color(.05, .045, .04), .7, 2, .2, .2, 0, .6)
	if not tient.has("rayon") or souffle <= 0 or _file in ["esquive", "saut"]: _eteint_rayon(); change("libre")
func _dessine(a: Vector3, b: Vector3, l: float) -> void:
	var im: ImmediateMesh = fais.mesh; im.clear_surfaces(); fais.global_transform = Transform3D(Basis(), a); var L := a.distance_to(b); if L < .5: return
	_fm.set_shader_parameter("longueur", L); var c: Vector3 = G.cam.c3.global_position; im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var n := 10
	for i in n + 1: var u := i / float(n); var p := a.lerp(b, u); var x := (b - a).cross(p - c).normalized() * l * (.45 + .55 * smoothstep(0, .06, u)); im.surface_set_uv(Vector2(u, 0)); im.surface_add_vertex(p - x - a); im.surface_set_uv(Vector2(u, 1)); im.surface_add_vertex(p + x - a)
	im.surface_end()
# ------------------------------------------------ Main Noire
func _main(dt: float) -> void:
	_pris -= dt; var mx := 2 + rang("main")
	if tient.has("main") and actif and etat in ["libre", "chute", "mur", "esquive"] and rocs.size() < mx and _pris <= 0: _pris = .26; _arrache()
	var i := 0
	for r in rocs.duplicate():
		if not is_instance_valid(r.n): rocs.erase(r); continue
		r.t += dt; var g: float = r.t * 1.8 + i * TAU / maxf(rocs.size(), 1); var but := centre() + Vector3(cos(g) * 1.9, 1.1 + sin(r.t * 2 + i) * .2, sin(g) * 1.9); r.n.global_position = (r.n.global_position as Vector3).lerp(but, 1.0 - exp(-dt * lerpf(4, 18, clampf(r.t, 0, 1)))); r.n.rotate(Vector3(.4, .8, .2).normalized(), dt * 2.4); i += 1
func _arrache() -> void:
	var a := randf() * TAU; var p := global_position + Vector3(cos(a), 0, sin(a)) * randf_range(2, 4); var s := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 2, 0), p - Vector3(0, 40, 0), 1)); if s: p = s.position
	var m := MeshInstance3D.new(); m.mesh = CosFx.Rocs.maille(randi()); m.material_override = CosFx.Rocs.matiere("falaise"); m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; niveau.add_child(m); m.global_position = p; m.scale = Vector3.ONE * .05; m.create_tween().tween_property(m, "scale", Vector3.ONE * randf_range(.5, .68), .3); m.rotation = Vector3(randf() * 6, randf() * 6, 0)
	rocs.append({"n": m, "t": 0.0}); G.son("main_noire", null, -9, 1.1); G.tremble(.12, 12); Fx.eclats(niveau, p, 6, "falaise", 4, .1); Fx.fumee(niveau, p, 4, 1.0, Color(.04, .035, .03), .7, 2, .3, .4, 0, .7)
func _lance_rocs() -> void:
	if rocs.is_empty(): return
	dernier_combat = 0; var L := rocs; rocs = []; var C := []; var u := regard_cam(); var c: Vector3 = G.cam.c3.global_position
	for g in get_tree().get_nodes_in_group("cible"): if g.etat != "mort" and g.global_position.distance_to(global_position) < 48 and u.angle_to(g.global_position + Vector3(0, 1.5, 0) - c) < .55: C.append([u.angle_to(g.global_position + Vector3(0, 1.5, 0) - c), g])
	C.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); var i := 0
	for r in L:
		if not is_instance_valid(r.n): continue
		var o := Jet.new(); o.n = r.n; o.niveau = niveau; o.deg = (17.0 + 4.0 * rang("main")) * force(); o.but = C[i % C.size()][1] if not C.is_empty() else null; o.v = u * 30.0 + Vector3(0, 2, 0); o.ret = i * .09; niveau.add_child(o); i += 1
var _mt := 0.0
func _melee(dt: float) -> void:
	# en mêlée, la caméra monte et recule un peu : les ennemis au sol restent dans l'image
	_mt -= dt; if _mt > 0: return
	if U.geant(): G.cam.melee = false; G.cam.plonge = -.22; return
	_mt = .25; var pres := false
	for g in niveau.gardes: if is_instance_valid(g) and g.global_position.distance_to(global_position) < 13.0: pres = true; break
	G.cam.melee = pres; G.cam.plonge = -.30 if pres else -.16
class Jet extends Node3D:
	var n: Node3D; var but = null; var v := Vector3.ZERO; var ret := 0.0; var t := 0.0; var deg := 16.0; var niveau: Node; var part := false
	func _physics_process(dt: float) -> void:
		t += dt; if not is_instance_valid(n): queue_free(); return
		if t < ret: return
		if not part: part = true; G.son("lancer", n.global_position, -3)
		if but != null and is_instance_valid(but) and but.etat != "mort": v = v.lerp((but.global_position + Vector3(0, 1.5, 0) - n.global_position).normalized() * 52.0, 1 - exp(-dt * (5 + t * 8)))
		else: v = v.lerp(v.normalized() * 48.0, dt * 4); v.y -= 9 * dt
		var a := n.global_position; var b := a + v * dt; n.global_position = b; n.rotate(Vector3(.6, .5, .3).normalized(), dt * 9)
		for g in get_tree().get_nodes_in_group("frappable"):
			var q: Vector3 = g.global_position + Vector3(0, 1.5, 0)
			if g.etat != "mort" and Geometry3D.get_closest_point_to_segment(q, a, b).distance_to(q) < g.rayon + 1.1:
				g.frappe(deg, a, "fort"); _eclate(b)
				if is_instance_valid(G.heros): G.heros.souffle = minf(100, G.heros.souffle + 5)
				return
		if t > 3.0 or not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b + v * dt, 1)).is_empty(): _eclate(b)
	func _eclate(p: Vector3) -> void: Fx.eclats(niveau, p, 14, "falaise", 9, .2, -v.normalized()); Fx.fumee(niveau, p, 8, 1.7, niveau.c_poussiere, 1.0, 4, .5, .1, 0, .5); G.son("impact_pierre", p, 2, .8); G.tremble(.2, 14); n.queue_free(); queue_free()
# ------------------------------------------------ porter quelqu'un ou quelque chose
func prend(o: Node3D) -> void: _portee = o; if o.get_parent(): o.reparent(niveau, false)
func depose() -> Node3D: var o := _portee; _portee = null; return o
func _process(_dt: float) -> void:
	var T := get_global_transform_interpolated(); if _bord and G.cam: var cb: Basis = G.cam.c3.global_basis; _bord.global_position = T.origin + Vector3(0, 2.6, 0) - cb.x * 1.8 + cb.z * 1.6
	if _portee and is_instance_valid(_portee): _portee.global_transform = T * Transform3D(Basis(), Vector3(0, 1.75, -.95))
	if h.ik == null: return
	for s in ["l", "r"]:
		var c := 1.0 if s == "r" else -1.0
		if _portee and is_instance_valid(_portee): h.ik.bras[s] = {"cible": T * Vector3(.42 * c, 1.72, -1.05), "w": 1.0}
		elif h.ik.bras.has(s) and not bras_libres: h.ik.bras.erase(s)
var bras_libres := false
func recoit(deg: float, de: Vector3, type := "leger", src: Node = null) -> String:
	if etat in ["chute", "mur"] and invuln <= 0: _fin_chute()
	if etat == "rayon": _eteint_rayon(); change("libre")
	return super(deg * (1.0 - .06 * rang("peau")), de, type, src)
func _meurt() -> void:
	for r in rocs: if is_instance_valid(r.n): r.n.queue_free()
	rocs.clear(); tient.clear(); sil.on = false; super()
func fige(a := "Idle_Loop", fondu := .3) -> void:
	tient.clear(); appui = false; _eteint_rayon(); sil.on = false
	for s in silm: s.on = false
	super(a, fondu)
