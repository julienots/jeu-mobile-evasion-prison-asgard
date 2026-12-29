extends Node
# épreuve de sauvegarde : reprise à chaque étape, mort, se relever, fichier abîmé, réglages
var ko := 0
func ok(n: String, c: bool, i: Variant = "") -> void: print(("OK  " if c else "KO  ") + n, "  ", i); if not c: ko += 1
func att(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func pret(m: Node, s := 30.0) -> bool:
	var t := 0.0
	while t < s:
		if m.niv and m.niv is Niveau and G.heros and is_instance_valid(G.heros) and G.heros.actif: return true
		await att(.2); t += .2
	return false
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; G.test = true
	for f in ["partie.json", "partie.bak", "reglages.json"]: DirAccess.open("user://").remove(f)
	G.charge(); var m: Node = load("res://scenes/main.tscn").instantiate(); add_child(m); RenderingServer.render_loop_enabled = false
	for k in 80: await att(.5); if G.ui.menu != null: break
	ok("titre au premier lancement", G.ui.menu != null); var tx := []; for l in G.ui.menu.find_children("*", "Button", true, false): tx.append(l.text)
	ok("pas de Continuer sans partie", not tx.has("Continuer"), tx)
	G.sv.etape = "prison"; G.sv.point = 1; G.sauve(); G.charge(); ok("étape relue", G.sv.etape == "prison" and int(G.sv.point) == 1); G.ui.ferme(); G.ui.choix.emit("continuer")
	ok("reprise en prison", await pret(m), G.heros.global_position if G.heros else null); await att(2); ok("héros au sol", G.heros.is_on_floor() and G.heros.global_position.y > -1, G.heros.global_position)
	G.heros.pv = 1; G.heros.recoit(999, G.heros.global_position + Vector3(0, 0, 2)); await att(5)
	ok("écran de mort", G.ui.menu != null and G.heros.etat == "mort"); G.ui.ferme(); G.ui.choix.emit("relever"); await att(1.5); ok("se relever en prison", await pret(m) and G.heros.pv > 50, G.heros.pv)
	G.sv.etape = "ile"; G.sv.pos = []; G.sv.point = 0; G.sauve(); G.ui.choix.emit("suite"); await att(3); ok("arrivée sur l'île", await pret(m, 60)); await att(2)
	var p: Vector3 = Mats.v(m.niv.P.camps[0].p) + Vector3(5, 1.5, 9); G.heros.global_position = p; await att(2); var q := G.heros.global_position; G.sv.eclats = 7; G.sauve(); G.sv.eclats = 0
	G.charge(); ok("éclats relus", int(G.sv.eclats) == 7); G.ui.choix.emit("titre"); await att(3); ok("titre en cours de partie", G.ui.menu != null and G.sv.etape == "ile", G.sv.etape); G.ui.ferme(); G.ui.choix.emit("continuer"); await att(2); ok("continuer sur l'île", await pret(m, 40)); await att(1)
	ok("même endroit", G.heros.global_position.distance_to(q) < 6, [q, G.heros.global_position])
	G.sauve(); G.sauve(); var f := FileAccess.open("user://partie.json", FileAccess.WRITE); f.store_string("{\"etape\": \"il"); f.close(); G.sv = {}; G.charge(); ok("fichier abîmé : la copie prend le relais", G.sv.etape == "ile" and int(G.sv.eclats) == 7, G.sv.etape)
	for n in ["partie.json", "partie.bak"]: f = FileAccess.open("user://" + n, FileAccess.WRITE); f.store_string("???"); f.close()
	G.charge(); ok("deux fichiers abîmés : partie neuve, sans plantage", G.sv.etape == "film"); G.rg.musique = .3; G.rg.gaucher = true; G.sauve_rg(); G.rg.musique = 1.0; G.rg.gaucher = false; G.charge(); ok("réglages relus", is_equal_approx(G.rg.musique, .3) and G.rg.gaucher)
	print("BILAN ", "tout passe" if ko == 0 else "%d échec(s)" % ko); get_tree().quit()
