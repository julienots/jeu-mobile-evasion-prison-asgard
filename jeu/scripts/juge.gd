class_name Juge extends Node3D
# Les juges en fuite, à leur vraie taille. Jardinière, Orfèvre, Greffière, puis l'Aube.
signal vaincu
const D := {
	"jardiniere": {"corps": "juge2", "nom": "La Jardinière", "ech": 25.0, "pv": 2100.0, "c": Color(1, .74, .36), "att": [["eventail", "graines", "paume"], ["faisceau", "graines", "racines", "paume"], ["racines", "graines", "faisceau", "paume", "eventail"]]},
	"orfevre": {"corps": "juge3", "nom": "L'Orfèvre", "ech": 27.0, "pv": 3300.0, "c": Color(1, .62, .24), "att": [["paume", "chaines", "eventail"], ["chaines", "faisceau", "paume", "graines"], ["chaines", "paume", "croix", "faisceau", "graines"]]},
	"greffiere": {"corps": "juge4", "nom": "La Greffière", "ech": 27.0, "pv": 4700.0, "c": Color(1, .84, .52), "att": [["rature", "eventail", "faisceau"], ["rature", "croix", "paume", "eventail"], ["rature", "croix", "faisceau", "racines", "paume"]]},
	"aube": {"corps": "aube", "nom": "L'Aube", "ech": 7.4, "pv": 6200.0, "c": Color(1, .90, .72), "att": [["fente", "eventail", "fente"], ["fente", "rature", "echos", "eventail"], ["fente", "echos", "croix", "faisceau", "graines", "fente"]]}}
var N: NivUnivers; var qui := "jardiniere"; var h: Humain; var vol: Vol; var etat := "fige"; var t := 0.0; var pv := 1.0; var pvm := 1.0; var posture := 0.0; var posture_max := 260.0; var rayon := 9.0; var phase := 1; var E := 25.0; var v := Vector3.ZERO; var dc := 1.5; var att := ""; var _der := ""; var _n := 0; var _dir := Vector3.FORWARD; var _p := Vector3.ZERO; var massif := true; var genre := "juge"; var coul := Color.WHITE; var ail: Array = []; var _touche := false; var lum: OmniLight3D; var halo: MeshInstance3D; var ma_ail: ShaderMaterial; var echos: Array = []; var invinc := false
func _init(n: NivUnivers, q: String) -> void: N = n; qui = q; var d: Dictionary = D[q]; E = d.ech; pv = d.pv; pvm = pv; coul = d.c; posture_max = pvm * .13; rayon = E * .36 if q != "aube" else 3.4; massif = q != "aube"
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; h = Humain.new(D[qui].corps, E); add_child(h); h.set_p("lisere", .22); h.joue("Idle_Loop", 0); h.ap.speed_scale = .35; vol = Vol.new(); vol.pose_net("porte"); vol.agit = .5; h.sk.add_child(vol); lum = OmniLight3D.new(); lum.light_color = coul; lum.light_energy = 3.2; lum.omni_range = E * 4; lum.omni_attenuation = .35; lum.position = Vector3(E * .5, E * 2.4, -E * 1.5); add_child(lum); h.mi.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 7, 6))
	# le halo de sa charge, derrière la tête : un soleil fendu
	halo = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * (2.6 if qui != "aube" else 3.4); halo.mesh = q; halo.material_override = CosFx.mat("halo", {"couleur": coul, "force": .9, "fente": .30 if qui != "aube" else .9, "rayons": {"jardiniere": 22.0, "orfevre": 12.0, "greffiere": 40.0, "aube": 28.0}[qui]}); halo.cast_shadow = 0; var b := h.attache("spine_03"); b.add_child(halo); halo.basis = h.sk.get_bone_global_rest(h.sk.find_bone("spine_03")).basis.inverse() * Basis(Vector3.UP, PI); halo.position = halo.basis * Vector3(0, .42, .30)
	if qui == "aube":
		var o: Node3D = (load("res://assets/env/ailes_aube.glb") as PackedScene).instantiate(); b.add_child(o); o.basis = halo.basis; ma_ail = CosFx.mat("or_vif", {"couleur": Color(1, .93, .80), "force": 1.3})
		for mi: MeshInstance3D in Mats.maillages(o): mi.material_override = ma_ail; mi.cast_shadow = 0; ail.append(mi)
		var hd := h.attache("hand_r"); var g: Node3D = (load("res://assets/chars/glaive.glb") as PackedScene).instantiate(); hd.add_child(g); for mi: MeshInstance3D in Mats.maillages(g): mi.material_override = CosFx.mat("or_vif", {"couleur": Color(1, .93, .8), "force": 1.6})
		g.position = Vector3(0, .08, .02); g.rotation = Vector3(PI / 2, 0, 0); g.scale = Vector3.ONE * 1.5
