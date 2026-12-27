class_name NivGeole extends Niveau
# La Geôle : réveil, quatre chaînes, la pierre qui éclate, le mur, puis la prison jusqu'à la corniche
var chaines: Array[Chaine] = []; var anneaux: Array[Vector3] = []; var menottes := {}; var mur: Mur; var ch := -1; var tient := false; var _v := 0.0; var _tir := 0.0; var _rate := 0; var _penche := 0.0; var _plan := {}; var film_complet := false; var _suivi := false; var L_dome: OmniLight3D; var portes: Array = []; var T := Transform3D(Basis(), Vector3(0, 0, -15)); var zones: Array = []; var T_cor: Transform3D; var saute := false; var point := 0; var lumieres: Array = []; var compteur: Label; var ecrit := ""; var chemin: Array = []; var _ci := 0
func _ready() -> void:
	monde(Color(.50, .47, .44), 2.3, Color(.10, .080, .058), .012, Vector3(.35, .55, -1), Color(1, .80, .52), 0.0); c_poussiere = Color(.46, .41, .34); expo = 1.75; lumiere(); y_mort = -40; ciel.set_shader_parameter("jour", .25); soleils([Vector4(-.55, .32, -1, 1), Vector4(.1, .5, -1, 1), Vector4(.7, .38, -.8, 1), Vector4(1, .24, .1, 1)])
	mir = Miroir.new(self); mir.qualite(int(G.rg.qualite)); add_child(mir); mir.hauteur = func() -> float:
		if heros and (heros.is_on_floor() or not heros.actif): _ysol = heros.global_position.y
		return _ysol
	mir.dalles(Mats.pose("cellule", self), 1.0); var J := Mats.json("cellule")
	for a in J.ancrages: anneaux.append(Mats.v(a.anneau))
	mur = Mur.new(); mur.niv = self; add_child(mur)
	L_dome = omni(Vector3(.6, 16.0, 3), Color(1, .80, .52), 5.0, 30); var sp := SpotLight3D.new(); sp.light_color = Color(1, .82, .56); sp.light_energy = 17; sp.spot_range = 26; sp.spot_angle = 17; sp.shadow_enabled = true; sp.shadow_bias = .04; sp.shadow_blur = 1.6; sp.light_size = .25; add_child(sp); sp.look_at_from_position(Vector3(.6, 19.6, 3), Vector3(0, 0, -.2), Vector3.FORWARD); lumieres.append(sp)
	var fr := omni(Vector3(0, 5.5, -8), Color(.62, .70, .74), 5.0, 20); lumieres.append(fr)
	for i in 3: rai(Vector3(.6, 19.6, 2.8), 5.5, 19.5, Vector3(-.13, i * 1.05, 0), .10)
	G.ambiance("amb_cellule", -10); poussieres(Vector3(0, 6, 0), Vector3(9, 6, 9), 90); point = int(G.sv.get("point", 0))
	if G.sv.etape == "prison": _prison(); _reprise()
	else: _enchaine()
# ------------------------------------------------ chaînes
func _enchaine() -> void:
	fais_heros(Vector3(0, .02, 0), 0); heros.actif = false; heros.fige("Crouch_Idle_Loop", 0); heros.h.ap.seek(1.0, true); heros.h.ap.speed_scale = .1; heros.h.set_pierre(0); heros.h.set_armure(0); heros.h.set_p("poussiere", 1.0); heros.h.set_p("lisere", .14)
	for s in ["l", "r"]: var b := heros.h.attache("hand_" + s); var m: Node3D = (load("res://assets/env/menotte.glb") as PackedScene).instantiate(); b.add_child(m); Mats.applique(m); m.scale = Vector3.ONE * .46; m.position = Vector3(0, .005, 0); m.rotation = Vector3(0, -PI / 2 if s == "l" else PI / 2, 0); menottes[s] = m; heros.h.ik.bras[s] = {"cible": Vector3.ZERO, "w": 1.0}
	heros.h.ik.regard = Vector3(0, 1.0, -5); heros.h.ik.w_regard = .7
	for k in 3: await get_tree().process_frame
	for i in 4: var c := Chaine.new(anneaux[i], _poignet(i), 1.03, .82); add_child(c); chaines.append(c)
	_suivi = true
