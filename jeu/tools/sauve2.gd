extends Node
# épreuve de sauvegarde du chapitre II. --lot=1 (vieille partie, île, films) ou 2 (univers, mort, fin)
var ko := 0; var m: Node
func ok(n: String, c: bool, i: Variant = "") -> void: print(("OK  " if c else "KO  ") + n, "  ", i); if not c: ko += 1
func att(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func jusque(f: Callable, s := 25.0) -> bool:
	var t := 0.0
	while t < s:
		if f.call(): return true
		await att(.1); t += .1
	return false
func libre() -> bool: return m.niv is NivUnivers and G.heros is Fin and is_instance_valid(G.heros) and G.heros.actif and m.niv.sc == "libre"
func ecris(d: Dictionary) -> void: var f := FileAccess.open("user://partie.json", FileAccess.WRITE); f.store_string(JSON.stringify(d)); f.close(); DirAccess.open("user://").remove("partie.bak")
func continue_() -> void: G.ui.ferme(); G.ui.choix.emit("continuer")
func film(n: String) -> bool: return await jusque(func() -> bool: return m.niv is Cine and m.niv.film == n and m.niv.pret)
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; G.test = true; RenderingServer.render_loop_enabled = false
	var lot := 1; for x in OS.get_cmdline_user_args(): if x.begins_with("--lot="): lot = int(x.trim_prefix("--lot="))
	if lot == 1:
		ecris({"version": 1, "etape": "nuit", "pos": [], "pv_max": 130.0, "force": 1.3, "eclats": 9, "souvenirs": [0, 1, 2], "defis": [0], "balises": [0, 1, 2], "camps": [], "boss": true, "film_vu": true, "intro_vue": true, "pont": 2, "temps": 900.0})
		G.charge(); m = load("res://scenes/main.tscn").instantiate(); add_child(m); ok("titre", await jusque(func() -> bool: return G.ui.menu != null))
		ok("vieille partie relue", G.sv.etape == "nuit" and int(G.sv.eclats) == 9 and G.sv.has("mondes")); continue_()
		ok("île de nuit", await jusque(func() -> bool: return m.niv is NivIle and G.heros and G.heros.actif, 40)); await att(1.5); ok("objectif vers l'ouest", G.ui.objectif.contains("ouest"), G.ui.objectif)
		var es: PhysicsDirectSpaceState3D = m.niv.get_world_3d().direct_space_state; var an := Mats.v(m.niv.P.ancrage_pont_suivant)
		for dz in [-8, -4, 0, 4, 8]:
			var li := ""
			for dx in range(-8, 26, 3): var rr := es.intersect_ray(PhysicsRayQueryParameters3D.create(an + Vector3(dx, 40, dz), an + Vector3(dx, -40, dz), 1)); li += "  ---" if rr.is_empty() else "%5.1f" % rr.position.y
			print("   sol dz=", dz, " ", li)
		G.heros.global_position = m.niv._bout() + Vector3(5, 3, 0); G.heros.reset_physics_interpolation(); await att(1.5); ok("bouton Tomber", G.ui.ctx_nom == "Tomber" and G.ui.ctx != "", [G.ui.ctx, G.heros.global_position])
		G.ui.ctx_appui.emit(); ok("film f1", await film("f1")); ok("sauvé pendant le film", G.sv.etape == "cine" and G.sv.cine == "f1"); await att(.5)
		G.charge(); G.ui.choix.emit("titre"); await att(2.5); ok("retour au titre", G.ui.menu != null and G.sv.etape == "cine", G.sv.etape); continue_(); ok("le film reprend", await film("f1")); G.ui.passe.emit(); ok("film f2", await film("f2")); G.ui.passe.emit()
		ok("univers 1", await jusque(libre, 40)); ok("acquis gardés", G.sv.pv_max == 130.0 and int(G.sv.eclats) == 9 and G.sv.univ == 1, [G.sv.pv_max, G.sv.eclats])
	else:
		ecris({"version": 1, "etape": "univers", "univ": 2, "pv_max": 130.0, "force": 1.5, "eclats": 20, "boss": true, "film_vu": true, "intro_vue": true, "vus": [1, 2], "mondes": {"1": [0, 1, 2], "2": [1]}, "juges": [1], "pouv": ["main", "rayon", "pas"], "stade": 2, "memoires": [0], "cine": "", "arrivee": false, "fin": -1})
		G.charge(); m = load("res://scenes/main.tscn").instantiate(); add_child(m); await jusque(func() -> bool: return G.ui.menu != null); continue_()
		ok("univers 2 repris", await jusque(libre, 40)); ok("monde détruit resté détruit", m.niv.morts_n() == 1 and m.niv.mondes[1].etat == "mort", m.niv.morts_n()); ok("pouvoirs", G.heros.pouv.size() == 3 and G.heros.stade == 2, G.heros.pouv)
		G.heros.invuln = 0; G.heros.recoit(9999, G.heros.global_position + Vector3(0, 0, 3)); ok("mort", await jusque(func() -> bool: return G.ui.menu != null and G.heros.etat == "mort", 8)); G.ui.ferme(); G.ui.choix.emit("relever"); await att(1); ok("se relever", await jusque(libre, 30) and G.heros.pv > 50 and m.niv.morts_n() == 1, G.heros.pv)
		m.niv._passe(1); await att(1); ok("retour dans l'univers 1", await jusque(func() -> bool: return libre() and m.niv.u == 1, 30)); ok("il est resté vide, faille ouverte", m.niv.morts_n() == 3 and m.niv.faille != null and is_instance_valid(m.niv.faille), G.ui.objectif)
		m.niv._passe(2); await att(1); ok("et retour au 2", await jusque(func() -> bool: return libre() and m.niv.u == 2, 30))
		G.ui.ouvre_pause(); await att(.6); ok("pause", G.ui.menu != null and get_tree().paused); G.ui._reprendre() if G.ui.has_method("_reprendre") else G.ui.ferme(); get_tree().paused = false
		G.sv.etape = "cine"; G.sv.cine = "f7"; G.sauve(); G.ui.choix.emit("suite"); await att(1); ok("dernier film", await film("f7")); await att(1.2); G.ui.passe.emit(); ok("choix proposé même si on passe", await jusque(func() -> bool: return G.ui.menu != null, 10)); var b: Array = G.ui.menu.get_children().filter(func(l: Node) -> bool: return l is Button); b[1].pressed.emit()
		for z in 10: if await jusque(func() -> bool: return not (m.niv is Cine) and G.ui.menu != null, 10): break
		else: print("   attente ", z, " T=", m.niv.T if m.niv is Cine else "-", " fin=", m.niv.fin if m.niv is Cine else "-", " choisit=", m.niv.choisit if m.niv is Cine else "-", " saut=", m.niv.saut if m.niv is Cine else "-", " pause=", get_tree().paused, " ts=", Engine.time_scale)
		ok("titre après la fin", not (m.niv is Cine) and G.ui.menu != null); ok("fin retenue", int(G.sv.fin) == 1); G.charge(); continue_(); ok("continuer après la fin", await jusque(libre, 40) and m.niv.u == 4, G.ui.objectif)
	print("BILAN ", "tout passe" if ko == 0 else "%d échec(s)" % ko); get_tree().quit()
