class_name Ennemis
# Ce qui défend les cieux : ailés, drakkars, ruines, lignes de lumière, graines
class Ligne extends Node3D:
	func _enter_tree() -> void: add_to_group("arretable")
	# trait qui s'annonce fin, puis s'embrase. Suit l'attache si donnée.
	var N: NivUnivers; var a := Vector3.ZERO; var b := Vector3.ZERO; var prep := .9; var dur := .5; var r := 3.0; var deg := 14.0; var t := 0.0; var suivi: Callable; var m: MeshInstance3D; var ma: ShaderMaterial; var _s := false; var coupe := true
	func _ready() -> void: top_level = true; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; m = MeshInstance3D.new(); m.mesh = ImmediateMesh.new(); ma = CosFx.mat("faisceau", {"vide": 0.0, "c_os": Color(1, .72, .34)}); m.material_override = ma; m.cast_shadow = 0; m.custom_aabb = AABB(Vector3.ONE * -9000, Vector3.ONE * 18000); add_child(m)
	func _process(dt: float) -> void:
		t += dt
		if suivi.is_valid():
			var q: Array = suivi.call(t)
			if q.is_empty(): queue_free(); return
			a = q[0]; b = q[1]
		var l := .35 * r * .5 + .1; var f := .5 * clampf(t * 4, 0, 1)
		if t > prep: var k := (t - prep) / dur; l = r * 1.6 * minf(1, (t - prep) * 14) * (1.0 - smoothstep(.75, 1.0, k)); f = 1.0; if not _s: _s = true; G.son("trait_or", a.lerp(b, .5), 6, .6); G.tremble(.25, 20)
		if t > prep + dur: queue_free(); return
		N.ruban(m.mesh, a, b, l); ma.set_shader_parameter("force", f); ma.set_shader_parameter("longueur", a.distance_to(b)); m.global_transform = Transform3D(Basis(), a)
		if t > prep and t < prep + dur * .85: var H: Fin = G.heros; var c := H.centre(); if Geometry3D.get_closest_point_to_segment(c, a, b).distance_to(c) < r + 1.2 * H.taille_v: H.recoit(deg, a.lerp(b, .5) if coupe else a, "lourd", null)
class Graine extends Node3D:
	func _enter_tree() -> void: add_to_group("arretable")
	# braise lente qui cherche ; se casse d'un coup
	var N: NivUnivers; var v := Vector3.ZERO; var t := 0.0; var etat := "vif"; var rayon := 2.4; var pv := 8.0; var deg := 12.0; var vm := 48.0; var m: MeshInstance3D; var coul := Color(1, .72, .34)
	func _ready() -> void: add_to_group("frappable"); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; m = MeshInstance3D.new(); m.mesh = CosFx.Rocs.maille(randi()); m.material_override = CosFx.mat("or_vif", {"couleur": coul, "force": 2.2}); m.scale = Vector3.ONE * 2.0; m.cast_shadow = 0; add_child(m)
	func centre() -> Vector3: return global_position
	func _process(dt: float) -> void:
		t += dt; var H: Fin = G.heros; var w := H.centre() - global_position; if t > .7: v = v.lerp(w.normalized() * vm, 1 - exp(-dt * 1.5))
		global_position += v * dt; m.rotate(Vector3(.5, .7, .4).normalized(), dt * 4); m.scale = Vector3.ONE * (2.0 + .25 * sin(t * 9))
		if w.length() < 3.2 * H.taille_v: H.recoit(deg, global_position, "lourd", null); _meurt()
		elif t > 9: _meurt()
	func frappe(_d: float, _de: Vector3, _ty: String) -> bool: _meurt(); return true
	func _meurt() -> void:
		if etat == "mort": return
		etat = "mort"; CosFx.eclair(N, global_position, 14, coul, .4, 1.4); CosFx.choc(N, global_position, 9, .4, coul); Fx.eclats(N, global_position, 8, "or", 16, .3); G.son("verre_casse", global_position, 0, 1.2); queue_free()