func _cote(i: int) -> String: return "r" if anneaux[i].x > 0 else "l"   # le héros regarde -Z : sa droite est +X
func _poignet(i: int) -> Vector3: return (menottes[_cote(i)] as Node3D).global_transform * Vector3(0, .12, 0)
func _process(d: float) -> void:
	if _suivi and heros:
		for s in ["l", "r"]:
			var r := Vector3.ZERO; var n := 0; var act := false; var ep: Vector3 = heros.h.os_monde("upperarm_" + s)
			for i in 4:
				if _cote(i) == s and not chaines[i].libre_b: r += (anneaux[i] - ep).normalized(); n += 1; act = act or i == ch
			var k: Dictionary = heros.h.ik.bras[s]; k.w = move_toward(k.w, 1.0 if n > 0 else 0.0, d * 1.6)
			if n > 0:
				var u := r.normalized(); var inv := Vector3(-signf(u.x) * .10, -.35, -.75); if n == 1: u = (u + Vector3(0, -.25, 0)).normalized()
				var but := ep + (u * lerpf(1.0, .42, _tir if act else _tir * .4) + inv * (_tir if act else _tir * .3)).limit_length(1.0) * 1.02; if _tir > .05: but += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * .018 * _tir
				k.cible = (k.cible as Vector3).lerp(but, 1 - exp(-d * 9)) if (k.cible as Vector3) != Vector3.ZERO else but
		for i in 4: if not chaines[i].libre_b: chaines[i].b = _poignet(i)
		_penche = lerpf(_penche, _tir, 1 - exp(-d * 6)); heros.h.sc.rotation.x = _penche * .20; heros.h.sc.position = Vector3(-signf(anneaux[ch].x) * .22 * _penche if ch >= 0 else 0.0, 0, -_penche * .32)
	if ch >= 0: _tire(d)
	if not _plan.is_empty() and cam and cam.cine:
		var a := 1 - exp(-d * float(_plan.k)); _plan.t += d; var osc := Vector3(sin(_plan.t * .31) * .10, sin(_plan.t * .43) * .07, 0); cam.cp = cam.cp.lerp(_plan.p + osc, a); cam.cl = cam.cl.lerp(_plan.l, a); cam.cf = lerpf(cam.cf, _plan.f - _tir * 5, a)
	if T_cor != Transform3D() and heros and not saute:
		var lo: Vector3 = T_cor.affine_inverse() * heros.global_position; if lo.z < -14.0 and lo.y < -3.5: saute = true; _grand_saut()
func plan(p: Vector3, l: Vector3, f := 45.0, k := 1.6, coupe := false) -> void:
	_plan = {"p": p, "l": l, "f": f, "k": k, "t": _plan.get("t", 0.0)}; cam.cine = true; if coupe: cam.cp = p; cam.cl = l; cam.cf = f
var fz := .16; var _bat := 0.0
func _tire(d: float) -> void:
	var c := chaines[ch]
	if tient: _v += d * (.62 - .16 * _fait) * (1.0 - _v * .25); _tir = lerpf(_tir, clampf(.25 + _v, 0, 1), 1 - exp(-d * 8))
	else: _v = move_toward(_v, 0, d * 1.6); _tir = lerpf(_tir, 0, 1 - exp(-d * 5))
	_bat -= d
	if tient and _bat < 0: _bat = randf_range(.16, .34); G.son("chaine_cliquetis", anneaux[ch], -6 + _v * 7, .8 + _v * .5); Fx.fumee(self, anneaux[ch], 2, .6, c_poussiere, 1.0, 1.0, .3, -.3, 0, .4); if _v > .5: G.tremble(.12 + _v * .16, 14)
	c.tension = _tir; c.chaleur = maxf(c.chaleur - d * .6, clampf((_v - .45) * 1.4, 0, 1)); G.ui.jauge = {"v": _v, "z0": _z0, "z1": _z0 + fz}; heros.h.set_p("lueur", .7 + _v * 1.8)
	if _v >= 1.0: tient = false; _manque(true)
var _z0 := .66; var _fait := 0
func _appui() -> void: if ch >= 0 and _bloc <= 0: tient = true; G.son("chaine_tension", anneaux[ch], 0)
var _bloc := 0
func _relache() -> void:
	if ch < 0 or not tient: return
	tient = false
	if _v >= _z0 - .01 and _v <= _z0 + fz + .01: _reussi()
	elif _v > .25: _manque(false)
func _manque(trop: bool) -> void:
	_rate += 1; if _rate >= 2: fz = minf(.30, fz + .05)
	G.son("chaine_cliquetis", anneaux[ch], 2); G.tremble(.2, 20); G.ui.astuce_("Trop tard. Lâche quand l'aiguille est dans l'or." if trop else "Trop tôt. Attends que l'aiguille entre dans l'or.", 3.0)
