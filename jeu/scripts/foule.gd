class_name Foule extends Node3D
# Les habitants : rues vivantes autour de toi, réactions selon ton Regard, figurants des scènes
const MAX := 90
var v: Ville; var J: Dictionary; var mm: Array[MultiMeshInstance3D] = []; var rang := [[], [], [], []]; var gens: Array = []; var acteurs := []; var nb := 60; var peur := 0.0; var _k := 0; var actif := true; var niveau: Node; var _cri := 0.0; var _sil := 0.0; var danger: Array = []
const TEINTES := [Color(1, .97, .92), Color(.80, .74, .66), Color(.66, .70, .70), Color(.92, .80, .62), Color(.72, .62, .58), Color(.60, .72, .68)]
func _init(ville: Ville) -> void:
	v = ville; J = JSON.parse_string(FileAccess.get_file_as_string("res://assets/chars/foule.json"))
	for i in 4:
		var m := MultiMeshInstance3D.new(); var k := str(i + 1); m.multimesh = MultiMesh.new(); m.multimesh.transform_format = MultiMesh.TRANSFORM_3D; m.multimesh.use_colors = true; m.multimesh.use_custom_data = true; m.multimesh.mesh = load("res://assets/chars/foule_%s.res" % k); m.multimesh.instance_count = MAX; m.custom_aabb = AABB(Vector3.ONE * -1200, Vector3.ONE * 2400); m.material_override = mat(k); m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(m); mm.append(m)
		m.multimesh.visible_instance_count = 0
static func _tx(p: String) -> Texture2D: var r = load(p); return ImageTexture.create_from_image(r) if r is Image else r
static func mat(k: String) -> ShaderMaterial:
	var s := ShaderMaterial.new(); s.shader = load("res://shaders/foule.gdshader"); s.set_shader_parameter("pos", _tx("res://assets/chars/foule_%s_pos.res" % k)); s.set_shader_parameter("nrm", _tx("res://assets/chars/foule_%s_nrm.res" % k)); s.set_shader_parameter("alb", load("res://assets/chars/foule_%s_d.png" % k)); return s
func cree(m: int, p: Vector3, yaw: float, clip: String, ech := 1.0) -> Dictionary:
	# places serrées : seuls les présents sont dessinés
	if rang[m].size() >= MAX: return {}
	var g := {"m": m, "i": rang[m].size(), "p": p, "y": yaw, "e": ech * randf_range(.95, 1.06), "clip": "", "f": randf(), "vit": 0.0, "but": null, "c": TEINTES.pick_random()}; rang[m].append(g); var q := mm[m].multimesh; q.visible_instance_count = rang[m].size(); q.set_instance_color(g.i, g.c); joue(g, clip); pose(g); return g
func teinte(g: Dictionary, c: Color) -> void:
	if not g.is_empty() and not g.get("mort", false): g.c = c; mm[g.m].multimesh.set_instance_color(g.i, c)
func joue(g: Dictionary, clip: String, vit := 1.0) -> void:
	if g.is_empty() or g.get("mort", false) or (g.clip == clip and vit == g.get("cv", 1.0)): return
	g.clip = clip; g.cv = vit; var c: Array = J[str(g.m + 1)].clips.get(clip, J[str(g.m + 1)].clips.calme); g.cd = Color(c[0], c[1], c[1] / float(c[2]) * vit, g.f); mm[g.m].multimesh.set_instance_custom_data(g.i, g.cd)
func pose(g: Dictionary) -> void: if not g.is_empty() and not g.get("mort", false): mm[g.m].multimesh.set_instance_transform(g.i, Transform3D(Basis(Vector3.UP, g.y).scaled(Vector3.ONE * g.e), g.p))
func ote(g: Dictionary) -> void:
	if g.is_empty() or g.get("mort", false): return
	var L: Array = rang[g.m]; var d: Dictionary = L.pop_back(); var q := mm[g.m].multimesh; g.mort = true
	if d.i != g.i:
		d.i = g.i; L[g.i] = d; q.set_instance_color(d.i, d.c); q.set_instance_custom_data(d.i, d.cd); pose(d)
	q.visible_instance_count = L.size()
