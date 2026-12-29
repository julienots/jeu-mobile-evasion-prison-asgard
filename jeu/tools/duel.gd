extends Node
# --duel : affronte le Sonneur sans triche, comme quelqu'un qui débute. --hab=0..1 (part des coups vus venir) --graine=n --duree=s
var ui: Ui; var hab := .35; var duree := 400.0; var t := 0.0; var tc := 0.0; var _ta := 0.0; var _vu := false; var _esq := false; var _quand := 0.0; var _e0 := ""; var _on := {}; var _tm := 0.0; var essai := 0; var _en := false; var B: Sonneur; var min_pv := 1.0; var tour := 0; var _ph := 1; var lent := 1.0; var _der := 0.0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(1); RenderingServer.render_loop_enabled = false
	for x in OS.get_cmdline_user_args():
		if x.begins_with("--hab="): hab = float(x.substr(6))
		if x.begins_with("--lent="): lent = float(x.substr(7))
		if x.begins_with("--duree="): duree = float(x.substr(8))
		if x.begins_with("--graine="): seed(int(x.substr(9)))
func _process(dt: float) -> void:
	t += dt
	if t > duree: print("FIN"); get_tree().quit(); return
	if ui.menu != null:
		if _en: _en = false; print("DUEL perdu en %.0f s, boss à %d %%  (essai %d)" % [tc, int(min_pv * 100), essai])
		_tm += dt; if _tm > 1.2: _tm = 0; ui.ferme(); ui.choix.emit("relever")
		return
	var N = G.niveau; var H = G.heros
	if not (N is NivIle) or H == null or not is_instance_valid(H): return
	if N.nuit:
		if _en: _en = false; print("DUEL GAGNÉ en %.0f s, vie restante %d  (essai %d)" % [tc, _der, essai]); tour += 1; essai = 0; G.sv = G.DEF.duplicate(true); G.sv.etape = "ile"; G.sv.balises = [0, 1, 2]; G.sv.pos = Array(PackedFloat64Array([0.0, 28.0, -140.0])); ui.choix.emit("relever")
		return
	if N._etat != "boss" or not is_instance_valid(N.boss):
		if ui.mode == "jeu" and H.actif: var w: Vector3 = Mats.v(N.P.arene) - H.global_position; w.y = 0; var q0 := Basis(Vector3.UP, -G.cam.lacet) * w.normalized(); ui.stick = Vector2(q0.x, q0.z)
		return
	B = N.boss
	if not _en: _en = true; tc = 0; essai += 1; min_pv = 1
	tc += dt; _der = H.pv; min_pv = minf(min_pv, B.pv / B.pvm); _ta -= dt
	if not H.actif: return
	var but: Node3D = B
	for g in N.gardes: if is_instance_valid(g) and g.etat != "mort" and g.global_position.distance_to(H.global_position) < 7: but = g
	var v: Vector3 = but.global_position - H.global_position; v.y = 0; var l: float = v.length() - but.rayon; var d := v.normalized()
	if B.etat == "attaque" and _e0 != "attaque": _vu = randf() < hab; _esq = false; _quand = B._prep + randf_range(-.12, .16)
	if B.etat == "attaque" and B.t < .1 and _e0 == "attaque" and _esq: _esq = false
	_e0 = B.etat
	var q := Basis(Vector3.UP, -G.cam.lacet) * d; ui.stick = Vector2(q.x, q.z) if l > 2.2 else Vector2.ZERO
	if B.etat == "attaque" and _vu and not _esq and B.t > _quand and B._an not in ["cloche", "pluie"]: _esq = true; var c := Basis(Vector3.UP, -G.cam.lacet) * d.cross(Vector3.UP); ui.stick = Vector2(c.x, c.z); H.appuie("esquive"); return
	for o in N.get_children():
		if o is Sonneur.Onde and not o.fait and not _on.has(o.get_instance_id()):
			var e: float = Vector2(o.global_position.x - H.global_position.x, o.global_position.z - H.global_position.z).length() - o.r
			if e < 3.2 and e > 0: _on[o.get_instance_id()] = 1; if randf() < hab + .15: H.appuie("saut")
	if H.souffle >= 100 and l < 8 and _ta < 0: G.sv.ult = Ultime.connus().pick_random(); H.appuie("eruption"); _ta = .5
	elif l < 3.4 and _ta < 0: _ta = randf_range(.28, .5) * lent; H.appuie("frappe"); H.relache("frappe")