signal cassee
func _reussi() -> void:
	var i := ch; _fait += 1; var p := (chaines[i].pts[chaines[i].n - 3]); _v = 0; _rate = 0
	if _fait < 2:
		G.son("chaine_fissure", p, 3); G.tremble(.45, 70); G.arret(.06); Fx.etincelles(self, p, 40, Color(1, .75, .4), 9); Fx.lumiere(self, p, Color(1, .7, .35), 6, 9, .5); _z0 = randf_range(.55, .72); _pierre(.065, heros.h.os_monde("lowerarm_" + _cote(i))); chaines[i].chaleur = 1.0; return
	ch = -1; G.ui.ctx = ""; G.son("chaine_rupture", p, 5); G.son("impact_pierre", p, 2, .7); G.tremble(.95, 160); G.arret(.12); Fx.etincelles(self, p, 80, Color(1, .8, .45), 14); Fx.lumiere(self, p, Color(1, .8, .5), 12, 16, .6); Fx.fumee(self, p, 14, 1.8, c_poussiere, 1.4, 5, .5, .4)
	chaines[i].rompt(); var mb: Node3D = (load("res://assets/env/maillon_brise.glb") as PackedScene).instantiate()
	for q: MeshInstance3D in Mats.maillages(mb):
		var r := RigidBody3D.new(); r.collision_layer = 8; r.collision_mask = 1; var co := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(.5, .18, .4); co.shape = bx; r.add_child(co); q.owner = null; q.get_parent().remove_child(q); r.add_child(q); Mats.applique(q); add_child(r); r.global_position = p; r.linear_velocity = Vector3(randf_range(-6, 6), randf_range(4, 8), randf_range(-5, 5)); r.angular_velocity = Vector3(9, 7, 4)
	mb.free(); _tir = 0; create_tween().tween_method(func(v: float) -> void: _penche = v, -.7, 0.0, .5); cassee.emit()
var _ch := 0.0
func _pierre(n: float, p: Vector3) -> void:
	# des plaques de roche tombent de lui
	var a := _ch; _ch = minf(1, _ch + n); create_tween().tween_method(heros.h.set_pierre, a, _ch, .35); G.son("roche_craque", p, 2); Fx.debris(self, p, "basalte", 6, Vector3(.4, .4, .4), Vector3(0, 1, -1.5), .28); Fx.fumee(self, p, 8, 1.0, c_poussiere, 1.0, 1.8, .4, .2); Fx.eclats(self, p, 12, "basalte", 4, .13)
func commence() -> void:
	# les quatre chaînes : les deux de derrière, puis les deux de devant
	G.ui.montre = true; G.ui.bandes = 0; G.ui.mode = "chaine"; G.ui.ctx_appui.connect(_appui); G.ui.ctx_relache.connect(_relache); G.ui.objectif_("Brise tes chaînes"); G.musique("mus_prison", 3); var ordre := [1, 2, 0, 3]
	for k in 4:
		var i: int = ordre[k]; var r := anneaux[i]; var sx := signf(r.x); _fait = 0; _z0 = .64
		if r.z > 0: plan(Vector3(-sx * 2.6, 1.55, -5.0), Vector3(sx * .55, 2.0, .2), 48, 1.5)
		else: plan(Vector3(-sx * 3.1, 2.7, 5.6), Vector3(sx * .7, 2.1, -1.2), 50, 1.5)
		if k > 0: await attend(1.3)
		ch = i; G.ui.ctx = "tirer"
		if k == 0: G.voix("lueur_1", "Tire."); G.ui.astuce_("Maintiens pour tendre la chaîne, lâche quand l'aiguille est dans l'or.", 9)
		elif k == 1: G.voix("lueur_2", "Encore.")
		elif k == 3: G.voix("lueur_3", "La dernière.")
		await cassee; if not vivant: return
		_pierre(.10, heros.h.os_monde("upperarm_" + _cote(i)))
		if k == 1: heros.h.joue("Zombie_Idle_Loop", .9)
	G.ui.ctx_appui.disconnect(_appui); G.ui.ctx_relache.disconnect(_relache); _mue()
func _mue() -> void:
	# la pierre éclate : la vraie forme
	G.ui.mode = "film"; G.ui.passer_ok = false; G.ui.bandes = 1; G.ui.objectif = ""; G.ui.astuce = ""; G.musique("", 1.2); heros.h.joue("Zombie_Idle_Loop", .5); plan(Vector3(.9, 1.9, -3.3), Vector3(0, 2.25, 0), 40, 2.2); var tw := create_tween(); tw.tween_method(func(v: float) -> void: heros.h.set_p("lueur", v), .8, 5.0, 2.6)
	for i in 3: await attend(.75 - i * .12); G.son("coeur", null, 4, 1.0 + i * .1); G.tremble(.25 + i * .12, 50); _pierre(.02, heros.h.os_monde(["spine_03", "thigh_l", "Head"][i]))
	await attend(.55); heros.h.joue("Spell_Simple_Enter", .25, .5); G.ralenti = .35; await attend(.16)
	for m in menottes.values(): m.visible = false
	_suivi = false; heros.h.sc.rotation.x = 0; heros.h.sc.position = Vector3.ZERO
	G.son("mur_explosion", null, 4); G.son("eboulement", null, 0); G.tremble(1.4, 350); G.arret(.10); create_tween().tween_method(heros.h.set_pierre, _ch, 1.0, .16); create_tween().tween_method(heros.h.set_armure, 0.0, 1.0, .75)
	for b in ["Head", "spine_03", "spine_01", "upperarm_l", "upperarm_r", "lowerarm_l", "lowerarm_r", "thigh_l", "thigh_r", "calf_l", "calf_r"]: var p: Vector3 = heros.h.os_monde(b); Fx.debris(self, p, "basalte", 5, Vector3(.3, .3, .3), (p - Vector3(0, 1.6, .2)).normalized() * 11, .34); Fx.fumee(self, p, 5, 1.6, Color(.05, .045, .04), 1.6, 7, .3, .2, 0, .8)
	Fx.eclats(self, Vector3(0, 2, 0), 60, "basalte", 13, .2); Fx.lumiere(self, Vector3(0, 2, -1), Color(1, .95, .84), 14, 20, .9); for i in 3: Fx.onde(self, Vector3(0, .1 + i, 0), 7 + i * 3, Color(.95, .88, .74), .5 + i * .15)
	heros.h.set_p("poussiere", 0.0); heros.h.set_lueur(3.0); plan(Vector3(-1.9, .75, -5.6), Vector3(0, 2.35, 0), 52, 3.0); await attend(.5); G.ralenti = 1.0; heros.h.joue("Idle_Loop", .8); G.son("lueur_souffle", null, 2, .7); create_tween().tween_method(heros.h.set_lueur, 3.0, 1.0, 2.4); G.musique("mus_combat", 2.5); await attend(1.9)
	plan(Vector3(1.5, 3.3, -2.6), Vector3(0, 2.9, 0), 36, 1.3); await attend(2.0); _libre()
