class_name NivVille extends Niveau
# Le Dernier Foyer : la ville ouverte
var v: Ville; var D_: Dernier; var P: Dictionary; var heure := 0.0; var _cyc := .30; var nuages: ShaderMaterial; var neige: CPUParticles3D; var etoile := 1.0
var foule: Foule; var his: Histoire; var cote: Adieux; var urg: Urgences; var film: Film3; var T3: Dictionary; var ctxs := []; var _ctx := {}; var _etat := "libre"; var but := {}; var _an := 0.0; var combat := 0.0; var feux := []; var pret := false; var suivi := -1.0; var figurants := []; var nuit_forcee := -1.0; var _lamp: Array[OmniLight3D] = []; var _lp: PackedVector3Array = []; var _amb := ""; var titre_q := ""
func _ready() -> void:
	sauve_pos = true; y_mort = -48; c_poussiere = Color(.74, .76, .78); jetons_max = 2; T3 = JSON.parse_string(FileAccess.get_file_as_string("res://assets/textes3.json"))
	monde(Color(.44, .52, .62), 1.2, Color(.36, .40, .46), .0032, Vector3(-.6, .34, -.5), Color(1, .84, .62), 1.7)
	v = Ville.new(); v.niveau = self; for e in v.L.p: if e[0] == "v_lampe": _lp.append(Vector3(e[1], e[2], e[3]) + Basis(Vector3.UP, e[4]) * (Vector3(1.5, 3.35, 0) * float(e[5])))
	air = Air.new(self, v.L.o); add_child(v); P = v.P; v.qualite(int(G.rg.qualite)); _mer(); _neige(); foule = Foule.new(v); foule.niveau = self; add_child(foule); add_child(air); _miroir()
	for i in 5: _lamp.append(omni(Vector3(0, -300, 0), Color(1, .70, .38), 2.4, 11))
	await get_tree().physics_frame; await get_tree().physics_frame
	var m := int(G.sv.m3); var p := Vector3(0, v.h(0, 24) + .1, 24); if not G.sv.pos.is_empty(): p = Mats.v(G.sv.pos) + Vector3(0, .4, 0); p.y = maxf(p.y, v.h(p.x, p.z) + .1)
	fais_heros(p, 0.0); v.tout(p); etoile = 1.0 if m < 5 else 0.0; _cyc = .30 if m < 5 else .75
	for i in 5: _foyer(i, i in ints(G.sv.foy))
	_navires(); D_.pierre(pierre_()); film = Film3.new(); film.N = self; add_child(film); his = Histoire.new(); his.N = self; cote = Adieux.new(); cote.N = self; urg = Urgences.new(); urg.N = self; add_child(his); add_child(cote); add_child(urg)
	G.ui.ctx_appui.connect(func() -> void: if not _ctx.is_empty() and G.ui.ctx != "" and G.ui.mode == "jeu": var c := _ctx; _ctx = {}; G.ui.ctx = ""; (c.f as Callable).call())
	_ciel(0.0); pret = true
func pret_() -> void:
	while not pret and vivant and is_inside_tree(): await get_tree().process_frame
func commence() -> void: G.ui.montre = true; G.ui.mode = "jeu"; G.ui.bandes = 0; _musique(); his.lance()
func ints(a: Array) -> Array: return a.map(func(x: Variant) -> int: return int(x))
func texte(k: String) -> String: return T3[k][1] if T3.has(k) else ""
func dit(k: String, mini := 1.8) -> float: return G.voix(k, texte(k), mini)
func pierre_() -> float: return [0.0, .16, .30, .46, .62, .80, .92][mini(G.sv.foy.size() + int(int(G.sv.m3) >= 6), 6)]
func seuls() -> bool: return _etat == "libre"
# ------------------------------------------------ foyers
func _foyer(i: int, on: bool) -> void:
	var f: Dictionary = v.foyers[i]; v.chaleur(i, 1.0 if on else 0.0); if feux.size() <= i: feux.append(null)
	if on and feux[i] == null: feux[i] = feu(f.p + Vector3(0, 3.1, 0), 3.2)
