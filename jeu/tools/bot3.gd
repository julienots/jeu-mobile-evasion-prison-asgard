extends Node
# joueur automatique du chapitre III : mêmes entrées qu'un doigt, sans triche.
# --m3=N --duree=s --photos=dossier --pas=s --films --fin=N (s'arrête quand m3 atteint N) --cote=adieux|courses|urgences|lanternes --hab=.7
var ui: Ui; var main: Node; var t := 0.0; var duree := 600.0; var d := ""; var pas := 3.0; var _pt := 0.0; var n := 0; var films := false; var fin := 7; var hab := .7; var cote := ""; var morts := 0; var _tm := 0.0; var _lt := 0.0; var _der := ""; var _h := {}; var _bloc := 0.0; var _pp := Vector3.ZERO; var _ta := 0.0; var _vu := {}; var choix := 0; var _m := -1; var _k := 0; var _tc := 0.0; var _film := false; var _sauts := 0; var seul := ""; var _joue := false; var _plonge_ := false; var _det := 0.0; var _deg := 0.0; var _pv := 0.0; var _tn := 0.0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; G.test = true; seed(3); RenderingServer.render_loop_enabled = false
	for x in OS.get_cmdline_user_args():
		if x.begins_with("--duree="): duree = float(x.trim_prefix("--duree="))
		if x.begins_with("--photos="): d = x.trim_prefix("--photos=")
		if x.begins_with("--pas="): pas = float(x.trim_prefix("--pas="))
		if x.begins_with("--fin="): fin = int(x.trim_prefix("--fin="))
		if x.begins_with("--hab="): hab = float(x.trim_prefix("--hab="))
		if x.begins_with("--cote="): cote = x.trim_prefix("--cote=")
		if x.begins_with("--meurt="): _meurt = Array(x.trim_prefix("--meurt=").split(",")).map(func(q: String) -> float: return float(q))
		if x.begins_with("--choix="): choix = int(x.trim_prefix("--choix="))
		if x.begins_with("--graine="): seed(int(x.trim_prefix("--graine=")))
		if x == "--films": films = true
		if x.begins_with("--film="): seul = x.trim_prefix("--film="); films = true; G.set_meta("film_seul", true)
