class_name Carte3 extends Control
# Carte de la ville et pouvoirs
var ui: Ui; var tex: Texture2D; var R := 300.0; var c := Vector2.ZERO; var N: NivVille; var _pins := []; var sel := ""
const POUV := [["elan", "Élan", "Tu tombes plus longtemps et plus vite."], ["cratere", "Cratère", "Ton arrivée ouvre plus large."], ["rayon", "Rayon", "Il mord plus fort et boit moins."], ["main", "Main Noire", "Une pierre de plus, plus lourde."], ["peau", "Écorce", "La pierre revenue encaisse."], ["poing", "Poings", "Chaque coup pèse davantage."]]
const PRIX := [4, 8, 14]
static func ouvre(u: Ui, f: Callable) -> void:
	u._fond(.93); var S := u.hud.size; var t := u._lab("La ville", 44); t.position = Vector2(u.marges.x + 40, S.y * .035); u.menu.add_child(t); var m := Carte3.new(); m.ui = u; m.N = G.niveau; m.R = S.y * .455; m.c = Vector2(S.x * .60, S.y * .5); m.set_anchors_preset(Control.PRESET_FULL_RECT); m.tex = load("res://assets/tex/ville_sol.png"); u.menu.add_child(m)
	var v := u._colonne(u.marges.x + 40, S.y * .16); v.add_theme_constant_override("separation", 9); for e in [[Color("c9973f"), "Ce qui t'attend"], [Color("ede3cf"), "Beffroi : touche pour y aller"], [Color("d9683f"), "Foyer allumé"], [Color("3f8f83"), "Adieu"]]: var l := u._lab(e[1], 24, null, Color(Ui.IVO, .85)); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); var p := Control.new(); p.custom_minimum_size = Vector2(26, 30); p.draw.connect(func() -> void: p.draw_circle(Vector2(13, 16), 8, e[0], true, -1, true)); h.add_child(p); h.add_child(l); v.add_child(h)
	var r := Ui.Ligne.new("Revenir"); r.pressed.connect(func() -> void: G.son("ui_retour"); f.call()); r.position = Vector2(u.marges.x + 28, S.y - u.marges.w - 98); u.menu.add_child(r)
func _w(p: Vector3) -> Vector2: return c + Vector2(p.x, p.z) / 640.0 * R
func _draw() -> void:
	# le plan est rond : la ville est un anneau
	var pts := PackedVector2Array(); var uv := PackedVector2Array(); for i in 72: var a := i * TAU / 72; var d := Vector2(cos(a), sin(a)); pts.append(c + d * R); uv.append(Vector2(.5, .5) + d * 640.0 / 1536.0)
	draw_circle(c, R + 4, Color("14110e"), true, -1, true); draw_colored_polygon(pts, Color(1, 1, 1), uv, _plan()); draw_arc(c, R + 2, .5, TAU - .2, 90, Color(Ui.IVO, .8), 3, true)
	for f in N.v.foyers:
		var p := _w(f.p); if f.f > .5: draw_circle(p, 9, Color("d9683f"), true, -1, true)
		draw_arc(p, 13, .4, TAU - .4, 24, Color("d9683f") if f.f > .5 else Color(Ui.IVO, .4), 2.5, true)
	for i in N.P.beffrois.size(): var ok: bool = i in N.ints(G.sv.beff); var p := _w(Mats.v(N.P.beffrois[i].p)); draw_circle(p, 9, Color(Ui.NOIR, .9), true, -1, true); draw_arc(p, 12, .5, TAU - .5, 24, Color(Ui.IVO, 1.0 if ok else .35), 3, true); if ok: draw_circle(p, 5, Ui.IVO, true, -1, true)
	for o in N.cote.pnj: if o != null and o.has("h") and is_instance_valid(o.h) and not o.i in N.ints(G.sv.adieux) and (N.v.chaud(o.p) > .3 or o.i == N.cote.en_cours): draw_circle(_w(o.p), 7, Color("3f8f83"), true, -1, true)
	if not N.but.is_empty(): var b := _w(N.but.p); draw_circle(b, 8, Color("c9973f"), true, -1, true); draw_arc(b, 15, 0, TAU, 28, Color("c9973f"), 3, true); draw_string(ui.F, b + Vector2(20, 8), N.but.n, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Ui.IVO)
	var h := _w(N.D_.global_position); var a := -N.cam.lacet - PI / 2; draw_colored_polygon(PackedVector2Array([h + Vector2.from_angle(a) * 17, h + Vector2.from_angle(a + 2.5) * 12, h + Vector2.from_angle(a - 2.5) * 12]), Color.WHITE)