func feu(p: Vector3, t: float, lum := true) -> Node3D:
	# flamme pleine : nappes de lueur, braises, lumière qui respire
	var n := Node3D.new(); add_child(n); n.position = p; var q := CPUParticles3D.new(); q.amount = int(26 * [.6, 1.0, 1.0][int(G.rg.qualite)]); q.lifetime = 1.1; q.preprocess = 1.1; var m := QuadMesh.new(); m.size = Vector2.ONE * t * .9; m.material = Fx.mat_part(2.4); q.mesh = m; q.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; q.emission_sphere_radius = t * .42; q.direction = Vector3.UP; q.spread = 12; q.gravity = Vector3(0, t * 1.1, 0); q.initial_velocity_min = t * .5; q.initial_velocity_max = t * 1.1; q.angle_max = 360; var cu := Curve.new(); cu.add_point(Vector2(0, .5)); cu.add_point(Vector2(.25, 1)); cu.add_point(Vector2(1, .1)); q.scale_amount_curve = cu; var g := Gradient.new(); g.set_color(0, Color(1, .82, .45, 0)); g.set_color(1, Color(.5, .08, .02, 0)); g.add_point(.12, Color(1, .78, .40, .85)); g.add_point(.5, Color(1, .40, .10, .6)); q.color_ramp = g; n.add_child(q)
	var b := CPUParticles3D.new(); b.amount = 16; b.lifetime = 2.6; b.preprocess = 2.6; var mb := QuadMesh.new(); mb.size = Vector2.ONE * .10; var sb := StandardMaterial3D.new(); sb.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sb.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; sb.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; sb.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sb.albedo_texture = rond(); sb.albedo_color = Color(2.2, 1.1, .4); mb.material = sb; b.mesh = mb; b.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; b.emission_sphere_radius = t * .5; b.gravity = Vector3(.5, 1.6, 0); b.initial_velocity_min = .5; b.initial_velocity_max = t; b.spread = 40; b.direction = Vector3.UP; n.add_child(b)
	var l := lueur(Vector3.ZERO, t * 1.2); l.queue_free(); if lum: var o := omni(Vector3(0, t * .6, 0), Color(1, .62, .28), 5.0, t * 9.0, n); n.set_meta("l", o)
	return n
func _bouche(a: Vector3, b: Vector3) -> bool: return not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1)).is_empty()
var _net := 0.0
func _place_nette(c: Vector3, u: Vector3) -> Vector3:
	# autour de la vasque, l'endroit le plus proche de lui où aucun montant ne gêne ni le profil ni le visage
	var mu := u; var ms := 1e9; for k in [0, 1, -1, 2, -2, 3, -3, 4, -4, 6, -6, 8, -8, 10, -10]:
		var w := u.rotated(Vector3.UP, k * .2); var q := c + w * 5.6; q.y = sol(q + Vector3(0, 3, 0), 6).y; if q.y > c.y + 1.7 or not libre_en(q + Vector3(0, 1.4, 0), .6): continue
		_angle(q + Vector3(0, 2.1, 0), w, 9.0, .12, c + w * 3.5 + Vector3(0, 3.5, 0)); var n: float = _net; var te := q + Vector3(0, 2.6, 0); _angle(te, w, 2.9, -.55, te); n += _net + absf(k) * .2
		if n < ms: ms = n; mu = w
	return mu
func _angle(t: Vector3, u: Vector3, d: float, vers: float, mi: Vector3) -> Vector3:
	# de côté, en évitant les montants : l'angle le plus proche de celui voulu d'où rien ne cache le personnage
	var co := u.cross(Vector3.UP); var mw := co; var ms := 1e9; for sg in [1.0, -1.0]: for x in 9:
		var de := (x - 4) * .16; var w: Vector3 = (co * sg + u * (vers + de)).normalized(); var n := absf(de) + (0.0 if sg > 0 else .05); var o := mi + w * d
		for y in [-1.0, 0.0, .5]: for z in [-.5, 0.0, .5]: if _bouche(o, t + Vector3(0, y, 0) + w.cross(Vector3.UP) * z): n += 1.0
		if _bouche(o, o + Vector3(0, .6, 0)) or not libre_en(o, .4): n += 4.0
		if n < ms: ms = n; mw = w
	_net = ms; return mw
func _belle_vue(c: Vector3, u: Vector3) -> Vector3:
	# la direction où rien ne passe entre la caméra qui recule et le foyer
	var mw := u; var ms := -1e9; for k in 24:
		var w := u.rotated(Vector3.UP, TAU * k / 24.0); var n := -absf(angle_difference(0.0, TAU * k / 24.0)) * .3
		for e in 9:
			var z := e / 8.0; var q := c + w * lerpf(24, 70, z) + Vector3(0, lerpf(13, 52, z), 0); if not libre_en(q, 4.5): n -= 3.0
			for x in [-6.0, 0.0, 6.0]: if _bouche(q, c + w * 9.0 + w.cross(Vector3.UP) * x + Vector3(0, 9, 0)): n -= 1.0
		if n > ms: ms = n; mw = w
	return mw
