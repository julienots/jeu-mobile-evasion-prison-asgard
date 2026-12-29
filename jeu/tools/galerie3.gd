extends Node3D
# planche : lignes = personnages, colonnes = poses ; args : p1,p2 poses sortie [ech]
func _ready() -> void:
	var ar := OS.get_cmdline_user_args(); var who := ar[0].split(","); var ans := ar[1].split(","); var out := ar[2]; var E := float(ar[3]) if ar.size() > 3 else 1.0; var yaw := float(ar[4]) if ar.size() > 4 else .6
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.15,.17,.19); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.5,.58,.66); e.ambient_light_energy = .8; e.tonemap_mode = Environment.TONE_MAPPER_ACES; we.environment = e; add_child(we)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-35,-40,0); l.light_energy = 2.4; l.light_color = Color(1,.88,.7); l.shadow_enabled = true; add_child(l)
	if OS.get_environment("NEUTRE") != "": l.light_color = Color.WHITE; l.light_energy = 1.7; l.rotation_degrees = Vector3(-32, 28, 0); e.background_color = Color(.36, .36, .36); e.ambient_light_color = Color(.8, .8, .8)
	var cam := Camera3D.new(); add_child(cam); var pas := 1.7 * E; var hh := 2.25 * E
	for j in who.size(): for i in ans.size():
		var h := Humain.new(who[j], E); add_child(h); h.position = Vector3((i - (ans.size() - 1) * .5) * (pas if OS.get_environment("GROS") == "" else .56 * E), -j * hh, 0); var p := ans[i].split("@"); h.rotation.y = PI + float(p[2] if p.size() > 2 else str(yaw)); h.joue(p[0], 0); h.ap.seek(h.ap.current_animation_length * float(p[1] if p.size() > 1 else "0.4"), true); h.ap.pause()
		if who[j] in ["halvar", "hab_4"] and OS.get_environment("NU") == "": var m := h.attache("hand_r"); var a: Node3D = load("res://assets/chars/%s.glb" % ("marteau" if who[j] == "halvar" else "baton")).instantiate(); m.add_child(a); Mats.applique(a); a.position = Vector3(0, .10, .02); a.rotation = Vector3(PI / 2 + (.8 if who[j] == "hab_4" else 0.0), 0, 0)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = maxf(who.size() * hh, ans.size() * pas / 1.6) ; cam.position = Vector3(0, hh * .47 - hh * (who.size() - 1) * .5, 14)
	if OS.get_environment("GROS") != "": cam.size = 1.05 * E; cam.position.y = 1.52 * E
	for k in 8: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_jpg(out, .9); get_tree().quit()
