extends Node3D
# planche de contrôle : personnage x animations
func _ready() -> void:
	var ar := OS.get_cmdline_user_args(); var who := ar[0]; var ans := ar[1].split(","); var out := ar[2]
	var we := WorldEnvironment.new(); var e := Environment.new(); e.glow_enabled = true; e.background_mode = Environment.BG_COLOR; e.background_color = Color(.12,.13,.14); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.5,.55,.6); e.ambient_light_energy = .7; e.tonemap_mode = Environment.TONE_MAPPER_ACES; we.environment = e; add_child(we)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-35,-30,0); l.light_energy = 2.2; l.light_color = Color(1,.9,.7); l.shadow_enabled = true; add_child(l)
	var fl := MeshInstance3D.new(); pass
	var cam := Camera3D.new(); add_child(cam); cam.fov = 28
	var hs := []; var n := ans.size()
	for i in n:
		var h := Humain.new(who, 1.0); add_child(h); if who == "heros": h.set_pierre(float(ar[3]) if ar.size() > 3 else 1.0); h.set_armure(1.0 if ar.size() < 4 else float(ar[4]))
		h.position.x = (i % 6 - 2.5) * 1.9; h.position.y = -(i / 6) * 2.45; hs.append(h)
		var p := ans[i].split("@"); h.rotation.y = PI + float(p[2] if p.size() > 2 else "0.5"); h.joue(p[0], 0); h.ap.seek(h.ap.current_animation_length * float(p[1] if p.size() > 1 else "0.4"), true); h.ap.pause()
	var ro := ceili(n/6.0); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = maxf(2.5*ro, 5.9); cam.position = Vector3(0, 1.05 - 2.45*(ro-1)/2.0, 12)
	for k in 6: await get_tree().process_frame
	if hs.size() == 1: cam.projection = Camera3D.PROJECTION_PERSPECTIVE; cam.fov = 35; cam.position = Vector3(0, 1.35, 3.6); hs[0].position.x = 0
	for k in 4: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out); get_tree().quit()