func allume(i: int, long := true) -> void:
	# il donne sa chaleur ; la ville revient, la pierre aussi
	var f: Dictionary = v.foyers[i]; var c: Vector3 = f.p; _etat = "scene"; var u: Vector3 = D_.global_position - c; u.y = 0; u = u.normalized() if u.length() > .5 else Vector3.BACK; u = _place_nette(c, u); var pied := c + u * 5.6; pied.y = sol(pied + Vector3(0, 3, 0), 6).y
	scene_on(); if long: await G.ui.fondu(1, .25); D_.global_position = pied; D_.rotation.y = atan2(u.x, u.z); D_.cap = D_.rotation.y; D_.reset_physics_interpolation(); G.ui.fondu(0, .4)
	D_.fige("Spell_Simple_Enter", .2); G.musique("", 1.0); G.son("lueur_absorption", null, 2, .7); var mi := c + u * 3.5 + Vector3(0, 3.5, 0); var ti := pied + Vector3(0, 2.1, 0); var k1 := _angle(ti, u, 9.0, .12, mi); var cote_ := u.cross(Vector3.UP) * signf(k1.dot(u.cross(Vector3.UP)))
	# de profil : lui à gauche, la vasque éteinte à droite, et la flamme entre les deux
	D_.h.anneau.visible = false; var lx := [omni(pied + k1 * 3.0 + u * .8 + Vector3(0, 3.2, 0), Color(.72, .84, 1), 6.0, 8.0), omni(c + u * 3.2 + cote_ * 1.6 + Vector3(0, 4.6, 0), Color(1, .62, .28), .0, 12.0)]
	film.plan(mi + k1 * 9.0 + Vector3(0, .9, 0), mi + Vector3(0, -.2, 0), 47, mi + k1 * 8.0 + Vector3(0, 1.6, 0), mi + Vector3(0, .2, 0), 47, 4.6); create_tween().tween_method(D_.h.set_lueur, 1.0, 4.5, 2.0); await attend(2.2); if not vivant: return
	D_.h.joue("Spell_Simple_Shoot", .1, .6); G.son("foyer_allume" if G.a_son("foyer_allume") else "soleil_eteint", null, 3); G.tremble(.9, 220); if feux[i] == null: feux[i] = feu(c + Vector3(0, 3.1, 0), 3.2)
	feux[i].scale = Vector3.ONE * .1; create_tween().tween_property(feux[i], "scale", Vector3.ONE, 1.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); CosFx.eclair(self, c + Vector3(0, 5, 0), 20, Color(1, .75, .42), .7, 1.2); Fx.onde(self, c, 26, Color(1, .74, .4), 1.4); create_tween().tween_method(D_.h.set_lueur, 4.5, 1.0, 2.4)
	# l'onde de chaleur court dans les rues, vue d'en haut
	create_tween().tween_property(lx[1], "light_energy", 5.0, .5); var R := v.rayon(i); create_tween().tween_method(func(r: float) -> void: v.chaleur(i, 1.0, r), 8.0, R, 8.4).set_trans(Tween.TRANS_SINE); await attend(2.4); if not vivant: return
	var w := _belle_vue(c, u); film.plan(c + w * 24 + Vector3(0, 13, 0), c + Vector3(0, 6, 0), 54, c + w * 70 + Vector3(0, 52, 0), c - w * 26, 60, 6.0); G.son("foule_joie", null, -4); await attend(5.6); if not vivant: return
	if not i in ints(G.sv.foy): G.sv.foy.append(i); G.sv.pv_max = float(G.sv.pv_max) + 15; G.sv.force = float(G.sv.force) + .08; regard(8); braises(4)
	# la pierre revient sur lui : visage et épaule, éclairés par le feu qu'il vient de rendre
	D_.h.joue("Idle_Loop", .3, .5); await get_tree().process_frame; var m := D_.h.os_monde("Head") + Vector3(0, -.22, 0); lx[0].position = m + cote_ * 1.8 + u * 1.4 + Vector3(0, .8, 0); var k3 := _angle(m, u, 2.9, -.55, m); film.plan(m + k3 * 2.9 + Vector3(0, .1, 0), m, 40, m + k3 * 2.3 + Vector3(0, .15, 0), m, 34, 3.6); G.son("roche_craque", null, 1, .7); D_.pierre(pierre_(), 2.6); Fx.eclats(self, m, 5, "falaise", 1.5, .05); await attend(1.4); G.son("roche_craque", null, -2, .55); await attend(1.8); if not vivant: return
	D_.h.anneau.visible = true
	for q in lx: q.queue_free()
	D_.pv = float(G.sv.pv_max); G.ui.lieu(f.nom + " brûle de nouveau"); scene_off(); _etat = "libre"; G.sauve(); G.son("sauvegarde", null, -5); _musique()