func dis(s: String) -> void: print("%6.1f  %s" % [t, s])
func _process(dt: float) -> void:
	var r := dt / maxf(Engine.time_scale, .001); t += r
	if d != "":
		_pt -= r; RenderingServer.render_loop_enabled = _pt < .1 or _ph
		if _pt < 0: _pt = pas; get_viewport().get_texture().get_image().save_jpg("%s_%03d.jpg" % [d, n], .85); n += 1
	if t > duree: dis("ARRÊT m3=%s foyers=%s morts=%d but=%s etat=%s" % [G.sv.m3, G.sv.foy, morts, G.niveau.but if G.niveau is NivVille else "", G.niveau._etat if G.niveau is NivVille else ""]); get_tree().quit(); return
	if ui.menu != null:
		_tm += r
		if _tm > 1.2:
			_tm = 0.0
			if G.heros and is_instance_valid(G.heros) and G.heros.etat == "mort": morts += 1; _h.clear(); dis("MORT n°%d (m3=%s)" % [morts, G.sv.m3]); ui.ferme(); ui.choix.emit("relever")
			else: var L := ui.menu.get_children().filter(func(l: Node) -> bool: return l is Button); if L.size() == 2: dis("choix %d" % choix); (L[choix] as Button).pressed.emit()
		return
	_tm = 0.0; if not (G.niveau is NivVille) or G.heros == null or not is_instance_valid(G.heros) or not G.niveau.pret or G.niveau.his == null: return
	var N: NivVille = G.niveau; var H := N.D_
	if seul != "":
		if not _joue and ui.montre: _joue = true; _film_seul(N)
		return
	if int(G.sv.m3) != _m: dis("=== mission %d : %s   (%.0f s, dégâts %.0f, braises %d, regard %.0f)" % [int(G.sv.m3), Histoire.NOMS[mini(int(G.sv.m3), 7)], t - _tn, _deg, int(G.sv.braises), float(G.sv.regard)]); _m = int(G.sv.m3); _tn = t; _deg = 0; if _m >= fin and cote == "": dis("FIN atteinte, morts=%d" % morts); get_tree().quit(); return
	if N.film.en_cours:
		if not _film: _film = true; dis("film")
		if not films and ui.passer_ok and N.film.T > 0 and not N.film.saut and N.film._p.size() > 0: ui.passe.emit()
		return
	if not _meurt.is_empty() and t > _meurt[0] and N._etat == "libre" and H.etat != "mort": _meurt.pop_front(); H.pv = 1; H.invuln = 0; H.recoit(999, H.global_position + Vector3(1, 0, 0), "lourd", null)
	_film = false; if H.pv < _pv: _deg += _pv - H.pv
	_pv = H.pv; for b in _h.keys():
		_h[b] -= r
		if _h[b] <= 0: _h.erase(b); H.relache(b)
	_lt -= r; if _lt < 0: _lt = 12.0; dis("%s/%s pv=%.0f elan=%.2f p=%s but=%s gardes=%d gens=%d ctx=%s%s" % [N._etat, H.etat, H.pv, H.elan, H.global_position.round(), N.but.get("n", ""), NivVille.vifs(N.gardes), N.foule.gens.size(), N._ctx.get("nom", ""), "" if ui.boss == null or not is_instance_valid(ui.boss) else " boss=%.0f ph%d %s" % [ui.boss.pv, ui.boss.phase, ui.boss.etat]])
	if ui.mode == "chaine": _tenir(N); return
	if not H.actif or N._etat != "libre" or H.etat in ["mort", "fige"]: ui.stick = Vector2.ZERO; return
	var c := _cible(N, H); var en := _ennemi(N, H)
	if en: _combat(N, H, en, r); return
	if c.is_empty(): ui.stick = Vector2.ZERO; if H.tient.has("saut"): H.relache("saut")
	if c.is_empty(): return
	_va(N, H, c, r)
func _tenir(N: NivVille) -> void:
	var j: Dictionary = N.his.jt; if j.is_empty(): return
	var c: float = (j.z0 + j.z1) * .5; var on: bool = j.v < c + .02
	if on != N.his.tire:
		if on: ui.ctx_appui.emit()
		else: ui.ctx_relache.emit()