static var _pl: ImageTexture
func _plan() -> Texture2D:
	# rues claires sur neige sombre, à l'encre
	if _pl: return _pl
	var im := tex.get_image(); if im.is_compressed(): im.decompress()
	im.convert(Image.FORMAT_RGBA8); im.resize(512, 512, Image.INTERPOLATE_BILINEAR); var d := im.get_data(); for i in 512 * 512: var r := d[i * 4] / 255.0; var g := d[i * 4 + 1] / 255.0; var k := .16 + r * .42 - g * .06; d[i * 4] = int(clampf(k * 1.0, 0, 1) * 235); d[i * 4 + 1] = int(clampf(k * .93, 0, 1) * 225); d[i * 4 + 2] = int(clampf(k * .82, 0, 1) * 215); d[i * 4 + 3] = 255
	im = Image.create_from_data(512, 512, false, Image.FORMAT_RGBA8, d); for o in N.v.L.o: var x := int((o[1] + 768.0) / 3.0); var y := int((o[3] + 768.0) / 3.0); im.fill_rect(Rect2i(x - 1, y - 1, 3, 3), Color(.80, .72, .58)); im.set_pixel(clampi(x - 1, 0, 511), clampi(y - 1, 0, 511), Color(.35, .31, .26)); im.set_pixel(clampi(x + 1, 0, 511), clampi(y + 1, 0, 511), Color(.35, .31, .26))
	_pl = ImageTexture.create_from_image(im); return _pl
func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed): return
	for i in N.P.beffrois.size(): if i in N.ints(G.sv.beff) and _w(Mats.v(N.P.beffrois[i].p)).distance_to(e.position) < 44:
		if N.his.occupe: G.son("ui_retour"); return
		G.son("ui_valide"); accept_event(); ui.ferme(); ui.get_tree().paused = false; N.cote.voyage(i); return
static func pouvoirs(u: Ui, f: Callable) -> void:
	u._fond(.92); var S := u.hud.size; var t := u._lab("Pouvoirs", 44); t.position = Vector2(u.marges.x + 40, S.y * .035); u.menu.add_child(t); var b := u._lab("%d braises" % int(G.sv.braises), 34, null, Color("c9973f")); b.position = Vector2(S.x - u.marges.z - 270, S.y * .05); u.menu.add_child(b)
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 40); g.add_theme_constant_override("v_separation", 10); g.position = Vector2(u.marges.x + 40, S.y * .155); u.menu.add_child(g); var lg: float = (S.x - u.marges.x - u.marges.z - 130) / 2
	for p in POUV: g.add_child(Pouv.new(p, lg, u, f))
	var r := Ui.Ligne.new("Revenir"); r.pressed.connect(func() -> void: G.son("ui_retour"); f.call()); r.position = Vector2(u.marges.x + 28, S.y - u.marges.w - 98); u.menu.add_child(r)
class Pouv extends Control:
	var p: Array; var u: Ui; var f: Callable; var k := 0.0; var bas := false
	func _init(q: Array, lg: float, ui_: Ui, r: Callable) -> void: p = q; u = ui_; f = r; custom_minimum_size = Vector2(lg, 146)
	func rang() -> int: return int((G.sv.rangs as Dictionary).get(p[0], 0))
	func _process(d: float) -> void: k = lerpf(k, 1.0 if bas else 0.0, 1 - exp(-d * 18)); queue_redraw()
	func _draw() -> void:
		var n := rang(); var c := Vector2(58, 72); var ok: bool = n < 3 and int(G.sv.braises) >= int(PRIX[mini(n, 2)]); draw_circle(c, 42 + k * 5, Color(.02, .017, .015), true, -1, true)
		for i in 3: var a := -PI / 2 + .16 + i * TAU / 3; draw_arc(c, 46 + k * 5, a, a + TAU / 3 - .32, 20, Ui.OR if i < n else Color(Ui.IVO, .25), 6, true)
		draw_string(u.F, c + Vector2(-40, 12), str(Carte3.PRIX[n]) if n < 3 else "III", HORIZONTAL_ALIGNMENT_CENTER, 80, 32, (Ui.IVO if ok else Color(Ui.IVO, .4)) if n < 3 else Ui.OR); draw_string(u.F, Vector2(126, 58), p[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Ui.IVO); draw_multiline_string(u.F, Vector2(126, 90), p[2], HORIZONTAL_ALIGNMENT_LEFT, size.x - 130, 23, 2, Color(Ui.IVO, .72))
	func _gui_input(e: InputEvent) -> void:
		if not (e is InputEventMouseButton): return
		if e.pressed: bas = true; return
		if not bas: return
		bas = false; if Rect2(Vector2.ZERO, size).has_point(e.position): achete()
	func achete() -> bool:
		var n := rang(); if n >= 3 or int(G.sv.braises) < Carte3.PRIX[n]: G.son("ui_retour"); return false
		G.sv.braises = int(G.sv.braises) - Carte3.PRIX[n]; G.sv.rangs[p[0]] = n + 1; if p[0] == "poing": G.sv.force = float(G.sv.force) + .09
		G.son("pouvoir", null, -2); G.sauve(); Carte3.pouvoirs(u, f); return true