func _libre() -> void:
	_plan = {}; G.sv.etape = "cellule"; G.ui.bandes = 0; heros.h.ik.bras.clear(); cam.place(0, -.10); cam.rends(1.5); heros.libere(); G.ui.mode = "jeu"; G.ui.boutons_vus = ["frappe"]; G.ui.objectif_("Brise le mur"); G.ui.reperes = [{"p": Vector3(0, 3.4, -14), "min": 3.0}]; mur.add_to_group("frappable"); G.ui.astuce_("Approche du mur et frappe.", 6)
class Mur extends Node3D:
	var niv: NivGeole; var etat := "vif"; var rayon := 1.6; var n := 0; var intact: Node3D; var blocs: Node3D; var corps_: StaticBody3D; var L: Array = []
	func _ready() -> void:
		position = Vector3(0, 0, -14.4); intact = Mats.pose("mur_intact", self, Vector3(0, 0, 14.4), 0, 1, false); blocs = Mats.pose("mur_blocs", self, Vector3(0, 0, 14.4), 0, 1, false); blocs.visible = false; corps_ = StaticBody3D.new(); corps_.collision_layer = 1; var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(8.4, 9, 1.6); c.shape = b; c.position = Vector3(0, 4.4, 0); corps_.add_child(c); add_child(corps_)
	func frappe(_d: float, de: Vector3, ty: String) -> bool:
		if etat == "mort": return false
		n += 1; var p := Vector3(clampf(de.x, -2.5, 2.5), 2.2, -13.6); G.son("impact_pierre", p, 4, .75); G.son("roche_craque", p, 3); Fx.eclats(niv, p, 26, "basalte", 7, .2, Vector3(0, .5, 1)); Fx.fumee(niv, p, 14, 2.0, niv.c_poussiere, 1.6, 3.5, .8, .2); G.tremble(.5 + n * .12, 70)
		if n >= 4 or (ty == "lourd" and n >= 2): _eclate(de); return true
		intact.visible = false; blocs.visible = true
		for m: Node3D in Mats.maillages(blocs): var v := m.position - Vector3(p.x, 2.2, m.position.z); var k := clampf(1.6 - v.length() * .3, .1, 1.3) * n; m.position += Vector3(randf_range(-.02, .02), randf_range(-.03, 0), -.05 * k); m.rotation += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * .018 * k
		for i in 3: var r := niv.rai(Vector3(randf_range(-2.4, 2.4), randf_range(1.5, 5.5), -13.9), .28, 7.0, Vector3(1.35 + randf_range(-.15, .15), randf_range(-.3, .3), randf_range(-.3, .3)), .5); L.append(r)
		return true
	func _eclate(_de: Vector3) -> void:
		etat = "mort"; corps_.queue_free(); intact.visible = false; blocs.visible = false; remove_from_group("frappable"); for r in L: r.queue_free()
		G.son("mur_explosion", null, 6); G.son("eboulement", global_position, 4); G.son("debris", global_position, 3); G.tremble(1.4, 400); G.arret(.13); G.ralenti = .4; niv.get_tree().create_timer(.7, true, false, true).timeout.connect(func() -> void: G.ralenti = 1.0)
		for m: MeshInstance3D in Mats.maillages(blocs):
			var gt := m.global_transform; var b := RigidBody3D.new(); b.collision_layer = 8; b.collision_mask = 1 | 8; b.mass = 60; var ab := m.mesh.get_aabb(); var c := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = ab.size * .82; c.shape = bx; c.position = ab.get_center(); b.add_child(c); var mm := MeshInstance3D.new(); mm.mesh = m.mesh; mm.material_override = Mats.m("basalte"); b.add_child(mm); niv.add_child(b); b.global_transform = gt; var o := gt.origin - Vector3(0, 2.4, -13); b.linear_velocity = Vector3(o.x * 1.6, 2.5 + o.y * .7 + randf_range(-1, 2), -randf_range(9, 19)) * clampf(1.5 - o.length() * .08, .5, 1.3); b.angular_velocity = Vector3(randf_range(-5, 5), randf_range(-4, 4), randf_range(-5, 5)); var t := b.create_tween(); t.tween_interval(randf_range(9, 14)); t.tween_property(mm, "scale", Vector3.ONE * .01, .8); t.tween_callback(b.queue_free)
		for i in 7: Fx.fumee(niv, Vector3(randf_range(-3, 3), randf_range(.8, 6), -14.5), 12, 3.4, Color(.62, .54, .43), 3.2, 7.0, 1.2, .25, 0, .55)
		Fx.eclats(niv, Vector3(0, 3, -14), 70, "basalte", 14, .26, Vector3(0, .3, -1)); Fx.lumiere(niv, Vector3(0, 4, -15), Color(1, .82, .5), 10, 22, 1.2); niv.mur_casse()
