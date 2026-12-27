extends Node3D
# planche matière : --q= --o=fichier --p=heros:pierre:armure,halvar --anim=Idle_Loop --tps=1 --gros=1 (buste) --yaws=0,1.57,3.14 --nuit=0,1 ; av=1 face
func _ready() -> void:
	var a := {"anim": "Idle_Loop", "tps": "1", "yaws": "0,1.57,3.14", "nuit": "0,1", "o": "/tmp/pv.jpg", "h": "1.18", "larg": "1.75"}
	for x in OS.get_cmdline_user_args(): var i := x.find("="); if i > 0: a[x.substr(2, i - 2)] = x.substr(i + 1)
	G.rg.qualite = int(a.get("q", "2")); if a.has("applique"): G.applique()
	var we := WorldEnvironment.new(); var e := Environment.new(); we.environment = e; add_child(we); var l := DirectionalLight3D.new(); add_child(l); l.shadow_enabled = true; l.directional_shadow_max_distance = 30; l.directional_shadow_mode = 0
	e.background_mode = Environment.BG_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.tonemap_mode = Environment.TONE_MAPPER_ACES if a.has("aces") else Environment.TONE_MAPPER_AGX; e.tonemap_exposure = float(a.get("expo", "1.15"))
	var sm := ProceduralSkyMaterial.new(); var sky := Sky.new(); sky.sky_material = sm; sky.radiance_size = Sky.RADIANCE_SIZE_128; e.sky = sky; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	var om := OmniLight3D.new(); add_child(om); om.light_color = Color(1, .74, .46); om.omni_range = 9
	var g := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 60); g.mesh = pm; var gm := StandardMaterial3D.new(); gm.albedo_color = Color(.62, .64, .68); gm.roughness = .9; g.material_override = gm; add_child(g)
	var cam := Camera3D.new(); add_child(cam); cam.fov = float(a.get("fov", "24")); cam.current = true
	var ps: PackedStringArray = a.p.split(","); var ys: PackedStringArray = a.yaws.split(","); var ims: Array[Image] = []; var E := float(a.h)
	for q in ps:
		var pp := q.split(":"); var L: Array[Humain] = []
		for j in ys.size():
			var h := Humain.new(pp[0], E); add_child(h); L.append(h); h.rotation.y = PI + float(ys[j]); h.position.x = (j - (ys.size() - 1) * .5) * float(a.larg) * (.62 if a.has("gros") else 1.0); h.joue(a.anim, 0); h.ap.seek(fmod(float(a.tps), h.ap.current_animation_length), true)
			if pp[0] == "heros": h.set_pierre(float(pp[1]) if pp.size() > 1 else .94); h.set_armure(float(pp[2]) if pp.size() > 2 else 1.0)
			if a.has("lueur"): h.set_p("lueur", float(a.lueur))
			if not a.has("bouge"): h.ap.pause()
		for n: String in a.nuit.split(","):
			var nu: bool = n == "1"; e.background_color = Color(.055, .075, .10) if nu else Color(.42, .44, .48); e.ambient_light_color = Color(.24, .36, .46) if nu else Color(.46, .54, .64); e.ambient_light_energy = 1.25 if nu else 1.35
			l.light_color = Color(.52, .70, .90) if nu else Color(1, .80, .58); l.light_energy = .75 if nu else 1.7; l.look_at_from_position(Vector3(-3, 5, 4) if not nu else Vector3(3, 5, 1.5), Vector3.ZERO); om.light_energy = 2.4 if nu else 0.0; om.position = Vector3(-3.2, 1.6, 3.0)
			sm.sky_top_color = Color(.02, .05, .08) if nu else Color(.25, .32, .42); sm.sky_horizon_color = Color(.10, .16, .20) if nu else Color(.85, .66, .48); sm.ground_bottom_color = Color(.08, .10, .13) if nu else Color(.5, .5, .52); sm.ground_horizon_color = sm.sky_horizon_color
			var W := float(a.larg) * ys.size(); var cy := .98 * E
			var ar := 1.6 * ys.size() / 3.0
			if a.has("gros"): cy = 1.52 * E; W *= .62
			cam.position = Vector3(0, cy + .1, maxf(W / ar * (1.0 if a.has("gros") else .80), 0) / (2 * tan(deg_to_rad(cam.fov * .5))) * 1.02); cam.look_at(Vector3(0, cy, 0))
			for k in (40 if a.has("bouge") else 14): await get_tree().process_frame
			await RenderingServer.frame_post_draw; ims.append(get_viewport().get_texture().get_image())
		for h in L: h.queue_free()
	var w := ims[0].get_width(); var hh := ims[0].get_height(); var out := Image.create(w, hh * ims.size(), false, ims[0].get_format())
	for i in ims.size(): out.blit_rect(ims[i], Rect2i(0, 0, w, hh), Vector2i(0, i * hh))
	out.save_jpg(a.o, .9); print("tri ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); get_tree().quit()