func _cible(N: NivVille, H: Dernier) -> Dictionary:
	if cote == "": return {} if N.but.is_empty() else {"p": N.but.p, "n": N.but.n, "ctx": true}
	var A := N.cote; match cote:
		"adieux":
			if not A.suite.is_empty() and not A.suite.P.is_empty(): return {"p": A.suite.P[0], "n": A.suite.nom, "ctx": true}
			if not A.cible_.is_empty(): return {"p": A.cible_.p, "n": A.cible_.n, "ctx": true, "tombe": A.cible_.n == "Le lac"}
			if A.en_cours >= 0: return {} if not (A.pnj[A.en_cours] != null and A.en_cours == 6) else {"p": A.pnj[6].p, "n": "Liv", "ctx": true}
			for o in A.pnj: if o != null and is_instance_valid(o.h) and not o.i in N.ints(G.sv.adieux): return {"p": o.p, "n": Adieux.L[o.i].nom, "ctx": true}
			if A.pnj.size() >= 8 and G.sv.adieux.size() >= 8: dis("8 adieux faits"); get_tree().quit()
		"courses":
			if A.course_en and not A.cible_.is_empty(): return {"p": A.cible_.p, "n": "anneau", "vol": true}
			for i in A._pistes.size(): if not G.sv.courses.has(str(i)): return {"p": A._pistes[i].d, "n": "course %d" % i, "ctx": true}
			if A._pistes.size() < 5: return {}
			dis("courses : %s" % G.sv.courses); get_tree().quit()
		"urgences":
			if N.urg.cur.is_empty(): N.urg.t = minf(N.urg.t, 1.0); N.urg.force = ["maree", "attaque", "chute", "maree", "froid"][_k % 5]
			if not N.urg.cur.is_empty(): if _der != N.urg.cur.ty: _der = N.urg.cur.ty; _k += 1; dis("urgence %s à %.0f m   (gardées %d, regard %.0f)" % [_der, H.global_position.distance_to(N.urg.cur.p), int(G.sv.urg), float(G.sv.regard)])
			return {} if N.urg.cur.is_empty() else {"p": N.urg.cur.p, "n": N.urg.cur.ty, "colle": true}
		"lanternes":
			var b := {}; var bd := 1e9; for x in A._lant: if x != null: var q: float = x.global_position.distance_to(H.global_position); if q < bd: bd = q; b = {"p": x.global_position, "n": "lanterne", "colle": true}
			if b.is_empty() and G.sv.lant.size() > 5: dis("toutes les lanternes"); get_tree().quit()
			return b
		"beffrois":
			for i in 6: if not i in N.ints(G.sv.beff): return {"p": Mats.v(N.P.beffrois[i].p) + Vector3(0, 42, 0), "n": N.P.beffrois[i].nom, "ctx": true}
			dis("6 beffrois"); get_tree().quit()
	return {}
func _ennemi(N: NivVille, H: Dernier) -> Node3D:
	var b: Node3D = null; var bd := 26.0; var L := N.gardes.duplicate(); if ui.boss and is_instance_valid(ui.boss) and ui.boss.etat != "scene": L.append(ui.boss)
	for g in L: if is_instance_valid(g) and g.etat != "mort" and (g is Boss3 or g.eveille or not N.his.occupe or true): var q: float = g.global_position.distance_to(H.global_position) - (0.0 if not (g is Boss3) else -2.0); if q < bd and (N.his.occupe or cote == "urgences" or q < 9): bd = q; b = g
	return b
func _combat(N: NivVille, H: Dernier, e: Node3D, r: float) -> void:
	if H.tient.has("saut"): H.relache("saut")
	_ta -= r; var v: Vector3 = e.global_position - H.global_position; v.y = 0; var l: float = v.length() - e.rayon; var u := v.normalized(); G.cam._repos = 99; G.cam.lacet = lerp_angle(G.cam.lacet, atan2(-v.x, -v.z), 1 - exp(-r * 6)); G.cam.tangage = lerpf(G.cam.tangage, -.16, r * 4)
	var q := Basis(Vector3.UP, -G.cam.lacet) * u; ui.stick = Vector2(q.x, q.z) if l > 2.1 else Vector2.ZERO
	for g in ([e] if e is Boss3 else N.gardes):
		if not is_instance_valid(g) or g.etat != "attaque" or g.global_position.distance_to(H.global_position) > 14: continue
		var k: int = g.get_instance_id(); if g.t < r * 1.5 or not _vu.has(k): _vu[k] = [randf() < hab, g._prep + randf_range(-.13, .14)]
		if _vu[k][0] and g.t > _vu[k][1]: _vu[k][0] = false; var c := Basis(Vector3.UP, -G.cam.lacet) * u.cross(Vector3.UP); ui.stick = Vector2(c.x, c.z); H.appuie("esquive"); return
	for o in N.get_children(): if o is Sonneur.Onde and not o.fait and not _vu.has(o.get_instance_id()): var z: float = Vector2(o.global_position.x - H.global_position.x, o.global_position.z - H.global_position.z).length() - o.r; if z < 3.2 and z > 0: _vu[o.get_instance_id()] = [false, 0]; if randf() < hab + .15: H.appuie("saut"); H.relache("saut")
	if H.souffle >= 100 and l < 7 and _ta < 0: G.sv.ult = Ultime.connus().pick_random(); print("  ULT ", G.sv.ult); H.appuie("eruption"); _ta = .5
	elif l < 3.3 and _ta < 0: _ta = randf_range(.28, .48); H.appuie("frappe"); H.relache("frappe")
	elif l > 9 and _ta < 0 and _h.is_empty(): _ta = 1.8; _h["main"] = .9; H.appuie("main")
