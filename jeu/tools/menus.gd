extends Node
# menus et roue au vrai toucher, dans une étape. --etape=ile|univers|ville
var ko := 0; var m: Node
func ok(n: String, c: bool, i: Variant = "") -> void:
	print(("OK  " if c else "KO  ") + n, "  ", i)
	if not c: ko += 1
func att(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func doigt(p: Vector2, bas: bool, i := 3) -> void:
	var e := InputEventScreenTouch.new(); e.index = i; e.position = p; e.pressed = bas; Input.parse_input_event(e); Input.flush_buffered_events()
func glisse(p: Vector2, r: Vector2, i := 3) -> void:
	var e := InputEventScreenDrag.new(); e.index = i; e.position = p; e.relative = r; Input.parse_input_event(e); Input.flush_buffered_events()
func jusque(f: Callable, s := 6.0) -> bool:
	var t := 0.0
	while t < s:
		if f.call(): return true
		await att(.05); t += .05
	return f.call()
func lignes() -> Array:
	return [] if G.ui.menu == null else G.ui.menu.find_children("*", "Button", true, false).filter(func(b: Node) -> bool: return b is Ui.Ligne)
func dedans(n: String) -> void:
	var S: Vector2 = G.ui.hud.size; var L := lignes(); var hors := []
	for b: Control in L:
		var f: Font = b.get_theme_font("font"); var w := 62 + f.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x; var r := b.get_global_rect()
		if r.position.x < 0 or r.position.y < 0 or r.position.x + w > S.x or r.end.y > S.y: hors.append([b.text, r])
	ok(n + " : tout tient dans l'écran", hors.is_empty() and not L.is_empty(), "%d boutons %s" % [L.size(), hors])
func presse(t: String) -> void:
	for b in lignes(): if b.text == t: b.pressed.emit(); return
	ok("bouton « %s » présent" % t, false)
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; var a := {}
	for x in OS.get_cmdline_user_args(): var i := x.find("="); if i > 0: a[x.substr(2, i - 2)] = x.substr(i + 1)
	var et: String = a.get("etape", "ile"); G.test = true; G.sv.etape = et; G.sv.balises = [0, 1, 2]; G.sv.m3 = 4; G.sv.chap3 = et == "ville"; G.sv.univ = 3; G.sv.pouv = ["main", "rayon", "pas", "ombre"]
	m = load("res://scenes/main.tscn").instantiate(); add_child(m)
	for k in 900:
		await get_tree().process_frame
		if G.niveau and is_instance_valid(G.niveau) and G.heros and is_instance_valid(G.heros) and G.ui.montre and G.ui.mode == "jeu": break
	await att(2.0); var u: Ui = G.ui; ok("en jeu", u.montre and u.mode == "jeu", [et, u.hud.size])
	u.ouvre_pause(); await att(.4); var T := lignes().map(func(b: Node) -> String: return b.text)
	for t in ["Reprendre", "Réglages", "Commandes", "Écran titre"]: ok("pause : " + t, t in T)
	dedans("pause"); presse("Réglages"); await att(.4); dedans("réglages"); ok("éclats d'image réglables", lignes().any(func(b: Node) -> bool: return b.text.begins_with("Éclats d'image")))
	presse("Revenir"); await att(.4); presse("Commandes"); await att(.4); dedans("commandes"); presse("Revenir"); await att(.4)
	presse("Reprendre"); await att(.4); ok("reprise", not get_tree().paused and u.menu == null)
	# la roue
	var H = G.heros; ok("héros libre", await jusque(func() -> bool: return G.heros.etat == "libre" and G.heros.actif, 14.0), H.etat); var L: Array = Ultime.connus(); ok("pouvoirs connus", L.size() > 1, L)
	if L.size() > 1:
		H.souffle = 100.0; H.invuln = 60.0; var p: Vector2 = u.pos("eruption"); var but: String = L[(L.find(Ultime.choisi()) + 1) % L.size()]
		var S: Vector2 = u.hud.size
		for k in L.size(): var q := u._roue_place(k, L.size()); ok("roue %s dans l'écran" % L[k], q.x > 54 and q.y > 54 and q.x < S.x - 54 and q.y < S.y - 54, q)
		var E: Transform2D = get_viewport().get_screen_transform() if false else get_viewport().get_final_transform()
		doigt(E * p, true); await jusque(func() -> bool: return u.roue); ok("appui long ouvre la roue", u.roue); var c := u._roue_place(L.find(but), L.size()); glisse(E * c, c - p); await att(.2); doigt(E * c, false); await att(.25)
		ok("le pouvoir visé est choisi", Ultime.choisi() == but, [but, Ultime.choisi()]); ok("la roue se ferme et le pouvoir part", not u.roue and await jusque(func() -> bool: return H.etat != "libre"), [H.etat, G.ralenti]); ok("puis le temps est rendu", await jusque(func() -> bool: return H.etat == "libre" and G.ralenti > .99, 16.0), [H.etat, G.ralenti])
		H.U.repos = 0.0; await att(.3); H.souffle = 100.0; H.U._souf0 = 100.0; await att(.3); var s0: float = H.souffle; doigt(E * p, true); await att(.09); doigt(E * p, false); await jusque(func() -> bool: return H.etat != "libre", 4.0); ok("appui court lance", H.souffle < s0 - 40 or H.etat in ["ultime", "eruption", "nom"], [H.etat, H.souffle])
	print("BILAN ", "tout passe" if ko == 0 else "%d KO" % ko); get_tree().quit()
