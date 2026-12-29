extends Node
# joueur automatique du chapitre II : joue vraiment (mêmes entrées qu'un doigt), sans triche. --duree=s --photos=dossier --rapide
var ui: Ui; var main: Node; var t := 0.0; var duree := 600.0; var d := ""; var _lt := 0.0; var _pt := 0.0; var n := 0; var morts := 0; var _tm := 0.0; var _h := {}; var _g := RandomNumberGenerator.new(); var _ph := {}; var _der := ""; var _bloc := 0.0; var _pp := Vector3.ZERO; var films := false; var pas := 8.0; var touches := 0; var choix := 0; var degats := 0.0; var _pv := 100.0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; _g.seed = 7; G.test = true
	for x in OS.get_cmdline_user_args():
		if x.begins_with("--duree="): duree = float(x.trim_prefix("--duree="))
		if x.begins_with("--photos="): d = x.trim_prefix("--photos=")
		if x.begins_with("--pas="): pas = float(x.trim_prefix("--pas="))
		if x.begins_with("--graine="): _g.seed = int(x.trim_prefix("--graine="))
		if x == "--films": films = true
		if x.begins_with("--choix="): choix = int(x.trim_prefix("--choix="))
	RenderingServer.render_loop_enabled = false
func dis(s: String) -> void: print("%6.1f  %s" % [t, s])
func _process(dt: float) -> void:
	var r := dt / maxf(Engine.time_scale, .001); t += r
	if d != "":
		_pt -= r; RenderingServer.render_loop_enabled = _pt < .3
		if _pt < 0: _pt = pas; get_viewport().get_texture().get_image().save_jpg("%s_%03d.jpg" % [d, n], .85); n += 1
	if t > duree: dis("ARRÊT morts=%d univ=%s mondes=%s juges=%s pouv=%s" % [morts, G.sv.univ, G.sv.mondes, G.sv.juges, G.sv.pouv]); get_tree().quit(); return
	if ui.menu != null:
		_tm += r
		if _tm > 2.0:
			_tm = 0.0
			if G.heros and is_instance_valid(G.heros) and G.heros is Fin and G.heros.etat == "mort": morts += 1; dis("MORT n°%d" % morts); ui.ferme(); ui.choix.emit("relever")
			elif main.niv is Cine: dis("choix final"); (ui.menu.get_children().filter(func(l: Node) -> bool: return l is Button)[choix] as Button).pressed.emit()
			else: dis("titre atteint : fin de partie ; etape=%s cine=%s fin=%s" % [G.sv.etape, G.sv.cine, G.sv.fin]); get_tree().quit()
		return
	_tm = 0.0
	if main.niv is Cine:
		if _der != main.niv.film: _der = main.niv.film; dis("film " + _der)
		if not films and main.niv.pret and main.niv.T > 1.0 and not main.niv.fin and ui.passer_ok: ui.passe.emit()
		return
	if not (main.niv is NivUnivers) or G.heros == null or not (G.heros is Fin): return
	_joue(r, main.niv, G.heros)
func _tiens(b: String, s: float) -> void:
	if _h.has(b): return
	_h[b] = s; G.heros.appuie(b)