func mur_casse() -> void:
	_prison(); G.sv.etape = "prison"; G.sv.point = 0; G.sauve(); G.ui.reperes = []; G.ui.objectif_("Sors de la Geôle"); G.ui.boutons_vus = ["frappe", "esquive", "parade", "saut"]; await attend(2.2); G.voix("lueur_4", "Ils ont peur de toi."); await attend(1.5)
	for g in gardes: if is_instance_valid(g): g.reveille()
	await attend(2.5); G.ui.astuce_("L'éclat d'or prévient : esquive ou pare avant l'impact.", 6)
# ------------------------------------------------ la prison
var mir: Miroir; var _ysol := 0.0
func _piece(n: String, av: Vector3, rot := 0.0) -> Node3D: var o := Mats.pose(n, self); mir.dalles(o, 1.0); o.global_transform = T; chemin.append(T * Vector3(0, 0, -1)); T = T * Transform3D(Basis(Vector3.UP, rot), av); return o
func _prison() -> void:
	if not zones.is_empty(): return
	zones = [[], [], []]; create_tween().tween_property(env, "ambient_light_energy", 4.5, 2.0); var t0 := T; _piece("couloir", Vector3(0, 0, -12)); _lampes(t0); t0 = T; _piece("couloir_casse", Vector3(0, 0, -12)); _lampes(t0); _piece("couloir_virage", Vector3(3.515, 0, -8.485), -PI / 4)
	if point < 1: for x in [-1.6, 1.8]: garde("lance", t0 * Vector3(x, .1, -7.5 + x), PI)
	var S1 := _salle(0, 1, 2); T = S1[1]; _porte(0); t0 = T; _piece("couloir", Vector3(0, 0, -12)); _lampes(t0); _piece("couloir_virage", Vector3(3.515, 0, -8.485), -PI / 4); var S2 := _salle(0, 2, 1); T = S2[1]; _porte(1); t0 = T; _piece("couloir_casse", Vector3(0, 0, -12)); _lampes(t0); T_cor = T; _piece("corniche", Vector3.ZERO); centres = [S1[0], S2[0]]
	var ex := Node3D.new(); add_child(ex); ex.global_transform = T_cor; var il: Node3D = (load("res://assets/env/ile.glb") as PackedScene).instantiate(); ex.add_child(il); il.position = Vector3(30, -250, -330); Mats.applique(il, false); var lx := omni(Vector3(0, 6, -9), Color(1, .84, .58), 3.0, 26, ex); lx.name = "jour"
	for r in 3: var m := rai(Vector3.ZERO, 7, 16, Vector3.ZERO, .14); m.reparent(ex, false); m.position = Vector3(-2 + r * 2, 7.5, -11); m.rotation = Vector3(1.15, 0, .1 * (r - 1))
	for k in 2:
		var S: Transform3D = centres[k]; for a in 4: var an := a * TAU / 4 + .5; Casse.cree("cloche_petite", S * Vector3(sin(an) * 12.6, 0, cos(an) * 12.6), an, 1.1, self, 14, .8, "or", Vector3(1.2, 1.7, 1.2), 1).son = "cloche_moyenne"
		omni(S * Vector3(0, 9, 0), Color(1, .80, .50), 5.2, 30); poussieres(S * Vector3(0, 5, 0), Vector3(14, 5, 14), 60)
