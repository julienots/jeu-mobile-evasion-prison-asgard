class_name NivIle extends Niveau
# Le Cimetière des Cloches : monde ouvert, trois balises, cinq défis, huit souvenirs, le Sonneur
var L: Dictionary; var P: Dictionary; var balises := []; var souv := []; var defis := []; var defi := {}; var boss: Sonneur; var barriere: Node3D; var _etat := "libre"; var herbe: Node3D; var _ctx_f: Callable; var camps := []; var combat := 0.0; var _an_t := 0.0; var intro := false; var nuit := false; var ecume: Array = []
const SOUV := [["La première", "Ta première étoile était rousse. Tu l'as éteinte pour entendre si elle respirait."], ["Le nom", "Ils ont gratté ton nom sur chaque pierre d'Asgard. Il en reste la place vide."], ["Les Muettes", "Quatre cents cloches ont refusé de sonner ta condamnation. On les a enterrées ici."], ["La chute", "Tu es tombé une fois déjà. Le trou s'appelle la mer."], ["Le Sonneur", "Avant d'être juge, il fondait des cloches pour les enfants. Il ne s'en souvient plus."], ["Le Poing", "Ils ont pesé ton Poing. La balance est encore cassée."], ["La Lueur", "Je suis ce qui restait dans la dernière étoile. Tu m'as gardée dans ta main. Tu ne m'as pas éteinte."], ["Les soleils", "Chaque soleil brûle une part de toi. Éteins-les, et tu redeviens entier."]]
const TYPES := ["casse", "vagues", "carillon", "casse", "vagues"]; const NOMS := ["Briser avant l'écho", "Tenir le cercle", "Le carillon", "Briser avant l'écho", "Tenir le cercle"]
func _ready() -> void:
	L = Mats.json("ile_layout"); P = L.poi; sauve_pos = true; y_mort = -8; nuit = bool(G.sv.boss)
	monde(Color(.40, .46, .50), 1.0, Color(.40, .31, .22), .0030, Vector3(-.62, .50, -.60), Color(1, .84, .60), 2.0); _heure(1.0 if nuit else 0.0); c_poussiere = Color(.62, .54, .42)
	Mats.pose("ile", self, Vector3.ZERO, 0, 1, false); Mats.corps("ile", self); _props(); _herbe(); _mer()
	jetons_max = 2; var p := Mats.v(P.arrivee); var b := Mats.v(P.arrivee_regard) - p; var yaw := atan2(-b.x, -b.z); await get_tree().physics_frame; await get_tree().physics_frame
	var neuf: bool = G.sv.pos.is_empty(); if not neuf: p = Mats.v(G.sv.pos) + Vector3(0, .6, 0)
	else: p = sol(p) + Vector3(0, .05, 0)
	fais_heros(p, yaw); heros.h.set_pierre(1); heros.h.set_armure(1); heros.libere(); poussieres(Vector3.ZERO, Vector3(12, 5, 12), 70).reparent(heros, false)
	_balises(); _souvenirs(); _defis(); _camps(); _arene(); G.ui.ctx_appui.connect(func() -> void: if _ctx_f.is_valid() and G.ui.ctx != "": _ctx_f.call()); G.ui.montre = true; G.ui.mode = "jeu"; G.ui.bandes = 0; G.ambiance("amb_vent_ile", -9); G.musique("mus_nuit" if nuit else "mus_ile", 2.5); _objectif()
	if neuf and not G.test: _arrivee(p, yaw)
	elif neuf: G.ui.lieu("Le Cimetière des Cloches")
func _heure(k: float) -> void:
	# 0 : quatre soleils ; 1 : le premier est éteint
	soleils([Vector4(-.62, .50, -.60, 1.0 - k), Vector4(.35, .30, -1, 1), Vector4(1, .42, -.15, 1), Vector4(.55, .26, 1, 1)]); ciel.set_shader_parameter("jour", lerpf(.80, .50, k)); ciel.set_shader_parameter("horizon", Color(.60, .40, .21).lerp(Color(.34, .215, .13), k)); ciel.set_shader_parameter("zenith", Color(.085, .125, .130).lerp(Color(.040, .066, .074), k))
	env.ambient_light_color = Color(.40, .46, .50).lerp(Color(.32, .45, .50), k); env.ambient_light_energy = lerpf(1.05, 1.9, k); env.fog_light_color = Color(.40, .30, .20).lerp(Color(.15, .135, .115), k); env.fog_density = lerpf(.0030, .0045, k); soleil.light_energy = lerpf(2.7, 2.2, k); soleil.light_color = Color(1, .84, .60).lerp(Color(1, .66, .40), k)
	if k > .5: soleil.look_at_from_position(Vector3(1, .42, -.15), Vector3.ZERO)
