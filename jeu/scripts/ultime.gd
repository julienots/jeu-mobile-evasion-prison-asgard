class_name Ultime extends Node
# Les grands pouvoirs, communs aux trois chapitres. Un seul part à la fois, quand le souffle est plein.
const L := {
	"eruption": ["Éruption", "Tout ce qui t'entoure s'envole."],
	"million": ["Le Millionième Coup", "Un seul coup. Devant toi, le sol se fend."],
	"etoiles": ["Pluie d'étoiles", "Les étoiles mortes retombent sur eux."],
	"arret": ["L'Arrêt", "Le monde se fige. Pas toi."],
	"montagne": ["La Montagne", "Ils t'ont fait pierre. Deviens-la."]}
const ORDRE := ["eruption", "million", "etoiles", "arret", "montagne"]
const PART_BOSS := .14; const T_ARRET := 6.0; const T_MONT := 14.0; const GEANT := 2.4
static var arrete := false; static var dette := {}   # l'Arrêt : coups retenus, par ennemi
var H: Heros; var id := ""; var ev := 0; var u := Vector3.FORWARD; var p0 := Vector3.ZERO; var front := 0.0; var vus := {}; var budget := {}; var cine := false; var arr_t := 0.0; var mont_t := 0.0; var _geles := []; var _voile: MeshInstance3D; var _hc := 0.0; var _scan := 0.0; var _chute0 := 1.0; var _pas_f := 0.0; var _n_et := 0; var repos := 0.0; var _souf0 := 0.0; var _muet := false
func _init(h: Heros) -> void: H = h; name = "ultime"
func _exit_tree() -> void:
	# le niveau s'en va : on rend tout, sans effet ni bruit
	arrete = false; dette = {}; _geles = []; mont_t = 0.0; _silence(false)
# ------------------------------------------------ ce qu'on possède
static func connus() -> Array:
	var sv: Dictionary = G.sv; if sv.etape in ["ville", "univers"] or sv.get("chap3", false): return ["eruption", "million", "etoiles", "arret"] + ([] if G.heros is Fin else ["montagne"])
	var n: int = sv.balises.size(); if sv.boss: n = 4
	return ORDRE.slice(0, n + 1)
static func choisi() -> String: var c := connus(); var x: String = G.sv.get("ult", "eruption"); return x if x in c else "eruption"
static func choisit(x: String) -> void: G.sv["ult"] = x
static func est_boss(e: Node) -> bool: return e is Sonneur or e is Boss3 or e is Juge
# ------------------------------------------------ dégâts : un chef ne tombe jamais d'un seul pouvoir
func blesse(e: Node, d: float, de: Vector3, ty: String) -> void:
	if not is_instance_valid(e) or e.etat == "mort": return
	if est_boss(e):
		var r: float = budget.get(e, float(e.pvm) * PART_BOSS); d = minf(d, r); budget[e] = r - d; if d < .5: return
		if e is Sonneur or e is Boss3: e.posture = minf(e.posture_max, e.posture + 34)
	e.frappe(d, de, ty)
func _pos(e: Node) -> Vector3: return e.centre() if e.has_method("centre") else (e as Node3D).global_position + Vector3(0, 1.3, 0)
func _tous() -> Array: return get_tree().get_nodes_in_group("frappable").filter(func(e: Node) -> bool: return e.etat != "mort")
func _cibles(r: float) -> Array:
	var c := H.centre_(); var o := get_tree().get_nodes_in_group("cible").filter(func(e: Node) -> bool: return e.etat != "mort" and _pos(e).distance_to(c) < r); o.sort_custom(func(a: Node, b: Node) -> bool: return _pos(a).distance_squared_to(c) < _pos(b).distance_squared_to(c)); return o
