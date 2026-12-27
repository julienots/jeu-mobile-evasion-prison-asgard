class_name Monde extends Node3D
# Un monde : bouclier tenu par trois ancres, croûte qui se fend, puis éclate en quarante morceaux
signal ouvert(m); signal detruit(m)
const G_ := {"verre": [Color(.32, .80, .66), Color(.75, 1, .86), Color(.70, 1, .82), .45], "jardin": [Color(.40, .72, .72), Color(1, .5, .2), Color(1, .72, .36), .8], "braise": [Color(1, .42, .14), Color(1, .40, .09), Color(1, .55, .18), .9], "cuivre": [Color(.90, .55, .28), Color(1, .5, .2), Color(1, .60, .22), .85], "marbre": [Color(1, .92, .76), Color(1, .76, .36), Color(1, .80, .42), .5], "os": [Color(.92, .84, .66), Color(1, .7, .4), Color(1, .72, .36), .9]}
var R := 90.0; var nom := ""; var type := "verre"; var etat := "clos"; var ancres: Array = []; var pv := 100.0; var id := 0; var niv: Node; var m: ShaderMaterial; var mc: ShaderMaterial; var corps_: MeshInstance3D; var ecu: MeshInstance3D; var me: ShaderMaterial; var fissure := 0.0; var _fi := 0.0; var props: Array = []; var teinte := Color.WHITE; var expl := 0.0; var _te := 0.0; var _tc := 9.0; var rasees := 0; var _cic := []; var _ci := 0; var lum: OmniLight3D; var rot := .006
func _init(d: Dictionary, n: Node) -> void:
	niv = n; R = d.r; nom = d.nom; type = d.type; id = d.id; position = d.p; teinte = d.get("teinte", Color.WHITE); rotation = d.get("rot", Vector3(randf() * .5, randf() * 6, randf() * .5)); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
func _ready() -> void:
	var g: Array = G_[type]; m = CosFx.mat("monde", {"carte": load("res://assets/tex/monde_%s_d.jpg" % type), "relief": load("res://assets/tex/monde_%s_m.png" % type), "grain": Mats.tex("falaise_d" if type not in ["marbre", "verre"] else "marbre_d"), "g_moy": .175 if type not in ["marbre", "verre"] else .58, "rayon": R, "teinte": teinte, "c_air": g[0], "c_lave": g[1], "c_fissure": g[2], "rugo": g[3], "nuage": {"jardin": .8, "verre": .45, "cuivre": .4, "braise": .5, "marbre": .35}.get(type, 0.0), "c_nuage": Color(.30, .22, .18) if type == "braise" else Color(.92, .94, .95)})
	corps_ = MeshInstance3D.new(); corps_.mesh = (Mats.maillages((load("res://assets/env/monde.glb") as PackedScene).instantiate())[0] as MeshInstance3D).mesh; corps_.set_surface_override_material(0, m); corps_.scale = Vector3.ONE * R; corps_.cast_shadow = 0; add_child(corps_); _cic = [Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]; m.set_shader_parameter("cic", _cic)