# ------------------------------------------------ construction
func _props() -> void:
	var lots := {}; var casses := ["tombe_1", "tombe_2", "tombe_3", "cloche_petite", "pilier_brise"]; var id := 0
	for q in L.props:
		var a: String = q.a; var p := Mats.v(q.p); var B := Basis.from_euler(Vector3(deg_to_rad(q.get("rx", 0.0)), deg_to_rad(q.r), 0)).scaled_local(Vector3.ONE * float(q.s)); var T := Transform3D(B, p); id += 1
		if a.begins_with("tombe") or (a == "cloche_petite" and not q.has("rx") and p.y < 21 and false): _tombe_casse(a, T, float(q.s)); continue
		var k := "%s|%d|%d" % [a, int(floorf(p.x / 90)), int(floorf(p.z / 90))]; if not lots.has(k): lots[k] = []
		lots[k].append(T)
	for k in lots:
		var a: String = k.split("|")[0]; var grand: bool = a in ["anneau_geant", "arene_sol", "tour_ruine", "arche", "cloche_grande", "cloche_fendue", "cloche_enterree", "ph_falaise_a", "pont_chaine", "ph_buste"]
		for me: Array in _meshes(a):
			var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = me[0]; m.instance_count = lots[k].size(); for i in lots[k].size(): m.set_instance_transform(i, lots[k][i] * me[1])
			var n := MultiMeshInstance3D.new(); n.multimesh = m; add_child(n); n.visibility_range_end = 0.0 if grand else (75.0 if a in ["ph_rocher_c", "ph_souche"] else 170.0); n.set_meta("vr", n.visibility_range_end); if not grand: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if a != "ph_rocher_c" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if a in ["ph_rocher_c", "herbe", "anneau_geant"]: continue
		var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0; add_child(b)
		for T: Transform3D in lots[k]: for f in Mats.formes(a): var c := CollisionShape3D.new(); c.shape = f[0]; c.transform = T * f[1]; b.add_child(c)
	for q in L.props: if q.a == "lampadaire_or": lampes.append(Transform3D(Basis(Vector3.UP, deg_to_rad(q.r)), Mats.v(q.p)) * (Vector3(1.5, 3.9, 0) * float(q.s)))
	for i in 4: _lum.append(omni(Vector3(0, -50, 0), Color(1, .72, .36), 3.2, 12))
var lampes := []; var _lum: Array = []; static var _mc := {}
func _meshes(a: String) -> Array:
	if _mc.has(a): return _mc[a]
	var f := a; var seul := ""; if a.begins_with("tombe_"): f = "tombe"; seul = a.capitalize().replace(" ", "_")
	var s: Node3D = (load("res://assets/env/%s.glb" % f) as PackedScene).instantiate(); var o := []
	for mi: MeshInstance3D in Mats.maillages(s):
		if seul != "" and mi.name != seul: continue
		var me: ArrayMesh = mi.mesh.duplicate(); for i in me.get_surface_count(): var mt := me.surface_get_material(i); if mt and mt.resource_name.begins_with("M_"): me.surface_set_material(i, Mats.m(mt.resource_name))
		o.append([me, mi.transform if seul == "" else Transform3D(mi.transform.basis, Vector3.ZERO)])
	s.free(); _mc[a] = o; return o
func _tombe_casse(a: String, T: Transform3D, s: float) -> void:
	var c := Casse.new(); c.pv = 14; c.rayon = .8 * s; c.mat = "marbre"; c.vol = Vector3(1.2, 1.5, .8) * s; c.niveau = self; c.gain = 1 if randf() < .3 else 0; add_child(c); c.global_transform = T.orthonormalized(); c.collision_layer = 1; c.collision_mask = 0; c.add_to_group("frappable")
	for me: Array in _meshes(a): var m := MeshInstance3D.new(); m.mesh = me[0]; m.transform = Transform3D(Basis().scaled(Vector3.ONE * s), Vector3.ZERO) * me[1]; m.visibility_range_end = 130; c.add_child(m); var b := CollisionShape3D.new(); var bx := BoxShape3D.new(); var ab := m.mesh.get_aabb(); bx.size = ab.size * s; b.shape = bx; b.position = m.transform * ab.get_center(); c.add_child(b)
func _herbe() -> void:
	herbe = Node3D.new(); add_child(herbe); var g := {}; var me: Mesh = _meshes("herbe")[0][0]
	for q in L.herbe: var k := Vector2i(int(floorf(q[0] / 36)), int(floorf(q[2] / 36))); if not g.has(k): g[k] = []
	for q in L.herbe: g[Vector2i(int(floorf(q[0] / 36)), int(floorf(q[2] / 36)))].append(q)
	for k in g:
		var A: Array = g[k]; var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = me; m.instance_count = A.size() * 2; var o := Vector3((k.x + .5) * 36, 0, (k.y + .5) * 36)
		for i in A.size() * 2: var q: Array = A[i / 2]; var d := Vector3.ZERO if i % 2 == 0 else Vector3(randf_range(-.9, .9), -.06, randf_range(-.9, .9)); var s: float = q[3] * randf_range(.8, 1.2) * .95; m.set_instance_transform(i, Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3(s * 1.25, s, s * 1.25)), Vector3(q[0], q[1], q[2]) + d - o))
		var n := MultiMeshInstance3D.new(); n.multimesh = m; n.position = o; n.cast_shadow = 0; n.visibility_range_end = 72; n.visibility_range_end_margin = 8; herbe.add_child(n)
	qualite(int(G.rg.qualite))
func qualite(q: int) -> void:
	super(q); if herbe: for n: MultiMeshInstance3D in herbe.get_children(): n.visibility_range_end = [34.0, 60.0, 95.0][q]; n.multimesh.visible_instance_count = int(n.multimesh.instance_count * [.5, .85, 1.0][q])
func _mer() -> void:
	# mer de nuages sous l'île
	var m := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(2600, 2600); m.mesh = p; var s := ShaderMaterial.new(); s.shader = load("res://shaders/nuages.gdshader"); s.set_shader_parameter("bruit", Fx.bruit()); m.material_override = s; m.position.y = -34; m.cast_shadow = 0; add_child(m); nuages = s