func vol() -> bool: return H is Fin
# ------------------------------------------------ départ
func lance() -> void:
	var x := choisi(); if x == "montagne" and mont_t > 0 or x == "arret" and arrete: return
	id = x; repos = 16.0; _souf0 = 0.0
	if id == "eruption":
		if vol(): (H as Fin)._lance_nom()
		else: H._lance_eruption()
		return
	H.change("ultime"); H.souffle = 0.0; H.invuln = 5.0; H.dernier_combat = 0.0; H.recul = Vector3.ZERO; ev = 0; vus = {}; budget = {}; front = 0.0; p0 = H.global_position; var e := H.vise(26.0) if not vol() else H.vise()
	if e: H.cible = e; u = _pos(e) - H.centre_()
	else: u = -H.global_basis.z if not vol() else (H as Fin).regard_cam()
	if not vol(): u.y = 0
	u = u.normalized(); if not vol() or Vector2(u.x, u.z).length() > .1: H.cap = atan2(-u.x, -u.z); H.rotation.y = H.cap
	if vol(): (H as Fin).vol.poids = 0.0
	var a: String = {"million": "Million", "etoiles": "Etoiles", "arret": "Arret", "montagne": "Montagne"}[id]; H.h.joue(a, .12, 1.0, true)
	match id:
		"million": _silence(true); G.son("ult_charge", null, 3); cine = _peut_cine()
		"etoiles": G.son("ult_appel", null, 2); cine = _peut_cine(); _ciel(.42, .7)
		"arret": G.son("ult_souffle", null, 0)
		"montagne": G.son("ult_pierre", null, 3); cine = _peut_cine()
	if G.ui: G.ui.pouvoir_nom(L[id][0])
func _peut_cine() -> bool: return G.cam != null and not G.cam.cine
func _rends(d := .5) -> void: if cine and G.cam and is_instance_valid(G.cam): cine = false; G.cam.rends(d)
func _oeil(f: Vector3, d: Vector3, L_: float) -> Vector3: return _oeil_(f, d, L_, Vector3.UP.cross(u))
func _oeil_(f: Vector3, d: Vector3, L_: float, lat: Vector3) -> Vector3:
	# recule jusqu'au premier mur ; si ce côté est bouché, on prend l'autre
	var best := f + d.normalized() * 1.5; var bl := 0.0; lat = lat.normalized(); var sp := H.get_world_3d().direct_space_state
	for s in [1.0, -1.0]:
		var v := d; if s < 0: v = d - lat * d.dot(lat) * 2.0
		v = v.normalized(); var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(f, f + v * (L_ + .4), 1)); var l: float = f.distance_to(r.position) - .4 if r else L_
		if l > bl + .5: bl = l; best = f + v * l
		if l >= L_ - .1: break
	return best
func _plan(f: Vector3, d: Vector3, L_: float, but: Vector3, fv: float, roulis := 0.0) -> void:
	if not cine: return
	G.cam.plan(_oeil(f, d, L_), but, fv, roulis)
func _silence(b: bool) -> void:
	if b == _muet: return
	_muet = b; var i := AudioServer.get_bus_index("Musique"); var fil := AudioServer.get_bus_effect_count(i) - 1; if fil < 0 or not (AudioServer.get_bus_effect(i, fil) is AudioEffectLowPassFilter): return
	AudioServer.set_bus_effect_enabled(i, fil, b)
func _ciel(k: float, d: float) -> void:
	# le jour baisse pendant l'appel, puis revient
	var n: Node = H.niveau if not vol() else (H as Fin).N; var e: Environment = n.get("env"); if e == null: return
	var b := float(n.get("expo")) * float(G.rg.lumiere) if n.get("expo") != null else e.tonemap_exposure; var t := n.create_tween(); t.tween_property(e, "tonemap_exposure", b * k, d); t.tween_interval(1.6); t.tween_property(e, "tonemap_exposure", b, 1.4)
# ------------------------------------------------ déroulé, appelé par le héros tant qu'il est dans l'état « ultime »
func pas(v: Vector3, dt: float) -> Vector3:
	H.dernier_combat = 0.0; var t := H.t
	match id:
		"million": _million(t, dt)
		"etoiles": _etoiles(t)
		"arret": _arret(t)
		"montagne": _montagne(t)
	return v.lerp(Vector3.ZERO, 1 - exp(-dt * 9)) if H.etat == "ultime" else v