func eteint_feux(on: bool) -> void:
	for f in feux: if f != null and is_instance_valid(f): f.visible = not on
var _aube: Node3D; var aube_f := 1.0; var _aq: ShaderMaterial
func aube(on: bool) -> void:
	# l'Aube brûle au-dessus de la ville, à la place de l'étoile
	if _aube == null:
		_aube = Node3D.new(); add_child(_aube); _aube.position = Vector3(-60, 300, -190); var m := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = 1; sp.height = 2; sp.radial_segments = 32; sp.rings = 16; m.mesh = sp; var em: ShaderMaterial = CosFx.mat("etoile").duplicate(); em.set_shader_parameter("blanc", .92); em.set_shader_parameter("force", 1.5); m.material_override = em; m.cast_shadow = 0; m.scale = Vector3.ONE * 13.4; _aube.add_child(m); var c := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * 95; c.mesh = q; c.material_override = CosFx.mat("couronne"); c.cast_shadow = 0; _aube.add_child(c)
	_aube.visible = on
func etoile_neuve(p: Vector3) -> Node3D:
	var n := Node3D.new(); add_child(n); n.position = p; var c := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * 34; c.mesh = q; c.material_override = CosFx.mat("couronne"); c.cast_shadow = 0; n.add_child(c); n.scale = Vector3.ONE * .001; return n
func lanterne_feu(p: Vector3) -> Node3D:
	var n := Ville.module("v_lanterne", self, p, randf() * TAU, 1.0, false); var h := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * 1.5; h.mesh = q; h.material_override = _halo(); h.cast_shadow = 0; h.position.y = .22; n.add_child(h); return n
static var _hm: StandardMaterial3D
static func _halo() -> StandardMaterial3D:
	if _hm == null: _hm = StandardMaterial3D.new(); _hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _hm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; _hm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; _hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _hm.albedo_texture = Niveau.rond(); _hm.albedo_color = Color(1.0, .56, .22, .55)
	return _hm
func libre_pres(p: Vector3, r: float) -> Vector3:
	# le premier endroit dégagé autour de p, au sol
	var sp := get_world_3d().direct_space_state; var q := PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = r; q.shape = s; q.collision_mask = 1
	for k in 160:
		var a := k * 2.4; var d := .55 * sqrt(float(k)) * maxf(r, 1.0); var c := Vector3(p.x + cos(a) * d, 0, p.z + sin(a) * d); c.y = v.h(c.x, c.z); if c.y < -30: continue
		q.transform = Transform3D(Basis(), c + Vector3(0, r + .55, 0)); if sp.intersect_shape(q, 1).is_empty() and dehors(c): return c
	return sol(p + Vector3(0, 4, 0), 10)
# ------------------------------------------------ mise en scène
func scene_on() -> void: _etat = "scene"; D_.fige("Idle_Loop"); D_.actif = false; G.ui.ctx = ""; G.ui.montre = false; G.ui.bandes = 1; G.ui.lache_tout(); for g in gardes: if is_instance_valid(g): g.set_physics_process(false)
func scene_off(yaw := INF) -> void:
	G.ui.montre = true; G.ui.mode = "jeu"; G.ui.bandes = 0; film._p = {}; cam.place(D_.rotation.y if yaw == INF else yaw); cam.rends(.9); D_.libere(); _etat = "libre"; for g in gardes: if is_instance_valid(g): g.set_physics_process(true)
