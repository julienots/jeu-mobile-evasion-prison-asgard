class_name Ui extends CanvasLayer
# Interface tactile : commandes, jauges, sous-titres, invites, menus
signal ctx_appui; signal ctx_relache; signal passe; signal choix(c)
const IVO := Color("ede3cf"); const NOIR := Color("0b0908"); const OR := Color("c9973f"); const VERT := Color("3f8f83")
var stick := Vector2.ZERO; var hud: Control; var montre := false; var ctx := ""; var ctx_nom := ""; var jauge := {}; var mode := "jeu"; var objectif := ""; var _obj_t := 0.0; var st_txt := ""; var st_t := 0.0; var st_a := 0.0
var F: Font; var FB: Font; var FT: Font; var ic := {}; var _doigts := {}; var _sid := -1; var _so := Vector2.ZERO; var _cid := -1; var appuis := {}; var _coup := 0.0; var _coup_a := 0.0; var pv_aff := 1.0; var t := 0.0; var boss: Node = null; var boss_nom := ""; var noir: ColorRect; var bandes := 0.0; var _bandes_v := 0.0; var menu: Control = null; var marges := Vector4(28, 18, 28, 18); var usages := {}; var reperes: Array = []; var titre_lieu := ""; var _tl_t := 0.0; var passer_ok := false; var _pt := 0.0; var boutons_vus := ["frappe", "esquive", "parade", "saut"]; var astuce := ""; var _as_t := 0.0
func _ready() -> void:
	layer = 5; process_mode = Node.PROCESS_MODE_ALWAYS; G.ui = self; F = load("res://assets/fonts/b.ttf"); FB = load("res://assets/fonts/bb.ttf"); FT = load("res://assets/fonts/t.ttf")
	for n in ["frappe", "esquive", "parade", "saut", "tirer", "main", "eruption", "pause", "eteindre", "cible", "rayon", "ombre", "fin", "pas", "million", "etoiles", "arret", "montagne", "achever"]: ic[n] = load("res://assets/ui/%s.svg" % n)
	hud = Control.new(); hud.set_anchors_preset(Control.PRESET_FULL_RECT); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(hud); hud.draw.connect(_dessine)
	noir = ColorRect.new(); noir.color = Color.BLACK; noir.set_anchors_preset(Control.PRESET_FULL_RECT); noir.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(noir)
	G.sous_titre.connect(func(s: String, d: float) -> void: st_txt = s; st_t = d); _marges(); get_viewport().size_changed.connect(_marges)
func _marges() -> void:
	var w := Vector2(DisplayServer.window_get_size()); var s := DisplayServer.get_display_safe_area(); var k := hud.size.x / maxf(w.x, 1); if w.x < 10 or s.size.x < 10 or not OS_mobile(): return
	marges = Vector4(maxf(28, s.position.x * k + 10), maxf(18, s.position.y * k + 6), maxf(28, (w.x - s.end.x) * k + 10), maxf(18, (w.y - s.end.y) * k + 6))
func OS_mobile() -> bool: return DisplayServer.get_name() == "android"
func voile_noir(a: float, b: float) -> void:
	var tw := create_tween(); tw.tween_property(noir, "color:a", 1.0, a); tw.tween_property(noir, "color:a", 0.0, b)
var pv_txt := ""; var _pv_t := 9.0; var roue := false; var _ru := -1; var _ru_t := 0.0; var _ru_p := Vector2.ZERO; var _ru_c := ""; var _deg := 0; var _deg_t := 9.0
func pouvoir_nom(s: String) -> void: pv_txt = s; _pv_t = 0.0
var _tn := 0  # seul le dernier fondu demandé agit ; les anciens finissent sans rien toucher, donc personne n'attend pour rien
func noir_net() -> void: _tn += 1; noir.color.a = 1.0
func fondu(a: float, d: float) -> Signal:
	_tn += 1; var n := _tn; var a0 := noir.color.a; var tw := create_tween(); tw.tween_method(_fd.bind(n), a0, a, d); return tw.finished
func _fd(x: float, n: int) -> void:
	if n == _tn: noir.color.a = x
func objectif_(s: String) -> void: objectif = s; _obj_t = 0.0
func lieu(s: String) -> void: titre_lieu = s; _tl_t = 0.0
func astuce_(s: String, d := 5.0) -> void: astuce = s; _as_t = d
func coup_recu(de: Vector3) -> void:
	_coup = 1.0; var v := de - (G.heros as Node3D).global_position; _coup_a = atan2(v.x, -v.z) + (G.cam as Cam).lacet
func pos(n: String) -> Vector2:
	var S := hud.size; var g: bool = G.rg.gaucher; var o: Vector2 = {"frappe": Vector2(118, 124), "esquive": Vector2(282, 96), "parade": Vector2(262, 252), "saut": Vector2(108, 312), "ctx": Vector2(424, 190), "eruption": Vector2(404, 340)}.get(n, Vector2.ZERO)
	if vol(): o = {"frappe": Vector2(118, 124), "esquive": Vector2(282, 96), "main": Vector2(262, 252), "rayon": Vector2(108, 312), "ombre": Vector2(424, 184), "eruption": Vector2(262, 412)}.get(n, o)
	if dern(): o = {"rayon": Vector2(98, 462), "main": Vector2(246, 402), "ctx": Vector2(428, 176), "eruption": Vector2(404, 330)}.get(n, o)
	return Vector2(marges.x + o.x if g else S.x - marges.z - o.x, S.y - marges.w - o.y)
func ray(n: String) -> float: return 78.0 if n == "frappe" or (n == "ctx" and mode == "chaine") else (58.0 if n != "ctx" else 62.0)
func vol() -> bool: return G.heros != null and is_instance_valid(G.heros) and G.heros is Fin
func dern() -> bool: return G.heros != null and is_instance_valid(G.heros) and G.heros is Dernier
func ppause() -> Vector2: return Vector2(hud.size.x - marges.z - 40, marges.y + 40)
func actifs() -> Array:
	if mode == "chaine": return ["ctx"]
	if mode != "jeu": return []
	var l := boutons_vus.duplicate(); if ctx != "": l.append("ctx")
	if dern():
		if G.heros.sans_pouvoir: return ["ctx"] if ctx != "" else []
		l.append_array(["main", "rayon"])
	if G.heros and is_instance_valid(G.heros) and (G.heros.souffle >= 100 or Ultime.connus().size() > 1): l.append("eruption")
	return l