func _fin_geste() -> void: _rends(.45); H.invuln = .5; H.h.set_lueur(1.0); if vol(): (H as Fin).vol.poids = 1.0
func _fini() -> void: _fin_geste(); H.change("libre"); id = ""
# ---------- Le Millionième Coup
func _million(t: float, dt: float) -> void:
	var c := H.centre_(); var n := H.niveau; var lat := Vector3.UP.cross(u); var poing := H.h.os_monde("hand_r")
	if t < 1.335:
		H.h.set_lueur(1.0 + t * 3.4); G.tremble(.10 + .20 * t)
		if t < .66: var k := t / .66; _plan(c + Vector3(0, .1, 0), u * .82 + lat * .62 - Vector3(0, .16, 0), lerpf(4.6, 3.7, k), c + Vector3(0, .45, 0), lerpf(44, 38, k), .05)
		else: var k := (t - .66) / .675; _plan(c + Vector3(0, .2, 0), -u * .86 - lat * .62 + Vector3(0, .10, 0), lerpf(4.8, 3.9, k), c + u * 6 + Vector3(0, .1, 0), lerpf(56, 42, k * k), -.06 * k)
		if Engine.get_physics_frames() % 4 == 0: Fx.fumee(n, poing, 1, .5 + t * .5, Color(.03, .027, .024), .5, 1.0, .1, .5, 0, .85)
		if Engine.get_physics_frames() % 6 == 0: var a := randf() * TAU; FxU.arc(n, poing, poing + Vector3(cos(a), randf_range(-1.4, .6), sin(a)) * (.5 + t), .05 + .05 * t, .14, 1)
		if ev == 0 and t > .12: ev = 1; _pierres(p0, 5.0, 26, 1.3)
		if ev == 1 and t > .70: ev = 2; G.son("coeur", null, 4, .8)
		return
	if not H._porte:
		H._porte = true; H.h.set_lueur(1.0); front = 0.0; var o := H.h.os_monde("hand_r"); _choc_cam(c, 0.0); G.cam._process(0.0); FxU.encre(n, c + u * .8, .15); G.arret(.15);   # la caméra coupe avant le flash : il fige le bon plan
		G.tremble(1.35, 320); G.son("ult_coup", null, 5); G.son("bang", null, 2, .6); _silence(false); _fend(n)
		CosFx.choc(n, o + u * 5, 5.0, .4, Color(1, .92, .78), .15, 1.2, 2.4); CosFx.disque(n, o + u, u, 8, .5, Color(.95, .88, .74), 1.1); CosFx.disque(n, o + u * 7, u, 15, .8, Color(.95, .88, .74), .9); FxU.gerbe_arcs(n, p0 + u * 2, 13.0, 9, .24, .5); Fx.lumiere(n, o + u, Color(1, .92, .78), 14, 26, .5); if not vol(): Fx.fumee(n, p0, 14, 3.0, n.c_poussiere, 1.6, 8, 1.4, .15, 0, .5)
	if front < 72.0:
		var f0 := front; front = minf(72.0, front + 116.0 * dt)
		for e in _tous():
			if vus.has(e): continue
			var q: Vector3 = _pos(e) - p0 - Vector3(0, 1.3, 0); var s := q.dot(u); var ly := q - u * s; var ra: float = float(e.rayon) if e.get("rayon") != null else 1.0
			if vol(): s /= 2.2
			if s < front + ra and s > -3.0 and ly.length() < (4.6 + maxf(s, 0) * .09 if not vol() else 12.0 + maxf(s, 0) * .3) + ra: vus[e] = 1; blesse(e, 96.0 * H.force(), _pos(e) - u * 4 - Vector3(0, .0, 0), "lourd")
		if int(front / 6.0) > int(f0 / 6.0): _jaillit(p0 + u * front * (1.0 if not vol() else 2.2), front)
		if vol(): (H as Fin).N.frappe_monde(p0 + u * front * 2.2, u, 9.0, 60.0 * H.force())
	_choc_cam(c, t - 1.335)
	if t > 2.02 and cine: _rends(.5)
	if t > 2.25: _fini()
func _choc_cam(c: Vector3, kk: float) -> void: var lat := Vector3.UP.cross(u); _plan(c + Vector3(0, .6, 0), -u * .84 + lat * .52 + Vector3(0, .20, 0), 6.0 + kk * 1.4, c + u * 13 + Vector3(0, .1, 0), 68 - kk * 8, .03)
func _fend(n: Node) -> void:
	if not vol(): FxU.fissure(n, p0 + u * 1.6, u, 72.0, 5.2, .62, 7.0); return
	var f := FxU.Fissure.new(); f.vide = true; f.o = H.centre_() + u * 2; f.u = u; f.L = 160.0; f.larg = 13.0; f.dur = .62; f.tenue = 5.0; n.add_child(f)   # le vide se fend aussi
