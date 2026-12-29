extends Node
# banc d'action : place des ennemis, lance un geste ou un pouvoir, photographie aux instants demandés
# --lieu=ile|ville|univers --a=million --t=.2,.6,… --o=préfixe --n=5 --q=1 --type=lance
var a := {}; var n: Node; var H: Heros; var ui: Ui; var E := []
func _ready() -> void:
	for x in OS.get_cmdline_user_args(): var i := x.find("="); if i > 0: a[x.substr(2, i - 2)] = x.substr(i + 1)
	ui = Ui.new(); add_child(ui); G.test = true; var lieu: String = a.get("lieu", "ile"); G.rg.qualite = int(a.get("q", "1")); G.sv.balises = [0, 1, 2]; G.sv.boss = a.has("nuit"); G.sv.ult_vus = ["million", "etoiles", "arret", "montagne"]; G.sv.force = 1.5
	G.sv.etape = {"ile": "ile", "ville": "ville", "univers": "univers"}[lieu]; if lieu == "ville": G.sv.m3 = 4; G.sv.chap3 = true; G.sv.foy = [0, 1, 2, 3]
	if lieu == "univers": G.sv.pouv = ["main", "rayon", "pas", "ombre", "nom"]; G.sv.stade = 3; G.sv.vus = [1, 2, 3, 4]; G.sv.arrivee = false
	G.applique(); n = NivVille.new() if lieu == "ville" else (NivUnivers.new(int(a.get("u", "1"))) if lieu == "univers" else load("res://scripts/niv_ile.gd").new()); add_child(n); RenderingServer.render_loop_enabled = false
	if lieu == "ville": await n.pret_()
	for k in 20: await get_tree().process_frame
	if lieu == "univers": n.depart_normal(); for k in 10: await get_tree().process_frame
	ui.noir.color.a = 0; H = n.H if lieu == "univers" else n.heros; G.sv.balises = [0, 1, 2]; ui.montre = true; ui.mode = "jeu"; H.libere(); H.actif = true; G.sv.ult = a.a if a.a in Ultime.ORDRE else "eruption"
	if lieu == "ile": var c: Dictionary = n.P.camps[int(a.get("camp", "1"))]; for x in n.camps: x.fait = true
	if lieu == "ile": H.global_position = n.sol(Mats.v(n.P.camps[int(a.get("camp", "1"))].p)) + Vector3(0, .2, 0); H.sur = H.global_position
	if lieu == "ville": if a.has("p"): var q: PackedStringArray = a.p.split(","); H.global_position = n.libre_pres(Vector3(float(q[0]), 0, float(q[1])), 1.8) + Vector3(0, .2, 0)
	H.rotation.y = float(a.get("cap", "0")); H.cap = H.rotation.y; if lieu != "univers": G.cam.place(H.rotation.y)
	for k in 12: await get_tree().physics_frame
	var nb := int(a.get("n", "5")); var f := -H.global_basis.z; var r := f.cross(Vector3.UP); var d0 := float(a.get("d", "4"))
	if lieu == "ile":
		for i in nb: var p: Vector3 = n.sol(H.global_position + f * (d0 + (i % 3) * 2.6) + r * ((i - (nb - 1) * .5) * 1.7)); var g := Garde.cree(a.get("type", "lance") if i != 2 else a.get("type", "bouclier"), p + Vector3(0, .1, 0), atan2(p.x - H.global_position.x, p.z - H.global_position.z), n); n.gardes.append(g); g.tombe.connect(func(z: Node) -> void: n.gardes.erase(z)); E.append(g)
	elif lieu == "ville": E = n.ombres(H.global_position + f * (d0 + 2.0), ["ombre", "ronce", "ombre", "bloc", "ombre", "ombre"].slice(0, nb), 3.0)
	for g in E: if not a.has("actifs"): g.set_physics_process(false); if g.has_method("change"): g.eveille = true
	for k in 14: await get_tree().physics_frame
	for g in E: if is_instance_valid(g): g.set_physics_process(true)
	H.souffle = 100; H.invuln = 0
	if a.has("rage"): H.rage = float(a.rage)
	if a.has("mes"): await _mesure(float(a.mes)); return
	var T: PackedStringArray = a.get("t", ".1,.5,1,1.5").split(","); var t := 0.0; var i := 0; _geste(); var pf := 0
	while i < T.size():
		if t + 1.0 / 60 >= float(T[i]): RenderingServer.render_loop_enabled = true; await get_tree().process_frame; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%d.jpg" % [a.o, i], .9); RenderingServer.render_loop_enabled = false; i += 1; print("t=%.2f etat=%s sc=%.2f pv=%.0f rage=%.1f %s" % [t, H.etat, Engine.time_scale, H.pv, H.rage, E.map(func(g) -> String: return ("%s %.0f y%.1f" % [g.etat, g.pv, g.global_position.y - H.global_position.y]) if is_instance_valid(g) else "-")])
		else: await get_tree().process_frame
		t += G.reel; ui.titre_lieu = "" if t < .1 else ui.titre_lieu; _suite(t)
	get_tree().quit()
