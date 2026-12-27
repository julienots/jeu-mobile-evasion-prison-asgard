extends Node3D
# planche des gestes : --g=nom,nom --n=6 --o=/chemin (de trois quarts)
var a := {"g": "Uppercut", "n": "6", "o": "/tmp/gv", "ang": "50", "t": ""}
func _ready() -> void:
	for x in OS.get_cmdline_user_args(): var i := x.find("="); if i > 0: a[x.substr(2, i - 2)] = x.substr(i + 1)
	G.test = true; var we := WorldEnvironment.new(); var e := Environment.new(); we.environment = e; add_child(we); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.42, .44, .48); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.55, .6, .68); e.ambient_light_energy = 1.4
	var l := DirectionalLight3D.new(); add_child(l); l.shadow_enabled = true; l.look_at_from_position(Vector3(4, 5, -3), Vector3.ZERO); l.light_energy = 1.8
	var m := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 60); m.mesh = pm; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(.5, .5, .5); mt.albedo_texture = load("res://assets/tex/pave_d.jpg"); mt.uv1_triplanar = true; m.material_override = mt; add_child(m)
	var h := Humain.new("heros" if not a.has("p") else a.p, 1.75); add_child(h); if h.vrai: h.set_pierre(.94); h.set_armure(1.0)
	h.vie.active = false; var c := Camera3D.new(); add_child(c); c.fov = 32; var an := deg_to_rad(float(a.ang)); var d := Vector3(sin(an), .12, -cos(an)); c.look_at_from_position(Vector3(0, 1.75, 0) + d * 9.2, Vector3(0, 1.75, 0)); c.current = true
	var n := int(a.n); var ims := []; var G_: PackedStringArray = a.g.split(",")
	for g in G_:
		var L := h.ap.get_animation(g).length
		for i in n:
			h.joue(g, 0, 1, true); h.ap.speed_scale = 0; h.ap.seek(L * i / float(n - 1), true); for k in 4: await get_tree().process_frame
			await RenderingServer.frame_post_draw; ims.append(get_viewport().get_texture().get_image())
	var w: int = ims[0].get_width(); var hh: int = ims[0].get_height(); var o := Image.create(w * n, hh * G_.size(), false, ims[0].get_format())
	for i in ims.size(): o.blit_rect(ims[i], Rect2i(0, 0, w, hh), Vector2i(w * (i % n), hh * (i / n)))
	o.save_jpg(a.o + ".jpg", .88); get_tree().quit()