func commence() -> void: add_to_group("cible"); add_to_group("frappable"); change("libre"); dc = 1.6; G.ui.boss = self; G.ui.boss_nom = D[qui].nom
func centre() -> Vector3: return h.os_monde("spine_03") if h else global_position
func viser() -> Vector3: return centre()
func tete() -> Vector3: return h.os_monde("Head")
func change(e: String) -> void: etat = e; t = 0.0; _n = 0; _touche = false
func _vers(d: Vector3, k: float, dt: float) -> void: if Vector2(d.x, d.z).length() > .05 * d.length(): rotation.y = lerp_angle(rotation.y, atan2(-d.x, -d.z), 1 - exp(-dt * k))
func _process(dt: float) -> void:
	t += dt; dc -= dt; var bt0 := sin(t * (5.0 if etat != "fige" else 1.6)) * (.30 if etat != "fige" else .10); for i in ail.size(): ail[i].rotation.y = (bt0 + .12) * (1.0 if i == 0 else -1.0)
	if etat == "fige": return
	var H: Fin = G.heros; if H == null or not is_instance_valid(H): return
	var w := H.centre() - centre(); var l := w.length(); var u := w / maxf(l, .01); var D0 := (E * 3.4 if massif else 34.0); var but := Vector3.ZERO
	if etat not in ["brise", "mort"]: posture = maxf(0, posture - dt * posture_max * .035)
	match etat:
		"libre":
			vol.pose = "porte" if massif else ("file" if l > 80 else "plane"); vol.vite = 3.5; var lat := u.cross(Vector3.UP).normalized() * sin(t * .4 + phase); but = u * clampf(l - D0, -30, 90 if massif else 160) + lat * (14 if massif else 40) + Vector3(0, sin(t * .9) * 4, 0); _vers(u, 3.0, dt); if H.etat == "mort": but = Vector3.ZERO; dc = 1.0
			if dc <= 0 and l < 420: _attaque()
		"attaque": but = _joue(w, l, u, dt)
		"brise":
			vol.pose = "freine"; posture = maxf(0, posture_max * (1 - t / 4.4)); h.set_p("lisere", .2 + .3 * absf(sin(t * 9))); if t > 4.4: posture = 0; h.set_p("lisere", .22); change("libre"); dc = .5
		"phase":
			vol.pose = "ouvre"; h.set_p("lisere", 1.6 + sin(t * 30) * .4); if t > 2.0: invinc = false; h.set_p("lisere", .22); change("libre"); dc = .4
		"mort": but = Vector3(0, -3, 0)
	v = v.lerp(but, 1 - exp(-dt * (2.0 if massif else 4.5))); if etat == "attaque" and att in ["paume", "fente"] and but.length() > 90: v = but
	global_position += v * dt; var m := N.dans_monde(global_position, E * .8) as Monde; if m: global_position = m.centre() + (global_position - m.centre()).normalized() * (m.R + E * .82)
	if global_position.length() > N.limite: global_position = global_position.normalized() * N.limite
	vol.inertie = (h.sk.global_basis.orthonormalized().inverse() * v * -.006).limit_length(.6)
	# le toucher du corps repousse
	if massif and l < rayon + 1.0 and H.etat not in ["esquive", "fige"]: H.recul = u * 30
func _attaque() -> void:
	var L: Array = (D[qui].att[phase - 1] as Array).duplicate(); if L.size() > 1: L.erase(_der)
	att = L.pick_random(); _der = att; change("attaque"); h.set_p("lisere", 1.5); G.son("lance_vent", null, 0, .5)