var centres: Array = []; var _vague := 0; var _salle_n := -1
func _salle(e: int, s: int, m: int) -> Array:
	var J: Array = Mats.json("salle").entrees; var P := func(i: int) -> Transform3D: return Transform3D(Basis(Vector3.UP, deg_to_rad(J[i].rotation_y_deg)), Mats.v(J[i].pos))
	var S: Transform3D = T * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO) * (P.call(e) as Transform3D).affine_inverse(); var o := Mats.pose("salle", self); mir.dalles(o, 1.0); o.global_transform = S; var jt := Mats.pose("porte", self, Vector3.ZERO, 0, 1, false); jt.global_transform = S * (P.call(e) as Transform3D); _joint(jt); for bt in ["Battant_G", "Battant_D"]: (jt.find_child(bt, true, false) as Node3D).visible = false
	var X: Transform3D = S * (P.call(s) as Transform3D); var tt := T; T = S * (P.call(m) as Transform3D); _porte(-1); T = tt
	chemin.append(S.origin); chemin.append(X.origin)
	for k in 6: var an := (k + .5) * TAU / 6; Mats.pose("lampadaire_or", self, S * Vector3(sin(an) * 17.4, 0, cos(an) * 17.4), an + S.basis.get_euler().y + PI / 2, 1.0, false); if k % 2 == 0: omni(S * Vector3(sin(an) * 15.5, 4.6, cos(an) * 15.5), Color(1, .72, .38), 4.2, 15)
	return [S, X]
func _lampes(t: Transform3D) -> void:
	for x in [-1, 1]: var l := Mats.pose("lampadaire_or", self, Vector3.ZERO, 0, .82, false); l.global_transform = t * Transform3D(Basis(Vector3.UP, -PI / 2).scaled(Vector3.ONE * .74), Vector3(x * 3.35, 0, -6 + x * 2.6))
	omni(t * Vector3(0, 4.4, -6), Color(1, .72, .38), 4.0, 13)
static var _m_joint: ArrayMesh
func _joint(o: Node3D) -> void:
	# bourrage sombre derrière l'encadrement : aucun jour entre le mur et la porte
	if _m_joint == null:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var A: Array[Vector2] = []; var B: Array[Vector2] = []; A.append(Vector2(3.55, -.6)); B.append(Vector2(5.4, -.6))
		for i in 17: var a := i * PI / 16; A.append(Vector2(cos(a) * 3.55, 4.9 + sin(a) * 3.7)); B.append(Vector2(cos(a) * 5.4, 4.9 + sin(a) * 5.4))
		A.append(Vector2(-3.55, -.6)); B.append(Vector2(-5.4, -.6)); st.set_normal(Vector3(0, 0, 1))
		for i in A.size() - 1: for q: Vector2 in [A[i], B[i], B[i + 1], A[i], B[i + 1], A[i + 1]]: st.add_vertex(Vector3(q.x, q.y, -.55))
		for q: Vector2 in [Vector2(-5.4, -2.2), Vector2(5.4, -2.2), Vector2(5.4, 1.6), Vector2(-5.4, -2.2), Vector2(5.4, 1.6), Vector2(-5.4, 1.6)]: st.add_vertex(Vector3(q.x, -.16, q.y))
		_m_joint = st.commit(); var m := StandardMaterial3D.new(); m.albedo_color = Color(.045, .038, .032); m.roughness = 1; m.metallic_specular = 0; m.cull_mode = BaseMaterial3D.CULL_DISABLED; _m_joint.surface_set_material(0, m)
	var i := MeshInstance3D.new(); i.mesh = _m_joint; i.cast_shadow = 0; o.add_child(i)
func _porte(k: int) -> void:
	var o := Mats.pose("porte", self); o.global_transform = T; _joint(o); var c := StaticBody3D.new(); var s := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(6.6, 8, .5); s.shape = b; s.position = Vector3(0, 4, -.55); c.add_child(s); o.add_child(c); c.collision_layer = 1
	if k >= 0: portes.append({"o": o, "c": c, "ouverte": false, "p": T * Vector3(0, 0, 1.4)}); T = T * Transform3D(Basis(), Vector3(0, 0, -1.1)); if point > k: _ouvre(k, true)
func _ouvre(k: int, tout_de_suite := false) -> void:
	var P: Dictionary = portes[k]; if P.ouverte: return
	P.ouverte = true; var g: Node3D = P.o.find_child("Battant_G", true, false); var d: Node3D = P.o.find_child("Battant_D", true, false)
	if tout_de_suite: g.rotation.y = 1.75; d.rotation.y = -1.75; P.c.queue_free(); return
	G.ui.ctx = ""; var y := (P.o as Node3D).global_rotation.y; heros.fige("Push_Loop", .25); heros.global_position = (P.o as Node3D).global_transform * Vector3(0, 0, .55) ; heros.rotation.y = y; heros.cap = y; heros.reset_physics_interpolation(); G.son("porte_or", P.p, 3); G.tremble(.25, 60); var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT); t.tween_property(g, "rotation:y", 1.75, 2.3); t.tween_property(d, "rotation:y", -1.75, 2.3); t.tween_property(heros, "global_position", (P.o as Node3D).global_transform * Vector3(0, .02, -2.6), 2.2)
	for i in 4: Fx.fumee(self, P.p + Vector3(randf_range(-2, 2), .3, 0), 5, 1.5, c_poussiere, 1.6, 1.5, .5, .2, 0, .4)
	await attend(2.3); P.c.queue_free(); G.ui.reperes = []; G.ui.objectif_("Sors de la Geôle"); heros.libere()