func habille() -> void:
	# végétation, flèches, forges : un lot par sorte, chaque pièce peut tomber
	var S: Array = {"verre": [["cristal", 60, .9, 2.0], ["arbre_verre", 34, .8, 1.5]], "jardin": [["arbre_verre", 46, .8, 1.6], ["fleche", 22, .7, 1.4]], "braise": [["tour_forge", 34, .7, 1.5], ["cristal", 26, .8, 1.5]], "cuivre": [["tour_forge", 30, .8, 1.6], ["fleche", 18, .7, 1.2]], "marbre": [["fleche", 48, .7, 1.7], ["arche", 22, 1.1, 2.0]], "os": [["fleche", 30, .8, 1.8], ["tour_ruine", 16, .7, 1.2]]}[type]
	var g := RandomNumberGenerator.new(); g.seed = id * 77 + 5; var q := [.6, 1.0, 1.0][int(G.rg.qualite)] as float
	for s in S:
		var n := int(s[1] * q * clampf(R / 90.0, .7, 1.5)); var P: Array[Vector3] = []; var T: Array[Transform3D] = []; var amas: Array[Vector3] = []
		for k in 7: amas.append(Vector3(g.randfn(), g.randfn(), g.randfn()).normalized())
		for i in n:
			var d := (amas[g.randi() % 7] + Vector3(g.randfn(), g.randfn(), g.randfn()) * .16).normalized(); var e := g.randf_range(s[2], s[3]); var x := d.cross(Vector3(.3, 1, .2)).normalized(); T.append(Transform3D(Basis(x, d, x.cross(d)).rotated(d, g.randf() * TAU).scaled(Vector3.ONE * e), d * R * .998)); P.append(d * R)
		var L := []
		for mi: MeshInstance3D in Mats.maillages((load("res://assets/env/%s.glb" % s[0]) as PackedScene).instantiate()):
			var im := MultiMeshInstance3D.new(); im.multimesh = MultiMesh.new(); im.multimesh.transform_format = MultiMesh.TRANSFORM_3D; var ms: ArrayMesh = mi.mesh.duplicate()
			for k in ms.get_surface_count(): ms.surface_set_material(k, NivUnivers.matiere(ms.surface_get_material(k).resource_name, type))
			im.multimesh.mesh = ms; im.multimesh.instance_count = n; im.cast_shadow = 0; im.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; im.visibility_range_end = R * 5.5; add_child(im)
			for i in n: im.multimesh.set_instance_transform(i, T[i] * mi.transform)
			L.append(im)
		var vif := PackedByteArray(); vif.resize(n); vif.fill(1); props.append({"n": n, "P": P, "vif": vif, "L": L, "nom": s[0]})
func arme(n := 3) -> void:
	# bouclier et ancres
	ecu = MeshInstance3D.new(); ecu.mesh = CosFx.sphere(); me = CosFx.mat("bouclier"); ecu.material_override = me; ecu.scale = Vector3.ONE * (R * 1.13); ecu.cast_shadow = 0; add_child(ecu); var g := RandomNumberGenerator.new(); g.seed = id * 13 + 1; var b := Basis.from_euler(Vector3(g.randf() * 6, g.randf() * 6, 0))
	for i in n:
		var a := TAU * i / n; var d := (b * Vector3(cos(a), .25 * sin(a * 2 + 1), sin(a))).normalized(); var x := Ancre.new(); x.monde = self; x.niv = niv; add_child(x); var ax := d.cross(Vector3(.2, 1, .3)).normalized(); x.transform = Transform3D(Basis(ax, d, ax.cross(d)), d * R * .99); ancres.append(x)
func centre() -> Vector3: return global_position
func choc_bouclier(p: Vector3) -> void:
	if ecu == null: return
	if _tc < .22: return
	me.set_shader_parameter("choc", (ecu.global_transform.affine_inverse() * p).normalized()); _tc = 0.0
func ancre_brisee(a: Node) -> void:
	ancres.erase(a); fissure = maxf(fissure, .28 * (3 - ancres.size())); m.set_shader_parameter("impact", to_local(a.global_position).normalized()); m.set_shader_parameter("impact_r", 0.0); create_tween().tween_method(func(v: float) -> void: m.set_shader_parameter("impact_r", v), 0.0, 3.8, 2.6); G.son("monde_fissure", global_position.lerp(G.heros.global_position, .8), 2)
	if ancres.is_empty(): _ouvre()
func _ouvre() -> void:
	etat = "fendu"; pv = 100.0
	if ecu:
		var e := ecu; ecu = null; var q := me; e.create_tween().tween_method(func(v: float) -> void: q.set_shader_parameter("force", v), 1.7, 0.0, 1.1).set_ease(Tween.EASE_OUT); e.create_tween().tween_property(e, "scale", e.scale * 1.22, 1.3).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT); get_tree().create_timer(1.35).timeout.connect(func() -> void: if is_instance_valid(e): e.queue_free())
	G.son("ancre_brise", null, 0, .6); ouvert.emit(self)
