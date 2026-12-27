extends Node
# Joueur automatique et photographe : --essai --etape=... --photos=dossier --duree=s [--tir=...]
var t := 0.0; var d := "/tmp/ph"; var duree := 20.0; var pas := 2.0; var _p := 0.0; var n := 0; var joue := false; var m := Vector2.ZERO; var log_t := 0.0; var vit := 1.0; var godmode := false; var _pp := Vector3.ZERO; var _bl := 0.0; var _ev := 0.0; var _se := 1.0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for x in OS.get_cmdline_user_args():
		if x.begins_with("--photos="): d = x.trim_prefix("--photos=")
		if x.begins_with("--duree="): duree = float(x.trim_prefix("--duree="))
		if x.begins_with("--pas="): pas = float(x.trim_prefix("--pas="))
		if x == "--bot": joue = true
		if x == "--dieu": godmode = true
	DirAccess.make_dir_recursive_absolute(d)
var _q := Vector3.INF
func _physics_process(dp: float) -> void:
	if G.heros and is_instance_valid(G.heros):
		var p: Vector3 = G.heros.global_position
		if _q != Vector3.INF and p.distance_to(_q) > 60.0 * dp + .5: print("  !!! SAUT de ", _q, " à ", p, " v=", G.heros.velocity, " recul=", G.heros.recul, " etat=", G.heros.etat, " sur=", G.heros.sur, " t=", t)
		_q = p
	else: _q = Vector3.INF
func _process(dt: float) -> void:
	t += dt / maxf(Engine.time_scale, .001); _p -= dt / maxf(Engine.time_scale, .001)
	if "--aveugle" in OS.get_cmdline_user_args(): RenderingServer.render_loop_enabled = false; _p = 1.0
	if _p <= 0: _p = pas; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/%03d.jpg" % [d, n], .85); n += 1
	if t > duree and not get_tree().root.is_queued_for_deletion(): print("FIN t=%.1f fps=%.1f" % [t, Engine.get_frames_per_second()]); get_tree().quit()
	if "--carte" in OS.get_cmdline_user_args() and G.niveau is NivIle and t > 2: _carte(); get_tree().quit(); return
	if joue: _joue(dt)
func _joue(_dt: float) -> void:
	if G.niveau is Cine: print("FILM ", G.niveau.film, " t=", t); get_tree().quit(); return
	var u: Ui = G.ui; var H = G.heros
	if u.menu and t > 1: return
	if u.mode == "chaine" and u.ctx == "tirer":
		var N = G.niveau; if N.ch >= 0: if not N.tient and N._v < .02: u.ctx_appui.emit()
		elif N.tient and N._v > N._z0 + N.fz * .4: u.ctx_relache.emit()
	if H == null or not is_instance_valid(H) or u.mode != "jeu" or not H.actif: return
	if godmode: H.pv = 100
	var c = H.vise(30); var but: Variant = null
	var droit := "--droit" in OS.get_cmdline_user_args(); if droit: c = null
	if c: but = c.global_position
	elif G.niveau is NivIle and "--route" in OS.get_cmdline_user_args(): but = _route(H.global_position)
	elif G.niveau is NivIle: but = G.niveau.but_bot() if not "--ouest" in OS.get_cmdline_user_args() else G.niveau._bout()
	elif not u.reperes.is_empty(): but = u.reperes[0].p
	elif G.niveau.has_method("but_bot"): but = G.niveau.but_bot()
	if but is Vector3:
		var v: Vector3 = but - H.global_position; v.y = 0; var l := v.length(); var q := Basis(Vector3.UP, -G.cam.lacet) * v.normalized(); u.stick = Vector2(q.x, q.z) if l > 2.6 else Vector2(q.x, q.z) * .13
		if l > 3 and H.etat == "libre": _bl = _bl + _dt if H.global_position.distance_to(_pp) < 1.6 * _dt else maxf(0, _bl - _dt * .5)
		_pp = H.global_position; _ev -= _dt
		if _bl > .8 and "--sonde" in OS.get_cmdline_user_args(): _sonde(H)
		if _bl > .8: _bl = 0; _ev = randf_range(.7, 1.8); _se = [-1.0, 1.0].pick_random(); H.appuie("saut"); print("  bloqué en ", H.global_position.snapped(Vector3.ONE * .1), " vers ", (but as Vector3).snapped(Vector3.ONE * .1))
		if _ev > 0: u.stick = u.stick.rotated(_se * 1.35)
		if G.cam.cadre == null: G.cam.lacet = lerp_angle(G.cam.lacet, atan2(-v.x, -v.z), .03)
		if c and l < 4.6 and Engine.get_process_frames() % 9 == 0: H.appuie(["frappe", "frappe", "frappe", "esquive", "parade"].pick_random()); H.relache("frappe"); H.relache("parade")
		if c == null and G.niveau is NivGeole and G.niveau.mur.etat != "mort" and l < 3.4 and Engine.get_process_frames() % 12 == 0: H.appuie("frappe"); H.relache("frappe")
	if c == null and G.niveau is NivIle and not G.niveau.defi.is_empty() and Engine.get_process_frames() % 10 == 0: H.appuie("frappe"); H.relache("frappe")
	if u.ctx != "" and (not droit or u.ctx_nom == "Tomber") and Engine.get_process_frames() % 30 == 0: u.ctx_appui.emit()
	if H.souffle >= 100 and c: G.sv.ult = Ultime.connus().pick_random(); print("  ULT ", G.sv.ult); H.appuie("eruption")
	log_t -= _dt
	if log_t < 0: log_t = 3; print("t=%.0f pos=%s pv=%.0f etat=%s gardes=%d obj=%s" % [t, H.global_position.snapped(Vector3.ONE * .1), H.pv, H.etat, G.niveau.gardes.size(), u.objectif]); if G.niveau is NivIle and G.niveau.boss and is_instance_valid(G.niveau.boss): var B: Sonneur = G.niveau.boss; print("   boss pv=%d/%d posture=%d etat=%s d=%.1f pos=%s" % [B.pv, B.pvm, B.posture, B.etat, B.global_position.distance_to(H.global_position), B.global_position.snapped(Vector3.ONE * .1)])