var nuages: ShaderMaterial
# ------------------------------------------------ balises
func _balises() -> void:
	for i in 3:
		var l: Dictionary = P.lieux[i]; var p := sol(Mats.v(l.p)); var n := Node3D.new(); add_child(n); n.position = p; var cl := Mats.pose("cloche_petite", n, Vector3(0, 1.5, 0), i, 1.7, false); var pil := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 1.5; cy.bottom_radius = 1.9; cy.height = 1.5; cy.radial_segments = 24; pil.mesh = cy; pil.material_override = Mats.m("marbre"); pil.position.y = .74; n.add_child(pil); var sb := StaticBody3D.new(); sb.collision_layer = 1; var cs := CollisionShape3D.new(); var cc := CylinderShape3D.new(); cc.radius = 1.8; cc.height = 4; cs.shape = cc; cs.position.y = 2; sb.add_child(cs); n.add_child(sb)
		var b := {"n": n, "p": p, "i": i, "nom": l.nom, "eteinte": i in _ints(G.sv.balises), "cl": cl}; balises.append(b)
		if not b.eteinte: var f := MeshInstance3D.new(); var fm := CylinderMesh.new(); fm.top_radius = 2.6; fm.bottom_radius = 1.1; fm.height = 150; fm.cap_top = false; fm.cap_bottom = false; f.mesh = fm; var s := ShaderMaterial.new(); s.shader = load("res://shaders/pilier.gdshader"); s.set_shader_parameter("bruit", Fx.bruit()); f.material_override = s; f.position.y = 77; f.cast_shadow = 0; n.add_child(f); b.f = f; b.l = omni(Vector3(0, 4.5, 0), Color(1, .78, .42), 5, 16, n)
func _ints(a: Array) -> Array: return a.map(func(x: Variant) -> int: return int(x))
func _eteint(b: Dictionary) -> void:
	G.ui.ctx = ""; _etat = "scene"; heros.actif = false; heros.fige("Spell_Simple_Enter", .2); var u: Vector3 = b.p - heros.global_position; heros.rotation.y = atan2(-u.x, -u.z); heros.cap = heros.rotation.y; G.ui.bandes = 1; var hp := heros.global_position; var side := u.normalized().cross(Vector3.UP); cam.plan(hp - u.normalized() * 4.2 + side * 3.4 + Vector3(0, 1.7, 0), b.p + Vector3(0, 3.6, 0), 52); G.son("lueur_absorption", null, 3, .8); G.musique("", .8)
	var s: ShaderMaterial = b.f.material_override; create_tween().tween_method(func(k: float) -> void: s.set_shader_parameter("force", k), 1.0, 2.4, 1.2); await attend(1.2); heros.h.joue("Spell_Simple_Shoot", .1, .7); G.son("soleil_eteint", null, 0, 1.4); G.tremble(.8, 150); var t := create_tween(); t.tween_property(b.f, "scale", Vector3(.02, 1, .02), .55).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN); t.parallel().tween_property(b.l, "light_energy", 0.0, .5)
	for i in 10: Fx.fumee(self, b.p + Vector3(0, 2 + i * .7, 0), 3, 1.5, Color(.04, .035, .03), 1.3, 2.5, .5, .3, 0, .8)
	await attend(.6); if not vivant: return
	b.f.queue_free(); b.eteinte = true; G.sv.balises.append(b.i); heros.h.set_lueur(3); create_tween().tween_method(heros.h.set_lueur, 3.0, 1.0, 1.5); G.son("cloche_grave", null, 2, .7); G.ui.lieu(b.nom + " s'est tue"); _gagne(5); heros.pv = float(G.sv.pv_max); await attend(1.8); G.ui.bandes = 0; cam.place(heros.rotation.y); cam.rends(1.0); heros.libere(); _etat = "libre"; G.musique("mus_ile", 3); G.sauve(); G.son("sauvegarde", null, -5); _objectif()
	if G.sv.balises.size() >= 3: _ouvre_arene()
	await attend(2.0); if vivant and _etat == "libre": _represailles(b.p)
func _represailles(p: Vector3) -> void:
	# les juges répondent : une escouade arrive pendant qu'il a de quoi l'accueillir
	var n: int = G.sv.balises.size(); var L_: Array = [["lance", "lance", "bouclier", "lance"], ["lance", "bouclier", "lance", "lanceur", "lance"], ["colosse", "lance", "bouclier", "lance", "lanceur", "lance"]][clampi(n, 1, 3) - 1]; var hp := heros.global_position; var u := p - hp; u.y = 0; u = u.normalized() if u.length() > 1 else Vector3.FORWARD; G.son("corne_drakkar" if G.a_son("corne_drakkar") else "cloche_moyenne", p, 6)
	for i in L_.size():
		var q := Vector3.INF
		for e in 14: var a: float = i * TAU / L_.size() + e * .45; var x := sol(hp + Vector3(cos(a), 0, sin(a)) * (11.0 + e * .4)); if absf(x.y - hp.y) < 2.2 and _voie(hp, x): q = x; break
		if q == Vector3.INF: continue
		var g := Garde.cree(L_[i], q + Vector3(0, .1, 0), atan2(q.x - hp.x, q.z - hp.z), self); gardes.append(g); g.tombe.connect(_tombe_repr); g.eveille = true; g.change("approche"); CosFx.eclair(self, q + Vector3(0, 2, 0), 5, Color(1, .82, .45), .5, 1.0); Fx.fumee(self, q, 8, 2.0, c_poussiere, 1.2, 3, 1.0, .2, 0, .4); await attend(.22); if not vivant: return
func _tombe_repr(g: Node) -> void: gardes.erase(g); _gagne(1)
func _voie(a: Vector3, b: Vector3) -> bool: var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a + Vector3(0, 1.4, 0), b + Vector3(0, 1.4, 0), 1)); return r.is_empty()
func _gagne(n: int) -> void:
	var a := int(G.sv.eclats); G.sv.eclats = a + n
	for s in [8, 18, 30, 45]: if a < s and a + n >= s: G.sv.pv_max = float(G.sv.pv_max) + 15; G.sv.force = float(G.sv.force) + .12; heros.pv = float(G.sv.pv_max); G.ui.astuce_("Ta lueur grandit : plus de vie, plus de force.", 4.5); G.son("ui_valide", null, 0); heros.h.set_lueur(3); create_tween().tween_method(heros.h.set_lueur, 3.0, 1.0, 1.5)