func fendu_net() -> void: etat = "fendu"; fissure = .85; _fi = .85; m.set_shader_parameter("impact_r", 4.0)
func rase(p: Vector3, r: float, u: Vector3, maxfx := 4) -> int:
	# abat ce qui dépasse autour du point ; renvoie le nombre de pièces
	if etat == "mort": return 0
	var l := to_local(p); var k := 0
	for s in props:
		var P: Array[Vector3] = s.P
		for i in s.n:
			if s.vif[i] and P[i].distance_to(l) < r + 6.0:
				s.vif[i] = 0; k += 1
				for im: MultiMeshInstance3D in s.L: im.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * .0001), P[i]))
				if k <= maxfx:
					var w := to_global(P[i] * 1.06); var n := (w - global_position).normalized(); var v: bool = s.nom in ["cristal", "arbre_verre"]; Fx.eclats(niv, w, 14, "os" if v else ("marbre" if s.nom != "tour_forge" else "basalte"), 26, 1.0, (n + u).normalized()); Fx.fumee(niv, w, 6, 6.0, Color(.45, .42, .36) if not v else Color(.5, .7, .62), 1.4, 9, 2.0, .02, 0, .45); G.son("verre_casse" if v else "debris", w, 3, .8)
	rasees += k; return k
func brule(p: Vector3, t := .10) -> void:
	# cicatrice : élargit la dernière si elle est proche
	var d := to_local(p).normalized(); var c: Vector4 = _cic[_ci]
	if c.w > 0 and Vector3(c.x, c.y, c.z).angle_to(d) < c.w * .7: _cic[_ci].w = minf(.34, c.w + t * .02)
	else: _ci = (_ci + 1) % 4; _cic[_ci] = Vector4(d.x, d.y, d.z, t)
	m.set_shader_parameter("cic", _cic)
func blesse(d: float, p: Vector3, u: Vector3) -> void:
	if etat == "clos": choc_bouclier(p); return
	if etat != "fendu": return
	pv -= d; fissure = clampf(1.0 - pv / 100.0 * .25, .75, 1.0)
	if pv <= 0: explose(p, u)
func explose(p: Vector3, u: Vector3, vite := false) -> void:
	if etat == "mort": return
	etat = "mort"; 
	for s in props: for im in s.L: im.queue_free()
	props.clear()
	if ecu: ecu.queue_free(); ecu = null
	for a in ancres: a.queue_free()
	ancres.clear(); corps_.mesh = load("res://assets/env/monde_eclats.res"); corps_.custom_aabb = AABB(Vector3.ONE * -4, Vector3.ONE * 8); mc = CosFx.mat("coeur", {"c_feu": G_[type][2]}); corps_.set_surface_override_material(0, m); corps_.set_surface_override_material(1, mc)
	var pu := (global_basis.inverse() * u).normalized() * .55
	for q in [m, mc]: q.set_shader_parameter("pousse", pu)
	fissure = 1.0; _fi = 1.0
	if vite: expl = 1.25; _te = 99.0; _regle(); m.set_shader_parameter("noirci", .35); mc.set_shader_parameter("chaleur", .25); m.set_shader_parameter("air", 0.0); fissure = 0.0; _fi = 0.0; return
	expl = .001; _te = 0.0; _regle(); var c := global_position; var feu: Color = G_[type][2]
	lum = OmniLight3D.new(); lum.light_color = feu; lum.light_energy = 7.0; lum.omni_range = R * 7; lum.omni_attenuation = .8; add_child(lum); create_tween().tween_property(lum, "light_energy", 0.0, 6.0)
	CosFx.eclair(niv, c, R * 6.0, feu, 1.3, .5); CosFx.eclair(niv, c, R * 2.6, Color(1, .96, .88), 1.6, .9); CosFx.choc(niv, c, R * 6.5, 2.4, feu, 0.0, .55, 6.0); CosFx.disque(niv, c, (u.cross(Vector3(.2, 1, .1)) + Vector3.UP * .4).normalized(), R * 9, 3.2, feu, .55); CosFx.disque(niv, c, u, R * 6, 2.6, Color(1, .95, .86), .4)
	for i in 3: CosFx.gerbe(niv, c, Vector3.ZERO, feu, 90, R * [1.6, 2.8, .9][i], R * .09, [3.2, 2.2, 4.5][i])
	Fx.fumee(niv, c, 34, R * 1.0, Color(.16, .13, .11), 6.0, R * .95, R * .7, .02, .05, .55); Fx.fumee(niv, c, 14, R * .7, Color(feu.r, feu.g * .8, feu.b * .7), 2.4, R * .6, R * .3, .02, 1.6, .6); G.son("monde_explose", null, 3); G.tremble(1.4, 500); detruit.emit(self)