func pctx() -> Vector2: return pos("ctx") if mode != "chaine" else Vector2((marges.x + 190) if G.rg.gaucher else hud.size.x - marges.z - 190, hud.size.y - marges.w - 190)
func _input(e: InputEvent) -> void:
	if menu: return
	if e is InputEventScreenTouch:
		var p: Vector2 = e.position
		if e.pressed:
			if mode == "film": _toque_film(); return
			if not montre: return
			if p.distance_to(ppause()) < 56: ouvre_pause(); return
			for b in actifs():
				if p.distance_to(pctx() if b == "ctx" else pos(b)) < ray(b) + 10:
					_doigts[e.index] = b
					if b == "eruption" and Ultime.connus().size() > 1: _roue_debut(e.index, p)
					else: _appuie(b)
					return
			var gauche := p.x < hud.size.x * .42; if G.rg.gaucher: gauche = p.x > hud.size.x * .58
			if gauche and _sid < 0 and mode == "jeu": _sid = e.index; _so = p; stick = Vector2.ZERO
			elif _cid < 0: _cid = e.index
		else:
			if e.index == _ru: _roue_fin(); _doigts.erase(e.index)
			elif _doigts.has(e.index): _relache(_doigts[e.index]); _doigts.erase(e.index)
			if e.index == _sid: _sid = -1; stick = Vector2.ZERO
			if e.index == _cid: _cid = -1
	elif e is InputEventScreenDrag:
		if e.index == _sid:
			var d: Vector2 = e.position - _so; if d.length() > 92: _so = e.position - d.normalized() * 92; d = d.normalized() * 92
			stick = d / 84.0; stick = stick.limit_length(1)
		elif e.index == _ru: _roue_glisse(e.position)
		elif e.index == _cid and G.cam: G.cam.tourne(e.relative)
		elif _doigts.has(e.index) and _doigts[e.index] in ["frappe", "rayon", "main", "saut"] and G.cam and (vol() or dern() or e.relative.length() > 3): G.cam.tourne(e.relative * (.95 if vol() or dern() else .6))
	elif e is InputEventKey and not e.echo:
		var k := {KEY_J: "frappe", KEY_K: "esquive", KEY_L: "parade", KEY_SPACE: "saut", KEY_E: "ctx", KEY_R: "eruption"}; if vol(): k[KEY_L] = "main"; k[KEY_SPACE] = "rayon"; k[KEY_F] = "ombre"
		if dern(): k[KEY_F] = "rayon"; k[KEY_G] = "main"
		if k.has(e.keycode) and montre: if e.pressed: _appuie(k[e.keycode])
		else: _relache(k[e.keycode])
		if e.pressed and e.keycode == KEY_ESCAPE: retour()
func _appuie(b: String) -> void:
	appuis[b] = 1.0; usages[b] = int(usages.get(b, 0)) + 1; if G.rg.vibration: Input.vibrate_handheld(8)
	if b == "ctx": ctx_appui.emit()
	elif G.heros and is_instance_valid(G.heros): G.heros.appuie(b)
func _relache(b: String) -> void:
	appuis.erase(b)
	if b == "ctx": ctx_relache.emit()
	elif G.heros and is_instance_valid(G.heros): G.heros.relache(b)
func _spectacle() -> bool: return G.heros != null and is_instance_valid(G.heros) and (G.heros.etat == "ultime" and G.heros.U.cine or G.heros.etat == "acheve" and G.heros._frappe.get("film", false))
# ------------------------------------------------ roue des grands pouvoirs : toucher lance, garder le doigt choisit
func _roue_debut(i: int, p: Vector2) -> void: _ru = i; _ru_t = 0.0; _ru_p = p; _ru_c = Ultime.choisi(); appuis["eruption"] = 1.0; if G.rg.vibration: Input.vibrate_handheld(8)
func _roue_place(k: int, n: int) -> Vector2: var a := -PI / 2 + (k - (n - 1) * .5) * minf(1.02, TAU / n); return pos("eruption") + Vector2(cos(a), sin(a)) * 150.0
func _roue_glisse(p: Vector2) -> void:
	if not roue: if p.distance_to(_ru_p) > 34: _ru_t = 1.0
	if not roue: return
	var L := Ultime.connus(); var d := p - pos("eruption"); if d.length() < 46: return
	var b := _ru_c; var bd := 9.0; for k in L.size(): var e := absf(angle_difference(d.angle(), (_roue_place(k, L.size()) - pos("eruption")).angle())); if e < bd: bd = e; b = L[k]
	if b != _ru_c: _ru_c = b; G.son("ui_choix" if G.a_son("ui_choix") else "ui_carte", null, -6); if G.rg.vibration: Input.vibrate_handheld(6)
func _roue_fin(lance := true) -> void:
	var ouverte := roue; _ru = -1; roue = false; appuis.erase("eruption"); if ouverte: G.ralenti = 1.0; Ultime.choisit(_ru_c)
	if not lance or G.heros == null or not is_instance_valid(G.heros): return
	usages["eruption"] = int(usages.get("eruption", 0)) + 1
	if G.heros.souffle >= 100: G.heros.appuie("eruption"); G.heros.relache("eruption")
	elif not ouverte: astuce_("Le souffle manque. Frappe pour le remplir.", 2.0)
func _roue_dessine() -> void:
	var L := Ultime.connus(); var c := pos("eruption"); hud.draw_rect(Rect2(Vector2.ZERO, hud.size), Color(.02, .017, .015, .46)); _anneau(c, 150, -PI, PI, Color(IVO, .16), 2); hud.draw_circle(c, 44, Color(.02, .017, .015, .85), true, -1, true); _anneau(c, 44, -PI / 2, -PI / 2 + TAU * G.heros.souffle / 100.0, OR, 5)
	for k in L.size():
		var p := _roue_place(k, L.size()); var on: bool = L[k] == _ru_c; var r := 54.0 if on else 43.0; hud.draw_circle(p, r, Color(.043, .036, .031, .94) if not on else IVO, true, -1, true); _anneau(p, r, -PI, PI, IVO if on else Color(IVO, .5), 2.6); hud.draw_texture_rect(ic[_icone(L[k])], Rect2(p - Vector2(r, r) * .56, Vector2(r, r) * 1.12), false, NOIR if on else Color(IVO, .85))
	var g := Vector2(hud.size.x * (.36 if not G.rg.gaucher else .64), hud.size.y * .44); _txt(g, _nom_ult(_ru_c), 50, IVO, F, HORIZONTAL_ALIGNMENT_CENTER, 700); _txt(g + Vector2(0, 42), str(Ultime.L[_ru_c][1]), 27, Color(IVO, .85), F, HORIZONTAL_ALIGNMENT_CENTER, 700)