func _objectif() -> void:
	var n: int = G.sv.balises.size(); G.ui.objectif_("Va au bout du monde, à l'ouest" if nuit else ("Éteins les balises des juges  %d / 3" % n if n < 3 else "Va prendre ton Poing au Sonneur"))
# ------------------------------------------------ souvenirs, défis, camps
func _souvenirs() -> void: for i in P.souvenirs.size(): var p := sol(Mats.v(P.souvenirs[i])) + Vector3(0, 1.7, 0); var pris: bool = i in _ints(G.sv.souvenirs); souv.append({"p": p, "i": i, "pris": pris, "n": null if pris else lueur(p, 1.25)}); if not pris: omni(Vector3.ZERO, Color(.95, .88, .75), 1.4, 6, souv[i].n)
func _ecoute(s: Dictionary) -> void:
	G.ui.ctx = ""; s.pris = true; G.sv.souvenirs.append(s.i); (s.n as Node).queue_free(); G.son("lueur_absorption", null, 0, 1.2); G.musique("mus_souvenir", .6, false); heros.h.set_lueur(2.4); create_tween().tween_method(heros.h.set_lueur, 2.4, 1.0, 1.5); G.ui.lieu(SOUV[s.i][0]); G.sous_titre.emit(SOUV[s.i][1], 7.5); _gagne(1); G.sauve(); await attend(6); if vivant and _etat != "boss": G.musique("mus_nuit" if nuit else "mus_ile", 3)
func _defis() -> void:
	for i in P.defis.size():
		var p := sol(Mats.v(P.defis[i])); var fait: bool = i in _ints(G.sv.defis); var m := Fx_cercle(p, 3.2, Color(.93, .87, .74) if not fait else Color(.25, .5, .46)); defis.append({"p": p, "i": i, "fait": fait, "n": m})
func Fx_cercle(p: Vector3, r: float, c: Color) -> MeshInstance3D: var mi := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2.ONE * r * 2; mi.mesh = pl; var m := ShaderMaterial.new(); m.shader = load("res://shaders/rayon.gdshader"); m.set_shader_parameter("mode", 1.0); m.set_shader_parameter("bruit", Fx.bruit()); m.set_shader_parameter("couleur", c); m.set_shader_parameter("force", 1.3); m.set_shader_parameter("t", .9); mi.material_override = m; mi.cast_shadow = 0; add_child(mi); mi.position = p + Vector3(0, .25, 0); return mi
func _lance_defi(d: Dictionary) -> void:
	G.ui.ctx = ""; var ty: String = TYPES[d.i]; defi = {"d": d, "ty": ty, "t": 0.0, "L": [], "n": 0, "v": 0}; G.ui.lieu(NOMS[d.i]); G.son("cloche_moyenne", null, 0); var p: Vector3 = d.p
	match ty:
		"casse":
			defi.t = 32.0; for i in 8: var a := i * TAU / 8 + randf_range(-.2, .2); var q := sol(p + Vector3(cos(a), 0, sin(a)) * (7.0 + 5.0 * (i % 3))); var c := Casse.cree("cloche_petite", q, a, 1.25, self, 10, .9, "or", Vector3(1.4, 1.9, 1.4)); c.son = "cloche_moyenne"; defi.L.append(c); c.au_bris = func(_x: Node) -> void: defi.n = int(defi.get("n", 0)) + 1
			G.ui.astuce_("Brise les huit cloches avant la fin de l'écho.", 4)
		"vagues": defi.t = 9999.0; G.ui.astuce_("Trois vagues. Reste debout.", 4); _vague_defi()
		"carillon":
			defi.t = 75.0; defi.ordre = [0, 1, 2, 3]; defi.ordre.shuffle(); defi.lu = false; for i in 4: var a := i * TAU / 4 + .4; var q := sol(p + Vector3(cos(a), 0, sin(a)) * 7.5); var c := Casse.cree("cloche_petite", q, a, 1.5, self, 1e9, 1.0, "or", Vector3(1.6, 2.2, 1.6)); c.remove_from_group("frappable"); var K := Carillon.new(); K.i = i; K.niv = self; K.rayon = 1.0; add_child(K); K.global_position = q; K.add_to_group("frappable"); defi.L.append(c); defi.L.append(K)
			G.ui.astuce_("Écoute l'ordre, puis frappe les cloches.", 5); _montre_carillon()
class Carillon extends Node3D:
	var i := 0; var niv: NivIle; var rayon := 1.0; var etat := "vif"
	func frappe(_d: float, _de: Vector3, _ty: String) -> bool: niv.sonne(i, global_position); return true
func _montre_carillon() -> void:
	await attend(1.4); for i in defi.get("ordre", []): if defi.is_empty() or not vivant: return
	for i in defi.get("ordre", []): var K: Node3D = defi.L[i * 2 + 1]; G.son("cloche_moyenne", K.global_position, 6, .8 + i * .14, 0); Fx.lumiere(self, K.global_position + Vector3(0, 2, 0), Color(1, .8, .4), 9, 9, .7); Fx.onde(self, K.global_position, 3, Color(1, .8, .4), .6); await attend(.85); if defi.is_empty(): return
	defi.lu = true
func sonne(i: int, p: Vector3) -> void:
	if defi.is_empty() or not defi.get("lu", false): return
	G.son("cloche_moyenne", p, 6, .8 + i * .14, 0); Fx.onde(self, p, 3, Color(1, .8, .4), .5)
	if defi.ordre[defi.n] == i: defi.n += 1; Fx.lumiere(self, p + Vector3(0, 2, 0), Color(.95, .9, .8), 7, 8, .5)
	elif defi.n > 0 and defi.ordre[defi.n - 1] == i: pass
	else: defi.n = 0; defi.lu = false; G.son("ui_retour"); G.ui.astuce_("Faux. Écoute encore.", 2.5); _montre_carillon()