class Aile extends Node3D:
	# garde ailé : tourne à distance, tire, plonge lance en avant
	var N: NivUnivers; var h: Humain; var vol: Vol; var etat := "vole"; var pv := 34.0; var rayon := 1.6; var t := 0.0; var v := Vector3.ZERO; var phase := 0.0; var dc := 2.0; var ails: Array = []; var recul := Vector3.ZERO; var maison := Vector3.ZERO; var arme: Node3D; var _tirs := 0; var _dir := Vector3.ZERO; var elite := false; var _bat := 0.0
	func _init(n: NivUnivers, p: Vector3, e := false) -> void: N = n; maison = p; elite = e; phase = randf() * TAU; dc = randf_range(1.0, 3.2)
	func _ready() -> void:
		add_to_group("frappable"); add_to_group("cible"); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; h = Humain.new("garde", 1.9 if elite else 1.62); add_child(h); h.set_p("lisere", .7); h.joue("Idle_Loop", 0); vol = Vol.new(); vol.pose_net("plane"); h.sk.add_child(vol); if elite: pv = 80.0
		var b := h.attache("spine_03"); var o: Node3D = (load("res://assets/env/ailes_or.glb") as PackedScene).instantiate(); b.add_child(o); o.basis = h.sk.get_bone_global_rest(h.sk.find_bone("spine_03")).basis.inverse() * Basis(Vector3.UP, PI); var ma := CosFx.mat("or_vif", {"force": 1.1}); for mi: MeshInstance3D in Mats.maillages(o): mi.material_override = ma; mi.cast_shadow = 0; ails.append(mi)
		var hd := h.attache("hand_r"); arme = (load("res://assets/chars/lance.glb") as PackedScene).instantiate(); hd.add_child(arme); Mats.applique(arme, false); arme.position = Vector3(0, .08, .02); arme.rotation = Vector3(PI / 2, 0, 0)
	func centre() -> Vector3: return global_position + Vector3(0, 1.6, 0)
	func viser() -> Vector3: return centre()
	func _process(dt: float) -> void:
		t += dt; dc -= dt; var H: Fin = G.heros; if H == null or not is_instance_valid(H): return
		var w := H.centre() - centre(); var l := w.length(); var u := w / maxf(l, .01); _bat += dt * (7.0 + v.length() * .05); var bt := sin(_bat) * .42; for i in ails.size(): ails[i].rotation.y = (bt + .15) * (1.0 if i == 0 else -1.0)
		var but := v; var hv: float = clampf(H.velocity.length(), 0, 90)
		match etat:
			"vole":
				var D := 34.0 + 8 * sin(t * .7 + phase); var lat := u.cross(Vector3.UP).normalized() * (1.0 if fmod(phase, 2.0) < 1.0 else -1.0); but = u * clampf((l - D) * 1.6, -30, 75 + hv) + lat * 17 + Vector3(0, sin(t * 1.3 + phase) * 9, 0) + H.velocity * .75 * smoothstep(120, 40, l); vol.pose = "file" if l > 70 else "plane"
				if dc <= 0 and l < 95 and H.etat != "mort" and not N.calme:
					if N.jeton(): change("lame" if l < 48 and randf() < (.6 if elite else .4) else "tir")
					else: dc = .5
			"tir":
				vol.pose = "tire"; but = H.velocity * .7 + Vector3(0, 3, 0); h.set_p("lisere", 1.2 + sin(t * 30) * .3)
				if t > .55 and t - .55 > _tirs * .17: _tirs += 1; var o := centre() + u * 2; var cib := H.centre() + H.velocity * minf(l / 95.0, .6) * .8; N.traits.tire(o, ((cib - o).normalized() + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * .025).normalized() * 95.0, 5.0, 1.1); G.son("trait_or", o, -2, 1.3)
				if _tirs >= (5 if elite else 3): _fini(2.4)
			"lame":
				vol.pose = "porte"; h.set_p("lisere", 1.6)
				if t < .62:
					but = H.velocity * .8 - u * 6; _dir = u
					if t < dt * 2: Fx.etincelles(N, centre() + u, 12, Color(1, .85, .5), 6); G.son("lance_vent", centre(), 4, .8)
				elif t < 1.15:
					vol.pose = "poing"; but = _dir * 125; v = but
					if l < 4.2 * H.taille_v and _tirs == 0: _tirs = 1; H.recoit(13, centre(), "lourd", self)
				else: _fini(2.8)
			"touche": but = Vector3.ZERO; vol.pose = "freine"; if t > .55: change("vole")
			"mort":
				rotation.x += dt * 4; rotation.z += dt * 3; if t > 1.1: CosFx.eclair(N, centre(), 12, Color(1, .74, .36), .4, 1.2); CosFx.gerbe(N, centre(), Vector3.ZERO, Color(1, .72, .34), 24, 26, .5, .9); Fx.eclats(N, centre(), 12, "or", 14, .3); G.son("debris", centre(), 0, 1.2); queue_free(); return
		v = v.lerp(but, 1 - exp(-dt * (2.2 if etat != "mort" else .2))); recul = recul.lerp(Vector3.ZERO, 1 - exp(-dt * 2.4)); global_position += (v + recul) * dt; var hm := N.dans_monde(global_position, 3.0) as Monde; if hm: global_position = hm.centre() + (global_position - hm.centre()).normalized() * (hm.R + 3.1)
		if N.ombre_active and etat != "mort": var q: Vector3 = N.ombre_active.global_position - global_position; if q.length() < N.ombre_active.R * 5: recul += q.normalized() * 210 * dt
		if etat != "mort": var f := _dir if etat == "lame" else u; if Vector2(f.x, f.z).length() > .1: rotation.y = lerp_angle(rotation.y, atan2(-f.x, -f.z), 1 - exp(-dt * 6))
		vol.inertie = (h.sk.global_basis.orthonormalized().inverse() * (but - v) * -.010).limit_length(.8)
	func change(e: String) -> void: etat = e; t = 0.0; _tirs = 0
	func _fini(d: float) -> void: change("vole"); dc = d * randf_range(.7, 1.3); h.set_p("lisere", .7); N.jetons -= 1
	func frappe(d: float, de: Vector3, ty: String) -> bool:
		if etat == "mort": return false
		if Ultime.retient(self, d, ty): return true
		pv -= d; h.flash = 1.0; var u := (centre() - de).normalized(); G.son("impact_armure", centre(), 2); if ty != "rayon": Fx.impact(N, centre(), u, "or", 1.8)
		if etat in ["tir", "lame"]: N.jetons -= 1; h.set_p("lisere", .7)
		recul = u * {"leger": 14.0, "fort": 60.0, "rayon": 8.0}.get(ty, 80.0)
		if pv <= 0: change("mort"); recul = u * 95; vol.poids = .3; h.joue("Death01", .1, 1.0, true); remove_from_group("cible"); remove_from_group("frappable"); N.gain(6, centre(), 1); N.abattu("aile")
		elif etat == "mort": pass
		else: change("touche")
		return true
