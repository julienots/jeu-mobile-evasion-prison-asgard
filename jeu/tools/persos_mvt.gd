extends Node3D
# essai de mouvement : héros réel (Dernier ou Heros), sol plat, pente, marches. --plan=course|arret|demi|saut|pente --o=prefixe --n=8 images ; --brut=1 sans Vie ni pieds
class Faux extends Node3D:
	var y_mort := -50.0; var c_poussiere := Color(.6, .6, .6)
var a := {"plan": "course", "o": "/tmp/pm", "q": "1", "n": "8"}; var H: Heros; var T := 0.0; var gl := 0.0; var ng := 0; var pp := {}; var ims: Array[Image] = []; var ui: Ui; var c: Camera3D; var cote := 0.0; var us := 0; var nu := 0
func _boite(p: Vector3, s: Vector3, r := Vector3.ZERO) -> void:
	var b := StaticBody3D.new(); var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = s; cs.shape = bs; b.add_child(cs); var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = s; m.mesh = bm; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(.5, .52, .55); mt.uv1_triplanar = true; mt.albedo_texture = load("res://assets/tex/pave_d.jpg"); m.material_override = mt; b.add_child(m); b.position = p; b.rotation = r; add_child(b)
func _ready() -> void:
	for x in OS.get_cmdline_user_args(): var i := x.find("="); if i > 0: a[x.substr(2, i - 2)] = x.substr(i + 1)
	G.rg.qualite = int(a.q); G.test = true; ui = Ui.new(); add_child(ui); ui.noir.color.a = 0; ui.hud.visible = false; G.ui = ui; var F := Faux.new(); add_child(F)
	var we := WorldEnvironment.new(); var e := Environment.new(); we.environment = e; add_child(we); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.42, .44, .48); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.55, .6, .68); e.ambient_light_energy = 1.4; e.tonemap_mode = Environment.TONE_MAPPER_AGX
	var l := DirectionalLight3D.new(); add_child(l); l.shadow_enabled = true; l.look_at_from_position(Vector3(4, 5, 3), Vector3.ZERO); l.light_energy = 1.8; l.light_color = Color(1, .86, .68); l.directional_shadow_max_distance = 40
	_boite(Vector3(0, -.5, 0), Vector3(200, 1, 200)); _boite(Vector3(0, 0, -20), Vector3(8, 1, 14), Vector3(deg_to_rad(22), 0, 0))
	for i in 8: _boite(Vector3(14, .15 + i * .3, -12 - i * .8), Vector3(8, .3 , .8 + .01)); 
	H = Heros.new(); H.niveau = F; add_child(H); var cam := Cam.new(); cam.cible = H; add_child(cam); cam.lacet = 0; c = Camera3D.new(); add_child(c); c.fov = 34; await get_tree().process_frame
	H.global_position = {"pente": Vector3(0, .6, -14.5), "travers": Vector3(-2, 2.6, -19), "marches": Vector3(14, .1, -10.5)}.get(a.plan, Vector3(0, .1, 0)); H.reset_physics_interpolation(); H.h.set_pierre(.94); H.h.set_armure(1.0); H.dernier_combat = 9
	if a.has("brut"): H.h.vie.active = false
	H.h.sk.skeleton_updated.connect(_mesure); c.current = true
func _physics_process(dt: float) -> void:
	if H == null or not c.current: return
	T += dt; var s := Vector2.ZERO
	match a.plan:
		"course": s = Vector2(0, -1)
		"marche": s = Vector2(0, -.3)
		"arret": s = Vector2(0, -1) if T < 1.4 else Vector2.ZERO
		"demi": s = Vector2(0, -1) if T < 1.2 else Vector2(0, 1)
		"virage": s = Vector2(0, -1).rotated(clampf(T - .8, 0, 3) * 1.6)
		"saut":
			s = Vector2(0, -1); if T > .6 and T < .62: H.appuie("saut")
		"travers": s = Vector2(.5, 0).rotated(-.4) if T < .9 else Vector2.ZERO
		"pente", "marches": s = Vector2(0, -.55) if T < float(a.get("stop", "1.5")) else Vector2.ZERO
	ui.stick = s
	if a.has("brut"): H.h.ik.active = false
func _process(_dt: float) -> void:
	if H == null or not c.current: return
	c.current = true; var p := H.get_global_transform_interpolated().origin; c.look_at_from_position(p + Vector3(8.5, 1.9, -.8), p + Vector3(0, 1.6, 0))
	nu += 1; var t0 := float(a.get("t0", "0.6")); var pas := float(a.get("pas", "0.1"))
	if T > t0 + ims.size() * pas and ims.size() < int(a.n):
		if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; ims.append(get_viewport().get_texture().get_image())
		else: ims.append(Image.create(1, 1, false, Image.FORMAT_RGB8))
		if ims.size() == int(a.n):
			print("glissement %.3f m/image posée (n=%d) images %d" % [gl / maxi(ng, 1), ng, nu])
			if ims[0].get_width() > 1:
				var w := ims[0].get_width(); var h := ims[0].get_height(); var col := 4; var o := Image.create(w * col, h * ceili(ims.size() / float(col)), false, ims[0].get_format())
				for i in ims.size(): o.blit_rect(ims[i], Rect2i(0, 0, w, h), Vector2i(w * (i % col), h * (i / col)))
				o.save_jpg(a.o + ".jpg", .88)
			get_tree().quit()
func _mesure() -> void:
	if T < .4: return
	var g := H.h.sk.get_global_transform_interpolated(); var y := g.origin.y; var r := []
	var mi := 9.0
	for s in ["l", "r"]:
		var w := g * H.h.sk.get_bone_global_pose(H.h.sk.find_bone("foot_" + s)).origin; r.append(w); if pp.has(s): mi = minf(mi, Vector2(w.x - pp[s].x, w.z - pp[s].z).length())
		pp[s] = w
	if mi < 9.0: gl += mi; ng += 1
	if a.has("dit"): print("%.2f v=%.1f " % [T, H.velocity.length()], H.h.ik.pieds, " wv ", H.h.ik._wv, " po ", H.h.ik.poids_pieds, " off ", H.h.ik._off, " vie ", H.h.vie.k, " ", H.h.vie.penche); print("%.2f v=%.1f %s g(%.2f %.2f) d(%.2f %.2f)" % [T, H.velocity.length(), H.h.actuel, r[0].y - y, r[0].z, r[1].y - y, r[1].z])