func _physics_process(_d: float) -> void:
	if heros == null or zones.is_empty() or heros.etat == "mort": return
	var hp := heros.global_position
	for k in centres.size():
		var S: Transform3D = centres[k]
		if _salle_n < 0 and point <= k and hp.distance_to(S.origin) < 15.0: _salle_n = k; _vague = 0; _lance_vague()
	if G.ui.mode == "jeu" and heros.etat == "libre":
		var c := ""
		for k in portes.size(): if not portes[k].ouverte and point > k and hp.distance_to(portes[k].p) < 3.4: c = "main"; _pk = k
		if c != G.ui.ctx: G.ui.ctx = c; G.ui.ctx_nom = "Ouvrir"
		if not G.ui.ctx_appui.is_connected(_ouvre_ctx): G.ui.ctx_appui.connect(_ouvre_ctx)
var _pk := 0
func _ouvre_ctx() -> void: if G.ui.ctx == "main": _ouvre(_pk)
const VAGUES := [[["lance", "lance"], ["bouclier", "lance", "lanceur"]], [["lanceur", "bouclier", "lance"], ["colosse", "lance"]]]
func _lance_vague() -> void:
	var S: Transform3D = centres[_salle_n]; var V: Array = VAGUES[_salle_n][_vague]; G.musique("mus_combat", 1.0); G.ui.objectif_("Ils barrent la sortie")
	if _salle_n == 0 and _vague == 0: G.ui.astuce_("Pare juste avant l'impact pour briser leur garde.", 6)
	if _salle_n == 0 and _vague == 1: G.ui.astuce_("Un bouclier se brise au coup lourd : maintiens Frapper.", 6)
	for i in V.size(): var a := (i - (V.size() - 1) / 2.0) * .75; var p := S * Vector3(sin(a) * 11, .1, -cos(a) * 11); Fx.fumee(self, p + Vector3(0, 1, 0), 12, 1.8, Color(1, .72, .32), 1.0, 3, .6, .8, .8, .5); Fx.lumiere(self, p + Vector3(0, 2, 0), Color(1, .75, .35), 6, 9, .8); var g := garde(V[i], p, 0); g.look_at(Vector3(heros.global_position.x, p.y, heros.global_position.z)); g.reveille(i == 0)
func _tombe(g: Garde) -> void:
	super(g); if _salle_n < 0 or not gardes.is_empty(): return
	await attend(1.2); if not vivant or heros.etat == "mort" or not gardes.is_empty() or _salle_n < 0: return
	_vague += 1
	if _vague < VAGUES[_salle_n].size(): _lance_vague(); return
	point = _salle_n + 1; G.sv.point = point; _salle_n = -1; G.sauve(); G.son("sauvegarde", null, -2); G.musique("mus_prison", 2); G.ui.objectif_("Ouvre la porte"); G.ui.reperes = [{"p": portes[point - 1].p + Vector3(0, 2, 0), "min": 4.0}]
func _reprise() -> void:
	mur.etat = "mort"; mur.intact.visible = false; mur.blocs.visible = false; mur.corps_.queue_free(); var p := Vector3(0, .1, -12); var y := 0.0
	if point > 0: var o: Node3D = portes[point - 1].o; p = o.global_transform * Vector3(0, .1, 2.2); y = o.global_rotation.y
	await get_tree().physics_frame; fais_heros(p, y); heros.h.set_pierre(1); heros.h.set_armure(1); heros.libere(); G.ui.montre = true; G.ui.mode = "jeu"; G.ui.bandes = 0; G.ui.objectif_("Sors de la Geôle"); G.musique("mus_prison", 1.5)
func matiere(_p: Vector3) -> String: return "pierre"
func _grand_saut() -> void:
	heros.actif = false; G.ui.montre = false; G.ui.reperes = []; G.voix("lueur_5", "Saute."); G.sv.etape = "ile"; G.sv.pos = []; G.sv.point = 0; G.sauve(); G.son("ruee", null, 0, .6); G.ui.bandes = 1; await attend(1.1); await G.ui.fondu(1, .9); G.ui.choix.emit("suite")
