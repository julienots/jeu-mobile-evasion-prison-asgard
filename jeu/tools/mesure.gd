extends Node
# banc : --etape=ville|ile|cellule --vue=x,y,z,lx,ly,lz,fov --q=1 --n=12 --tours=3 --cas="nom:appel;nom:appel" : chaque cas est une expression évaluée sur le niveau, les cas alternent
func _ready() -> void:
	var a := {}; for x in OS.get_cmdline_user_args(): var i := x.find("="); if i > 0: a[x.substr(2, i - 2)] = x.substr(i + 1)
	Engine.max_fps = 0; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var ui := Ui.new(); add_child(ui); G.test = true; G.sv.etape = a.get("etape", "ville"); G.rg.qualite = int(a.get("q", "1")); G.rg.ips = 0; G.applique()
	var n: Node = (load("res://scripts/%s.gd" % {"cellule": "niv_geole", "prison": "niv_geole", "ile": "niv_ile", "ville": "niv_ville", "univers": "niv_univers"}[G.sv.etape]) as GDScript).new(); add_child(n)
	for k in 6: await get_tree().process_frame
	ui.noir.color.a = 0; ui.hud.visible = false
	if a.has("appel"): for m in a.appel.split(","): n.call(m)
	var f: PackedStringArray = a.get("vue", "1.4,2.0,26.6,0,1.6,24,40").split(","); if n.cam: n.cam.plan(Vector3(float(f[0]), float(f[1]), float(f[2])), Vector3(float(f[3]), float(f[4]), float(f[5])), float(f[6]))
	for k in 10: await get_tree().process_frame
	var C := []; for c in String(a.get("cas", "tel quel:0")).split(";"): var p: PackedStringArray = c.split(":", true, 1); var e := Expression.new(); e.parse(p[1], ["G", "RS"]); C.append([p[0], e, []])
	var N := int(a.get("n", "10"))
	for t in int(a.get("tours", "3")):
		for c in C:
			(c[1] as Expression).execute([G, RenderingServer], n); for k in 3: await get_tree().process_frame
			var u := Time.get_ticks_usec(); for k in N: await get_tree().process_frame
			c[2].append((Time.get_ticks_usec() - u) / 1000.0 / N)
			if t == 0: c.append("%d appels, %d k tri" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	for c in C: c[2].sort(); print("MESURE %-22s %6.1f ms   (%s)  %s" % [c[0], c[2][c[2].size() / 2], ", ".join(c[2].map(func(x: float) -> String: return "%.0f" % x)), c[3]])
	get_tree().quit()