func _icone(x: String) -> String: return "fin" if x == "eruption" and vol() and "nom" in G.heros.pouv else x
func _nom_ult(x: String) -> String: return "Ton Nom" if _icone(x) == "fin" else str(Ultime.L[x][0])
func _rage_dessine() -> void:
	# la rage : un mot qui grossit, et le filet qui se vide dessous
	var H: Heros = G.heros; if vol() or H.rage < .2: _deg = 0; return
	var n := int(H.rage); if n != _deg: _deg_t = 0.0 if n > _deg else _deg_t; _deg = n
	var x := hud.size.x - marges.z - 100.0; var y := marges.y + 62.0; var k := 1.0 + .35 * exp(-_deg_t * 7.0); var c := IVO if n < 5 else OR; if n > 0: var s := int((30 + n * 3) * k); var w := F.get_string_size(Heros.DEGRES[n], HORIZONTAL_ALIGNMENT_LEFT, -1, s).x; _txt(Vector2(x - w, y), Heros.DEGRES[n], s, c)
	var f := H.rage - n if n < 5 else 1.0; hud.draw_line(Vector2(x - 150, y + 16), Vector2(x, y + 16), Color(0, 0, 0, .5), 5, true); hud.draw_line(Vector2(x - 150 * f, y + 16), Vector2(x, y + 16), Color(c, .95), 3, true)
	if H.contre > 0: _txt(Vector2(x - 58, y + 46), "Coup double", 24, IVO, F, HORIZONTAL_ALIGNMENT_CENTER, 200)
func _marque_achever() -> void:
	var g: Garde = G.heros.a_achever; var cm: Camera3D = G.cam.c3; var P := g.global_position + Vector3(0, 2.5 * g.ech, 0); if cm.is_position_behind(P): return
	var q := cm.unproject_position(P); var b := sin(t * 7) * 4; for s in [-1.0, 1.0]: hud.draw_line(q + Vector2(15 * s, -13 + b), q + Vector2(0, 2 + b), Color(0, 0, 0, .7), 9, true)
	for s in [-1.0, 1.0]: hud.draw_line(q + Vector2(15 * s, -13 + b), q + Vector2(0, 2 + b), OR, 5, true)
func lache_tout() -> void:
	if _ru >= 0: _roue_fin(false)
	for i in _doigts: _relache(_doigts[i])
	_doigts.clear(); _sid = -1; _cid = -1; stick = Vector2.ZERO; appuis.clear()
func _toque_film() -> void:
	if not passer_ok: return
	if _pt > 0: _pt = 0; passe.emit()
	else: _pt = 3.0
func _process(d: float) -> void:
	var r: float = G.reel; t += r; _obj_t += r; _tl_t += r; st_t -= r; _pt -= r; _as_t -= r; st_a = move_toward(st_a, 1.0 if st_t > 0 else 0.0, r * 4); _coup = maxf(0, _coup - r * 1.6); _bandes_v = lerpf(_bandes_v, bandes, 1 - exp(-r * 4))
	if _sid < 0 and montre and not menu and DisplayServer.get_name() != "android" and not G.test: stick = Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))).limit_length(1)
	_pv_t += r; _deg_t += r
	if _ru >= 0:
		_ru_t += r; if not roue and _ru_t > .28: roue = true; G.son("ui_carte", null, -4)
		if roue: G._ln += 1; G.ralenti = .10
		if not montre or menu or mode != "jeu": _roue_fin(false)
	if G.heros and is_instance_valid(G.heros): pv_aff = lerpf(pv_aff, G.heros.pv / float(G.sv.pv_max), 1 - exp(-r * 6))
	hud.queue_redraw()