func journal() -> Array: return [["La Geôle", 1], ["Une prison sans porte, creusée dans un astre mort. Ils l'ont laissée dériver pour ne plus t'entendre.", 2], ["Sors, et saute.", 0]]
# ------------------------------------------------ fin du film : la pétrification et le réveil
func film_fin(depuis_film: bool) -> void:
	while chaines.size() < 4: await get_tree().process_frame
	G.ui.mode = "film"; G.ui.montre = false; G.ui.bandes = 1; var H := heros.h
	if depuis_film:
		# recale sur la musique : le cœur doit battre à 87 s, même si le chargement a traîné
		var mp: float = G._mus[G._mi].get_playback_position() if G.mus_nom == "mus_film" else 70.0; var kt := clampf((87.0 - mp - 5.6) / 11.45, .70, 1.25) if mp > 60 else 1.0
		H.set_pierre(1); H.set_armure(1); H.set_p("poussiere", 0.0); H.ap.speed_scale = .5; H.joue("Zombie_Idle_Loop", 0); plan(Vector3(2.6, 1.2, -5.2), Vector3(0, 2.2, 0), 46, 1.2, true); G.ui.fondu(0, .5); await attend(1.2 * kt)
		create_tween().tween_method(H.set_armure, 1.0, 0.0, 2.2); create_tween().tween_method(H.set_pierre, 1.0, 0.0, 6.0).set_trans(Tween.TRANS_SINE); plan(Vector3(-1.0, 2.5, -2.5), Vector3(0, 2.6, 0), 38, .35); for i in 7: G.son("roche_craque", null, -3 + i * .5, 1.1 - i * .05); G.tremble(.12); if i < 5: G.son("coeur", null, 2 - i * 2, 1.0 - i * .09); await attend(.85 * kt)
		H.joue("Crouch_Idle_Loop", 1.6, .1); plan(Vector3(0, 7.5, 9), Vector3(0, 2.6, 0), 44, .35); create_tween().tween_method(func(v: float) -> void: H.set_p("poussiere", v), 0.0, 1.0, 4.0); create_tween().tween_property(L_dome, "light_energy", .9, 4.5); for l in lumieres: create_tween().tween_property(l, "light_energy", l.light_energy * .12, 4.5)
		for y in [1, 12, 140, 2300, 48000, 610000, 1000000]: ecrit = "%s hiver%s" % [_sep(y), "" if y == 1 else "s"]; G.ui.astuce = ecrit; G.ui.titre_lieu = ecrit; G.ui._tl_t = 1.0; await attend(.62 * kt)
		await attend(.6 * kt); G.ui.titre_lieu = ""
	else: plan(Vector3(0, 7.5, 9), Vector3(0, 2.6, 0), 44, .35, true); L_dome.light_energy = .9; for l in lumieres: l.light_energy *= .12
	if not depuis_film: G.ui.fondu(0, 2.0)
	H.set_p("lueur", 0.0); var e := lueur(Vector3(.57, 19.4, 2.84), 1.0); var le := omni(Vector3.ZERO, Color(.95, .88, .76), 1.1, 7, e); G.son("lueur_souffle", null, 0); plan(Vector3(2.2, 2.0, -5.0), Vector3(.1, 3.4, .6), 46, .8); var A := e.position; var B := Vector3(1.6, 6.0, -1.8); var C := Vector3(-1.0, 3.2, -2.0); var D: Vector3 = H.os_monde("spine_03") + Vector3(0, .1, -.55); var tw := create_tween(); tw.tween_method(func(k: float) -> void: e.position = A.bezier_interpolate(B, C, D, k) + Vector3(sin(k * 19) * .12, 0, cos(k * 15) * .12) * (1 - k); _plan.l = Vector3(0, 2.0, 0).lerp(e.position, .55), 0.0, 1.0, 4.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await attend(3.0); G.son("lueur_souffle", null, 0, 1.2); await tw.finished; create_tween().tween_property(e, "scale", Vector3.ONE * .05, .35); G.son("lueur_absorption", null, 2); await attend(.35); e.queue_free(); plan(Vector3(.5, 1.7, -3.0), Vector3(0, 2.1, 0), 40, 1.6)
	for i in 3: G.son("coeur", null, 5, .85 + i * .1); G.tremble(.3, 60); H.set_p("lueur", 2.6); create_tween().tween_method(func(v: float) -> void: H.set_p("lueur", v), 2.6, .55 + i * .2, .8); await attend(.95 - i * .1)
	G.voix("film_8", "Réveille-toi."); create_tween().tween_method(func(v: float) -> void: H.set_p("poussiere", v), 1.0, .25, 1.4); _pierre(.02, H.os_monde("Head")); for l in lumieres: create_tween().tween_property(l, "light_energy", l.light_energy / .12, 2.5)
	create_tween().tween_property(L_dome, "light_energy", 5.0, 2.5); await attend(1.9); G.sv.film_vu = true; G.sv.etape = "cellule"; G.sauve(); commence()
func _sep(n: int) -> String:
	var s := str(n); var o := ""
	for i in s.length():
		o += s[i]
		if (s.length() - i - 1) % 3 == 0 and i < s.length() - 1: o += " "
	return o
func but_bot() -> Variant:
	if chemin.is_empty(): return Vector3(0, 0, -14)
	var l: Array = chemin + [T_cor * Vector3(0, 0, -8), T_cor * Vector3(0, 0, -30)]
	while _ci < l.size() - 1 and heros.global_position.distance_to(l[_ci]) < 4.0: _ci += 1
	return l[_ci]