func _jaillit(p: Vector3, s: float) -> void:
	var n := H.niveau; if vol(): CosFx.disque(n, p, u, 10 + s * .2, .6, Color(.95, .88, .74), 1.5); CosFx.fumee_noire(n, p, 4, 5.0, .8, 6, 2.0); return
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 4, 0), p - Vector3(0, 9, 0), 1); var r := H.get_world_3d().direct_space_state.intersect_ray(q); if r: p = r.position
	else: return
	Fx.eclats(n, p, 9, "falaise", 13, .34, (Vector3.UP * 1.4 + u * .5).normalized()); Fx.fumee(n, p + Vector3(0, .5, 0), 5, 2.8, n.c_poussiere, 1.5, 6, 1.4, .8, 0, .5); G.son("impact_pierre", p, 4, .6); if int(s / 6.0) % 3 == 0: FxU.gerbe_arcs(n, p, 6.0, 4, .16, .3); Fx.lumiere(n, p + Vector3(0, 1, 0), Color(1, .55, .22), 5, 11, .5)
	if n.has_method("cratere") and int(s / 6.0) in [2, 6, 10]: n.cratere(p, 3.4)
func _pierres(p: Vector3, r: float, nb: int, d: float) -> void:
	# les cailloux se décollent du sol
	Fx.eclats(H.niveau, p, 1, "falaise", 1, .01); var q := CPUParticles3D.new(); q.one_shot = true; q.emitting = false; q.amount = int(nb * [.5, .8, 1.0][int(G.rg.qualite)]); q.lifetime = d + .5; q.explosiveness = .3; q.mesh = Fx._pm; q.material_override = Mats.m("falaise"); q.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING; q.emission_ring_axis = Vector3.UP; q.emission_ring_radius = r; q.emission_ring_inner_radius = 1.0; q.emission_ring_height = .1; q.direction = Vector3.UP; q.spread = 8; q.gravity = Vector3(0, 1.4, 0); q.initial_velocity_min = .3; q.initial_velocity_max = 1.2; q.angular_velocity_max = 120; q.angle_max = 360; q.scale_amount_min = .05; q.scale_amount_max = .22; q.cast_shadow = 0
	var cu := Curve.new(); cu.add_point(Vector2(0, 0)); cu.add_point(Vector2(.15, 1)); cu.add_point(Vector2(.85, 1)); cu.add_point(Vector2(1, 0)); q.scale_amount_curve = cu; H.niveau.add_child(q); q.global_position = p + Vector3(0, .1, 0); q.emitting = true; q.finished.connect(q.queue_free)
# ---------- Pluie d'étoiles
func _etoiles(t: float) -> void:
	var c := H.centre_(); var lat := Vector3.UP.cross(u)
	if t < .95: _plan(c, u * .72 + lat * .5 - Vector3(0, .20, 0), 5.2 - t * .8, c + Vector3(0, 1.1 + t * 1.5, 0), 52, .04)
	elif t < 2.2: _plan(c + Vector3(0, 1.0, 0), -u * .88 + lat * .3 + Vector3(0, .36, 0), 9.0 + t, c + u * 9 + Vector3(0, 3.2, 0), 70)
	if ev == 0 and t > .55: ev = 1; H.h.set_lueur(3.0); G.tremble(.5, 80); var hd := (H.h.os_monde("hand_l") + H.h.os_monde("hand_r")) * .5; CosFx.eclair(H.niveau, hd + Vector3(0, .6, 0), 5, Color(1, .86, .6), .6, 1.0); CosFx.disque(H.niveau, hd + Vector3(0, 1, 0), Vector3.UP, 12, .8, Color(1, .8, .5), 1.6)
	if ev == 1 and t > .95: ev = 2; _seme()
	if ev == 2 and t > 1.42: ev = 3; H.h.set_lueur(1.0); G.tremble(.7, 90); if not vol(): Fx.onde(H.niveau, p0, 9, Color(1, .8, .5), .5)
	if t > 2.15 and cine: _rends(.7)
	if t > 2.25: _fini()