func _txt(p: Vector2, s: String, sz: int, c: Color, f: Font = null, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void:
	var q := p; if w > 0 and al == HORIZONTAL_ALIGNMENT_CENTER: q.x -= w / 2
	hud.draw_string_outline(f if f else F, q, s, al, w, sz, 8, Color(0, 0, 0, c.a * .80)); hud.draw_string(f if f else F, q, s, al, w, sz, c)
func _anneau(p: Vector2, r: float, a0: float, a1: float, c: Color, w: float) -> void: if a1 - a0 > .002: hud.draw_arc(p, r, a0, a1, maxi(6, int((a1 - a0) * r * .22)), c, w, true)
func _bouton(b: String, p: Vector2, r: float, i: String, nom: String) -> void:
	var on := appuis.has(b); var k := .92 if on else 1.0; hud.draw_circle(p, r * k, Color(.043, .036, .031, .62 if not on else .85), true, -1, true); _anneau(p, r * k, -.95, 4.85, Color(IVO, .75 if not on else 1.0), 2.4)
	var s := r * 1.06 * k; hud.draw_texture_rect(ic[i], Rect2(p - Vector2(s, s) / 2, Vector2(s, s)), false, Color(IVO, .92)); if int(usages.get(b, 0)) < 4 and nom != "": _txt(p + Vector2(0, r + 24), nom, 22, IVO, F, HORIZONTAL_ALIGNMENT_CENTER, 220)
func _bouton_ult() -> void:
	var x := Ultime.choisi(); var p := pos("eruption"); var r := ray("eruption"); var s: float = G.heros.souffle / 100.0
	var U_: Ultime = G.heros.U; var reste := U_.arr_t / Ultime.T_ARRET if Ultime.arrete else (U_.mont_t / Ultime.T_MONT if U_.mont_t > 0 else 0.0)
	if reste > 0: _bouton("eruption", p, r, _icone(x), ""); _anneau(p, r + 9, -PI / 2, -PI / 2 + TAU * reste, OR, 7); return
	if s >= 1.0: _bouton("eruption", p, r, _icone(x), _nom_ult(x)); _anneau(p, r + 8 + sin(t * 4) * 3, -.95, 4.85, Color(OR, .85), 4)
	else: hud.draw_circle(p, r * .74, Color(.043, .036, .031, .5), true, -1, true); var z := r * .78; hud.draw_texture_rect(ic[_icone(x)], Rect2(p - Vector2(z, z) / 2, Vector2(z, z)), false, Color(IVO, .42)); _anneau(p, r * .74, -PI / 2, -PI / 2 + TAU * s, Color(OR, .8), 4)
func _bouton_vol(b: String) -> void:
	var F_: Fin = G.heros; var p := pos(b); var r := ray(b); var nom_: bool = "nom" in F_.pouv; var pas_: bool = "pas" in F_.pouv
	_bouton(b, p, r, {"eruption": "fin" if nom_ else "eruption", "esquive": "pas" if pas_ else "esquive"}.get(b, b), {"frappe": "Frapper", "esquive": "Le Pas" if pas_ else "Esquiver", "main": "Main Noire", "rayon": "Rayon", "ombre": "L'Ombre", "eruption": "Ton Nom" if nom_ else "Éruption"}[b])
	var k := 0.0
	if b == "ombre": k = F_.recharge.ombre / F_.rech_max.ombre
	elif b == "rayon": k = 1.0 - F_.souffle / 100.0
	elif b == "esquive" and pas_: k = F_.recharge.pas / F_.rech_max.pas
	if b == "rayon": _anneau(p, r - 7, -PI / 2, -PI / 2 + TAU * (1 - k), OR, 4)
	elif k > .01: hud.draw_circle(p, r * .9, Color(.03, .026, .022, .55), true, -1, true); _anneau(p, r - 7, -PI / 2, -PI / 2 + TAU * (1 - k), IVO, 5)
	if b == "main" and not F_.rocs.is_empty(): for i in F_.rocs.size(): var a := -PI / 2 + (i - (F_.rocs.size() - 1) * .5) * .34; hud.draw_circle(p + Vector2(cos(a), sin(a)) * (r + 13), 5, IVO, true, -1, true)
	if b == "eruption": _anneau(p, r + 8 + sin(t * 4) * 3, -.95, 4.85, Color(IVO, .5), 3)
func _vis_dern() -> void:
	# élan autour du saut, souffle autour du rayon, rochers tenus
	var D: Dernier = G.heros; var p := pos("saut"); var r := ray("saut"); if D.elan < .995 or D.etat in ["chute", "mur"]: _anneau(p, r + 8, -PI / 2, -PI / 2 + TAU * clampf(D.elan, 0, 1), IVO if D.elan > .25 else OR, 6)
	_anneau(pos("rayon"), ray("rayon") - 7, -PI / 2, -PI / 2 + TAU * D.souffle / 100.0, OR, 4); var pm := pos("main"); for i in D.rocs.size(): var a := -PI / 2 + (i - (D.rocs.size() - 1) * .5) * .34; hud.draw_circle(pm + Vector2(cos(a), sin(a)) * (ray("main") + 13), 5, IVO, true, -1, true)
	if D.etat in ["chute", "rayon"] or not D.rocs.is_empty(): var c := hud.size / 2 - Vector2(0, hud.size.y * .02); hud.draw_circle(c, 2.6, Color(IVO, .75), true, -1, true); _anneau(c, 15, .5, 2.6, Color(IVO, .3), 2); _anneau(c, 15, .5 + PI, 2.6 + PI, Color(IVO, .3), 2)
func eclair(c: Color, d: float) -> void:
	# éblouissement bref
	var r := ColorRect.new(); r.color = Color(c, .92); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(r); move_child(r, 0); var tw := r.create_tween(); tw.set_ignore_time_scale(true); tw.tween_property(r, "color:a", 0.0, d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); tw.tween_callback(r.queue_free)
func _vis_vol() -> void:
	# réticule et marque de cible
	var S := hud.size; var F_: Fin = G.heros; if G.cam.cine: return
	var c := S / 2 - Vector2(0, S.y * .02); hud.draw_circle(c, 2.6, Color(IVO, .75), true, -1, true); _anneau(c, 15, .5, 2.6, Color(IVO, .30), 2); _anneau(c, 15, .5 + PI, 2.6 + PI, Color(IVO, .30), 2)
	if F_.cible and is_instance_valid(F_.cible) and F_.cible.etat != "mort" and not (F_.cible is Juge):
		var P: Vector3 = F_.cible.centre(); var cam: Camera3D = G.cam.c3; if cam.is_position_behind(P): return
		var q := cam.unproject_position(P); var ap: float = clampf(F_.cible.rayon / maxf(P.distance_to(cam.global_position), 1) * S.y * .9, 16, 150); for i in 3: var a := t * .8 + i * TAU / 3; _anneau(q, ap, a, a + 1.1, Color(IVO, .85), 2.6)
func _dessine() -> void:
	var S := hud.size; var c := hud
	if _bandes_v > .005: c.draw_rect(Rect2(0, 0, S.x, S.y * .105 * _bandes_v), Color.BLACK); c.draw_rect(Rect2(0, S.y - S.y * .105 * _bandes_v, S.x, S.y * .105 * _bandes_v + 1), Color.BLACK)
	if _coup > 0:
		var ce := S / 2; for i in 14: var a := _coup_a - PI / 2 + (i - 6.5) * .05; _anneau(ce, S.y * .43 + sin(i * 2.3) * 6, a, a + .045, Color(.93, .87, .74, _coup * (1 - absf(i - 6.5) / 8)), 9)
	if montre and not menu:
		if mode in ["jeu", "chaine"] and G.heros and is_instance_valid(G.heros): _vitale(Vector2(marges.x + 58, marges.y + 58))
		if mode == "jeu" and not _spectacle():
			_reperes()
			if _sid >= 0: _anneau(_so, 84, .3, TAU - .3, Color(IVO, .45), 2.2); c.draw_circle(_so + stick * 84, 34, Color(.043, .036, .031, .7), true, -1, true); _anneau(_so + stick * 84, 34, 0, TAU, Color(IVO, .85), 2.4)
			else: var p := Vector2(S.x - marges.z - 150 if G.rg.gaucher else marges.x + 150, S.y - marges.w - 150); _anneau(p, 84, .3, TAU - .3, Color(IVO, .22), 2.0); _anneau(p, 30, 0, TAU, Color(IVO, .28), 2.0)
			for b in actifs():
				if roue and b == "eruption": continue
				if b == "ctx": _bouton("ctx", pctx(), ray("ctx"), ctx, ctx_nom)
				elif b == "eruption" and (not vol() or Ultime.choisi() != "eruption"): _bouton_ult()
				elif vol(): _bouton_vol(b)
				elif b == "frappe" and G.heros.a_achever and is_instance_valid(G.heros.a_achever): _bouton(b, pos(b), ray(b) + 5, "achever", ""); _anneau(pos(b), ray(b) + 14 + sin(t * 7) * 3, -PI, PI, OR, 5); _txt(pos(b) + Vector2(0, ray(b) + 34), "Achever", 25, OR, F, HORIZONTAL_ALIGNMENT_CENTER, 220)
				else: _bouton(b, pos(b), ray(b), b, {"frappe": "Frapper", "esquive": "Esquiver", "parade": "Parer", "saut": "Sauter" if not dern() else "Saut, puis chute", "eruption": "Éruption", "main": "Main Noire", "rayon": "Rayon"}[b])
				if dern(): _vis_dern()
			if G.heros and is_instance_valid(G.heros) and G.heros.etat == "charge": _anneau(pos("frappe"), 90, -PI / 2, -PI / 2 + TAU * G.heros.charge, IVO, 7)
			if vol(): _vis_vol()
			_rage_dessine(); if G.heros and is_instance_valid(G.heros) and G.heros.a_achever and is_instance_valid(G.heros.a_achever): _marque_achever()
			if roue: _roue_dessine()
		if mode == "chaine" and ctx != "": _jauge()
		var pp := ppause(); c.draw_circle(pp, 34, Color(.043, .036, .031, .45), true, -1, true); c.draw_texture_rect(ic.pause, Rect2(pp - Vector2(21, 21), Vector2(42, 42)), false, Color(IVO, .8))
		if objectif != "" and mode in ["jeu", "chaine"]: var al := 1.0 if _obj_t < 7 else .72; _txt(Vector2(marges.x + 132, marges.y + 52), objectif, 25, Color(IVO, al * clampf(_obj_t * 2, 0, 1)), F)
		if (G.sv.eclats > 0 or dern()) and mode == "jeu": _txt(Vector2(marges.x + 132, marges.y + 82), ("%d éclats" % int(G.sv.eclats)) if not dern() else "%d braises" % int(G.sv.braises), 20, Color(IVO, .65), F)
		if boss and is_instance_valid(boss) and boss.pv > 0: var w := S.x * .40; var x0 := S.x / 2 - w / 2; var y := S.y - marges.w - 26; _txt(Vector2(S.x / 2, y - 14), boss_nom, 25, IVO, F, HORIZONTAL_ALIGNMENT_CENTER, 500); c.draw_line(Vector2(x0, y), Vector2(x0 + w, y), Color(0, 0, 0, .65), 12, true); c.draw_line(Vector2(x0, y), Vector2(x0 + w * boss.pv / boss.pvm, y), OR, 7, true); if boss.posture > 0: c.draw_line(Vector2(S.x / 2 - w * .5 * boss.posture / boss.posture_max, y + 11), Vector2(S.x / 2 + w * .5 * boss.posture / boss.posture_max, y + 11), Color(IVO, .9), 3, true)
	if _as_t > 0 and montre and not menu and mode != "film": var a := clampf(_as_t * 2, 0, 1); _txt(Vector2(S.x / 2, S.y * .23), astuce, 28, Color(IVO, a), F, HORIZONTAL_ALIGNMENT_CENTER, S.x * .7)
	if _pv_t < 1.9 and not menu: var a := clampf(_pv_t * 9, 0, 1) * clampf((1.9 - _pv_t) * 2.5, 0, 1); var s := int(54 + 22 * exp(-_pv_t * 9)); _txt(Vector2(S.x / 2, S.y * .86), pv_txt, s, Color(IVO, a), F, HORIZONTAL_ALIGNMENT_CENTER, S.x * .9)
	if titre_lieu != "" and _tl_t < 5.0 and not menu: var a := clampf(_tl_t * .8, 0, 1) * clampf((5 - _tl_t) * 1.0, 0, 1); _txt(Vector2(S.x / 2, S.y * (.36 if not vol() else .80)), titre_lieu, 54, Color(IVO, a), F, HORIZONTAL_ALIGNMENT_CENTER, S.x * .9)
	if st_a > 0 and not menu:
		if _bandes_v > .5: _txt(Vector2(S.x / 2, S.y - S.y * .0525 + 10), st_txt, 30, Color(IVO, st_a), F, HORIZONTAL_ALIGNMENT_CENTER, S.x * .96)
		else: _txt(Vector2(S.x / 2, S.y - (marges.w + 62 if mode == "chaine" else marges.w + 40) - (46 if boss and is_instance_valid(boss) else 0)), st_txt, 31, Color(IVO, st_a), F, HORIZONTAL_ALIGNMENT_CENTER, S.x * .62)
	if mode == "film" and _pt > 0: _txt(Vector2(S.x - marges.z - 330, marges.y + 46), "Touche encore pour passer", 24, Color(IVO, minf(1, _pt)), F)
func _vitale(p: Vector2) -> void:
	# soleil noir : la vie est l'anneau d'os, le souffle l'anneau intérieur
	hud.draw_circle(p, 46, Color(.02, .017, .015, .9), true, -1, true); _anneau(p, 46, -PI / 2, -PI / 2 + TAU, Color(1, 1, 1, .12), 9); var bas := pv_aff < .3; var c := Color(IVO, 1.0 if not bas else .6 + .4 * sin(t * 7)); _anneau(p, 46, -PI / 2, -PI / 2 + TAU * clampf(pv_aff, 0, 1), c, 9)
	var s: float = G.heros.souffle / 100.0; _anneau(p, 32, -PI / 2, -PI / 2 + TAU * s, OR if s >= 1 else Color(OR, .6), 4); hud.draw_circle(p, 15 + (sin(t * 3) * 1.5 if s >= 1 else 0.0), Color(IVO, .16 + .6 * float(s >= 1)), true, -1, true)
func _jauge() -> void:
	var p := pctx(); var r := 132.0; hud.draw_circle(p, r + 14, Color(.03, .026, .022, .45), true, -1, true); _bouton("ctx", p, 78, ctx, ""); _anneau(p, r, -PI / 2, -PI / 2 + TAU * .999, Color(1, 1, 1, .14), 15)
	if jauge.has("z0"): var z0: float = jauge.z0; var z1: float = jauge.z1; _anneau(p, r, -PI / 2 + TAU * z0, -PI / 2 + TAU * z1, OR, 19)
	var v: float = clampf(jauge.get("v", 0.0), 0, 1); var dedans: bool = v >= jauge.get("z0", 2) and v <= jauge.get("z1", 3); _anneau(p, r, -PI / 2, -PI / 2 + TAU * v, Color.WHITE if dedans else IVO, 9)
	if v > .01: var a := -PI / 2 + TAU * v; hud.draw_circle(p + Vector2(cos(a), sin(a)) * r, 13, Color.WHITE if dedans else IVO, true, -1, true)
	_txt(p + Vector2(0, -r - 30), "Lâche !" if dedans else ("Maintiens" if v < .02 else "Encore…"), 32, IVO, F, HORIZONTAL_ALIGNMENT_CENTER, 320)
func _reperes() -> void:
	# objectifs au bord de l'écran
	var cam: Camera3D = G.cam.c3; var S := hud.size
	var combat: bool = G.mus_nom in ["mus_combat", "mus_boss", "mus_juge"]; _rep_a = move_toward(_rep_a, .18 if combat else 1.0, get_process_delta_time() * 1.5)
	for r in reperes:
		var P: Vector3 = r.p; var d := P.distance_to(G.heros.global_position); if d < r.get("min", 9.0): continue
		var sec: bool = r.get("sec", false); if sec and (d > 70.0 or _rep_a < .3): continue
		var arr := cam.is_position_behind(P); var q := cam.unproject_position(P); if arr: q = S - q; q.y = S.y
		var b := Rect2(Vector2(marges.x + 170, 100), S - Vector2(marges.x + marges.z + (560 if dern() and not G.heros.sans_pouvoir else 340), 280)); var dedans := b.has_point(q) and not arr
		if not dedans: var ce := b.get_center(); var v := (q - ce); var k := minf(absf(b.size.x / 2 / maxf(absf(v.x), .01)), absf(b.size.y / 2 / maxf(absf(v.y), .01))); q = b.get_center() + v * k
		if not dedans and (sec or not r.get("bord", true)): continue
		var c := Color(r.get("c", IVO), _rep_a); hud.draw_circle(q, 11, Color(0, 0, 0, .7 * _rep_a), true, -1, true); _anneau(q, 11, .4, TAU - .4, c, 3); _txt(q + Vector2(0, 34 if (q - S * .5).length() > 190 else -22), ("%s  %d m" % [r.n, int(d)]) if r.has("n") else "%d m" % int(d), 21, Color(c.lerp(Color.WHITE, .35), .95 * _rep_a), F, HORIZONTAL_ALIGNMENT_CENTER, 340)
var _rep_a := 1.0
# ------------------------------------------------------------ menus
class Ligne extends Button:
	var t := 0.0; var f := 0.0; var grand := 34
	func _init(s: String, g := 34) -> void:
		text = s; grand = g; flat = true; alignment = HORIZONTAL_ALIGNMENT_LEFT; custom_minimum_size = Vector2(430, 90); focus_mode = Control.FOCUS_NONE; add_theme_font_override("font", load("res://assets/fonts/b.ttf")); add_theme_font_size_override("font_size", g)
		for n in ["font_color", "font_hover_color", "font_focus_color"]: add_theme_color_override(n, Ui.IVO)
		add_theme_color_override("font_pressed_color", Color.WHITE); add_theme_color_override("font_disabled_color", Color(Ui.IVO, .35)); add_theme_color_override("font_outline_color", Color(0, 0, 0, .7)); add_theme_constant_override("outline_size", 8); var sb := StyleBoxEmpty.new(); sb.content_margin_left = 62
		for n in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]: add_theme_stylebox_override(n, sb)
		button_down.connect(func() -> void: G.son("ui_clic", null, -4))
	func _process(d: float) -> void: t += d; f = lerpf(f, 1.0 if button_pressed or is_pressed() else 0.0, 1 - exp(-d * 18)); queue_redraw()
	func _draw() -> void: var p := Vector2(26, size.y / 2); var c := Color(Ui.IVO, .35 if disabled else .9); draw_circle(p, 10 + f * 5, Color(.02, .017, .015), true, -1, true); draw_arc(p, 13 + f * 5, t * .5, t * .5 + 5.3, 30, c, 2.6 + f * 1.5, true)