func _va(N: NivVille, H: Dernier, c: Dictionary, r: float) -> void:
	if c.n != _der: _der = c.n; dis("va : %s à %.0f m" % [c.n, H.global_position.distance_to(c.p)])
	var p: Vector3 = c.p; var o := H.global_position; var w := p - o; var h := Vector2(w.x, w.z).length(); G.cam._repos = 99
	if c.get("ctx", false) and not N._ctx.is_empty() and N._ctx.p.distance_to(p) < 10.5 and H.is_on_floor(): ui.stick = Vector2.ZERO; _tc -= r; if _tc < 0: _tc = .8; ui.ctx_appui.emit()
	if c.get("ctx", false) and not N._ctx.is_empty() and N._ctx.p.distance_to(p) < 10.5: return
	_bloc = _bloc + r if o.distance_to(_pp) < .05 + r * .8 else maxf(0, _bloc - r * .5); _pp = o; if _bloc > 2.5: _bloc = 0; _sauts += 1; _det = 1.6; dis("bloqué en %s (%s) vers %s" % [o.round(), H.etat, p.round()])
	_det -= r; var lac := atan2(-w.x, -w.z) + (1.3 * (1 if _sauts % 2 else -1) if _det > 0 else 0.0); G.cam.lacet = lerp_angle(G.cam.lacet, lac, 1 - exp(-r * 7)); var loin: bool = h > 26 or w.y > 4.5 or c.get("vol", false) or (c.get("colle", false) and w.y > 2.0) or _det > 0 or c.get("tombe", false)
	if H.sans_pouvoir: loin = false
	if not loin:
		if H.tient.has("saut"): H.relache("saut")
		ui.stick = Vector2(0, -1 if h > (1.0 if c.get("colle", false) else 2.0) else 0); G.cam.tangage = lerpf(G.cam.tangage, -.16, r * 3); return
	# la chute : on prend de la hauteur, puis on file, puis on plonge
	var haut: float = N.v.h(o.x, o.z) + 34.0; if c.get("vol", false): haut = -999
	var ta := 0.0; var cible_y := p.y + (1.0 if w.y > -3 else 0.0); var dy := cible_y - o.y - 1.0
	if c.get("tombe", false): 
		if o.y > p.y + 32: _plonge_ = true
		elif H.is_on_floor(): _plonge_ = false
		ta = clampf(atan2(dy, maxf(h, .5)), -1.15, .1) if _plonge_ else .8
	elif w.y > 12 and h < 30: # monter en s'écartant, puis se poser dessus
		G.cam.lacet = atan2(-w.x, -w.z) + (PI if h < 13 else 0.0); ta = 1.0
	elif h > 34 and o.y < maxf(haut, p.y + 8): ta = .75
	elif h > 34 and dy < 0: ta = maxf(atan2(dy, h), -.3) if h > 90 else atan2(dy, h)
	else: ta = clampf(atan2(dy + (1.5 if dy > 4 else 0.0), maxf(h, .5)), -1.1, .60 if h > 4 else 1.3)
	G.cam.tangage = lerpf(G.cam.tangage, clampf(ta - .20, -1.15, .62), 1 - exp(-r * 8)); ui.stick = Vector2(0, -1 if H.is_on_floor() and H.etat == "libre" else 0)
	if H.etat == "libre" and H.is_on_floor():
		if H.tient.has("saut"): H.relache("saut")
		elif H.elan > .55 or c.get("vol", false): H.appuie("saut")
	elif H.elan < .07 and H.tient.has("saut"): H.relache("saut")
	elif not H.tient.has("saut") and not H.is_on_floor() and H.elan > .4: H.appuie("saut")
	if H.etat == "chute" and h > 60 and H.pas_air <= 0 and randf() < .01: H.appuie("esquive")