func _seme() -> void:
	var C := _cibles(46.0 if not vol() else 190.0); var n := H.niveau; var N := 12; var k := 1.0 if not vol() else 3.4; var ciel := (Vector3(0, .60, 0) + u * 1.0 + Vector3.UP.cross(u) * .45).normalized() * 95.0 * k; var milieu := p0 + u * 12.0 * k
	for i in N + 1:
		var gros := 1.0 if i < N else 2.6; var p := milieu
		if i == N: p = _sous(C[0]) if not C.is_empty() else milieu
		elif not C.is_empty() and i < maxi(C.size(), 8): p = _sous(C[i % C.size()]) + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * (1.2 if i < C.size() else 4.5) * k
		else: var a := randf() * TAU; p = milieu + Vector3(cos(a), 0, sin(a)) * randf_range(4, 17) * k
		if not vol(): var r := H.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 30, 0), p - Vector3(0, 30, 0), 1)); if r: p = r.position
		if vol() and i % 3 == 0: p += Vector3(0, randf_range(-14, 14), 0)
		var s := FxU.Comete.new(); s.a = p + ciel + Vector3(randf_range(-9, 9), 0, randf_range(-9, 9)) * k; s.b = p; s.d = .95 if i < N else 1.15; s.ret = .05 + i * .10 + (.3 if i == N else 0.0); s.gros = gros * (1.0 if not vol() else 2.6); s.au_sol = _tombe; n.add_child(s)
	G.son("ult_chute", null, 2)
func _sous(e: Node) -> Vector3: return (e as Node3D).global_position if not vol() else _pos(e)
func _tombe(p: Vector3, g: float) -> void:
	if not is_instance_valid(H) or not H.is_inside_tree(): return
	var n := H.niveau; var gr := g > 2.0 and not vol() or g > 5.0; var R := (4.4 if not gr else 11.0) * (1.0 if not vol() else 3.6); var k := 1.0 if not vol() else 3.0
	for e in _tous(): var d := _pos(e).distance_to(p + (Vector3(0, 1.3, 0) if not vol() else Vector3.ZERO)); var ra: float = float(e.rayon) if e.get("rayon") != null else 1.0; if d < R + ra: blesse(e, (30.0 if not gr else 80.0) * H.force() * (1.0 - .4 * clampf(d / R, 0, 1)), p, "envol")
	CosFx.eclair(n, p + Vector3(0, 1, 0) * k, (5 if not gr else 15) * k, Color(1, .74, .42), .28 if not gr else .55, .9); Fx.eclats(n, p, 8 if not gr else 26, "falaise", (9 if not gr else 17) * k, (.2 if not gr else .42) * k); Fx.fumee(n, p + Vector3(0, .6, 0), 5 if not gr else 18, (2.4 if not gr else 4.6) * k, Color(.09, .07, .055), 1.4 if not gr else 2.4, (4 if not gr else 11) * k, 1.0 * k, .5, 0, .7); _n_et += 1; if gr or _n_et % 4 == 0: Fx.lumiere(n, p + Vector3(0, 1.6, 0) * k, Color(1, .58, .24), 4 if not gr else 5, (10 if not gr else 20) * k, .35 if not gr else .8)
	G.son("ult_impact" if gr else "mur_explosion", p, 6 if gr else -1, randf_range(.95, 1.25) if not gr else .8); G.tremble(.45 if not gr else 1.3, 30 if not gr else 260)
	if vol(): (H as Fin).N.frappe_monde(p, u, 6.0 if not gr else 15.0, (14.0 if not gr else 55.0) * H.force()); if gr: CosFx.choc(n, p, R * 1.6, .9, Color(1, .82, .5), .5, 1.3)
	if vol(): return
	Fx.onde(n, p, R * 1.3, Color(1, .72, .4), .45)
	if n.has_method("cratere") and (gr or randf() < .3): n.cratere(p, 2.6 if not gr else 6.5)
	if gr: FxU.encre(n, p, .12); G.arret(.09); FxU.rose(n, p, 13, 6, 6.0); CosFx.choc(n, p, 14, .7, Color(1, .82, .5), .5, 1.3); Fx.braises(n, p + Vector3(0, .4, 0), 5, 40, 3.0)
# ---------- L'Arrêt
func _arret(t: float) -> void:
	if ev == 0 and t > .34: ev = 1; G.tremble(.3)
	if ev == 1 and t > .60: ev = 2; _fige_monde()
	if t > .95 or (ev == 2 and (H._file != "" or H.dir_stick().length() > .4)): _fini()