class Glisse extends Control:
	# curseur de réglage
	var v := .5; var nom := ""; var chg: Callable; var a := 0.0; var b := 1.0; var fmt: Callable
	func _init(n: String, val: float, mn: float, mx: float, f: Callable, fm: Callable) -> void: nom = n; v = (val - mn) / (mx - mn); a = mn; b = mx; chg = f; fmt = fm; custom_minimum_size = Vector2(560, 90)
	func _gui_input(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventMouseMotion and e.button_mask & 1): v = clampf((e.position.x - 250) / 270.0, 0, 1); chg.call(lerpf(a, b, v)); queue_redraw(); accept_event()
	func _draw() -> void: var F: Font = load("res://assets/fonts/b.ttf"); draw_string(F, Vector2(0, 49), nom, HORIZONTAL_ALIGNMENT_LEFT, 240, 27, Ui.IVO); draw_line(Vector2(250, 40), Vector2(520, 40), Color(Ui.IVO, .25), 4, true); draw_line(Vector2(250, 40), Vector2(250 + 270 * v, 40), Ui.IVO, 4, true); draw_circle(Vector2(250 + 270 * v, 40), 17, Ui.NOIR, true, -1, true); draw_arc(Vector2(250 + 270 * v, 40), 17, 0, TAU, 32, Ui.IVO, 3, true); draw_string(F, Vector2(545, 49), fmt.call(lerpf(a, b, v)), HORIZONTAL_ALIGNMENT_LEFT, 90, 22, Color(Ui.IVO, .7))