func regard(n: float) -> void: G.sv.regard = clampf(float(G.sv.regard) + n, 0, 100)
func braises(n: int, p: Variant = null) -> void: G.sv.braises = int(G.sv.braises) + n; G.son("braise_prise" if G.a_son("braise_prise") else "ui_valide", null, -4); if p is Vector3: Fx.etincelles(self, p, 18, Color(1, .7, .35), 5)
func marque(p: Vector3, nom: String, texte_: String) -> void: but = {"p": p, "n": nom}; if texte_ != "": G.ui.objectif_(texte_); titre_q = texte_
func sans_marque() -> void: but = {}
func sans_marque_tmp() -> void: pass
func ctx(p: Vector3, r: float, nom: String, icone: String, f: Callable) -> Dictionary: var c := {"p": p, "r": r, "nom": nom, "ic": icone, "f": f}; ctxs.append(c); return c
func autour(c: Vector3, r: float, a: float) -> Vector3:
	# un point debout à la même hauteur que c : jamais sous un quai, jamais dans le vide
	for k in 26:
		var b := a + k * .7; var d := r * (1.0 - k * .03); var q := sol(Vector3(c.x + cos(b) * d, c.y + 3.5, c.z + sin(b) * d), 7); if absf(q.y - c.y) < 2.6 and libre_en(q) and dehors(q): return q
	return c
func dehors(p: Vector3) -> bool:
	# rien au-dessus et pas de murs tout autour : on n'est pas dans une maison ni dans une tour creuse
	var sp := get_world_3d().direct_space_state; if not sp.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, .8, 0), p + Vector3(0, 95, 0), 1)).is_empty(): return false
	var n := 0
	for i in 8: var a := i * TAU / 8; if not sp.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.6, 0), p + Vector3(cos(a) * 7, 1.6, sin(a) * 7), 1)).is_empty(): n += 1
	return n < 7
func libre_en(p: Vector3, r := .55) -> bool: var q := PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = r; q.shape = s; q.collision_mask = 1; q.transform = Transform3D(Basis(), p + Vector3(0, r + .5, 0)); return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()
func ombres(p: Vector3, L: Array, r := 9.0) -> Array:
	var o := []
	for i in L.size(): var q := autour(p, r, i * TAU / L.size() + randf() * .8); var g := Givre.nait(L[i], q + Vector3(0, .1, 0), atan2(q.x - D_.global_position.x, q.z - D_.global_position.z), self); g.eveille = true; g.change("approche"); g.set_physics_process(_etat != "scene"); o.append(g)
	G.son("givre_cri", p, 2); return o
func gardes_or(p: Vector3, L: Array, r := 5.0) -> Array:
	var o := []
	for i in L.size(): o.append(garde(L[i], autour(p, r, i * TAU / L.size() + randf() * .5) + Vector3(0, .1, 0), randf() * TAU))
	return o
func _perdus(hp: Vector3) -> void:
	# un ennemi tombé dans un trou revient au combat
	for g in gardes:
		if not is_instance_valid(g) or g.etat == "mort" or not g.eveille: continue
		var dy: float = g.global_position.y - hp.y; var bas: bool = g.global_position.y < v.h(g.global_position.x, g.global_position.z) - 3 or (dy < -5.5 and D_.is_on_floor()); var k: float = g.get_meta("perdu", 0.0) + .2 if bas else 0.0; g.set_meta("perdu", k)
		if k > 5.0: g.set_meta("perdu", 0.0); g.global_position = autour(hp, 7.0, randf() * TAU) + Vector3(0, .1, 0); g.velocity = Vector3.ZERO; g.reset_physics_interpolation()
static func vifs(L: Array) -> int:
	var n := 0; for g in L: if is_instance_valid(g) and g.etat != "mort": n += 1
	return n
func _navires() -> void:
	for i in P.navires.size(): var q: Array = P.navires[i]; var d := Mats.pose("drakkar", self, Vector3(q[0], q[1], q[2]), q[3] + PI * .5, 1.0, false); d.set_meta("y", q[1]); figurants.append(d)
func _musique() -> void:
	if _etat == "scene": return
	var n: int = G.sv.foy.size(); G.musique("mus_ville_nuit" if heure > .6 else ("mus_ville_chaude" if n >= 3 else "mus_ville"), 4.0)
	var a := "amb_dehors" if Vector2(D_.global_position.x, D_.global_position.z).length() > 445 else ("amb_port" if D_.global_position.x > 290 and absf(D_.global_position.z) < 170 else ("amb_ville_vive" if v.chaud(D_.global_position) > .5 else "amb_ville_froide")); if a != _amb: _amb = a; G.ambiance(a if G.a_son(a) else "amb_vent_ile", -9)