func _vague_defi() -> void:
	var V := [["lance", "lance"], ["bouclier", "lance", "lanceur"], ["colosse", "lance"]]; if nuit: V = [["lance", "bouclier", "lance"], ["bouclier", "lanceur", "lanceur"], ["colosse", "colosse"]]
	var p: Vector3 = defi.d.p; var A: Array = V[defi.v]; for i in A.size(): var a := i * TAU / A.size() + randf(); var q := sol(p + Vector3(cos(a), 0, sin(a)) * 9); Fx.fumee(self, q + Vector3(0, 1, 0), 10, 1.8, Color(1, .72, .32), 1, 3, .6, .8, .8, .5); var g := garde(A[i], q + Vector3(0, .1, 0)); g.set_meta("defi", true); g.poste = p; g.reveille(false); defi.L.append(g)
func _suit_defi(dt: float) -> void:
	defi.t -= dt; var ty: String = defi.ty; var ok := false; var d: Dictionary = defi.d
	if ty == "casse": G.ui.objectif = "Cloches  %d / 8     %d s" % [defi.n, ceili(defi.t)]; G.ui._obj_t = 1.0; ok = defi.n >= 8
	elif ty == "carillon": G.ui.objectif = "Carillon  %d / 4     %d s" % [defi.n, ceili(defi.t)]; G.ui._obj_t = 1.0; ok = defi.n >= 4
	else:
		G.ui.objectif = "Vague  %d / 3" % (defi.v + 1); G.ui._obj_t = 1.0; var viv := 0; for g in defi.L: if is_instance_valid(g) and g.etat != "mort": viv += 1
		if viv == 0: defi.v += 1; defi.L.clear(); if defi.v >= 3: ok = true
		else: _vague_defi()
	var perdu: bool = defi.t <= 0 or heros.etat == "mort" or heros.global_position.distance_to(d.p) > 60
	if not ok and not perdu: return
	for x in defi.L: if is_instance_valid(x): x.queue_free()
	if ok: d.fait = true; G.sv.defis.append(d.i); ((d.n as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("couleur", Color(.25, .5, .46)); G.ui.lieu("Réussi"); G.son("ui_valide", null, 3); G.musique("mus_victoire", .3, false); _gagne(5); G.sauve(); get_tree().create_timer(6, false).timeout.connect(func() -> void: if vivant and _etat != "boss": G.musique("mus_nuit" if nuit else "mus_ile", 2))
	elif heros.etat != "mort": G.ui.lieu("Raté"); G.son("ui_retour", null, 2)
	defi = {}; _objectif()
func _camps() -> void:
	for i in P.camps.size():
		var c: Dictionary = P.camps[i]; var fait: bool = i in _ints(G.sv.camps) and not nuit; camps.append({"i": i, "p": Mats.v(c.p), "n": int(c.n), "fait": fait, "g": [], "la": false})
func _peuple(c: Dictionary) -> void:
	c.la = true; var L_: Array = [["lance", "lance", "bouclier", "lanceur"], ["lance", "bouclier", "lanceur", "colosse"]][int(nuit or c.n >= 4)]; if c.i == 0: L_ = ["lance", "lance"]
	for k in c.n:
		var a: float = k * TAU / c.n + c.i; var q := sol(c.p + Vector3(cos(a), 0, sin(a)) * (3.5 + k)); var r := []
		if k == 0:
			for z in 3: r.append(sol(c.p + Vector3(cos(a + z * 2.1), 0, sin(a + z * 2.1)) * 9))
		c.g.append(garde(L_[k % L_.size()], q + Vector3(0, .15, 0), randf() * TAU, r))
func _suit_camps() -> void:
	var hp := heros.global_position
	for c in camps:
		if c.fait: continue
		var d: float = hp.distance_to(c.p)
		if not c.la and d < 78: _peuple(c)
		elif c.la:
			var v := 0; for g in c.g: if is_instance_valid(g) and g.etat != "mort": v += 1
			if d > 150 and v > 0 and _etat == "libre":
				# loin : le camp se rendort, on libère la mémoire
				var loin := true; for g in c.g: if is_instance_valid(g) and g.etat != "mort" and g.global_position.distance_to(hp) < 70: loin = false
				if loin:
					for g in c.g: if is_instance_valid(g): gardes.erase(g); g.queue_free()
					c.g = []; c.la = false; continue
			if v == 0: c.fait = true; if not nuit: G.sv.camps.append(c.i)
			if v == 0: _gagne(1); heros.pv = minf(float(G.sv.pv_max), heros.pv + 25); G.sauve(); G.son("sauvegarde", null, -5)
# ------------------------------------------------ boucle
func _physics_process(dt: float) -> void:
	if heros == null: return
	var hp := heros.global_position; _an_t -= dt; (Mats.m("herbe") as ShaderMaterial).set_shader_parameter("heros", hp)
	if not defi.is_empty(): _suit_defi(dt)
	if _an_t <= 0:
		_an_t = .25; _suit_camps(); _lumieres(hp); _reperes(hp); var c := false; for g in gardes: if is_instance_valid(g) and g.eveille and g.global_position.distance_to(hp) < 30: c = true
		combat = 5.0 if c else combat - .25
		if _etat == "libre" and defi.is_empty(): if combat > 4.9 and G.mus_nom != "mus_combat": G.musique("mus_combat", .8)
		elif combat < 0 and G.mus_nom == "mus_combat" and _etat == "libre" and defi.is_empty(): G.musique("mus_nuit" if nuit else "mus_ile", 3.5)
	_contexte(hp); if boss == null and barriere == null and G.sv.balises.size() >= 3 and not nuit and _etat == "libre" and hp.distance_to(Mats.v(P.arene)) < 22: _boss()
func _lumieres(hp: Vector3) -> void: lampes.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(hp) < b.distance_squared_to(hp)); for i in 4: _lum[i].position = lampes[i]
func _contexte(hp: Vector3) -> void:
	var c := ""; var nom := ""
	if _etat == "libre" and heros.etat == "libre":
		for b in balises: if not b.eteinte and hp.distance_to(b.p) < 5.2: if _garde_pres(b.p, 26): G.ui.astuce_("Les gardes d'abord.", .4)
		else: c = "eteindre"; nom = "Éteindre"; _ctx_f = _eteint.bind(b)
		for s in souv: if not s.pris and hp.distance_to(s.p) < 3.6: c = "main"; nom = "Écouter"; _ctx_f = _ecoute.bind(s)
		if defi.is_empty(): for d in defis: if not d.fait and hp.distance_to(d.p) < 3.6 and c == "": c = "cible"; nom = NOMS[d.i]; _ctx_f = _lance_defi.bind(d)
		if nuit and c == "" and hp.distance_to(_bout()) < 9.0: c = "esquive"; nom = "Tomber"; _ctx_f = _tombe_du_monde
	G.ui.ctx = c; G.ui.ctx_nom = nom
func _garde_pres(p: Vector3, r: float) -> bool:
	for g in gardes: if is_instance_valid(g) and g.etat != "mort" and g.global_position.distance_to(p) < r: return true
	return false
func _reperes(hp: Vector3) -> void:
	var R := []; if _etat != "boss": for b in balises: if not b.eteinte: R.append({"p": b.p + Vector3(0, 5, 0), "c": Color("c9973f"), "min": 12.0})
	if G.sv.balises.size() >= 3 and not nuit and boss == null: R.append({"p": Mats.v(P.arene) + Vector3(0, 4, 0), "c": Color("c9973f"), "min": 14.0})
	if nuit: R.append({"p": _bout() + Vector3(0, 4, 0), "c": Color("ede3cf"), "min": 10.0})
	for d in defis: if not d.fait and hp.distance_to(d.p) < 85 and defi.is_empty() and _etat == "libre": R.append({"p": d.p + Vector3(0, 2.5, 0), "min": 6.0, "sec": true})
	for s in souv: if not s.pris and hp.distance_to(s.p) < 45 and _etat == "libre": R.append({"p": s.p, "c": Color("3f8f83"), "min": 6.0, "sec": true})
	G.ui.reperes = R
func _bout() -> Vector3: return Mats.v(P.ancrage_pont_suivant) + Vector3(17.5, .6, 0) # le dernier sol avant le vide, à l'ouest
func _tombe_du_monde() -> void:
	# là où le pont s'arrête, le chapitre II commence
	if _etat != "libre": return
	_etat = "scene"; G.ui.ctx = ""; G.ui.montre = false; G.ui.bandes = 1; heros.actif = false; heros.fige("Idle_Loop"); var p := heros.global_position; var o := Vector3(-1, 0, 0); heros.cap = PI * .5; heros.rotation.y = PI * .5; G.musique("", 1.5); G.son("lueur_souffle", null, 0, .7)
	cam.plan(p - o * 6.5 + Vector3(0, 3.6, 1.8), p + o * 30 + Vector3(0, 3, 0), 52); await attend(2.4); if not vivant: return
	G.sv.cine = "f1"; G.sv.etape = "cine"; G.sauve(); get_parent().aller("cine")
func matiere(p: Vector3) -> String:
	if p.distance_to(Mats.v(P.arene)) < 26: return "pierre"
	for b in balises: if p.distance_to(b.p) < 9: return "pierre"
	return "herbe"
func journal() -> Array:
	var a := [["Le Cimetière des Cloches", 1], ["Balises éteintes : %d / 3" % G.sv.balises.size(), 0], ["Défis réussis : %d / 5" % G.sv.defis.size(), 0], ["Souvenirs : %d / 8" % G.sv.souvenirs.size(), 0], ["Éclats d'étoile : %d" % int(G.sv.eclats), 0]]
	for i in _ints(G.sv.souvenirs): a.append([SOUV[i][0], 1]); a.append([SOUV[i][1], 2])
	return a
# ------------------------------------------------ arrivée
func _arrivee(p: Vector3, yaw: float) -> void:
	_etat = "scene"; G.ui.montre = false; G.ui.bandes = 1; heros.actif = false; heros.fige("Jump_Loop", 0); heros.freeze_y = true; heros.collision_mask = 0; heros.global_position = p + Vector3(0, 95, 30); heros.reset_physics_interpolation(); var f := -Basis(Vector3.UP, yaw).z; cam.plan(p + Vector3(9, 2.2, 7), p + Vector3(0, 60, 10), 60); G.son("ruee", null, 2, .5); var t := create_tween(); t.tween_property(heros, "global_position", p, 1.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t.parallel().tween_property(cam, "cl", p + Vector3(0, 2, 0), 1.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for i in 14: await attend(.13); Fx.fumee(self, heros.global_position + Vector3(0, 2, 0), 3, 2.2, Color(.05, .045, .04), 1.2, 1, .4, .3, 0, .8)
	await t.finished if t.is_running() else attend(.01); heros.freeze_y = false; heros.collision_mask = 5; heros.h.joue("NinjaJump_Land", .02, .55, true); G.son("mur_explosion", null, 4); G.son("onde_choc", null, 3); G.tremble(1.4, 350); G.arret(.1); Fx.onde(self, p, 11, Color(.95, .88, .74), .8); Fx.fumee(self, p, 40, 3.4, c_poussiere, 2.6, 11, 1.6, .2, 0, .55); Fx.debris(self, p + Vector3(0, .6, 0), "falaise", 22, Vector3(1.5, .3, 1.5), Vector3(0, 9, 0), .7); Fx.eclats(self, p, 50, "falaise", 12, .3)
	await attend(2.2); heros.h.joue("Idle_Loop", .9); cam.plan(p - f * 7 + Vector3(-2.6, 3.4, 0), p + f * 40 + Vector3(0, 4, 0), 58); G.ui.lieu("Le Cimetière des Cloches"); await attend(3.2); G.voix("lueur_7", "Le Sonneur garde ton Poing. Va le reprendre."); await attend(2.6); G.ui.bandes = 0; cam.place(yaw); cam.rends(1.4); heros.libere(); G.ui.montre = true; _etat = "libre"; _objectif(); G.ui.astuce_("Les colonnes de lumière sont les balises des juges. Éteins-les.", 6); G.sauve()
# ------------------------------------------------ arène
func _arene() -> void:
	if nuit: return
	boss_socle = sol(Mats.v(P.boss)) ; if G.sv.balises.size() >= 3: return
	barriere = Node3D.new(); add_child(barriere); var c := Mats.v(P.arene); var m := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = P.arene_rayon + .5; cy.bottom_radius = P.arene_rayon + .5; cy.height = 22; cy.cap_top = false; cy.cap_bottom = false; cy.radial_segments = 64; m.mesh = cy; var s := ShaderMaterial.new(); s.shader = load("res://shaders/pilier.gdshader"); s.set_shader_parameter("bruit", Fx.bruit()); s.set_shader_parameter("force", .30); s.set_shader_parameter("mur", 1.0); m.material_override = s; m.cast_shadow = 0; barriere.add_child(m); m.global_position = c + Vector3(0, 9, 0); var b := StaticBody3D.new(); b.collision_layer = 1; barriere.add_child(b)
	for i in 24: var a := i * TAU / 24; var q := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(.6, 26, 7.6); q.shape = bx; b.add_child(q); q.global_position = c + Vector3(cos(a), 0, sin(a)) * (P.arene_rayon + .5) + Vector3(0, 9, 0); q.rotation.y = -a
var boss_socle := Vector3.ZERO
func _ouvre_arene() -> void:
	if barriere == null: return
	_etat = "scene"; heros.actif = false; heros.fige("Idle_Loop"); G.ui.montre = false; G.ui.bandes = 1; var c := Mats.v(P.arene); await G.ui.fondu(1, .5); cam.plan(c + Vector3(26, 16, 52), c + Vector3(0, 6, 0), 50); G.ui.fondu(0, .5); await attend(1.3); G.son("cloche_grave", null, 6, .7); G.son("soleil_eteint", null, 0, 1.2); G.tremble(.8, 120); var m := barriere.get_child(0) as MeshInstance3D; var t := create_tween(); t.tween_property(m, "scale:y", .01, 1.4).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN); await attend(2.6); barriere.queue_free(); barriere = null; await G.ui.fondu(1, .5); cam.place(heros.rotation.y); cam.cine = false; G.ui.fondu(0, .6); heros.libere(); G.ui.montre = true; G.ui.bandes = 0; _etat = "libre"; _objectif()
func _boss() -> void:
	_etat = "scene"; defi = {}; for g in gardes.duplicate(): if is_instance_valid(g): g.queue_free()
	gardes.clear(); jetons = 0; G.sauve(); var c := Mats.v(P.arene); boss = Sonneur.new(); boss.niveau = self; boss.centre = c; boss.R = float(P.arene_rayon) - 1.0; add_child(boss); boss.global_position = boss_socle + Vector3(0, .05, 0); boss.rotation.y = PI; boss.reset_physics_interpolation(); heros.actif = false; heros.fige("Idle_Loop", .3); var u: Vector3 = boss.global_position - heros.global_position; heros.rotation.y = atan2(-u.x, -u.z); heros.cap = heros.rotation.y; G.ui.montre = false; G.ui.bandes = 1; G.musique("", .8); cam.plan(boss.global_position + Vector3(4.5, 1.4, 8.5), boss.global_position + Vector3(0, 4.6, 0), 46); G.son("cloche_grave", null, 5, .6); await attend(1.3); boss.h.joue("Idle_Rail_Call", .4, .8); G.voix("boss_1", "Le rocher s'est levé. Sonnez !"); create_tween().tween_property(cam, "cp", boss.global_position + Vector3(-3.0, 1.0, 7.0), 3.4).set_trans(Tween.TRANS_SINE); await attend(1.6); G.son("cloche_boss_onde", null, 6); G.tremble(1.0, 250); Fx.onde(self, boss.global_position, 20, Color(1, .76, .4), 1.1); G.ui.lieu("Le Sonneur"); await attend(2.2); if not vivant: return
	G.ui.titre_lieu = ""; _cloture(true); cam.place(heros.rotation.y); cam.cadre = boss; cam.dist = 8.2; cam.rends(1.1); heros.libere(); G.ui.montre = true; G.ui.bandes = 0; G.ui.boss = boss; G.ui.boss_nom = "Le Sonneur, premier juge"; G.ui.objectif_("Reprends ton Poing"); G.musique("mus_boss", .5); _etat = "boss"; boss.vaincu.connect(_victoire); heros.mort.connect(func() -> void: G.sv.aide = mini(4, int(G.sv.get("aide", 0)) + 1); G.sauve()); boss.commence(); G.ui.astuce_(["Saute par-dessus les ondes.", "Quand son marteau s'allume, esquive.", "Pare sa charge : il s'ouvre, et là tu frappes.", "Souffle plein ? Éruption."][int(G.sv.get("aide", 0)) % 4], 6)
var _clo: StaticBody3D
func _cloture(on: bool) -> void:
	if not on: if _clo: _clo.queue_free(); _clo = null
	if not on: return
	_clo = StaticBody3D.new(); _clo.collision_layer = 1; add_child(_clo); var c := Mats.v(P.arene); for i in 24: var a := i * TAU / 24; var q := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(.6, 26, 7.6); q.shape = bx; _clo.add_child(q); q.global_position = c + Vector3(cos(a), 0, sin(a)) * (P.arene_rayon - .3) + Vector3(0, 9, 0); q.rotation.y = -a
func _victoire() -> void:
	_etat = "scene"; for g in gardes.duplicate(): if is_instance_valid(g): g.change("mort")
	heros.actif = false; heros.invuln = 99; G.ui.montre = false; G.ui.bandes = 1; G.ui.boss = null; G.ui.titre_lieu = ""; G.ralenti = .3; G.tremble(1.2, 300); G.musique("", .4); G.son("cloche_grave", null, 6, .5); cam.cadre = null; cam.dist = 6.4; var bp: Vector3 = boss.global_position; var u: Vector3 = (heros.global_position - bp); u.y = 0; u = u.normalized(); cam.plan(bp + u * 9 + Vector3.UP.cross(u) * 4 + Vector3(0, 1.6, 0), bp + Vector3(0, 3.6, 0), 48); boss.h.joue("Death01", .3, .75, true); await get_tree().create_timer(1.2, true, false, true).timeout; G.ralenti = 1.0; heros.fige("Idle_Loop", .3); G.voix("boss_mort", "Mon soleil."); await attend(2.4); if not vivant: return
	# le soleil s'éteint
	create_tween().tween_method(func(k: float) -> void: boss.h.set_p("dissol", k), 0.0, 1.0, 2.6); Fx.etincelles(self, bp + Vector3(0, 1, 0), 60, Color(1, .75, .35), 7); var s := Vector3(-.62, .50, -.60).normalized(); var hp := heros.global_position; cam.plan(hp - s * Vector3(1, 0, 1) * 7.5 + Vector3(1.8, 1.0, 0), hp + s * 40 + Vector3(0, 2, 0), 50); heros.rotation.y = atan2(-s.x, -s.z); heros.cap = heros.rotation.y; heros.h.joue("Spell_Simple_Idle_Loop", .6); G.son("soleil_eteint", null, 5); await attend(3.2); var t := create_tween(); t.tween_method(_heure, 0.0, 1.0, 1.6).set_trans(Tween.TRANS_EXPO); G.tremble(1.0, 400); await attend(1.8); G.musique("mus_victoire", .3, false); G.voix("lueur_6", "Un soleil de moins."); heros.h.set_lueur(4); create_tween().tween_method(heros.h.set_lueur, 4.0, 1.0, 4.0); await attend(3.0)
	G.sv.boss = true; nuit = true; G.sv.force = float(G.sv.force) + .4; G.sv.pv_max = float(G.sv.pv_max) + 25; heros.pv = float(G.sv.pv_max); boss.queue_free(); _cloture(false); G.ui.lieu("Tu as repris ton Poing"); cam.plan(hp + s * Vector3(1, 0, 1) * 4.6 + Vector3(1.2, 1.4, 0), hp + Vector3(0, 2.3, 0), 44); await attend(4.2); if not vivant: return
	G.sauve(); G.ui.bandes = 0; cam.place(heros.rotation.y); cam.rends(1.5); heros.libere(); heros.invuln = 0; G.ui.montre = true; _etat = "libre"; camps.clear(); _camps(); G.musique("mus_nuit", 2); _objectif(); G.ui.astuce_("Ton troisième coup fend maintenant l'air. Trois soleils brûlent encore, au-delà du bord du monde.", 8)
var _as: AStar3D; var _ch_b: Array = []; var _ch_but := Vector3.INF
func but_bot() -> Variant:
	# joueur automatique : suit les sentiers jusqu'au prochain objectif
	var but := Mats.v(P.arene); for b in balises: if not b.eteinte: but = b.p; break
	if nuit:
		but = _bout()
		if not G.sv.get("_bout", false): for x in defis + souv: if not x.get("fait", false) and not x.get("pris", false): but = x.p; break
	var hp := heros.global_position
	if defi.get("ty", "") == "casse":
		var m := 1e9
		for x in defi.L: if is_instance_valid(x) and x.etat != "mort" and hp.distance_to(x.global_position) < m: m = hp.distance_to(x.global_position); but = x.global_position
		return but
	if hp.distance_to(but) < 16: return but
	if _as == null:
		_as = AStar3D.new(); var id := 0
		for l in P.sentiers:
			for i in l.size():
				_as.add_point(id, Mats.v(l[i]))
				if i > 0: _as.connect_points(id - 1, id)
				id += 1
		for a in id: for b in range(a + 1, id): if _as.get_point_position(a).distance_to(_as.get_point_position(b)) < 11.0: _as.connect_points(a, b)
	if _ch_but != but or _ch_b.is_empty(): _ch_but = but; _ch_b = Array(_as.get_point_path(_as.get_closest_point(hp), _as.get_closest_point(but))); _ch_b.append(but)
	var bi := 0; var bd := 1e9
	for i in _ch_b.size(): var q: float = hp.distance_to(_ch_b[i]); if q < bd: bd = q; bi = i
	if bd > 30: _ch_b.clear(); return but
	return _ch_b[mini(_ch_b.size() - 1, bi + 1)]