func _fond(op := .74) -> Control:
	if menu: menu.queue_free()
	lache_tout(); menu = Control.new(); menu.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(menu); var r := ColorRect.new(); r.color = Color(.03, .026, .022, op); r.set_anchors_preset(Control.PRESET_FULL_RECT); menu.add_child(r); return menu
func ferme() -> void: if menu: menu.queue_free(); menu = null
func _lab(s: String, sz: int, f: Font = null, c := IVO) -> Label: var l := Label.new(); l.text = s; l.add_theme_font_override("font", f if f else F); l.add_theme_font_size_override("font_size", sz); l.add_theme_color_override("font_color", c); l.add_theme_color_override("font_outline_color", Color(0, 0, 0, .6)); l.add_theme_constant_override("outline_size", 8); return l
func _colonne(x: float, y: float) -> VBoxContainer: var v := VBoxContainer.new(); v.position = Vector2(x, y); v.add_theme_constant_override("separation", 2); menu.add_child(v); return v
func titre(continuer: bool) -> void:
	_fond(0.0); montre = false; var S := hud.size; var g := TextureRect.new(); var gt := GradientTexture2D.new(); var gr := Gradient.new(); gr.set_color(0, Color(.02, .017, .015, .92)); gr.set_color(1, Color(.02, .017, .015, 0)); gt.gradient = gr; gt.fill_to = Vector2(1, 0); g.texture = gt; g.size = Vector2(S.x * .62, S.y); g.mouse_filter = Control.MOUSE_FILTER_IGNORE; menu.add_child(g)
	var x := marges.x + 44; var a := _lab("Le Millionième", 66, FT); a.position = Vector2(x, S.y * .07); menu.add_child(a); var b := _lab("Hiver", 112, FT); b.position = Vector2(x, S.y * .07 + 58); menu.add_child(b)
	var v := _colonne(x - 12, S.y * .07 + 218); var L := []; if continuer: L.append(["Continuer", "continuer"])
	if G.sv.etape != "ville" and int(G.sv.fin) < 0: L.append(["Chapitre III", "chap3"])
	elif G.sv.has("autre"): L.append(["Chapitres I et II", "chap12"])
	L += [["Nouvelle partie", "nouvelle"], ["Réglages", "reglages"], ["Crédits", "credits"]]
	for i in L: var l := Ligne.new(i[0], 36); l.custom_minimum_size.y = 82.0 if L.size() < 5 else 72.0; v.add_child(l); l.pressed.connect(func() -> void: _titre_choix(i[1], continuer))