# ------------------------------------------------ boucle
func _physics_process(_dt: float) -> void:
	if not pret or D_ == null or not vivant: return
	_an -= _dt; if _an > 0: return
	_an = .2; var hp := D_.global_position; var c := false; foule.danger = []; for g in gardes: if is_instance_valid(g) and g.eveille and g.etat != "mort": foule.danger.append(g); if g.global_position.distance_to(hp) < 34: c = true
	combat = 5.0 if c else combat - .2; if _etat == "libre" and not his.boss: if combat > 4.9 and G.mus_nom not in ["mus_combat", "mus_givre"]: G.musique("mus_givre" if G.a_son("mus_givre") and not get_tree().get_nodes_in_group("givre").is_empty() else "mus_combat", .8)
	if _etat == "libre" and not his.boss and combat < 0 and combat > -.3 or (Engine.get_physics_frames() % 240 < 12 and combat < 0 and _etat == "libre" and not his.boss and not cote.course_en): _musique()
	_contexte(hp); _reperes(hp); _lampes(hp); _perdus(hp)
	if suivi >= 0: v.chaleur(0, 1.0 - smoothstep(24.0, 190.0, Vector2(hp.x, hp.z).length()))
func _contexte(hp: Vector3) -> void:
	_ctx = {}; var bd := 1e9; if _etat == "libre" and D_.etat in ["libre", "atterri"] and not G.ui.menu and D_.is_on_floor():
		for x in ctxs: var d: float = hp.distance_to(x.p); if d < x.r and d < bd: _ctx = x; bd = d
	G.ui.ctx = _ctx.get("ic", "") if G.ui.mode == "jeu" else G.ui.ctx; G.ui.ctx_nom = _ctx.get("nom", "") if G.ui.mode == "jeu" else G.ui.ctx_nom
func _reperes(hp: Vector3) -> void:
	var R := []; if not but.is_empty(): R.append({"p": but.p + Vector3(0, 3, 0), "n": but.n, "c": Color("c9973f"), "min": 7.0})
	if _etat == "libre": urg.reperes(R, hp); cote.reperes(R, hp)
	G.ui.reperes = R
func _lampes(hp: Vector3) -> void:
	# cinq lumières vraies suivent les réverbères les plus proches des rues chaudes
	var L := []; for q in _lp: var d := q.distance_squared_to(hp); if d < 2500.0: L.append([d, q])
	L.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); for i in 5: var on: bool = i < L.size() and v.chaud(L[i][1]) > .4; _lamp[i].position = L[i][1] if on else Vector3(0, -300, 0); _lamp[i].light_energy = lerpf(.5, 2.8, heure)
func sol_sur(p: Vector3) -> bool: return super(p) and p.y > -30
func matiere_sol() -> void: pass
func journal() -> Array:
	var a := [["Le Dernier Foyer", 1], [titre_q, 2], ["Foyers : %d / 5" % G.sv.foy.size(), 0], ["Regard de la ville : %s" % ["la peur", "la méfiance", "le respect", "l'affection"][clampi(int(float(G.sv.regard) / 26), 0, 3)], 0], ["Adieux : %d / 8" % G.sv.adieux.size(), 0], ["Beffrois : %d / 6" % G.sv.beff.size(), 0], ["Courses : %d / 5" % G.sv.courses.size(), 0], ["Lanternes : %d / %d" % [G.sv.lant.size(), P.lanternes.size()], 0], ["Vies gardées au chaud : %d" % int(G.sv.urg), 0]]
	for i in ints(G.sv.adieux): a.append([Adieux.L[i].nom, 1]); a.append([texte("a%d_b" % (i + 1)), 2])
	return a
func fais_heros(p: Vector3, yaw: float) -> void:
	D_ = Dernier.new(); heros = D_; heros.niveau = self; add_child(heros); heros.global_position = p; heros.rotation.y = yaw; heros.cap = yaw; heros.reset_physics_interpolation(); heros.sur = p; cam = Cam.new(); cam.cible = heros; add_child(cam); cam.place(yaw); cam.c3.far = 2600; heros.mort.connect(_mort); D_.pierre(0.0)
func qualite(q: int) -> void:
	super(q); if v: v.qualite(q)
var mir: Miroir; var rais := 1.0
func _miroir() -> void:
	mir = Miroir.new(self); mir.ajoute(v.m_sol); mir.murs = Ville.matiere(); mir.qualite(int(G.rg.qualite)); add_child(mir)
	mir.hauteur = func() -> float: var o: Vector3 = heros.global_position if heros and not cam.cine else (cam.c3.global_position - cam.c3.global_basis.z * 9.0 if cam else Vector3.ZERO); return v.h(o.x, o.z)
	# seulement s'il y a de l'eau ou de la glace autour
	mir.utile = func() -> bool: var o: Vector3 = cam.c3.global_position if cam else Vector3.ZERO; return v.chaud(o) > .05 or v.chaud(o - cam.c3.global_basis.z * 25.0) > .05 or Vector2(o.x + 151, o.z - 588).length() < 190.0