func _joue(r: float, N: NivUnivers, H: Fin) -> void:
	for b in _h.keys():
		_h[b] -= r
		if _h[b] <= 0: _h.erase(b); H.relache(b)
	if H.pv < _pv - .5: touches += 1; degats += _pv - H.pv
	_pv = H.pv; _lt -= r
	if _lt < 0:
		_lt = 10.0; var j := "" if N.juge == null or not is_instance_valid(N.juge) else " juge=%d/%d %s ph%d" % [N.juge.pv, N.juge.pvm, N.juge.etat, N.juge.phase]; dis("u%d %s pv=%.0f souffle=%.0f v=%.0f morts_mondes=%d %s%s" % [N.u, H.etat, H.pv, H.souffle, H.velocity.length(), N.morts_n(), N.sc, j]); var bb := N.but_bot(); if not bb.is_empty(): print("          but %s à %.0f m (rayon %.0f)%s h=%s cible=%s touches=%d degats=%.0f" % [bb.k, H.centre().distance_to(bb.p), bb.r, "" if not bb.has("m") else " pv=%.0f %s" % [bb.m.pv, bb.m.etat], _h, "-" if not is_instance_valid(H.cible) or H.cible == null else H.cible.get_class() + str(H.cible.centre().distance_to(H.centre())), touches, degats])
	if not H.actif or N.sc != "libre": ui.stick = Vector2.ZERO; return
	var b := N.but_bot(); if b.is_empty(): ui.stick = Vector2.ZERO; return
	if b.k != _der: _der = b.k; dis("but : " + b.k)
	var o := H.centre(); var p: Vector3 = b.p
	# un monde barre la route : on le contourne
	var obst: Monde = N.monde_vise(o, (p - o).normalized(), maxf(0, o.distance_to(p) - 14.0)) if b.k != "monde" else null
	if obst:
		var c := obst.centre(); var u := (o - c).normalized(); var q := (p - c); q = (q - u * q.dot(u)); q = q.normalized() if q.length() > 1 else u.cross(Vector3.UP).normalized(); p = c + (q + u * .35).normalized() * (obst.R * 1.35 + 22)
	# menace proche : on la règle d'abord
	var en: Node3D = null
	if b.k in ["ancre", "monde"]: for e in get_tree().get_nodes_in_group("cible"): if not (e is Monde.Ancre) and e.etat != "mort" and e.centre().distance_to(o) < 60: en = e
	if en and _bloc < .5 and fmod(t, 16.0) < 9.0: p = en.centre()
	var w := p - o; var l := w.length(); G.cam._repos = 99; G.cam.lacet = lerp_angle(G.cam.lacet, atan2(-w.x, -w.z), 1 - exp(-r * 7)); G.cam.tangage = lerpf(G.cam.tangage, clampf(atan2(w.y, Vector2(w.x, w.z).length()), -1.3, 1.3), 1 - exp(-r * 7))
	var D: float = {"juge": b.r + 26.0, "ancre": 8.0, "faille": 0.0, "monde": 0.0}[b.k]; ui.stick = Vector2(sin(t * 1.3) * .35 if b.k == "juge" else 0.0, -1.0 if l > D else .15)
	_bloc = _bloc + r if H.global_position.distance_to(_pp) < .3 and H.etat == "libre" else maxf(0, _bloc - r); _pp = H.global_position; if _bloc > 3.0: dis("bloqué en %s vers %s (%s)" % [H.global_position.round(), p.round(), b.k]); _bloc = 0.0; H.appuie("esquive")
	# pouvoirs
	if _h.is_empty() and obst == null:
		if H.souffle >= 100 and (b.k == "juge" or en) and l < 90: _ult(); H.appuie("eruption"); return
		if b.k == "monde" and l < b.r + 170: _tiens("frappe", 1.0)
		elif H.a("ombre") and H.recharge.ombre <= 0 and l < 130 and b.k == "juge": _tiens("ombre", .1)
		elif H.a("rayon") and H.souffle > 45 and l < 150 and b.k in ["juge", "ancre"] and _g.randf() < .02: _tiens("rayon", 1.6)
		elif H.a("main") and l < 140 and b.k != "faille" and _g.randf() < .02: _tiens("main", 1.3)
		elif l < 120 and b.k != "faille" and _g.randf() < .10: _tiens("frappe", .06)
	if N.juge and is_instance_valid(N.juge) and N.juge.etat == "attaque" and _g.randf() < .02 and not _h.has("frappe"): H.appuie("esquive")

func _ult() -> void: G.sv.ult = Ultime.connus().pick_random(); print("  ULT ", G.sv.ult)