func _titre_choix(c: String, cont: bool) -> void:
	match c:
		"reglages": reglages(func() -> void: titre(cont))
		"credits": credits(func() -> void: titre(cont))
		"chap3":
			if cont and not G.sv.has("autre"): confirme("Aller au chapitre III ?", "Ta partie des chapitres I et II est gardée. Tu la retrouves depuis cet écran.", "Y aller", func() -> void: ferme(); choix.emit("chap3"), func() -> void: titre(cont))
			else: ferme(); choix.emit("chap3")
		"nouvelle":
			if cont: confirme("Recommencer depuis le début ?", "Ta partie en cours sera effacée.", "Recommencer", func() -> void: ferme(); choix.emit("nouvelle"), func() -> void: titre(cont))
			else: ferme(); choix.emit("nouvelle")
		_: ferme(); choix.emit(c)
func confirme(q: String, d: String, oui: String, f: Callable, g: Callable) -> void:
	_fond(.86); var S := hud.size; var v := _colonne(S.x / 2 - 300, S.y * .26); v.add_child(_lab(q, 42)); v.add_child(_lab(d, 26, F, Color(IVO, .75))); var e := Control.new(); e.custom_minimum_size.y = 26; v.add_child(e); var a := Ligne.new(oui); a.pressed.connect(f); v.add_child(a); var b := Ligne.new("Revenir"); b.pressed.connect(func() -> void: G.son("ui_retour"); g.call()); v.add_child(b)
func ouvre_pause() -> void:
	if menu or not montre or mode == "film": return
	get_tree().paused = true; G.ralenti = 1.0; G.sauve(); G.son("ui_carte"); _fond(.80); var S := hud.size; var v := _colonne(marges.x + 40, S.y * .10); v.add_child(_lab("Pause", 52)); var e := Control.new(); e.custom_minimum_size.y = 14; v.add_child(e)
	for i in [["Reprendre", _reprend], ["Réglages", func() -> void: reglages(_rep)], ["Commandes", func() -> void: commandes(_rep)], ["Écran titre", func() -> void: ferme(); get_tree().paused = false; choix.emit("titre")]] + _plus3(): var l := Ligne.new(i[0]); l.custom_minimum_size.y = 78 if dern() else 90; l.pressed.connect(i[1]); v.add_child(l)
	if G.niveau and G.niveau.has_method("journal"): _journal(G.niveau.journal())
func _plus3() -> Array: return [["Carte", func() -> void: Carte3.ouvre(self, _rep)], ["Pouvoirs", func() -> void: Carte3.pouvoirs(self, _rep)]] if dern() else []
func _journal(L: Array) -> void:
	var S := hud.size; var sc := ScrollContainer.new(); sc.position = Vector2(S.x * .46, S.y * .12); sc.size = Vector2(S.x * .54 - marges.z - 20, S.y * .78); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; menu.add_child(sc); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sc.add_child(v)
	for e in L: var l := _lab(e[0], 30 if e[1] == 1 else 23, F, IVO if e[1] < 2 else Color(IVO, .72)); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = sc.size.x - 24; l.mouse_filter = Control.MOUSE_FILTER_PASS; v.add_child(l)
func _rep() -> void: ferme(); ouvre_pause()
func _reprend() -> void: ferme(); get_tree().paused = false
func pause_auto() -> void: if montre and not menu: ouvre_pause()
func retour() -> void:
	if menu and get_tree().paused: G.sauve_rg(); _reprend()
	elif montre: ouvre_pause()