func _regle() -> void:
	for q in [m, mc]: q.set_shader_parameter("expl", expl); q.set_shader_parameter("tour", expl * 1.9)
func _process(dt: float) -> void:
	if etat != "mort": rotate_object_local(Vector3.UP, rot * dt)
	elif _te < 90.0:
		_te += dt; expl = 1.35 * (1.0 - exp(-_te * .55)) + .004 * _te; _regle(); mc.set_shader_parameter("chaleur", maxf(.25, 1.25 * exp(-_te * .16))); m.set_shader_parameter("air", .8 * exp(-_te * 1.5)); m.set_shader_parameter("noirci", minf(.35, _te * .05)); fissure = maxf(0.0, 1.0 - _te * .12)
	if absf(_fi - fissure) > .002: _fi = move_toward(_fi, fissure, dt * .8); m.set_shader_parameter("fissure", _fi)
	if _tc < 6.0 and ecu: _tc += dt; me.set_shader_parameter("t_choc", _tc)
class Ancre extends Node3D:
	# fuseau d'or planté dans le monde
	var monde: Monde; var niv: Node; var pv := 90.0; var pvm := 90.0; var etat := "vif"; var rayon := 5.0; var h_ := 11.0; var _r: Node3D; var _b: MeshInstance3D; var genre := "ancre"
	func _ready() -> void:
		add_to_group("cible"); add_to_group("frappable"); _r = Mats.pose("ancre", self, Vector3.ZERO, 0, 1.0, false, false); _b = MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = .5; c.bottom_radius = 1.6; c.height = monde.R * .9; c.cap_top = false; c.cap_bottom = false; _b.mesh = c; _b.material_override = CosFx.mat("pilier", {"force": .9}); _b.position.y = monde.R * .45 + 12; _b.cast_shadow = 0; add_child(_b)
	func centre() -> Vector3: return global_transform * Vector3(0, h_, 0)
	func viser() -> Vector3: return centre()
	func frappe(d: float, de: Vector3, _ty: String) -> bool:
		if etat == "mort": return false
		pv -= d; var p := centre(); var u := (p - de).normalized(); G.son("impact_armure", p, 3, .6); Fx.impact(niv, p - u * 3, -u, "or", 3.0); monde.choc_bouclier(p)
		if pv <= 0:
			etat = "mort"; remove_from_group("cible"); remove_from_group("frappable"); G.son("ancre_brise", p, 6); G.tremble(.7, 90); CosFx.eclair(niv, p, 60, Color(1, .75, .4), .7, 1.2); CosFx.choc(niv, p, 46, .8, Color(1, .76, .4)); CosFx.gerbe(niv, p, global_basis.y, Color(1, .72, .34), 50, 60, 1.6, 1.4); Fx.eclats(niv, p, 26, "or", 34, 1.4, global_basis.y); niv.gain(12, p, 3); monde.ancre_brisee(self); queue_free()
		return true
