extends Node
# captures des menus et du HUD : --ecran=titre|reglages|commandes|credits|pause|mort|jeu|chaine --o=fichier
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var a := {}; for x in OS.get_cmdline_user_args(): var i := x.find("="); if i > 0: a[x.substr(2, i - 2)] = x.substr(i + 1)
	G.test = true; if a.has("save"): G.sv.etape = a.save
	var m: Node = load("res://scenes/main.tscn").instantiate(); add_child(m)
	for k in 400:
		await get_tree().process_frame
		if m.niv and m.niv is Niveau and m.niv.heros: break
	for k in 8: await get_tree().process_frame
	var u: Ui = G.ui
	for e in a.ecran.split(","):
		match e:
			"titre": m.titre(); for k in 45: await get_tree().process_frame
			"confirme3": u._titre_choix("chap3", true)
			"reglages": u.reglages(func() -> void: pass)
			"commandes": u.commandes(func() -> void: pass)
			"credits": u.credits(func() -> void: pass)
			"confirme": u._titre_choix("nouvelle", true)
			"pause": u.ferme(); u.montre = true; u.ouvre_pause()
			"mort": get_tree().paused = false; u.mort()
			"jeu": pass
		for k in 14: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%s.jpg" % [a.o, e], .9)
	get_tree().quit()
