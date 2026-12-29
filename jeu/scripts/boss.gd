class_name Sonneur extends CharacterBody3D
# Le Sonneur : premier juge. Marteau-battant, tête de cloche, trois phases.
signal vaincu
const ECH := 3.0
var h: Humain; var pv := 680.0; var pvm := 680.0; var aide := 0; var kd := 1.0; var posture := 0.0; var posture_max := 110.0; var etat := "assis"; var t := 0.0; var phase := 1; var niveau: Niveau; var rayon := 1.35; var arme: Node3D; var centre := Vector3.ZERO; var R := 25.0; var _an := ""; var _dc := 1.5; var _n := 0; var _prep := 1.0; var _im := .3; var _fait := false; var recul := Vector3.ZERO; var _dir := Vector3.ZERO; var _der := ""; var _sons_t := 0.0
func _ready() -> void:
	# chaque défaite l'use un peu : moins de vie, des coups moins lourds (quatre fois au plus)
	aide = clampi(int(G.sv.get("aide", 0)), 0, 4); kd = 1.0 - .14 * aide; pvm *= 1.0 - .09 * aide; pv = pvm
	collision_layer = 4; collision_mask = 1 | 2; add_to_group("frappable"); add_to_group("cible"); var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = rayon; s.height = 5.6; c.shape = s; c.position.y = 2.8; add_child(c)
	h = Humain.new("sonneur", ECH); add_child(h); h.set_p("lisere", .3); var m := h.attache("hand_r"); arme = (load("res://assets/chars/marteau.glb") as PackedScene).instantiate(); m.add_child(arme); Mats.applique(arme); arme.position = Vector3(0, .10, .02); arme.rotation = Vector3(PI / 2, 0, 0); arme.scale = Vector3.ONE * .85; h.joue("Idle_No_Loop", 0); h.ap.speed_scale = .6
func change(e: String) -> void: etat = e; t = 0.0; _fait = false
func commence() -> void: change("approche"); _dc = 1.2
func _tourne(v: Vector3, k: float, dt: float) -> void: rotation.y = lerp_angle(rotation.y, atan2(-v.x, -v.z), 1 - exp(-k * dt))
func tete() -> Vector3: return h.os_monde("Head") + Vector3(0, .6, 0)
func _bout() -> Vector3: return arme.global_transform * Vector3(0, 1.05, 0)
func _physics_process(dt: float) -> void:
	var H := G.heros as Heros; if H == null or not is_instance_valid(H): return
	t += dt; _dc -= dt; var av := H.global_position - global_position; av.y = 0; var l := av.length(); var u := av / maxf(l, .01); var v := Vector3.ZERO
	if etat not in ["brise", "mort"]: posture = maxf(0, posture - dt * 2.5)
	match etat:
		"assis": pass
		"approche":
			_tourne(av, 4.5, dt); if H.etat == "mort": h.joue("Idle_Loop", .3); return
			if l > 5.0: v = u * (3.6 + phase * .8); h.joue("Walk_Loop", .3, 1.0); h.ap.speed_scale = clampf(v.length() / (1.05 * ECH), .7, 1.9)
			else: h.joue("Sword_Idle", .3, .8)
			_sons_t -= dt * float(l > 5.0); if _sons_t < 0 and l > 5: _sons_t = .75; G.son("pas_pierre", global_position, 2, .55); G.tremble(.18 * clampf(1.6 - l / 22, 0, 1)); Fx.fumee(niveau, global_position, 4, 1.4, niveau.c_poussiere, .8, 2, .6, .1, 0, .35)
			if _dc <= 0: _choisit(l)
		"attaque": v = _joue(av, l, u, dt)
		"brise":
			posture = maxf(0, posture_max * (1 - t / 4.2)); if t > 4.2: posture = 0; change("approche"); _dc = .6; h.set_p("lisere", .3)
		"phase":
			if t > 2.3: change("approche"); _dc = .8
		"mort": pass
	recul = recul.move_toward(Vector3.ZERO, 30 * dt); velocity = Vector3(v.x + recul.x, -1.0 if is_on_floor() else velocity.y - 24 * dt, v.z + recul.z); move_and_slide()
	var c := global_position - centre; c.y = 0; if c.length() > R - 2.0: var q := centre + c.normalized() * (R - 2.0); global_position.x = q.x; global_position.z = q.z