func _fini(d := 1.4) -> void: change("libre"); dc = d * [.85, .65, .48][phase - 1]; h.set_p("lisere", .22)
func ligne(a: Vector3, b: Vector3, prep: float, r: float, deg := 14.0, dur := .45) -> Ennemis.Ligne: var x := Ennemis.Ligne.new(); x.N = N; x.a = a; x.b = b; x.prep = prep; x.r = r; x.deg = deg; x.dur = dur; N.add_child(x); return x
func _joue(w: Vector3, l: float, u: Vector3, dt: float) -> Vector3:
	var H: Fin = G.heros; var K := [1.0, .86, .74][phase - 1] as float
	match att:
		"eventail":
			vol.pose = "tire"; _vers(u, 4, dt); var o := h.os_monde("hand_l") + u * E * .15; if t > .8 * K and _n < 3 + phase and t > .8 * K + _n * .42 * K:
				_n += 1; G.son("trait_or", o, 10, .55); CosFx.eclair(N, o, E * .8, coul, .2, 1.2); var cib := H.centre() + H.velocity * clampf(l / 130.0, 0, 1.4) * .75; var d0 := (cib - o).normalized(); var x := d0.cross(Vector3.UP).normalized(); var y := x.cross(d0); var n := 9 + phase * 2
				for i in n: var a := (i - (n - 1) * .5) * .062; N.traits.tire(o, (d0 + (x if _n % 2 else y) * a).normalized() * 130, 7.0, 2.6 if massif else 1.8, 4.5)
			if t > .8 * K + (3 + phase) * .42 * K + .3: _fini(1.1)
			return -u * 4
		"graines":
			vol.pose = "ouvre"; _vers(u, 3, dt); if t > .6 and _n < 4 + phase * 2 and t > .6 + _n * .12: _n += 1; var g := Ennemis.Graine.new(); g.N = N; g.coul = coul; g.vm = 46 + phase * 8; var a := _n * 2.4; g.v = (global_basis * Vector3(cos(a), sin(a), -.3)) * 60; N.add_child(g); g.global_position = centre() + g.v * .15; G.son("lancer", g.global_position, 4, .8)
			if t > 1.7: _fini(1.8)
		"faisceau":
			vol.pose = "rayon"; if _n == 0: _n = 1; _dir = u.rotated(Vector3.UP, .28); var s := ligne(Vector3.ZERO, Vector3.ZERO, 1.1 * K, E * .10 + 1.0, 18, 2.3); s.coupe = false; s.suivi = func(_x: float) -> Array: return [] if etat != "attaque" or att != "faisceau" else [(h.os_monde("hand_l") + h.os_monde("hand_r")) * .5, centre() + _dir * 520]; G.son("rayon_debut", null, -2, .7)
			var c := centre(); _dir = _dir.slerp((H.centre() - c).normalized(), 1 - exp(-dt * (1.05 + phase * .22))).normalized(); _vers(_dir, 6, dt); if t > 1.1 * K + 2.4: _fini(1.5)
		"paume":
			# il se jette de tout son poids, puis l'onde s'ouvre
			if t < .95 * K: vol.pose = "serre"; _vers(u, 5, dt); _dir = u; _p = H.centre(); h.sc.rotation.z = sin(t * 34) * .012 * t; return -u * 22
			vol.pose = "poing"; var d := (_p - centre()); if _n == 0: _n = 1; G.son("bang", null, 0, .6); G.tremble(.4, 40)
			if _n == 1:
				if l < rayon + 6 and not _touche: _touche = true; H.recoit(24, centre(), "lourd", self)
				if d.dot(_dir) < E * .5 or t > 2.6: _n = 2; _p = centre() + _dir * E * .5; t = 10; CosFx.choc(N, _p, E * 3.4, 1.0, coul, 0, 1.4, 2.0); CosFx.disque(N, _p, _dir, E * 4, 1.0, coul, 2.0); G.son("onde_choc", null, 4, .7); G.tremble(1.0, 120); _touche = false
				return _dir * 230
			var R := E * 3.4 * (1.0 - pow(2.0, -10.0 * (t - 10.0))); var dh := H.centre().distance_to(_p); if t < 10.5 and not _touche and absf(dh - R) < 9: _touche = true; H.recoit(15, _p, "lourd", self)
			if t > 10.9: _fini(1.6)
			return -v * .2
		"racines", "chaines", "croix", "rature":
			vol.pose = "trou" if att in ["racines", "chaines"] else "tire"; _vers(u, 3, dt); var nb: int = {"racines": 7, "chaines": 6, "croix": 4, "rature": 9}[att] + phase; var pas: float = {"racines": .20, "chaines": .16, "croix": .5, "rature": .10}[att]
			if t > .45 and _n < nb and t > .45 + _n * pas * K:
				_n += 1; var c := H.centre() + H.velocity * .8; G.son("trait_or", c, -2, 1.8)
				match att:
					"racines": var d := Vector3(randf_range(-1, 1), randf_range(-.4, .4), randf_range(-1, 1)).normalized(); var q := c + Vector3(randf_range(-12, 12), randf_range(-8, 8), randf_range(-12, 12)); ligne(q - d * 140, q + d * 140, 1.0 * K, 3.4, 13)
					"chaines": var a := _n * TAU / nb; var x := u.cross(Vector3.UP).normalized(); var y := x.cross(u); var q := c + (x * cos(a) + y * sin(a)) * 11; ligne(centre() - u * 5, q + (q - centre()).normalized() * 160, 1.15 * K, 2.6, 13)
					"croix": var x := u.cross(Vector3.UP).normalized(); var y := x.cross(u); var a := _n * .7; for s in [0.0, PI / 2]: var d := x * cos(a + s) + y * sin(a + s); ligne(c - d * 170, c + d * 170, .95 * K, 3.6, 15)
					"rature":
						var x := u.cross(Vector3.UP).normalized(); var y := x.cross(u); var a := .5 * float(phase); var d := x * cos(a) + y * sin(a); var e := y * cos(a) - x * sin(a); if _n == 1: _p = c
						var q := _p + e * ((_n - nb * .5) * 11.0); ligne(q - d * 190, q + d * 190, .9 * K, 4.4, 13, .35)
			if t > .45 + nb * pas * K + 1.3: _fini(1.2)
		"echos":
			vol.pose = "ouvre"; _vers(u, 4, dt); if _n == 0 and t > .5:
				_n = 1; G.son("faille", null, 0, 1.4); for i in 3: var a := (i + .5) * TAU / 3; var x := u.cross(Vector3.UP).normalized(); var y := x.cross(u); var p := H.centre() + (x * cos(a) + y * sin(a)) * 46; var e := Echo.new(); e.N = N; e.J = self; e.dl = 1.0 + i * .38 * K; N.add_child(e); e.global_position = p; CosFx.choc(N, p, 14, .5, Color(1, .93, .8))
			if t > 2.9: _fini(1.0)
			return -u * 18
		"fente":
			var pr := .62 * K; if t < pr: vol.pose = "porte"; _vers(u, 12, dt); _dir = (H.centre() + H.velocity * .16 - centre()).normalized(); if _n == 0: _n = 1; ligne(centre(), centre() + _dir * 120, pr, .4, 0, .02); CosFx.eclair(N, h.os_monde("hand_r"), 10, coul, .4, 1.5)
			if t < pr: return H.velocity * .8 - u * 10
			if t < pr + .34: vol.pose = "poing"; if not _touche and l < 5.2 + H.taille_v * 1.6: _touche = true; H.recoit(20, centre(), "lourd", self)
			if t < pr + .34: return _dir * 270
			if _touche or fmod(float(phase), 4.0) == 1.0 or _n > phase: _fini(.7)
			else: t = .15; _n += 1; _touche = false
	return Vector3.ZERO
