extends Node
# vues fixes : --etape= --point= --vues="x,y,z,lx,ly,lz,fov;..." --h=chute,armure --o=prefixe
func _ready() -> void:
	var a := {}; for x in OS.get_cmdline_user_args(): var i := x.find("="); if i > 0: a[x.substr(2, i - 2)] = x.substr(i + 1)
	var ui := Ui.new(); add_child(ui); G.test = true; G.sv.etape = a.get("etape", "cellule"); G.sv.point = int(a.get("point", "0")); G.rg.qualite = int(a.get("q", "1")); G.applique()
	if a.has("nuit"): G.sv.boss = true; G.sv.balises = [0.0, 1.0, 2.0]
	if a.has("balises"): G.sv.balises = Array(a.balises.split(","))
	var n: Node = (load(a.niv) as GDScript).new() if a.has("niv") else (NivGeole.new() if G.sv.etape in ["cellule", "prison"] else load("res://scripts/niv_ile.gd").new()); add_child(n)
	for k in 12: await get_tree().process_frame
	ui.noir.color.a = 0; ui.hud.visible = a.has("ui")
	if a.has("h") and n.heros: var h: PackedStringArray = a.h.split(","); n.heros.h.set_pierre(float(h[0])); n.heros.h.set_armure(float(h[1])); n.heros.h.set_p("poussiere", float(h[2]) if h.size() > 2 else 0.0); n.heros.h.set_p("lueur", 1.0)
	if a.has("anim"): n.heros.h.joue(a.anim, 0); n.heros.h.ap.seek(float(a.get("tps", "1")), true)
	if a.has("appel"): for m in a.appel.split(","): n.call(m)
	if a.has("saute"):
		RenderingServer.render_loop_enabled = false
		for k in int(a.saute): await get_tree().process_frame
		RenderingServer.render_loop_enabled = true
	var i := 0
	for v in a.vues.split(";"):
		var f: PackedStringArray = v.split(","); var p := Vector3(float(f[0]), float(f[1]), float(f[2])); var l := Vector3(float(f[3]), float(f[4]), float(f[5]))
		if a.has("rel") and n.heros: p = n.heros.global_transform * p; l = n.heros.global_transform * l
		if a.has("r"):
			var R: Transform3D
			match a.r:
				"S0": R = n.centres[0]
				"S1": R = n.centres[1]
				"P0": R = n.portes[0].o.global_transform
				"P1": R = n.portes[1].o.global_transform
				"cor": R = n.T_cor
				"arene": R = Transform3D(Basis(), n.boss_socle if "boss_socle" in n else Mats.v(n.P.arene))
				"boss": R = n.boss.global_transform
				_: R = Transform3D(Basis(), Mats.v(n.P[a.r][int(a.get("i", "0"))]) if n.P[a.r][0] is Array else Mats.v(n.P[a.r][int(a.get("i", "0"))].pos))
			p = R * p; l = R * l
		if "_plan" in n: n._plan = {}
		if n.cam: n.cam.plan(p, l, float(f[6]) if f.size() > 6 else 50.0)
		else: var c := Camera3D.new(); n.add_child(c); c.look_at_from_position(p, l); c.fov = float(f[6]) if f.size() > 6 else 50.0; c.far = 1400; c.current = true
		for k in int(a.get("att", "5")): await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%d.jpg" % [a.o, i], .9); if a.has("mir") and n.has_node("miroir"): n.get_node("miroir").vue.get_texture().get_image().save_png("%s_m%d.png" % [a.o, i])
		i += 1
	print("draw calls ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " tri ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); get_tree().quit()