func _choisit(l: float) -> void:
	var L := []; if l < 9: L += ["ecrase", "balaye", "balaye"]
	if l > 7: L += ["charge", "ecrase_loin"]
	if phase >= 2: L += ["cloche"]
	if phase >= 3: L += ["pluie"]
	if L.size() > 1: L.erase(_der)
	_der = L.pick_random(); _attaque(_der)
func _attaque(a: String) -> void:
	change("attaque"); _an = a; _n = 0; var T: Dictionary = {"ecrase": ["Sword_Attack", 1.0, .38], "ecrase_loin": ["Sword_Dash", .95, .32], "balaye": ["Sword_Regular_C", .95, .60], "charge": ["Shield_Dash", 1.05, .10], "cloche": ["Spell_Simple_Enter", 1.1, .40], "pluie": ["Spell_Simple_Enter", .9, .40]}; var x: Array = T[a]; _prep = x[1] * [1.32, 1.14, 1.0][phase - 1]; _im = x[2]; h.joue(x[0], .2, 1.0, true); h.set_p("lisere", 1.2); Fx.lumiere(niveau, _bout(), Color(1, .75, .35), 5, 10, .6); Fx.etincelles(niveau, _bout(), 14, Color(1, .8, .4), 4); G.son("lance_vent", global_position, 0, .6)
func _joue(av: Vector3, l: float, u: Vector3, dt: float) -> Vector3:
	var v := Vector3.ZERO; var pr := _im * .5; var H := G.heros as Heros
	if t < _prep:
		_tourne(av, 5 if t < _prep * .75 else 1.5, dt); h.ap.speed_scale = .9 if h.temps() < pr else .04; _dir = -global_basis.z
		if _an == "charge" and t > _prep - .3: _dir = u
		if _an == "cloche" or _an == "pluie": h.sc.rotation.z = sin(t * 16) * .05 * t
		return v
	var tt := t - _prep; h.ap.speed_scale = 1.05; var ti := (_im - pr) / 1.05
	match _an:
		"ecrase", "ecrase_loin":
			if tt < ti: v = _dir * (clampf((l - 4.5) / maxf(ti, .1), 0, 24) if _an == "ecrase_loin" else 3.0)
			elif not _fait:
				_fait = true; h.set_p("lisere", .3); var p := global_position + _dir * 4.6; _sol(p, 4.2, 16); _onde(p, 17.0, 12.0, 8)
				if phase >= 3: get_tree().create_timer(.45, false).timeout.connect(func() -> void: if etat != "mort": _onde(p, 17.0, 12.0, 8))
			if tt > ti + 1.15: _fin(1.0)
		"balaye":
			if tt < ti: v = _dir * 4.0
			elif not _fait:
				_fait = true; h.set_p("lisere", .3); G.son("coup_vide", global_position, 4, .5); G.tremble(.3); if l < 8.2 and (-global_basis.z).angle_to(u) < 1.35 and H.global_position.y - global_position.y < 3.0: H.recoit(13 * kd, global_position, "fort", self)
			if tt > ti + .9:
				if phase >= 3 and _n == 0 and l < 9: _n = 1; t = _prep * .45; _fait = false; h.joue("Sword_Attack", .15, 1, true); _im = .38; _an = "ecrase"; h.set_p("lisere", 1.2); return v
				_fin(.8)
		"charge":
			h.joue("Sprint_Loop", .15, 1.0); v = _dir * 17.0; _dir = _dir.slerp(u, dt * .7).normalized(); _tourne(_dir, 12, dt); if Engine.get_physics_frames() % 6 == 0: Fx.fumee(niveau, global_position, 5, 1.8, niveau.c_poussiere, 1, 2.5, .8, .15, 0, .4); G.tremble(.25); G.son("pas_pierre", global_position, 3, .5)
			if not _fait and l < 3.6: 
				_fait = true; var r := H.recoit(15 * kd, global_position, "fort", null); if r == "pare": posture = posture_max; _brise(); return Vector3.ZERO
			var c := global_position - centre; c.y = 0
			if c.length() > R - 2.6 and _dir.dot(c) > 0 or tt > 2.6: Fx.debris(niveau, global_position + _dir * 2 + Vector3(0, 2, 0), "marbre", 10, Vector3(1, 1, 1), -_dir * 6, .5); G.son("eboulement", global_position, 2); G.tremble(.7, 90); if tt < 2.6: _brise(2.4) 
			if tt > 2.6: _fin(.6)
		"cloche":
			h.sc.rotation.z = sin(t * 14) * .10 * clampf(1.6 - tt, 0, 1); var k := int(tt / .62)
			if k >= _n and _n < 2 + phase - 1: _n += 1; h.joue("Spell_Simple_Shoot", .05, 1.0, true); G.son("cloche_boss_onde", global_position, 5, 1.0); G.tremble(.45, 40); _onde(global_position, 22.0, 13.0, 8)
			if tt > .62 * (2 + phase - 1) + .7: h.set_p("lisere", .3); h.sc.rotation.z = 0; _fin(.9)
		"pluie":
			if not _fait: _fait = true; h.joue("Idle_Rail_Call", .2, 1); G.son("cloche_grave", global_position, 5, .8); for i in 8: _chute(H.global_position + H.velocity * .5 if i == 0 else centre + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).limit_length(1) * (R - 5), i * .22)
			if tt > 2.2: h.set_p("lisere", .3); h.sc.rotation.z = 0; _fin(.5)
	return v