func _fige_monde() -> void:
	arrete = true; dette = {}; _mq = 0; arr_t = T_ARRET; _scan = 0.0; _geles = []; budget = {}; G.son("arret_debut", null, 4); G.tremble(.8, 120); G.arret(.08); _silence(true); var n := H.niveau; var p := H.h.os_monde("hand_r"); CosFx.choc(n, p, 16 if not vol() else 60, .7, Color(.95, .90, .8), .0, 1.0, 2.2)
	if G.peut("contact") and int(G.rg.qualite) > 0: _voile = FxU.plein("arret", 118); var s: ShaderMaterial = _voile.material_override; s.set_shader_parameter("but", FxU.ecran(p)); n.add_child(_voile); var tw := _voile.create_tween(); tw.tween_method(func(x: float) -> void: s.set_shader_parameter("r", x), 0.0, 2.4, .55).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	else: var e: Environment = n.get("env"); if e: e.adjustment_saturation = .15
	_gele()
func _gele() -> void:
	for e in get_tree().get_nodes_in_group("cible") + get_tree().get_nodes_in_group("arretable"):
		if e in _geles or e.process_mode == Node.PROCESS_MODE_DISABLED: continue
		if e.get("etat") == "mort": continue
		if e is CollisionObject3D: e.disable_mode = CollisionObject3D.DISABLE_MODE_KEEP_ACTIVE
		e.process_mode = Node.PROCESS_MODE_DISABLED; _geles.append(e)
	var f: Node = H.niveau.get("foule") if H.niveau.get("foule") else null; if f and f.is_physics_processing(): f.set_physics_process(false)
	var tr: Node = H.niveau.get("traits") if H.niveau.get("traits") else null; if tr: tr.set_process(false)
static func retient(e: Node3D, d: float, ty: String) -> bool:
	# pendant l'Arrêt, le coup porte mais rien ne bouge : on lui laisse sa marque, il paiera après
	if not arrete: return false
	var x: Array = dette.get(e, [0.0, "leger", 0]); x[0] += d; x[2] += 1; if ty != "leger": x[1] = ty
	dette[e] = x; var c: Vector3 = e.centre() if e.has_method("centre") else e.global_position + Vector3(0, 1.4, 0); var n: Node = G.niveau; Fx.etincelles(n, c, 6, Color(1, .9, .7), 6); _marque(n, c); G.son("arret_coup", c, 1, 1.0 + .04 * mini(x[2], 12)); return true
static var _mq := 0
static func _marque(n: Node, c: Vector3) -> void:
	# chaque coup retenu laisse une fêlure de lumière sur le corps, jusqu'à ce que le temps reparte
	_mq += 1; if _mq > 26: return
	var d := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized() * randf_range(.8, 1.5); var f := FxU.arc(n, c + d, c - d * .9, .10, 7.0, 1); f.add_to_group("feles")
func _rend_monde() -> void:
	if not arrete: return
	arrete = false; arr_t = 0.0; get_tree().call_group("feles", "queue_free"); _silence(false); G.son("arret_fin", null, 5)
	for e in _geles: if is_instance_valid(e): e.process_mode = Node.PROCESS_MODE_INHERIT
	_geles = []; var n: Node = H.niveau if is_instance_valid(H) else null; if n == null or not is_instance_valid(n) or not n.is_inside_tree(): dette = {}; if is_instance_valid(_voile): _voile.queue_free(); return
	if n == null or not is_instance_valid(n) or not n.is_inside_tree(): return
	var f: Node = n.get("foule") if n.get("foule") else null; if f: f.set_physics_process(true)
	var tr: Node = n.get("traits") if n.get("traits") else null; if tr: tr.set_process(true)
	if is_instance_valid(_voile): var v := _voile; var s: ShaderMaterial = v.material_override; s.set_shader_parameter("but", FxU.ecran(H.centre_())); var tw := v.create_tween(); tw.set_ignore_time_scale(true); tw.tween_method(func(x: float) -> void: s.set_shader_parameter("r", x), 1.6, 0.0, .28); tw.tween_callback(v.queue_free); _voile = null
	var env: Environment = n.get("env"); if env: env.adjustment_saturation = 1.05
	var D := dette; dette = {}; var gros := false
	for e in D: if is_instance_valid(e) and e.etat != "mort": gros = true
	if gros: G.arret(.12); G.tremble(1.1, 220); var c0 := H.centre_(); FxU.encre(n, c0 - G.cam.c3.global_basis.z * 5, .12)
	for e in D:
		if not is_instance_valid(e) or e.etat == "mort": continue
		var c := _pos(e); var de := H.centre_(); de.y = c.y; blesse(e, float(D[e][0]) * 1.35, de, "envol" if int(D[e][2]) > 2 or D[e][1] != "leger" else "fort"); FxU.gerbe_arcs(n, c, 3.0, 4, .10, .3, false); CosFx.eclair(n, c, 4, Color(1, .9, .72), .25, 1.0)
	H.souffle = minf(35.0, H.souffle)