func reglages(f: Callable) -> void:
	_fond(.90); var S := hud.size; var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 44 if S.x > 1400 else 16); h.position = Vector2(marges.x + 40, S.y * .15); menu.add_child(h); var ti := _lab("Réglages", 44); ti.position = Vector2(marges.x + 40, S.y * .035); menu.add_child(ti)
	var a := VBoxContainer.new(); a.add_theme_constant_override("separation", -2); var b := VBoxContainer.new(); b.add_theme_constant_override("separation", -2); var c := VBoxContainer.new(); c.add_theme_constant_override("separation", -2); h.add_child(a); h.add_child(b); h.add_child(c); var pc := func(x: float) -> String: return "%d %%" % int(round(x * 100))
	a.add_child(Glisse.new("Musique", G.rg.musique, 0, 1, func(x: float) -> void: G.rg.musique = x; G.applique(), pc)); a.add_child(Glisse.new("Effets et voix", G.rg.effets, 0, 1, func(x: float) -> void: G.rg.effets = x; G.applique(), pc)); a.add_child(Glisse.new("Caméra", G.rg.sensib, .4, 2.2, func(x: float) -> void: G.rg.sensib = x, pc)); a.add_child(Glisse.new("Luminosité", G.rg.lumiere, .7, 1.5, func(x: float) -> void: G.rg.lumiere = x; if G.niveau and is_instance_valid(G.niveau): G.niveau.lumiere(), pc))
	var cyc := func(nom: String, cle: String, vals: Array, noms: Array) -> void:
		var l := Ligne.new("", 28); l.custom_minimum_size.x = 300; var maj := func() -> void: var i := vals.find(G.rg[cle] if not (G.rg[cle] is float) else int(G.rg[cle])); l.text = "%s : %s" % [nom, noms[maxi(0, i)]]
		maj.call(); l.pressed.connect(func() -> void: var i := vals.find(G.rg[cle] if not (G.rg[cle] is float) else int(G.rg[cle])); G.rg[cle] = vals[(i + 1) % vals.size()]; maj.call(); G.applique()); (b if b.get_child_count() < 4 else c).add_child(l)
	cyc.call("Image", "qualite", [0, 1, 2], ["Économe", "Équilibrée", "Belle"]); cyc.call("Fluidité", "ips", [30, 40, 60], ["30 images/s", "40 images/s", "60 images/s"]); cyc.call("Flou de vitesse", "flou", [true, false], ["oui", "non"]); cyc.call("Éclats d'image", "eclats", [true, false], ["oui", "non"]); cyc.call("Vibrations", "vibration", [true, false], ["oui", "non"]); cyc.call("Sous-titres", "sous_titres", [true, false], ["oui", "non"]); cyc.call("Main", "gaucher", [false, true], ["droitier", "gaucher"])
	var r := Ligne.new("Revenir"); r.pressed.connect(func() -> void: G.sauve_rg(); G.son("ui_retour"); f.call()); r.position = Vector2(marges.x + 28, S.y - marges.w - 98); menu.add_child(r)
func commandes(f: Callable) -> void:
	_fond(.90); var S := hud.size; var v := _colonne(marges.x + 40, S.y * .05); v.add_theme_constant_override("separation", 9); v.add_child(_lab("Commandes", 44))
	var V := ["Glisse à gauche : tu tombes là où tu regardes. Garde le doigt au bord et la chute s'emballe.", "Glisse à droite pour viser. Tu peux aussi viser en gardant le doigt sur un pouvoir.", "Frapper te jette sur la cible. Maintiens, puis lâche : tu traverses tout, même un monde fendu.", "La Main Noire arrache la roche tant que tu la tiens. Relâche : elle part.", "Le Rayon boit ton souffle. Détruire le remplit.", "Esquiver traverse les coups et efface les traits d'or.", "Quand l'anneau intérieur est plein, touche le grand pouvoir pour le lancer. Garde le doigt dessus pour en changer."]
	var V3 := ["Glisse à gauche pour marcher, garde le doigt au bord pour courir. Glisse à droite pour regarder.", "Saute, puis garde le doigt sur Saut : tu tombes là où tu regardes. Glisse ce doigt pour viser.", "Vers le bas tu reprends de l'élan, vers le haut tu en perds.", "Touche une façade pendant la chute : tu cours dessus. Lâche pour t'en arracher.", "Plus tu tombes vite, plus le cratère est large.", "Main Noire : garde le doigt, les pierres se lèvent. Lâche, elles partent.", "Rayon : il boit ton souffle, tes coups le remplissent.", "Le quatrième coup envoie l'ennemi en l'air : frappe encore, tu le suis. Brisé ou presque mort, tu peux l'achever.", "Grand pouvoir : touche pour lancer, garde le doigt pour choisir."]
	for s in V if vol() else V3 if dern() else ["Glisse à gauche pour marcher, garde le doigt au bord pour courir.", "Glisse à droite pour tourner la caméra.", "Frapper : quatre coups. Le dernier l'envoie en l'air ; frappe encore et tu le suis. Maintiens, puis lâche : le sol s'ouvre.", "Ennemi brisé ou presque mort : Frapper devient Achever.", "Frapper en l'air : tu tombes comme un rocher.", "Parer au dernier moment brise l'ennemi. Esquiver au dernier moment double ton coup suivant.", "Varie tes coups : la rage monte, et ta force avec elle.", "Anneau intérieur plein : touche le grand pouvoir pour le lancer. Garde le doigt dessus pour en changer."]: var l := _lab(s, 27, F, Color(IVO, .88)); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = S.x - marges.x - marges.z - 100; v.add_child(l)
	var r := Ligne.new("Revenir"); r.pressed.connect(func() -> void: G.son("ui_retour"); f.call()); r.position = Vector2(marges.x + 28, S.y - marges.w - 98); menu.add_child(r)
func credits(f: Callable) -> void:
	_fond(.92); var S := hud.size; var v := _colonne(marges.x + 40, S.y * .06); v.add_theme_constant_override("separation", 8); v.add_child(_lab("Crédits", 44))
	for s in ["Un jeu Super Essence Studio.", "Animations et corps de base : Quaternius, licence CC0.", "Pierres, métaux et végétation numérisés : Poly Haven, licence CC0.", "Moteur : Godot Engine, licence MIT.", "Polices : Uncial Antiqua et Alegreya Sans, licence OFL.", "Musiques, sons et décors fabriqués pour ce jeu.", "Voix de synthèse (Supertonic 3)."]: v.add_child(_lab(s, 27, F, Color(IVO, .88)))
	var r := Ligne.new("Revenir"); r.pressed.connect(func() -> void: G.son("ui_retour"); f.call()); r.position = Vector2(marges.x + 28, S.y - marges.w - 98); menu.add_child(r)
func choix_fin(a: String, b: String, f: Callable) -> void:
	# les deux dernières mains
	lache_tout(); menu = Control.new(); menu.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(menu); var S := hud.size
	for i in 2: var l := Ligne.new([a, b][i], 38); l.position = Vector2(S.x * [.10, .60][i], S.y * .70); l.custom_minimum_size = Vector2(S.x * .32, 100); menu.add_child(l); l.modulate.a = 0; create_tween().tween_property(l, "modulate:a", 1.0, 1.2); l.pressed.connect(func() -> void: ferme(); f.call(i))
func mort() -> void:
	_fond(.55); montre = false; var S := hud.size; var l := _lab("Le rocher se rendort" if not vol() else "Un ciel tient encore", 54); l.position = Vector2(0, S.y * .30); l.size.x = S.x; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; menu.add_child(l); var v := _colonne(S.x / 2 - 190, S.y * .52); var a := Ligne.new("Se relever"); a.pressed.connect(func() -> void: ferme(); choix.emit("relever")); v.add_child(a); var b := Ligne.new("Écran titre"); b.pressed.connect(func() -> void: ferme(); choix.emit("titre")); v.add_child(b)