func _fin(d: float) -> void: change("approche"); _dc = d * [1.65, 1.3, 1.0][phase - 1] + randf_range(0, .5); h.sc.rotation.z = 0
func _sol(p: Vector3, r: float, d: float) -> void:
	G.son("onde_choc", p, 5, .8); G.son("impact_pierre", p, 4, .6); G.tremble(.85, 90); Fx.fumee(niveau, p, 20, 2.8, niveau.c_poussiere, 1.6, 7, 1.2, .25, 0, .55); Fx.eclats(niveau, p, 28, "marbre", 10, .3); var H := G.heros as Heros; var v := H.global_position - p; v.y = 0; if v.length() < r and H.global_position.y - global_position.y < 2.5: H.recoit(d * kd, p, "fort", self)
func _onde(p: Vector3, r: float, vit: float, d: float) -> void: var o := Onde.new(); o.R = r; o.vit = vit; o.deg = d * kd; o.niveau = niveau; niveau.add_child(o); o.global_position = Vector3(p.x, centre.y + .14, p.z)
func _chute(p: Vector3, ret: float) -> void: var c := ClocheChute.new(); c.niveau = niveau; c.ret = ret; c.deg = 12.0 * kd; niveau.add_child(c); c.global_position = Vector3(p.x, centre.y, p.z)
func pare() -> void: posture = minf(posture_max, posture + 55); recul = global_basis.z * 6; if posture >= posture_max: _brise()
func _brise(d := 4.2) -> void: change("brise"); t = 4.2 - d; h.sc.rotation.z = 0; h.joue("Idle_Shield_Break", .1, .5, true); h.set_p("lisere", 1.6); G.son("cloche_grave", global_position, 5, .6); G.tremble(.6, 100); Fx.onde(niveau, global_position, 7, Color(.95, .88, .74), .6); G.ui.astuce_("Il est ouvert. Frappe.", 2.5)
func frappe(d: float, de: Vector3, ty: String) -> bool:
	if etat in ["mort", "assis", "phase"]: return false
	if Ultime.retient(self, d, ty): return true
	var u := global_position - de; u.y = 0; u = u.normalized(); var p := global_position + Vector3(0, 2.3, 0) - u * rayon; if etat == "brise": d *= 1.8
	else: posture += d * (.42 if ty != "lourd" else .8)
	pv -= d; h.flash = .7; Fx.impact(niveau, p, -u, "or", 1.4 if ty == "leger" else 2.2); G.son("impact_armure", p, 2, .75); if ty != "leger": G.son("cloche_moyenne", p, -4, .8)
	if pv <= 0: _meurt(); return true
	var ph := 1 if pv > pvm * .66 else (2 if pv > pvm * .33 else 3)
	if ph > phase: phase = ph; _phase()
	elif posture >= posture_max and etat != "brise": _brise()
	return true
func _phase() -> void:
	change("phase"); posture = 0; h.set_p("lisere", .3); h.sc.rotation.z = 0; h.joue("Idle_Rail_Call", .2, 1.2, true); G.son("cloche_boss_onde", global_position, 6, .8); G.tremble(1.0, 200); Fx.onde(niveau, global_position, 16, Color(1, .76, .4), .8); G.voix("boss_%d" % phase, "Tu n'as plus de nom." if phase == 2 else "Asgard a froid."); var H := G.heros as Heros; var v := H.global_position - global_position; v.y = 0; if v.length() < 9: H.recul = v.normalized() * 20
	# il se fend : trois lueurs s'en échappent et te soignent
	for i in 3: var o := Garde.Orbe.new(); o.v = 13.0; niveau.add_child(o); o.global_position = global_position + Vector3(i - 1, 3.4, 0)
	if phase == 2: var g := niveau.garde("lance", centre + Vector3(15, .2, 4)); g.reveille(false)
	if phase == 3: var g := niveau.garde("lanceur", centre + Vector3(-18, .2, 8)); g.reveille(false)