func _film_seul(N: NivVille) -> void:
	var F := N.film; dis("film " + seul); _pt = .5; var h := func(i: int) -> Vector3: var b: Vector3 = Mats.v(N.P.beffrois[i].p); return b + Vector3(0, 42.0, 0) + Vector3(-4.35, .05, 1.49).rotated(Vector3.UP, atan2(b.x, b.z))
	match seul:
		"g1": await F.g1()
		"fenetres": await F.fenetres(h.call(0))
		"g2": var bout: Vector3 = Mats.v(N.P.quais[2]) + Vector3(18, 0, 0); var p: Node3D = N.figurants[2]; N.figurants.erase(p); p.global_position = Vector3(bout.x + 23, -16.0, bout.z + 17); N.D_.global_position = N.his.place(bout); await F.g2(p, N.his.place(bout))
		"g3": await F.g3(N.his.place(Vector3(-324, 14, 52)))
		"g4": N.aube(false); await F.g4(h.call(4))
		"g5": await F.g5(N.his.place(Mats.v(N.P.cloche) + Vector3(0, 0, 14)))
		"g6": await F.g6()
		"carte": _pt = 1e9; N._etat = "libre"; G.sv.beff = [0, 1, 2]; process_mode = PROCESS_MODE_ALWAYS; await _att(1.0); N.marque(Mats.v(N.P.quais[2]), "Le Port", "Rejoins le Port des Chaînes"); await _att(.8); await _photo("jeu"); Carte3.ouvre(ui, func() -> void: pass); await _att(.6); await _photo("carte")
		"ecrans":
			# jeu, combat, mur, chute, carte, pouvoirs, pause, commandes
			_pt = 1e9; N._etat = "libre"; await _att(2.5); await _photo("jeu"); ui.stick = Vector2(0, -1); await _att(1.2); await _photo("course"); N.D_.appuie("saut"); G.cam.tangage = .5; await _att(1.1); await _photo("chute"); await _att(1.0); G.cam.tangage = -.1; await _att(.8); await _photo("vol"); N.D_.relache("saut"); ui.stick = Vector2.ZERO; await _att(2.0)
			N.ombres(N.D_.global_position, ["ombre", "ronce", "ombre"], 6.0); await _att(1.3); N.D_.appuie("frappe"); N.D_.relache("frappe"); await _att(.35); await _photo("combat"); N.D_.appuie("rayon"); await _att(.8); await _photo("rayon"); N.D_.relache("rayon"); await _att(.6)
			G.sv.braises = 23; G.sv.beff = [0, 1, 2]; process_mode = PROCESS_MODE_ALWAYS; ui.ouvre_pause(); await _att(.6); await _photo("pause"); Carte3.ouvre(ui, func() -> void: pass); await _att(.6); await _photo("carte"); Carte3.pouvoirs(ui, func() -> void: pass); await _att(.6); await _photo("pouvoirs"); ui.commandes(func() -> void: pass); await _att(.6); await _photo("commandes")
		_: N.v.chaleur(int(seul), 0.0); N.D_.global_position = N.his.place(N.v.foyers[int(seul)].p + Vector3(0, 0, 12)); await N.allume(int(seul))
	dis("fini"); get_tree().quit()
func _att(d: float) -> void: await get_tree().create_timer(d, true).timeout
var _ph := false; var _meurt := []
func _photo(n: String) -> void:
	_ph = true; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%s.jpg" % [d, n], .9); _ph = false; dis("photo " + n)