# ---------- La Montagne
func _montagne(t: float) -> void:
	var c := H.centre_(); var lat := Vector3.UP.cross(u); var n := H.niveau
	if t < 1.12: _plan(c - Vector3(0, .6, 0), u * .9 + lat * .5 + Vector3(0, .10, 0), 5.6, c - Vector3(0, .3, 0), 50, .04)
	elif t < 2.2: var k := clampf((t - 1.12) / .5, 0, 1); _plan(c - Vector3(0, .9, 0), u * .9 + lat * .55 - Vector3(0, .02, 0), 6.5 + 6.0 * k, H.global_position + Vector3(0, 1.6 + 3.1 * k, 0), 56, .04)
	if ev == 0 and t > .42: ev = 1; H._porte = true; G.son("onde_choc", null, 0, .7); G.tremble(.7, 90); FxU.rose(n, p0, 7, 5, 6.0); _aspire()
	if ev >= 1 and t < 1.12: G.tremble(.35); if Engine.get_physics_frames() % 9 == 0: FxU.gerbe_arcs(n, p0, 5.0, 3, .12, .2)
	if ev == 1 and t > 1.06: ev = 2; _chute0 = H.h.chute; mont_t = T_MONT; var tw := H.create_tween().set_parallel(); tw.tween_method(_grandit, 1.0, GEANT, .52).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_method(H.h.set_pierre, _chute0, .16, .5); G.cam.gros_vise = 1.62
	if ev == 2 and t > 1.58: ev = 3; G.son("ult_rugit", null, 6); G.arret(.07); G.tremble(1.4, 420); FxU.encre(n, H.global_position + Vector3(0, 5, 0), .12, false); Fx.onde(n, p0, 22, Color(.95, .88, .74), .8, 1.5); Fx.fumee(n, p0, 22, 4.0, n.c_poussiere, 2.0, 12, 2.2, .2, 0, .5); Fx.eclats(n, p0, 26, "falaise", 14, .36); for e in _tous(): if _pos(e).distance_to(c) < 12: blesse(e, 34.0 * H.force(), c, "envol")
	if t > 2.15: _fini(); H.h.joue("Idle_Loop", .3)
func _aspire() -> void:
	# la pierre des environs lui revient
	for i in [10, 16, 22][int(G.rg.qualite)]:
		var a := randf() * TAU; var r := randf_range(4, 8); var p := p0 + Vector3(cos(a) * r, .1, sin(a) * r); var m := MeshInstance3D.new(); m.mesh = CosFx.Rocs.maille(i); m.material_override = CosFx.Rocs.matiere("falaise"); m.cast_shadow = 0; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; H.niveau.add_child(m); m.global_position = p; m.scale = Vector3.ONE * .02; var s := randf_range(.22, .52); var tw := m.create_tween(); tw.tween_interval(randf() * .25); tw.tween_property(m, "scale", Vector3.ONE * s, .12); var but := p0 + Vector3(randf_range(-.4, .4), randf_range(.6, 2.2), randf_range(-.4, .4))
		tw.parallel().tween_property(m, "global_position", p + Vector3(0, randf_range(1.0, 2.6), 0), .28).set_ease(Tween.EASE_OUT); tw.parallel().tween_property(m, "rotation", Vector3(randf() * 5, randf() * 5, 0), .5); tw.tween_property(m, "global_position", but, .20).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); tw.tween_callback(m.queue_free)