var _k := 0
func _geste() -> void:
	match a.a:
		"traverse", "ecrase", "souleve": H.set_meta("ach", a.a); E[E.size() / 2].change("brise"); for g in E: if g != E[E.size() / 2] and a.has("seul"): n.gardes.erase(g); g.queue_free()
		"parfaite": H.appuie("esquive")
		"combo": H.appuie("frappe"); H.relache("frappe")
		"roue": ui._roue_debut(0, ui.pos("eruption"))
		_: if a.a in Ultime.ORDRE: H.appuie("eruption")
func _suite(t: float) -> void:
	match a.a:
		"combo": if t > .12 * _k: _k += 1; H.appuie("frappe"); H.relache("frappe")
		"traverse", "ecrase", "souleve": if _k == 0 and H.a_achever: _k = 1; H.appuie("frappe"); H.relache("frappe")
		"parfaite": if _k == 0 and t > .08: _k = 1; print("recoit ", H.recoit(20, H.global_position + Vector3(0, 0, 3), "fort", null))
		"arret": if t > 1.1 and H.etat == "libre" and Engine.get_process_frames() % 8 == 0: H.appuie("frappe"); H.relache("frappe")
		"montagne": if t > 2.4 and a.has("cogne") and Engine.get_process_frames() % 10 == 0: H.appuie("frappe"); H.relache("frappe")
		"roue": if _k == 0 and t > .4: _k = 1; ui._roue_glisse(ui._roue_place(int(a.get("k", "2")), Ultime.connus().size()))

func _mesure(dur: float) -> void:
	# temps de chaque image, au repos puis pendant le pouvoir ; tranches de .4 s de temps réel
	RenderingServer.render_loop_enabled = true; var R := []; for k in 14: await get_tree().process_frame
	for k in 14: var z := Time.get_ticks_usec(); await get_tree().process_frame; R.append((Time.get_ticks_usec() - z) / 1000.0)
	R.sort(); var base: float = R[7]; var B := {}; var t := 0.0; _geste()
	while t < dur:
		var z := Time.get_ticks_usec(); await get_tree().process_frame; var ms := (Time.get_ticks_usec() - z) / 1000.0; var k := int(t / .4); if not B.has(k): B[k] = []
		B[k].append(ms); t += G.reel; _suite(t)
	var s := ""; var pic := 0.0
	for k in B: B[k].sort(); var m: float = B[k][B[k].size() / 2]; pic = maxf(pic, m); s += " %.2f" % (m / base)
	print("MES %s %s repos %.0f ms, pic x%.2f |%s" % [a.get("lieu", "ile"), a.a, base, pic / base, s]); get_tree().quit()