func vitesse(m: int, clip: String) -> float: var d: Dictionary = J[str(m + 1)]; return float(d.get("marche_ms" if clip == "marche" else "course_ms", d.get("v_marche" if clip == "marche" else "v_court", 1.35 if clip == "marche" else 3.6)))
# ------------------------------------------------ figurants des scènes
func acteur(m: int, p: Vector3, yaw: float, clip: String, ech := 1.0) -> Dictionary:
	var g := cree(m, p, yaw, clip, ech); if not g.is_empty(): acteurs.append(g)
	return g
func va(g: Dictionary, but: Vector3, course := false, apres := "calme") -> void: if not g.is_empty(): g.but = but; g.course = course; g.apres = apres; joue(g, "court" if course else "marche")
func ote_acteurs() -> void:
	for g in acteurs: ote(g)
	acteurs.clear()
func renvoie(g: Dictionary) -> void: ote(g); acteurs.erase(g)
# ------------------------------------------------ vie des rues
func _place(H: Vector3, d0: float, d1: float) -> Dictionary:
	for e in 14:
		var a := randf() * TAU; var d := randf_range(d0, d1); var q := H + Vector3(cos(a) * d, 0, sin(a) * d); var r := Vector2(q.x, q.z).length(); if r > 414: continue
		if randf() > .22 + .78 * v.chaud(q): continue
		var best := 0.0; var bd := 1e9; for c in v.L.rues: var x := absf(r - float(c[0])); if x < bd: bd = x; best = float(c[0])
		var th := atan2(q.z, q.x); if r < 46: best = maxf(r, 14); bd = 0
		if bd > 32: continue
		var off := randf_range(-3.0, 3.0); var s: float = [-1.0, 1.0].pick_random(); var p := Vector3(cos(th) * (best + off), 0, sin(th) * (best + off)); if p.distance_to(Vector3(H.x, 0, H.z)) < d0 * .8: continue
		p.y = v.h(p.x, p.z); if p.y < -20: continue
		return {"p": p, "R": best + off, "th": th, "s": s}
	return {}
func _physics_process(dt: float) -> void:
	for g in acteurs: _marche(g, dt)
	var H := G.heros as Heros; if H == null or not actif: return
	var hp := H.global_position; var hc := v.chaud(hp); var n := int(nb * (.35 + .65 * hc) * [.5, .8, 1.0][int(G.rg.qualite)]); _cri -= dt; if Vector2(hp.x, hp.z).length() > 520: n = 0
	if gens.size() < n and Engine.get_physics_frames() % 3 == 0:
		var q := _place(hp, 26.0 if gens.size() > n * .6 else 12.0, 95.0)
		if not q.is_empty(): var m: int = [0, 0, 1, 1, 2, 3].pick_random(); var g := cree(m, q.p, 0, "marche", 1.0); if not g.is_empty(): g.merge(q, true); g.etat = "va" if randf() < .66 else "reste"; g.t = randf() * 8; gens.append(g)
	var R := float(G.sv.get("regard", 10)); var combat := not danger.is_empty()
	for g in gens.duplicate():
		var gp: Vector3 = g.p; var d := gp.distance_to(hp); if d > 125 or (gens.size() > n + 6 and d > 45): ote(g); gens.erase(g); continue
		g.t -= dt; var froid := v.chaud(g.p) < .35; var vers := hp - gp
		if combat:
			for e in danger: if is_instance_valid(e) and e.etat != "mort" and e.global_position.distance_to(g.p) < 16 and g.etat != "fuit": g.etat = "fuit"; g.t = randf_range(3, 5); g.s = signf(sin(g.th - atan2(e.global_position.z, e.global_position.x))) if absf(sin(g.th - atan2(e.global_position.z, e.global_position.x))) > .005 else g.s; _crie(g)
		match g.etat:
			"va":
				_arc(g, vitesse(g.m, "marche"), dt); joue(g, "marche")
				if g.t < 0: g.t = randf_range(4, 14); g.etat = "reste" if randf() < .35 else "va"
				if d < 12.0 and absf(vers.y) < 6: _reagit(g, R, vers)
			"reste":
				joue(g, "froid" if froid else ("assis" if g.f > .82 else "calme")); if g.t < 0: g.t = randf_range(8, 20); g.etat = "va"
				if d < 11.0 and absf(vers.y) < 6: _reagit(g, R, vers)
			"fuit":
				_arc(g, vitesse(g.m, "court"), dt); joue(g, "court"); if g.t < 0: g.etat = "va"; g.t = 5
			"regarde": g.y = lerp_angle(g.y, atan2(-vers.x, -vers.z), 1 - exp(-dt * 5)); if g.t < 0 and d > 13: g.etat = "va"; g.t = 8
			"tasse": joue(g, "peur"); if g.t < 0: g.etat = "fuit"; g.t = 3.0
		pose(g)