class Drakkar extends Node3D:
	# navire d'or : patrouille autour d'un monde et tire par bordées ; se casse en trois
	var N: NivUnivers; var etat := "vif"; var pv := 190.0; var rayon := 11.0; var t := 0.0; var c := Vector3.ZERO; var D := 200.0; var ang := 0.0; var inc := Basis(); var dc := 3.0; var parts: Array = []; var salve := -1; var _st := 0.0; var vit := 20.0; var genre := "drakkar"; var alerte := false
	func _init(n: NivUnivers, centre_: Vector3, d: float, a: float) -> void: N = n; c = centre_; D = d; ang = a; inc = Basis.from_euler(Vector3(randf_range(-.4, .4), 0, randf_range(-.4, .4)))
	func _ready() -> void: add_to_group("frappable"); add_to_group("cible"); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; var o: Node3D = (load("res://assets/env/drakkar.glb") as PackedScene).instantiate(); add_child(o); for mi: MeshInstance3D in Mats.maillages(o): mi.cast_shadow = 0; parts.append(mi); for k in mi.mesh.get_surface_count(): mi.set_surface_override_material(k, NivUnivers.matiere(mi.mesh.surface_get_material(k).resource_name, "or"))
	func centre() -> Vector3: return global_position + global_basis.y * 4
	func viser() -> Vector3: return centre()
	func _process(dt: float) -> void:
		t += dt; var H: Fin = G.heros; if H == null or not is_instance_valid(H): return
		if etat == "mort":
			for q in parts: q.n.position += q.v * dt; q.n.rotate(q.a, q.w * dt)
			if t > 1.6 and not parts.is_empty() and not parts[0].has("f"): parts[0].f = 1; for q in parts: CosFx.eclair(N, q.n.global_position, 40, Color(1, .74, .36), .5, 1.0); CosFx.gerbe(N, q.n.global_position, Vector3.ZERO, Color(1, .7, .32), 24, 40, 1.2, 1.2)
			if t > 7: queue_free()
			return
		ang += vit / D * dt; var p := c + inc * Vector3(cos(ang) * D, sin(ang * 2) * 14, sin(ang) * D); var tg := inc * Vector3(-sin(ang), .1 * cos(ang * 2), cos(ang)); var w := H.centre() - p; var l := w.length(); global_position = p + Vector3(0, sin(t * .7) * 2, 0); global_basis = Basis.looking_at(tg, (Vector3.UP + w.normalized() * .25).normalized())
		if l < 330 and not alerte: alerte = true; G.son("corne_drakkar", p, 8)
		if l > 420: alerte = false
		dc -= dt; if dc <= 0 and l < 240 and not N.calme and H.etat != "mort" and not N.cache(p, H.centre()): dc = 4.6; salve = 10; _st = 0; G.son("corne_drakkar", p, 2, 1.4)
		if salve > 0: _st -= dt; if _st <= 0: _st = .09; salve -= 1; var o := p + tg * (salve - 5) * 3.4 + global_basis.y * 5; var cib := H.centre() + H.velocity * clampf(l / 120.0, 0, 1.2) * .7; N.traits.tire(o, ((cib - o).normalized() + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * .04).normalized() * 120, 6.0, 1.9, 4.0); if salve % 3 == 0: G.son("trait_or", o, 6, .8)
	func frappe(d: float, de: Vector3, ty: String) -> bool:
		if etat == "mort": return false
		if Ultime.retient(self, d, ty): return true
		pv -= d; var p := centre(); var u := (p - de).normalized(); G.son("impact_armure", p, 5, .7); Fx.impact(N, p - u * 6, -u, "or", 3.0); if pv > 0: return true
		etat = "mort"; t = 0; remove_from_group("cible"); remove_from_group("frappable"); var L := []; for mi: MeshInstance3D in parts: L.append({"n": mi, "v": global_basis.inverse() * (u * randf_range(14, 40) + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 14), "a": Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized(), "w": randf_range(.5, 1.4)})
		parts = L; G.son("drakkar_brise", p, 10); G.tremble(.9, 120); CosFx.eclair(N, p, 90, Color(1, .74, .36), .8, 1.4); CosFx.choc(N, p, 60, .9, Color(1, .76, .4)); CosFx.gerbe(N, p, Vector3.ZERO, Color(1, .7, .32), 70, 70, 1.8, 1.6); Fx.eclats(N, p, 30, "or", 36, 1.5); Fx.fumee(N, p, 14, 14, Color(.2, .16, .12), 2.6, 16, 8, .02, .1, .5); N.gain(20, p, 5); N.abattu("drakkar"); return true