func _mer() -> void:
	var m := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(7000, 7000); m.mesh = p; nuages = ShaderMaterial.new(); nuages.shader = load("res://shaders/nuages.gdshader"); nuages.set_shader_parameter("bruit", Fx.bruit()); m.material_override = nuages; m.position.y = -52; m.cast_shadow = 0; add_child(m)
func _neige() -> void:
	neige = CPUParticles3D.new(); neige.amount = [90, 220, 380][int(G.rg.qualite)]; neige.lifetime = 5.0; neige.preprocess = 5.0; neige.local_coords = false; neige.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; neige.emission_box_extents = Vector3(22, 9, 22); var q := QuadMesh.new(); q.size = Vector2.ONE * .085; var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.albedo_texture = rond(); s.albedo_color = Color(.92, .95, 1, .85); q.material = s; neige.mesh = q; neige.gravity = Vector3(.5, -1.0, .3); neige.initial_velocity_min = .3; neige.initial_velocity_max = 1.4; neige.direction = Vector3(.5, -1, .2); neige.spread = 40; neige.scale_amount_min = .5; neige.scale_amount_max = 1.5; add_child(neige)
var traces: Traces; var air: Air
func trace(p: Vector3, cap: float, gauche: bool, hv := 3.0) -> void:
	# seulement sur le sol naturel, dans la neige
	var y := v.h(p.x, p.z); if absf(p.y - y) > .3 or v.chaud(p) > .5: return
	var n := Vector3(v.h(p.x - .6, p.z) - v.h(p.x + .6, p.z), 1.2, v.h(p.x, p.z - .6) - v.h(p.x, p.z + .6)).normalized(); if n.y < .75: return
	if traces == null: traces = Traces.new(); add_child(traces)
	traces.marque(Vector3(p.x, y, p.z), n, cap + randf_range(-.08, .08), gauche, .92 if hv < 8 else 1.05, Color(.30, .32, .36, .50 * (1.0 - v.chaud(p))))
func essai_traces() -> void:
	for i in 14: var g := i % 2 == 0; trace(heros.global_position + heros.global_basis * Vector3(-.24 if g else .24, 0, .1 + i * .95), heros.cap, g)
func essai_chaud() -> void:
	for i in 5: v.chaleur(i, 1.0)
func essai_nuit() -> void: _cyc = .75
func essai_lac() -> void: heros.global_position = Vector3(-150, v.h(-150, 570) + .1, 570); heros.reset_physics_interpolation()
func essai_cratere() -> void: await get_tree().create_timer(.4).timeout; cratere(heros.global_position - heros.global_basis.z * 7.0, 4.2)
func essai_pas() -> void:
	await get_tree().create_timer(.4).timeout; var o := heros.global_position; Fx.gerbe(self, o + heros.global_basis * Vector3(1.6, 0, -1.5), 1.25); Fx.poudre(self, o + heros.global_basis * Vector3(-1.6, 0, -1.5), -heros.global_basis.z, 1.2)
func essai_flou() -> void: (get_node("vitesse") as Rendu.Vue).essai = .9
func essai_soir() -> void: _cyc = .47
func borne(H: Heros) -> void:
	# plafond du ciel et bord du monde
	if H.global_position.y > 190: H.velocity.y = minf(H.velocity.y, -4.0)
	var r := Vector2(H.global_position.x, H.global_position.z); if r.length() > 770: H.velocity -= Vector3(r.x, 0, r.y).normalized() * 3.0
func cratere(p: Vector3, r: float) -> void:
	v.cratere(p, r); Fx.braises(self, p + Vector3(0, .2, 0), r * .55, 34, 2.6); Fx.lumiere(self, p + Vector3(0, 1.2, 0), Color(1, .42, .12), 5.0, r * 2.6, 2.2); if cote: cote.cratere(p, r)
func matiere(p: Vector3) -> String:
	if absf(p.y - v.h(p.x, p.z)) < .3 and v.flaque(p): return "eau"
	return "neige" if v.chaud(p) < .45 and G.a_son("pas_neige") else "pierre"
