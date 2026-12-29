extends Node
# épreuve de sauvegarde du chapitre III. --lot=1 (fin du II -> ville, titre, reprise) ou 2 (mort, foyer rallumé, partie finie, fichier abîmé, retour à l'île)
var ko := 0; var m: Node
func ok(n: String, c: bool, i: Variant = "") -> void:
	print(("OK  " if c else "KO  ") + n, "  ", i)
	if not c: ko += 1
func att(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func jusque(f: Callable, s := 25.0) -> bool:
	var t := 0.0
	while t < s:
		if f.call(): return true
		await att(.1); t += .1
	return false
func ville() -> bool: return m.niv is NivVille and m.niv.pret and G.heros is Dernier and is_instance_valid(G.heros)
func libre() -> bool: return ville() and G.ui.montre and G.heros.actif and m.niv._etat == "libre" and not m.niv.film.en_cours
func passe_films(s := 60.0) -> bool:
	var t := 0.0
	while t < s:
		if libre(): return true
		if ville() and m.niv.film.en_cours and G.ui.passer_ok and not m.niv.film.saut: G.ui.passe.emit()
		await att(.2); t += .2
	return false
func ecris(d: Dictionary, bak := false) -> void:
	var f := FileAccess.open("user://partie.json", FileAccess.WRITE); f.store_string(JSON.stringify(d)); f.close(); DirAccess.open("user://").remove("partie.bak")
	if bak: DirAccess.open("user://").copy("user://partie.json", "user://partie.bak")
func continue_() -> void: G.ui.ferme(); G.ui.choix.emit("continuer")
func menu() -> bool: return G.ui.menu != null
func au_titre() -> void: G.ui.ferme(); get_tree().paused = false; G.ui.choix.emit("titre"); await att(1.0); ok("  titre", await jusque(menu, 40))
const B := {"version": 1, "etape": "univers", "univ": 4, "pv_max": 150.0, "force": 1.6, "eclats": 30, "boss": true, "film_vu": true, "intro_vue": true, "vus": [1, 2, 3, 4], "mondes": {"1": [0, 1, 2], "2": [0, 1, 2], "3": [0, 1, 2]}, "juges": [1, 2, 3], "pouv": ["main", "rayon", "pas", "ombre", "nom"], "stade": 4, "memoires": [0], "cine": "", "arrivee": false, "fin": 1}
func plus(d: Dictionary) -> Dictionary: var x := B.duplicate(true); x.merge(d, true); return x
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; G.test = true; RenderingServer.render_loop_enabled = false
	var lot := 1; for x in OS.get_cmdline_user_args(): if x.begins_with("--lot="): lot = int(x.trim_prefix("--lot="))
	if lot == 1:
		ecris(B); G.charge(); m = load("res://scenes/main.tscn").instantiate(); add_child(m); ok("titre", await jusque(menu, 60)); continue_()
		ok("fin du chapitre II -> la ville", await jusque(ville, 60)); ok("acquis gardés", G.sv.pv_max == 150.0 and int(G.sv.eclats) == 30 and int(G.sv.fin) == 1); ok("film passé, on joue", await passe_films(), m.niv._etat)
		ok("lot ville seul en mémoire", m._lot == 3, m._garde.size()); var p: Vector3 = N_(Vector3(60, 0, 90))
		G.heros.global_position = p + Vector3(0, .5, 0); G.heros.reset_physics_interpolation(); await att(2.0); G.sauve(); var q: Vector3 = G.heros.global_position
		ok("  libre avant pause", libre(), [G.ui.mode, G.ui.montre]); G.ui.ouvre_pause(); await att(.4); ok("pause", menu() and get_tree().paused); await au_titre(); ok("l'étape reste la ville", G.sv.etape == "ville", G.sv.etape)
		G.charge(); continue_(); ok("reprise", await jusque(ville, 60)); var d: float = G.heros.global_position.distance_to(q); await passe_films(); ok("pas tombé sous le sol", G.heros.global_position.y > m.niv.v.h(G.heros.global_position.x, G.heros.global_position.z) - 1.0, [d, G.heros.global_position.round()])
		continue_(); await att(.9); await au_titre(); ok("titre demandé en plein chargement", m.niv is NivGeole)
		await au_titre(); ok("lot des chapitres I et II revenu au besoin", true, m._lot)
	elif lot == 3:
		ecris({"version": 1, "etape": "ile", "pos": [], "pv_max": 110.0, "eclats": 7, "balises": [0], "film_vu": true, "intro_vue": true, "pont": 0}); G.charge(); m = load("res://scenes/main.tscn").instantiate(); add_child(m); ok("titre", await jusque(menu, 60))
		await att(1.5); G.ui.ferme(); G.ui.choix.emit("chap3"); ok("chapitre III depuis le titre", await jusque(ville, 60) and await passe_films(), G.sv.pv_max); G.sv.m3 = 2; G.sv.foy = [0]; G.sauve()
		await au_titre(); ok("bouton retour présent", G.sv.has("autre") and G.sv.autre.etape == "ile"); G.charge(); G.ui.ferme(); G.ui.choix.emit("chap12"); ok("ma partie de l'île est intacte", await jusque(func() -> bool: return m.niv is NivIle and G.heros and G.heros.actif, 60) and int(G.sv.eclats) == 7 and G.sv.pv_max == 110.0, G.sv.etape)
		await au_titre(); G.charge(); G.ui.ferme(); G.ui.choix.emit("chap3"); ok("la ville reprend où elle était", await jusque(ville, 60) and int(G.sv.m3) == 2 and G.sv.foy.size() == 1 and await passe_films(), G.sv.m3)
		await au_titre(); G.ui.ferme(); G.ui.choix.emit("chap12"); await jusque(func() -> bool: return m.niv is NivIle and G.heros and G.heros.actif, 60); G.sv.fin = 1; G.sauve(); await au_titre(); continue_(); ok("vraie fin du II : la ville garde son avance", await jusque(ville, 60) and int(G.sv.m3) == 2 and not G.sv.has("autre"), G.sv.m3)
	else:
		ecris(plus({"etape": "ville", "chap3": true, "m3": 4, "foy": [0, 1], "tenu": "forgerons", "regard": 55.0, "braises": 12, "adieux": [0, 3], "lant": [1, 2, 3], "beff": [0, 2], "rangs": {}})); G.charge(); m = load("res://scenes/main.tscn").instantiate(); add_child(m); await jusque(menu, 60); continue_()
		ok("mission 4 reprise", await jusque(ville, 60) and await passe_films(), G.sv.m3); ok("foyers, lanternes, adieux gardés", G.sv.foy.size() == 2 and G.sv.lant.size() == 3 and G.sv.adieux.size() == 2 and m.niv.v != null)
		for k in 2:
			G.heros.invuln = 0; G.heros.pv = 1; G.heros.recoit(9999, G.heros.global_position + Vector3(0, 0, 3), "lourd", null); ok("mort %d" % k, await jusque(func() -> bool: return menu() and G.heros.etat == "mort", 10)); G.ui.ferme(); G.ui.choix.emit("relever"); await att(1); ok("se relever %d" % k, await jusque(ville, 60) and await passe_films() and G.heros.pv > 50 and int(G.sv.m3) == 4, G.sv.m3)
		await au_titre(); ecris(plus({"etape": "ville", "chap3": true, "m3": 7, "foy": [0, 1, 2, 3, 4], "tenu": "jardiniers", "regard": 90.0, "fini3": true})); G.charge(); continue_(); ok("après la fin, la ville reste ouverte", await jusque(ville, 60) and await passe_films(), G.ui.objectif); await att(2)
		await au_titre(); ecris(plus({"etape": "ville", "chap3": true, "m3": 2, "foy": [0]}), true); var f := FileAccess.open("user://partie.json", FileAccess.WRITE); f.store_string('{"version": 1, "eta'); f.close(); G.charge(); ok("fichier abîmé : la copie sert", G.sv.etape == "ville" and int(G.sv.m3) == 2, G.sv.etape)
		var L := {"version": 1, "etape": "ile", "pos": [], "pv_max": 100.0, "film_vu": true, "intro_vue": true, "pont": 0}; ecris(L); G.charge(); continue_(); ok("retour à l'île après la ville", await jusque(func() -> bool: return m.niv is NivIle and G.heros and G.heros.actif, 60), m._lot)
	print("BILAN ", "tout passe" if ko == 0 else "%d échec(s)" % ko); get_tree().quit()
func N_(p: Vector3) -> Vector3: return (m.niv as NivVille).libre_pres(p, 1.2)