func _sonde(H: Heros) -> void:
	var r := []; for i in 8: var a := i * TAU / 8; r.append([H.test_move(H.global_transform.translated(Vector3(0, .35, 0)), Vector3(sin(a), 0, cos(a)) * .7)])
	print("  sonde sol=", H.is_on_floor(), " mur=", H.is_on_wall(), " v=", H.velocity.snapped(Vector3.ONE * .1), " stick=", G.ui.stick, " fig=", H.freeze_y, " solt=", H._sol_t, " nsol=", H.get_floor_normal(), " bloc=", r, " file=", H._file, " ts=", Engine.time_scale)
	for i in H.get_slide_collision_count(): var c := H.get_slide_collision(i); print("    ", c.get_collider(), " ", c.get_collider().get_parent().name, " n=", c.get_normal().snapped(Vector3.ONE * .01), " p=", (c.get_position() - H.global_position).snapped(Vector3.ONE * .01))

func _carte() -> void:
	var es: PhysicsDirectSpaceState3D = G.niveau.get_world_3d().direct_space_state
	print("but=", G.niveau.but_bot(), " chemin=", G.niveau._ch_b)
	for z in range(-64, 24, 4):
		var li := "%4d " % z
		for x in range(-180, -96, 4): var r := es.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 60, z), Vector3(x, -30, z), 1)); li += "  --" if r.is_empty() else "%3d%s" % [int(r.position.y), "." if r.normal.y > .7 else "#"]
		print(li)

# --route : chemin praticable calculé sur le vrai sol (rayons + gabarit du héros), puis suivi pas à pas jusqu'au bout du monde
var _rt: PackedVector2Array = []; var _ri := 0
func _route(hp: Vector3) -> Vector3:
	var fin: Vector3 = G.niveau._bout()
	if _rt.is_empty():
		var es: PhysicsDirectSpaceState3D = G.niveau.get_world_3d().direct_space_state; var A := AStar2D.new(); var K := {}; var co := CapsuleShape3D.new(); co.radius = .75; co.height = 2.2; var q := PhysicsShapeQueryParameters3D.new(); q.shape = co; q.collision_mask = 1 | 4; var W := 2.0
		for iz in range(-100, 101):
			for ix in range(-100, 101):
				var x := ix * W; var z := iz * W; var y := 70.0
				for k in 4:
					var r := es.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, y, z), Vector3(x, -9, z), 1)); if r.is_empty(): break
					y = r.position.y - .3; if r.normal.y < .68: continue
					q.transform = Transform3D(Basis(), r.position + Vector3(0, 1.75, 0)); if not es.intersect_shape(q, 1).is_empty(): continue
					var id := (iz + 100) * 201 + ix + 100; A.add_point(id, Vector2(x, z)); K[id] = r.position.y; break
		for id in K:
			for o in [1, 201, 202, 200]: if K.has(id + o) and absf(K[id] - K[id + o]) < 1.7 and A.get_point_position(id).distance_to(A.get_point_position(id + o)) < 3: A.connect_points(id, id + o)
		var d0 := A.get_closest_point(Vector2(hp.x, hp.z)); var d1 := A.get_closest_point(Vector2(fin.x, fin.z)); _rt = A.get_point_path(d0, d1); var l := 0.0; for i in range(1, _rt.size()): l += _rt[i].distance_to(_rt[i - 1])
		print("ROUTE cases=", K.size(), " points=", _rt.size(), " longueur=", int(l), " m  de ", hp.snapped(Vector3.ONE), " à ", fin.snapped(Vector3.ONE)); if _rt.is_empty(): print("ROUTE AUCUN CHEMIN"); get_tree().quit(); return fin
	var h2 := Vector2(hp.x, hp.z)
	for i in range(_ri, mini(_ri + 6, _rt.size())): if h2.distance_to(_rt[i]) < 1.8: _ri = i + 1
	if _ri >= _rt.size(): return fin
	return Vector3(_rt[_ri].x, hp.y, _rt[_ri].y)