func _grandit(k: float) -> void: H.gabarit = k; H.h.sc.scale = Vector3.ONE * Heros.ECH * k; H.h.ech = Heros.ECH * k
func _rapetisse() -> void:
	if mont_t <= 0 and H.gabarit <= 1.01: return
	mont_t = 0.0; var n := H.niveau; G.cam.gros_vise = 1.0; var tw := H.create_tween().set_parallel(); tw.tween_method(_grandit, H.gabarit, 1.0, .4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN); tw.tween_method(H.h.set_pierre, H.h.chute, _chute0, .45); G.son("eboulement", H.global_position, 2, 1.2); G.tremble(.5, 60)
	Fx.debris(n, H.global_position + Vector3(0, 4, 0), "falaise", 12, Vector3(1.2, 2.6, 1.2), Vector3.ZERO, .7); Fx.fumee(n, H.global_position + Vector3(0, 2, 0), 14, 3.2, n.c_poussiere, 1.8, 4, 1.8, .3, 0, .5)
func pas_geant() -> void:
	var p := H.global_position; G.son("colosse_g_pas" if G.a_son("colosse_g_pas") else "onde_choc", p, 2, .9); G.tremble(.34, 24); Fx.fumee(H.niveau, p, 5, 2.2, H.niveau.c_poussiere, 1.1, 4, 1.0, .15, 0, .45); Fx.onde(H.niveau, p, 4.2, Color(.95, .88, .74), .4, .7); for e in _tous(): if not est_boss(e) and Vector2(e.global_position.x - p.x, e.global_position.z - p.z).length() < 3.0 and absf(e.global_position.y - p.y) < 3: e.frappe(9.0 * H.force(), p, "envol")
# ------------------------------------------------ suivi hors du geste
const DITS := {"million": "Tu as retenu ce coup un million d'années. Lâche-le.", "etoiles": "Elles sont mortes de ta main. Elles t'obéissent encore.", "arret": "Le temps t'a tenu. À toi de le tenir.", "montagne": "Ils t'ont fait montagne. Montre-leur."}
var _vu_t := 2.5
func _apprend(dt: float) -> void:
	# un pouvoir gagné se dit une fois, quand il est libre de ses mouvements
	_vu_t -= dt; if _vu_t > 0: return
	_vu_t = .5; if not H.actif or H.etat != "libre" or G.ui == null or not G.ui.montre or G.ui.mode != "jeu": return
	var V: Array = G.sv.get("ult_vus", []); var neufs := connus().filter(func(x: String) -> bool: return x != "eruption" and not x in V); if neufs.is_empty(): return
	G.sv["ult_vus"] = V + neufs; if neufs.size() == 1: choisit(neufs[0]); H.souffle = 100.0; G.ui.lieu(L[neufs[0]][0]); G.voix("ult_" + neufs[0], DITS[neufs[0]]); G.son("pouvoir" if G.a_son("pouvoir") else "ui_valide", null, -2)
	else: G.ui.astuce_("Nouveaux grands pouvoirs. Garde le doigt sur le cercle doré pour choisir.", 6.0)
	G.sauve()
func _physics_process(dt: float) -> void:
	if not is_instance_valid(H): return
	_apprend(dt); repos = maxf(0.0, repos - dt)
	# juste après un grand pouvoir, le souffle revient deux fois moins vite : il doit rester un événement
	if repos > 0 and H.souffle > _souf0: H.souffle = _souf0 + (H.souffle - _souf0) * .4
	_souf0 = H.souffle
	if arrete:
		arr_t -= dt / maxf(Engine.time_scale, .2); _scan -= dt; if _scan < 0: _scan = .12; _gele()
		if arr_t <= 0 or H.etat in ["mort", "fige"] or not H.actif: _rend_monde()
	if mont_t > 0 and H.etat != "ultime":
		mont_t -= dt; if randf() < dt * 1.6: var a := H.h.os_monde(["hand_l", "hand_r", "Head"].pick_random()); FxU.arc(H.niveau, a, a + Vector3(randf_range(-2, 2), randf_range(-3, 1), randf_range(-2, 2)), .12, .2)
		if mont_t <= 0 or H.etat in ["mort", "fige"] or not H.actif: _rapetisse()
func geant() -> bool: return mont_t > 0
func coupe() -> void:
	# une scène commence, ou il tombe : plus rien ne traîne
	if arrete: _rend_monde()
	_silence(false); if is_instance_valid(H) and H.is_inside_tree():
		if H.gabarit > 1.01: mont_t = 0.0; _grandit(1.0); H.h.set_pierre(_chute0); if G.cam and is_instance_valid(G.cam): G.cam.gros_vise = 1.0; G.cam.gros = 1.0
		if cine and G.cam and is_instance_valid(G.cam): cine = false; G.cam.rends(.3)
	id = ""
