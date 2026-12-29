extends Node
# banc du chapitre II : --univ=n --plan="t action;…" --o=prefixe  (actions : photo, stick x y, cam lacet tangage, appuie b, relache b, tp x y z, monde i, don p, juge, tout)
var N: NivUnivers
func _ready() -> void:
	var a := {}; for x in OS.get_cmdline_user_args(): var i := x.find("="); if i > 0: a[x.substr(2, i - 2)] = x.substr(i + 1)
	var ui := Ui.new(); add_child(ui); G.test = true; var u := int(a.get("univ", "1")); G.rg.qualite = int(a.get("q", "2")); G.applique()
	G.sv.pouv = ["main", "rayon", "pas", "ombre", "nom"] if a.has("tout") else ["main"]; G.sv.stade = int(a.get("stade", "0")); G.sv.vus = [1, 2, 3, 4]
	if a.has("mondes"): G.sv.mondes[str(u)] = Array(a.mondes.split(",")).map(func(x: String) -> int: return int(x))
	if a.has("juges"): G.sv.juges = Array(a.juges.split(",")).map(func(x: String) -> int: return int(x))
	N = NivUnivers.new(u); add_child(N); for k in 8: await get_tree().process_frame
	ui.noir.color.a = 0; var t0 := N._hor; var n := 0; if a.has("nohud"): ui.hud.visible = false
	for e in a.plan.split(";"):
		var f: PackedStringArray = e.strip_edges().split(" "); var q := float(f[0]); while N._hor - t0 < q: RenderingServer.render_loop_enabled = f[1] == "photo" and N._hor - t0 > q - .35; await get_tree().process_frame
		var H := N.H
		match f[1]:
			"photo": RenderingServer.render_loop_enabled = true; await get_tree().process_frame; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%02d.jpg" % [a.o, n], .9); n += 1; print("%02d t=%.2f etat=%s v=%.0f pos=%s souffle=%.0f pv=%.0f dc=%d tri=%d" % [n - 1, N._hor - t0, H.etat, H.velocity.length(), H.global_position.snapped(Vector3.ONE), H.souffle, H.pv, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
			"stick": ui.stick = Vector2(float(f[2]), float(f[3]))
			"cam": N.cam.lacet = float(f[2]); N.cam.tangage = float(f[3]); N.cam._repos = 99
			"libre": N.cam._repos = 0
			"appuie": H.appuie(f[2])
			"relache": H.relache(f[2])
			"tp": H.global_position = Vector3(float(f[2]), float(f[3]), float(f[4])); H.reset_physics_interpolation()
			"monde": N.mondes[int(f[2])].fendu_net(); for x in N.mondes[int(f[2])].ancres.duplicate(): N.mondes[int(f[2])].ancres.erase(x); x.queue_free()
			"ouvre": N.mondes[int(f[2])].ancres.clear(); N.mondes[int(f[2])]._ouvre()
			"vers": var w: Vector3 = N.mondes[int(f[2])].centre() - H.centre(); N.cam.lacet = atan2(-w.x, -w.z); N.cam.tangage = atan2(w.y, Vector2(w.x, w.z).length()); N.cam._repos = 99
			"souffle": H.souffle = float(f[2])
			"don": N.donne(f[2])
			"juge": N._juge_arrive()
			"dieu": H.invuln = 9999
			"plan": N.cam.plan(H.centre() + Vector3(float(f[2]), float(f[3]), float(f[4])) * H.taille_v, H.centre() + Vector3(0, float(f[5]) if f.size() > 5 else 0.0, 0), float(f[6]) if f.size() > 6 else 45.0)
			"jeu": N.cam.cine = false
			"aile": N._aile(H.centre() + Vector3(8, 1, -26))
			"pvj": N.juge.pv = float(f[2])
	get_tree().quit()
