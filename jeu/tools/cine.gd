extends Node
# banc des films : --f=f1 --t=1,3,5 --o=prefixe  (images aux secondes données)
func _ready() -> void:
	var a := {}; for x in OS.get_cmdline_user_args(): var i := x.find("="); if i > 0: a[x.substr(2, i - 2)] = x.substr(i + 1)
	var ui := Ui.new(); add_child(ui); G.test = true; G.rg.qualite = int(a.get("q", "2")); G.applique(); var c := Cine.new(a.f); add_child(c); var n := 0; var L: PackedFloat64Array = (a.t as String).split_floats(","); var ok := [false]; c.fini.connect(func(_f: String) -> void: ok[0] = true); if a.has("choix"): c.set_meta("choix", int(a.choix))
	while not c.pret: await get_tree().process_frame
	while n < L.size() and not ok[0]:
		RenderingServer.render_loop_enabled = c.T > L[n] - .35 or G.test == false
		await get_tree().process_frame
		if c.T >= L[n]: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%02d.jpg" % [a.o, n], .9); print("%02d t=%.2f dc=%d tri=%d noir=%.2f" % [n, c.T, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), ui.noir.color.a]); n += 1
	RenderingServer.render_loop_enabled = false
	if a.has("fin"): while not ok[0]: await get_tree().process_frame
	print("fini=", ok[0], " T=%.1f" % c.T); get_tree().quit()