func _reagit(g: Dictionary, R: float, vers: Vector3) -> void:
	if g.get("vu", 0.0) > Time.get_ticks_msec() * .001 - 14.0: return
	g.vu = Time.get_ticks_msec() * .001; var x: float = R + (g.f - .5) * 34.0
	if x < 28: g.etat = "tasse" if g.f > .7 else "fuit"; g.t = randf_range(2.4, 4.5); g.s = signf(-vers.cross(Vector3(cos(g.th), 0, sin(g.th))).y) if g.s == 0 else (-1.0 if Vector3(-sin(g.th), 0, cos(g.th)).dot(vers) > 0 else 1.0); _crie(g)
	elif x < 52: g.etat = "regarde"; g.t = 4.0; joue(g, "calme"); _dit(g, ["p_doute_1", "p_doute_2"], .10)
	elif x < 74: g.etat = "regarde"; g.t = 3.2; joue(g, "incline")
	else: g.etat = "regarde"; g.t = 3.6; joue(g, "salue"); _dit(g, ["p_ami_2"] if g.m == 2 else ["p_ami_1"], .22)
func _crie(g: Dictionary) -> void: _dit(g, ["p_peur_1", "p_peur_2"], .12)
func _dit(g: Dictionary, L: Array, pr: float) -> void:
	if niveau.get("_etat") != "libre" or niveau.film.en_cours: return
	if _cri > 0 or randf() > pr or G._voix.playing or G.ui.mode != "jeu": return
	_cri = 22.0; var k: String = L.pick_random(); G.son("voix_" + k, g.p + Vector3(0, 1.6, 0), 4, 1.0, 0); if niveau.has_method("texte") and G.sv.temps > 0: G.sous_titre.emit(niveau.texte(k), 2.6)
func _arc(g: Dictionary, vit: float, dt: float) -> void:
	g.th += g.s * vit * dt / g.R; var p := Vector3(cos(g.th) * g.R, 0, sin(g.th) * g.R); p.y = v.h(p.x, p.z); if p.y < -16: g.s = -g.s; g.th += g.s * .05; return
	var t: Vector3 = Vector3(-sin(g.th), 0, cos(g.th)) * float(g.s); g.p = p; g.y = lerp_angle(g.y, atan2(-t.x, -t.z), 1 - exp(-dt * 8))
func _marche(g: Dictionary, dt: float) -> void:
	if g.but == null: return
	var e: Vector3 = g.but - g.p; e.y = 0; if e.length() < .35: g.but = null; joue(g, g.apres); pose(g); return
	g.p += e.normalized() * vitesse(g.m, "court" if g.course else "marche") * dt; if not g.get("fixe_y", false): g.p.y = v.h(g.p.x, g.p.z)
	g.y = lerp_angle(g.y, atan2(-e.x, -e.z), 1 - exp(-dt * 8)); pose(g)