func frappe(d: float, de: Vector3, ty: String) -> bool:
	if etat in ["mort", "fige"] or invinc: return etat != "mort"
	if Ultime.retient(self, d, ty): return true
	var c := centre(); var u := (c - de).normalized(); var p := c - u * rayon * .8; if etat == "brise": d *= 1.9
	pv -= d; h.flash = .7; if ty != "rayon": Fx.impact(N, p, -u, "or", 3.4); Fx.eclats(N, p, 12, "marbre", 26, .9, -u); G.son("impact_armure", p, 8, .6)
	if etat != "brise": posture += d * (1.0 if ty != "lourd" else 1.5)
	if pv <= 0: change("mort"); remove_from_group("cible"); remove_from_group("frappable"); G.ui.boss = null; vaincu.emit(); return true
	var ph := 3 if pv < pvm * .34 else (2 if pv < pvm * .67 else 1)
	if ph > phase: phase = ph; invinc = true; posture = 0; change("phase"); CosFx.choc(N, c, E * 4, 1.0, coul, 0, 1.6, 2.0); G.son("onde_choc", null, 3, .6); G.tremble(.9, 90); N.phase_juge(self); H_repousse(); return true
	if posture >= posture_max: posture = posture_max; change("brise"); G.arret(.12); G.son("ancre_brise", null, 2, .8); CosFx.disque(N, c, u, E * 3, .8, Color(1, .95, .85), 2.0); G.tremble(1.0, 120); G.ui.astuce_("Brisé. Vide-toi sur lui.", 2.2)
	return true
func H_repousse() -> void: var H: Fin = G.heros; H.recul = (H.centre() - centre()).normalized() * 90
class Echo extends Node3D:
	# l'Aube d'un autre ciel : même fente, une seule fois
	var N: NivUnivers; var J: Juge; var dl := 1.0; var t := 0.0; var h: Humain; var vol: Vol; var m: ShaderMaterial; var d := Vector3.ZERO; var tou := false
	func _ready() -> void: physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; h = Humain.new("aube", J.E); add_child(h); m = CosFx.mat("or_vif", {"couleur": Color(1, .92, .78), "force": .8, "dissol": .5}); h.mi.material_override = m; vol = Vol.new(); vol.pose_net("porte"); h.sk.add_child(vol)
	func _process(dt: float) -> void:
		t += dt; var H: Fin = G.heros; var c := global_position + Vector3(0, J.E, 0); if t < dl: d = (H.centre() - c).normalized(); global_position += H.velocity * dt * .8; rotation.y = atan2(-d.x, -d.z)
		elif t < dl + .4: vol.pose = "poing"; global_position += d * 250 * dt; if not tou and c.distance_to(H.centre()) < 5.4 + H.taille_v: tou = true; H.recoit(13, c, "lourd", null)
		if t > dl + .3: m.set_shader_parameter("dissol", clampf(.5 + (t - dl - .3) * 1.2, 0, 1))
		if t > dl + .75: queue_free()