class Ruine extends Node3D:
	# morceau d'architecture à la dérive
	var N: NivUnivers; var etat := "vif"; var rayon := 5.0; var pv := 26.0; var nom := ""; var mat := "marbre"; var w := Vector3.ZERO; var haut := 4.0
	func _init(n: NivUnivers, m: String, p: Vector3, e: float) -> void: N = n; nom = m; position = p; scale = Vector3.ONE * e; rotation = Vector3(randf() * 6, randf() * 6, randf() * 6); w = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * .05; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	func _ready() -> void:
		add_to_group("frappable"); var o := Mats.pose(nom, self, Vector3.ZERO, 0, 1, false, false); var a := AABB(); for mi: MeshInstance3D in Mats.maillages(o): a = a.merge(mi.transform * mi.get_aabb()); mi.visibility_range_end = 620.0
		o.position = -a.get_center(); rayon = a.size.length() * .30 * scale.x
	func centre() -> Vector3: return global_position
	func _process(dt: float) -> void: rotate(w.normalized(), w.length() * dt)
	func frappe(d: float, de: Vector3, _t: String) -> bool:
		if etat == "mort": return false
		pv -= d; var p := global_position; var u := (p - de).normalized(); if pv > 0: Fx.eclats(N, p - u * rayon * .5, 10, mat, 14, .5, -u); G.son("impact_pierre", p, 4, .7); return true
		etat = "mort"; Fx.eclats(N, p, 34, mat, 26, rayon * .16, u); Fx.eclats(N, p, 12, mat, 12, rayon * .30, u); Fx.fumee(N, p, 16, rayon * 1.3, Color(.40, .36, .30), 2.2, rayon * 1.8, rayon * .5, .02, 0, .5); CosFx.disque(N, p, u, rayon * 3, .6, Color(1, .9, .72)); G.son("mur_explosion", p, 6, 1.1); G.tremble(.45, 40); N.gain(5, p, 1); queue_free(); return true
class Orbe extends Node3D:
	var v := 4.0; var t := 0.0; var vel := Vector3.ZERO
	func _ready() -> void: physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.5, 1.8); m.mesh = q; m.material_override = CosFx.mat("lueur"); m.cast_shadow = 0; add_child(m); vel = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 24
	func _process(dt: float) -> void:
		t += dt; var H: Fin = G.heros; if H == null or not is_instance_valid(H): return
		var d := H.centre() - global_position; if t < .4: vel = vel.lerp(Vector3.ZERO, 1 - exp(-dt * 3)); global_position += vel * dt; return
		var k := (t - .4); global_position += H.velocity * dt * clampf(k, 0, 1) + d.normalized() * minf(d.length(), (30 + 160 * k) * dt)
		if (H.centre() - global_position).length() < 1.6 * H.taille_v or t > 5: H.absorbe(v, global_position); queue_free()