func _ciel(dt: float) -> void:
	# l'étoile tourne en neuf minutes ; nuit = 0..1
	_cyc = fmod(_cyc + dt / 540.0, 1.0); var a := _cyc * TAU; var y := sin(a) * .62 + .10; var d := Vector3(cos(a), y, -.55).normalized(); heure = 1.0 - smoothstep(-.06, .26, y); var soir := smoothstep(.05, .30, y); if etoile < .5: heure = 1.0
	if nuit_forcee >= 0: heure = nuit_forcee; soir = 1.0 - heure
	var c := v.chaud(heros.global_position) if heros else 0.0; soleils([Vector4(d.x, d.y, d.z, etoile), Vector4(0, -1, 0, 0), Vector4(.1, -1, 0, 0), Vector4(0, -1, .1, 0)])
	_ciel_met("jour", lerpf(.86, .34, heure)); _ciel_met("zenith", Color(.13, .19, .26).lerp(Color(.03, .055, .08), heure)); _ciel_met("anneau", 1.0)
	var haut := Color(.50, .60, .74).lerp(Color(.31, .39, .49), heure).lerp(Color(.62, .52, .42), c * .30); var e_h := lerpf(.96, .74, heure) + .62 * c * heure; var ren := Color(.62, .56, .50).lerp(Color(.24, .34, .42), heure).lerp(Color(.80, .54, .32), c * .5)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.ambient_light_sky_contribution = lerpf(.22, .10, heure)
	ambiance(haut, e_h, ren, lerpf(.34, .34, heure), Color(.42, .49, .58).lerp(Color(.27, .33, .40), heure).lerp(Color(.58, .48, .40), c * .34), lerpf(.50, 1.12, heure))
	env.fog_light_color = Color(.46, .49, .53).lerp(Color(.62, .43, .30), (1 - soir) * .75).lerp(Color(.115, .142, .168), heure).lerp(Color(.50, .37, .26), c * .30 * (1 - heure * .5)); var alt := clampf((cam.c3.global_position.y - 20.0) / 110.0, 0, 1) if cam and cam.c3 else 0.0; env.fog_density = lerpf(.0026, .0034, heure) * lerpf(1.0, .72, c) * lerpf(1.0, .52, alt)
	if _aube and _aube.visible: var A := clampf(aube_f, 0, 1); _aube.scale = Vector3.ONE * maxf(A, .001) * (1.0 + .04 * sin(Time.get_ticks_msec() * .003)); soleil.light_energy = 1.05 * A; soleil.light_color = Color(1, .80, .58); soleil.global_basis = Basis.looking_at(-_aube.position.normalized()); ambiance(Color(.50, .47, .46), .8, Color(.6, .5, .4), .3, env.ambient_light_color.lerp(Color(.42, .42, .44), A * .5), env.ambient_light_energy); env.fog_light_color = env.fog_light_color.lerp(Color(.24, .19, .16), A * .6); _ciel_met("horizon", env.fog_light_color); RenderingServer.global_shader_parameter_set("nuit_v", heure); return
	var lune := Vector3(-.35, .75, .45).normalized(); var dd := d if heure < .55 else lune; soleil.light_energy = lerpf(2.5, .0, smoothstep(0, .5, heure)) if heure < .55 else lerpf(0.0, .80, smoothstep(.6, 1, heure)); soleil.light_color = Color(1, .60, .34).lerp(Color(1, .88, .70), soir) if heure < .55 else Color(.64, .73, .84); soleil.global_basis = Basis.looking_at(-dd)
	_ciel_met("horizon", env.fog_light_color); RenderingServer.global_shader_parameter_set("nuit_v", heure)
func _process(dt: float) -> void:
	if heros == null or cam == null or neige == null: return
	var c: Vector3 = cam.c3.global_position; v.suit(c.lerp(heros.global_position, .5) if not cam.cine else c); _ciel(dt); for d in figurants: if is_instance_valid(d) and d.has_meta('y'): d.position.y = float(d.get_meta('y')) + sin(Time.get_ticks_msec() * .0006 + d.position.z) * .35; d.rotation.z = sin(Time.get_ticks_msec() * .0005 + d.position.z) * .025
	v.m_sol.set_shader_parameter("tps", Time.get_ticks_msec() * .001); neige.global_position = c + Vector3(0, 5, 0) - cam.c3.global_basis.z * 9; soleil.directional_shadow_max_distance = [40.0, 75.0, 120.0][int(G.rg.qualite)]