func _meurt() -> void:
	pv = 0; change("mort"); collision_layer = 0; remove_from_group("frappable"); remove_from_group("cible"); h.sc.rotation.z = 0; h.set_p("lisere", 1.4); vaincu.emit()
class Onde extends Node3D:
	func _enter_tree() -> void: add_to_group("arretable")
	# onde de cloche à sauter
	var R := 16.0; var vit := 13.0; var deg := 12.0; var r := 1.5; var niveau: Node; var m: ShaderMaterial; var m2: MeshInstance3D; var fait := false
	func _ready() -> void:
		physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; var a := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2.ONE * R * 2; a.mesh = p; m = ShaderMaterial.new(); m.shader = load("res://shaders/rayon.gdshader"); m.set_shader_parameter("mode", 1.0); m.set_shader_parameter("bruit", Fx.bruit()); m.set_shader_parameter("force", 2.4); a.material_override = m; a.cast_shadow = 0; add_child(a); m2 = MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 1; c.bottom_radius = 1; c.height = 1; c.cap_top = false; c.cap_bottom = false; c.radial_segments = 48; c.rings = 1; m2.mesh = c; var s := ShaderMaterial.new(); var sh := Shader.new(); sh.code = "shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled; void fragment(){ float h = 1.0-UV.y*2.0; if (UV.y > 0.5) discard; ALBEDO = vec3(1.0,0.72,0.34)*pow(UV.y*2.0,2.2)*1.3; ALPHA = 1.0; }"; s.shader = sh; m2.material_override = s; m2.cast_shadow = 0; add_child(m2)
	func _physics_process(dt: float) -> void:
		r += vit * dt; m.set_shader_parameter("t", r / R); m2.scale = Vector3(r, 1.5, r); m2.position.y = .75 - .1; var H := G.heros as Heros
		if H and is_instance_valid(H) and not fait: var v := H.global_position - global_position; var hh := v.y; v.y = 0; if absf(v.length() - r) < .75 and hh < .85: fait = true; H.recoit(deg, global_position, "leger", null)
		if r > R: queue_free()
class ClocheChute extends Node3D:
	func _enter_tree() -> void: add_to_group("arretable")
	var niveau: Node; var deg := 12.0; var ret := 0.0; var t := 0.0; var b: Node3D; var o: MeshInstance3D; var fait := false
	func _ready() -> void: o = MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2.ONE * 6.4; o.mesh = p; var m := ShaderMaterial.new(); m.shader = load("res://shaders/rayon.gdshader"); m.set_shader_parameter("mode", 1.0); m.set_shader_parameter("bruit", Fx.bruit()); m.set_shader_parameter("force", 1.6); o.material_override = m; o.cast_shadow = 0; o.position.y = .16; add_child(o); o.visible = false; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	func _process(dt: float) -> void:
		t += dt; var k := (t - ret) / 1.35; if k < 0: return
		o.visible = not fait; (o.material_override as ShaderMaterial).set_shader_parameter("t", lerpf(.95, .35, clampf(k, 0, 1)))
		if k > .55 and b == null: b = Mats.pose("cloche_petite", self, Vector3(0, 40, 0), 0, 2.3, false)
		if b and not fait: b.position.y = lerpf(40, 0, clampf((k - .55) / .45, 0, 1) ** 2)
		if k >= 1 and not fait:
			fait = true; G.son("cloche_moyenne", global_position, 5, .7); G.son("impact_pierre", global_position, 2, .7); G.tremble(.4, 30); Fx.fumee(niveau, global_position, 12, 2, niveau.c_poussiere, 1.2, 5, .8, .2, 0, .5); Fx.debris(niveau, global_position + Vector3(0, 1.5, 0), "or", 8, Vector3(1, 1, 1), Vector3(0, 5, 0), .5); b.queue_free(); var H := G.heros as Heros; var v := H.global_position - global_position; if Vector2(v.x, v.z).length() < 3.1 and v.y < 4: H.recoit(deg, global_position, "fort", null)
			get_tree().create_timer(.5).timeout.connect(queue_free)
