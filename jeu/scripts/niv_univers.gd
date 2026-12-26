class_name NivUnivers extends Niveau
# Un univers ouvert : quatre mondes à défendre d'un côté, à finir de l'autre
const U := {
	1: {"nom": "Les Vergers de Verre", "ciel": "ciel_verre", "mus": "mus_verre", "juge": "jardiniere", "neb": .62, "expo": 1.05, "amb": Color(.34, .50, .50), "ae": .85, "astre": Vector3(-.55, .32, -.78), "ca": Color(1, .78, .46), "ra": .06, "sol": Color(1, .86, .66), "se": 1.55, "cd": Color(.42, .72, .64), "dn": Vector3(.25, .9, .35), "poudre": Color(.8, 1, .92), "roc": "falaise",
		"mondes": [{"nom": "Tessel", "type": "verre", "r": 92.0, "p": Vector3(30, -40, 180)}, {"nom": "Ombrage", "type": "jardin", "r": 78.0, "p": Vector3(470, 60, -170)}, {"nom": "Halva", "type": "verre", "r": 124.0, "p": Vector3(-500, -90, -260), "teinte": Color(.92, .86, 1.0)}, {"nom": "Rosée", "type": "jardin", "r": 66.0, "p": Vector3(90, 230, -620), "teinte": Color(1.05, .95, .85)}], "mem": Vector3(-160, 330, 60), "ruines": ["arche", "pilier", "tour_ruine", "pilier_brise"]},
	2: {"nom": "La Forge Noyée", "ciel": "ciel_forge", "mus": "mus_forge", "juge": "orfevre", "neb": .62, "expo": 1.05, "amb": Color(.52, .38, .28), "ae": .75, "astre": Vector3(.62, .20, -.75), "ca": Color(1, .50, .18), "ra": .10, "sol": Color(1, .66, .40), "se": 1.6, "cd": Color(.60, .34, .18), "dn": Vector3(-.35, .85, .3), "poudre": Color(1, .62, .30), "roc": "basalte",
		"mondes": [{"nom": "Enclume", "type": "braise", "r": 104.0, "p": Vector3(-60, -30, 150)}, {"nom": "Scorie", "type": "cuivre", "r": 72.0, "p": Vector3(-470, 110, -120)}, {"nom": "Grand Creuset", "type": "braise", "r": 134.0, "p": Vector3(480, -120, -330), "teinte": Color(1.0, .88, .80)}, {"nom": "Rivet", "type": "cuivre", "r": 60.0, "p": Vector3(-80, 260, -640), "teinte": Color(.85, 1, .95)}], "mem": Vector3(250, 340, 120), "ruines": ["pilier_brise", "arche", "mur_ruine", "pilier"]},
	3: {"nom": "Le Tribunal Blanc", "ciel": "ciel_blanc", "mus": "mus_blanc", "juge": "greffiere", "neb": .72, "expo": .92, "amb": Color(.62, .58, .52), "ae": .80, "astre": Vector3(.10, .52, -.85), "ca": Color(1, .86, .58), "ra": .075, "sol": Color(1, .92, .78), "se": 1.35, "cd": Color(.60, .54, .44), "dn": Vector3(.05, .95, .3), "poudre": Color(.55, .47, .36), "roc": "marbre", "inv": 1.0,
		"mondes": [{"nom": "Sceau", "type": "marbre", "r": 98.0, "p": Vector3(50, -20, 160)}, {"nom": "Marge", "type": "os", "r": 76.0, "p": Vector3(490, 90, -190)}, {"nom": "Grand Registre", "type": "marbre", "r": 138.0, "p": Vector3(-520, -60, -320), "teinte": Color(1, .94, .86)}, {"nom": "Virgule", "type": "os", "r": 62.0, "p": Vector3(120, 270, -660)}], "mem": Vector3(-240, 360, 100), "ruines": ["ph_statue", "arche", "pilier", "ph_buste"]},
	4: {"nom": "La Trame", "ciel": "ciel_trame", "mus": "mus_trame", "juge": "aube", "neb": .62, "expo": 1.0, "amb": Color(.42, .40, .44), "ae": .9, "astre": Vector3(0, -.95, -.3), "ca": Color(1, .82, .56), "ra": .03, "sol": Color(1, .90, .74), "se": 1.4, "cd": Color(.45, .42, .5), "dn": Vector3(.3, .8, -.4), "poudre": Color(1, .92, .78), "roc": "basalte",
		"mondes": [{"nom": "Un ciel d'eau", "type": "b", "r": 58.0, "p": Vector3(20, -30, 260)}, {"nom": "Un ciel de cendre", "type": "b", "r": 74.0, "p": Vector3(300, 60, 80)}, {"nom": "Un ciel de lait", "type": "b", "r": 50.0, "p": Vector3(-290, 90, 100)}, {"nom": "Un ciel sans mer", "type": "b", "r": 92.0, "p": Vector3(-180, -140, -260)}, {"nom": "Un ciel jeune", "type": "b", "r": 44.0, "p": Vector3(190, 190, -200)}, {"nom": "Le ciel d'Asgard", "type": "b", "r": 84.0, "p": Vector3(420, -60, -380)}], "mem": Vector3(0, 380, 0), "ruines": []}}
const STADE := {1: "rayon", 2: "pas", 3: "ombre", 4: "nom"}
const PV := {"main": ["La Main Noire", "Maintiens pour arracher la roche. Relâche pour la jeter.", "l_main"], "rayon": ["Le Rayon Noir", "Maintiens et vise. Il boit ton souffle.", "l_rayon"], "pas": ["Le Pas", "Esquiver traverse tout, et ta chute est plus longue.", "l_pas"], "ombre": ["L'Ombre", "Elle avale ce qu'elle touche. Laisse-la revenir.", "l_ombre"], "nom": ["Ton Nom", "Quand l'anneau est plein, dis-le.", "l_nom"]}
var u := 1; var d: Dictionary; var H: Fin; var mondes: Array = []; var rocs: CosFx.Rocs; var traits: CosFx.Traits; var vitesse: CosFx.Vitesse; var gratuit := false; var tex_ciel: Texture2D; var lum_ciel := 1.0; var ombre_active: Node3D = null; var limite := 1500.0; var sc := "libre"; var juge: Juge; var faille: Node3D; var faille_r: Node3D; var mem: Node3D; var _ts := 0.0; var vus := {}; var morts := {"aile": 0, "drakkar": 0}; var _dits := {}; var _mus_t := 0.0; var _tl := 0.0; var fini := false; var _hor := 0.0
static var _mx := {}
static func matiere(n: String, type := "") -> Material:
	n = n.trim_prefix("M_").split(".")[0]; var k := n + type; if _mx.has(k): return _mx[k]
	var m: Material
	match n:
		"verre": m = CosFx.mat("verre", {"teinte": {"jardin": Color(.95, .52, .30), "braise": Color(1, .42, .16)}.get(type, Color(.40, .80, .66))})
		"nuit": m = Fin._nuit()
		"aube": m = CosFx.mat("or_vif", {"couleur": Color(1, .93, .80)})
		"or": m = Mats.m("or").duplicate(); m.emission_enabled = true; m.emission = Color(.42, .26, .09); m.emission_energy_multiplier = .35; m.metallic = .8
		_: m = Mats.m(n)
	_mx[k] = m; return m
func _init(n := 1) -> void: u = n
func _ready() -> void:
	d = U[u]; tex_ciel = load("res://assets/tex/%s.jpg" % d.ciel); lum_ciel = d.neb; expo = d.expo; G.sv.univ = u; _ciel(); for p in G._pool3: p.unit_size = 70.0; p.max_distance = 1400.0
	var faits := liste(G.sv.mondes.get(str(u), [])); fini = u in liste(G.sv.juges)
	rocs = CosFx.Rocs.new(_champ_rocs(), d.roc); rocs.niv = self; add_child(rocs); traits = CosFx.Traits.new(); traits.niv = self; add_child(traits); vitesse = CosFx.Vitesse.new([140, 220, 300][int(G.rg.qualite)], d.poudre, 1.0 if not d.has("inv") else .7); add_child(vitesse)
	for i in d.mondes.size():
		var x: Dictionary = d.mondes[i].duplicate(); x.id = i; var m: Monde = Monde.new(x, self) if x.type != "b" else Bulle.new(x, self); add_child(m); mondes.append(m); m.ouvert.connect(_ouvert); m.detruit.connect(_detruit)
		if i in faits: m.explose(m.position + Vector3(0, 0, m.R), Vector3(.3, .1, -1).normalized(), true); continue
		m.habille(); if u < 4: m.arme(3); if fini: for a in m.ancres.duplicate(): m.ancres.erase(a); a.queue_free()
		if u < 4 and fini: m.ecu.queue_free(); m.ecu = null; m.fendu_net()
	var g := RandomNumberGenerator.new(); g.seed = u * 91
	for i in [9, 14, 18][int(G.rg.qualite)]: if not d.ruines.is_empty(): var p := Vector3(g.randf_range(-600, 600), g.randf_range(-160, 260), g.randf_range(-800, 520)); if dans_monde(p, 40) == null: add_child(Ennemis.Ruine.new(self, d.ruines[g.randi() % d.ruines.size()], p, g.randf_range(1.6, 3.4) * (4.0 if d.ruines[0] == "ph_statue" and false else 1.0)))
	if not fini and u < 4: for i in 3: if not i in faits: var m: Monde = mondes[i]; add_child(Ennemis.Drakkar.new(self, m.position, m.R + 95.0 + i * 15, g.randf() * TAU))
	_heros(); if not (u - 1) in liste(G.sv.memoires): _memoire(d.mem)
	G.ui.montre = true; G.ui.mode = "jeu"; G.ui.bandes = 0; _boutons(); G.ambiance("amb_espace", -12); G.musique(d.mus, 2.5); if fini: _eteint_net(); _ouvre_faille(true)
	if u > 1: faille_r = _faille(H.global_position + Vector3(70, 10, 60), U[u - 1].ciel, 40)
	_objectif()
static func liste(a: Array) -> Array: return a.map(func(x: Variant) -> int: return int(x))
func _ciel() -> void:
	G.niveau = self; var w := WorldEnvironment.new(); env = Environment.new(); env.background_mode = Environment.BG_SKY; var s := Sky.new(); ciel = CosFx.mat("cosmos", {"pano": tex_ciel, "inverse": d.get("inv", 0.0), "neb": d.neb, "etoiles": 1.0, "astre": Vector4(d.astre.x, d.astre.y, d.astre.z, 1), "c_astre": d.ca, "r_astre": d.ra, "c_disque": d.cd, "disque_n": d.dn, "disque": 1.0 if u < 4 else .6}); s.sky_material = ciel; s.radiance_size = Sky.RADIANCE_SIZE_64; s.process_mode = Sky.PROCESS_MODE_QUALITY; env.sky = s
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = d.amb; env.ambient_light_energy = d.ae; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = 5.0; env.glow_enabled = true; env.glow_intensity = .6; env.glow_bloom = .05; env.glow_hdr_threshold = 1.05; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE; env.adjustment_enabled = true; env.adjustment_contrast = 1.06; env.adjustment_saturation = 1.06; w.environment = env; add_child(w)
	soleil = DirectionalLight3D.new(); add_child(soleil); soleil.look_at_from_position(d.astre, Vector3.ZERO); soleil.light_color = d.sol; soleil.light_energy = d.se; soleil.shadow_enabled = false; lumiere(); qualite(int(G.rg.qualite))
	# contre-jour froid : la silhouette noire se détache toujours
	var c := DirectionalLight3D.new(); add_child(c); c.look_at_from_position(Vector3(-d.astre.x, -.35, -d.astre.z), Vector3.ZERO); c.light_color = Color(d.amb).lerp(Color.WHITE, .35); c.light_energy = .55; c.light_specular = .4
func _champ_rocs() -> Array:
	var g := RandomNumberGenerator.new(); g.seed = u * 17; var L := []; var n := [170, 240, 300][int(G.rg.qualite)] as int; var k := 0
	while L.size() < n and k < n * 6:
		k += 1; var a := g.randf() * TAU; var p: Vector3
		if L.size() < n * .55: var R := 330.0 + g.randfn() * 34; p = Vector3(cos(a) * R, g.randfn() * 16 + sin(a * 2) * 50, sin(a) * R * .9 - 60)
		else: p = Vector3(g.randf_range(-700, 700), g.randf_range(-220, 320), g.randf_range(-900, 640))
		var r := g.randf_range(1.6, 4.5) if g.randf() < .82 else g.randf_range(6, 15); var ok := true
		for m in d.mondes: if p.distance_to(m.p) < m.r + r + 12: ok = false
		if ok and p.distance_to(depart()) > 30: L.append([p, r])
	return L
func depart() -> Vector3: return Vector3(0, 40, 560) if u < 4 else Vector3(0, 20, 470)
func _heros() -> void:
	H = Fin.new(); heros = H; H.niveau = self; H.N = self; H.stade = int(G.sv.stade); H.contour = [1.0, 1.1, .15, 1.2][u - 1]; H.pouv = (G.sv.pouv as Array).duplicate(); add_child(H); H.global_position = depart(); H.rotation.y = 0; H.cap = 0; H.taille(1.0 if u < 4 else 3.0); H.souffle = 40.0; cam = CamVol.new(); cam.cible = H; add_child(cam); cam.place(0, -.06); H.mort.connect(_mort); G.heros = H
func _boutons() -> void:
	var L := ["frappe", "esquive"]; for p in ["main", "rayon", "ombre"]: if p in H.pouv: L.append(p)
	G.ui.boutons_vus = L
func _exit_tree() -> void: for p in G._pool3: p.unit_size = 9.0; p.max_distance = 90.0
func qualite(q: int) -> void: if env: env.glow_enabled = q > 0
# ------------------------------------------------ requêtes
func vivants() -> Array: return mondes.filter(func(m: Monde) -> bool: return m.etat != "mort")
func morts_n() -> int: return mondes.size() - vivants().size()
func cache(a: Vector3, b: Vector3) -> bool:
	for m in mondes: if m.etat != "mort" and Geometry3D.get_closest_point_to_segment(m.centre(), a, b).distance_to(m.centre()) < m.R * .97: return true
	return false
func dans_monde(p: Vector3, r: float) -> Monde:
	for m in mondes: if m.etat != "mort" and p.distance_to(m.centre()) < m.R + r: return m
	return null
func hors_monde(p: Vector3, r: float) -> Vector3: var m := dans_monde(p, r + .5); return p if m == null else m.centre() + (p - m.centre()).normalized() * (m.R + r + .5)
func _rs(o: Vector3, w: Vector3, c: Vector3, R: float) -> float:
	# rayon contre sphère : distance, ou -1
	var q := c - o; var b := q.dot(w); if b < 0: return -1.0
	var h2 := q.length_squared() - b * b; return -1.0 if h2 > R * R else maxf(0, b - sqrt(R * R - h2))
func monde_vise(o: Vector3, w: Vector3, L: float) -> Monde:
	var best: Monde = null; var bd := L
	for m in mondes: if m.etat != "mort": var x := _rs(o, w, m.centre(), m.R); if x >= 0 and x < bd: bd = x; best = m
	return best
func lance_rayon(o: Vector3, w: Vector3, L: float, r: float) -> Dictionary:
	var bd := L; var q: Variant = null
	for g in get_tree().get_nodes_in_group("frappable"): if g.etat != "mort": var x := _rs(o, w, g.centre(), g.rayon * .8 + r); if x >= 0 and x < bd: bd = x; q = g
	for m in mondes: if m.etat != "mort": var x := _rs(o, w, m.centre(), m.R); if x >= 0 and x < bd: bd = x; q = m
	var out := {"p": o + w * bd}; if q != null: out.o = q
	return out
func cibles_devant(o: Vector3, w: Vector3, L: float) -> Array:
	var A := []; for g in get_tree().get_nodes_in_group("frappable"): if g.etat != "mort" and not (g is Ennemis.Ruine): var v: Vector3 = g.centre() - o; var a := w.angle_to(v); if a < .75 and v.length() < L + g.rayon and not cache(o, g.centre()): A.append([a * 60 + v.length() * .2, g])
	A.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); return A.map(func(x: Array) -> Node: return x[1])
func source_roc(p: Vector3, L: float) -> Dictionary:
	var i := rocs.proche(p, L); if i >= 0: var q := rocs.P[i]; rocs.casse(i, Vector3.UP, false); Fx.fumee(self, q, 5, rocs.R[i] * 1.4, Color(.32, .29, .25), 1.0, 4, 1, .02, 0, .5); return {"p": q, "mat": rocs.mat}
	for m in vivants(): if m.centre().distance_to(p) < m.R + L * .8 and u < 4: var n: Vector3 = (p - m.centre()).normalized() + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * .18; var q: Vector3 = m.centre() + n.normalized() * m.R; Fx.eclats(self, q, 14, "falaise", 26, .9, n); Fx.fumee(self, q, 6, 6, Color(.36, .32, .27), 1.4, 8, 2, .02, 0, .5); return {"p": q, "mat": rocs.mat}
	return {"p": p + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized() * 60, "mat": rocs.mat}
func jeton() -> bool:
	if jetons >= jetons_max + int(u > 1): return false
	jetons += 1; return true
func ruban(im: ImmediateMesh, a: Vector3, b: Vector3, l: float) -> void:
	im.clear_surfaces(); if a.distance_to(b) < .2 or l < .01: return
	var c := cam.c3.global_position; im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); for i in 13: var k := i / 12.0; var p := a.lerp(b, k); var x := (b - a).cross(p - c).normalized() * l; im.surface_set_uv(Vector2(k, 0)); im.surface_add_vertex(p - x - a); im.surface_set_uv(Vector2(k, 1)); im.surface_add_vertex(p + x - a)
	im.surface_end()
func trait_noir(a: Vector3, b: Vector3) -> void:
	var m := MeshInstance3D.new(); m.mesh = ImmediateMesh.new(); var q := CosFx.mat("faisceau", {"longueur": a.distance_to(b)}); m.material_override = q; m.cast_shadow = 0; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(m); m.global_position = a; ruban(m.mesh, a, b, .35 * H.taille_v); var t := m.create_tween(); t.tween_method(func(v: float) -> void: q.set_shader_parameter("force", v), .9, 0.0, .45); t.tween_callback(m.queue_free)
# ------------------------------------------------ ce que ses pouvoirs font au monde
func gain(s: float, p: Vector3, n := 1) -> void:
	if H.etat == "mort": return
	H.souffle = minf(100, H.souffle + s * .35); for i in n: var o := Ennemis.Orbe.new(); o.v = 3.5; add_child(o); o.global_position = p
	G.sv.eclats = int(G.sv.eclats) + n
func frappe_monde(p: Vector3, w: Vector3, r: float, deg: float) -> bool:
	var ok := false
	for i in rocs.dans(p, r): rocs.casse(i, w); H.souffle = minf(100, H.souffle + 1.5); ok = true
	for m in vivants():
		var l: float = p.distance_to(m.centre()) - m.R; if l > r: continue
		ok = true; var s: Vector3 = m.centre() + (p - m.centre()).normalized() * m.R; var n: Vector3 = (s - m.centre()).normalized(); var k: int = m.rase(s, r * 1.2, w); if k > 0: H.souffle = minf(100, H.souffle + k * 1.5)
		Fx.eclats(self, s, 22, rocs.mat, 34, 1.0 + r * .06, n); Fx.fumee(self, s, 10, r * 1.5, Color(.38, .33, .28), 1.8, r * 1.8, r * .4, .02, 0, .5); CosFx.disque(self, s + n * 1.5, n, r * 3.2, .7, Color(1, .92, .78)); G.son("mur_explosion", s, 6, .9); m.brule(s, clampf(r / m.R * .8, .03, .25))
		if m.etat == "fendu": m.blesse(deg * .55, s, w)
		else: m.choc_bouclier(s)
	return ok
func brule_monde(m: Monde, p: Vector3, w: Vector3, f: float, _k: float) -> void:
	m.brule(p, .05); m.rase(p, 9.0 * H.taille_v, w, 2); if m.etat == "fendu": m.blesse(f * .42, p, w)
	else: m.choc_bouclier(p)
func rase_segment(a: Vector3, b: Vector3, r: float) -> void:
	if Engine.get_physics_frames() % 3: return
	for i in rocs.n: if rocs.vif[i] and Geometry3D.get_closest_point_to_segment(rocs.P[i], a, b).distance_to(rocs.P[i]) < rocs.R[i] + r: rocs.casse(i, (b - a).normalized())
func aspire(c: Vector3, R: float, dt: float, k: float) -> void:
	traits.vide_autour(c, R * .45)
	for i in rocs.n:
		if not rocs.vif[i]: continue
		var v := c - rocs.P[i]; var l := v.length(); if l > R * 1.4: continue
		if l < R * .16: rocs.casse(i, v, false); H.souffle = minf(100, H.souffle + 1); continue
		var w := v / l; rocs.P[i] += (w * (30 + 90 * (1 - l / (R * 1.4))) + w.cross(Vector3.UP) * 34) * dt * k; rocs._pose(i)
func efface(c: Vector3, R: float, deg: float, total: bool) -> void:
	traits.vide_autour(c, R * 1.2); for g in get_tree().get_nodes_in_group("frappable"): if g.etat != "mort" and g.centre().distance_to(c) < R + g.rayon: g.frappe(deg, c, "lourd")
	for i in rocs.dans(c, R): rocs.casse(i, (rocs.P[i] - c).normalized(), rocs.P[i].distance_to(c) < 130)
	for m in vivants(): if m.centre().distance_to(c) < R + m.R: var w: Vector3 = (m.centre() - c).normalized(); m.rase(m.centre() - w * m.R, R * .5, w); if m.etat == "fendu": m.blesse(100.0 if total else 55.0, m.centre() - w * m.R, w)
# ------------------------------------------------ le corps contre les mondes
func collisions(h: Fin, p0: Vector3, dt: float) -> void:
	if sc != "libre": return
	var c := h.centre(); var v := h.velocity; var sp := v.length(); var kt := h.taille_v; var vm := h.vitesse_max()
	for m in mondes:
		if m.etat == "mort": continue
		var w: Vector3 = c - m.centre(); var l := w.length(); var R: float = m.R + 1.6 * kt; if l > R + 40: continue
		var n := w / maxf(l, .1)
		if l < R + sp * dt * 1.5 and m.etat == "fendu" and v.dot(n) < 0 and (h.etat == "perce" or sp > vm * 1.35): _traverse(m, v.normalized()); return
		if l < R:
			var ent := -v.dot(n); h.global_position += n * (R - l); if ent > 0: h.velocity = v + n * ent
			if ent > 42: var s: Vector3 = m.centre() + n * m.R; frappe_monde(s, -n, clampf(ent * .10, 4, 14) * kt, ent * .12); G.tremble(clampf(ent / 160, .2, .9), 50); if h.etat == "perce": h.change("libre"); h.velocity = n * 34 + (v + n * ent) * .5
		elif l < R + 9 * kt and sp > 38:
			var k: int = m.rase(c, 4.5 * kt, v.normalized(), 2); if k > 0: h.souffle = minf(100, h.souffle + k * 1.2); G.tremble(.25, 15)
			if Engine.get_physics_frames() % 5 == 0: var s: Vector3 = m.centre() + n * m.R; Fx.fumee(self, s, 4, 5 * kt, Color(.42, .38, .32), 1.5, 5, 2, .02, 0, .42)
	for i in rocs.dans(c, 1.7 * kt + sp * dt * .5):
		if sp > 40 or h.etat in ["perce", "esquive", "bond"]:
			rocs.casse(i, v.normalized()); h.souffle = minf(100, h.souffle + 2); G.tremble(.22, 15)
			if rocs.R[i] > 6 and h.etat not in ["perce", "esquive"]: h.velocity *= .8
		else: var w := (c - rocs.P[i]).normalized(); h.global_position = rocs.P[i] + w * (rocs.R[i] + 1.7 * kt) - Vector3(0, 1.75 * kt, 0)
	if c.length() > limite: h.global_position = c.normalized() * limite - Vector3(0, 1.75 * kt, 0); h.velocity = h.velocity.slide(c.normalized()); G.ui.astuce_("Il n'y a rien au-delà. Pas encore.", 2.0)
	if mem and c.distance_to(mem.global_position) < 7 * kt: _prend_memoire()
	if faille and c.distance_to(faille.global_position) < 16 * kt: _passe(u + 1)
	elif faille_r and c.distance_to(faille_r.global_position) < 13 * kt: _passe(u - 1)
# ------------------------------------------------ événements
func attends_reel(s: float) -> Signal: return get_tree().create_timer(s, true, false, true).timeout
func dit(k: String, tx: String) -> void:
	if _dits.has(k): return
	_dits[k] = 1; G.voix(k, tx)
func _debut_scene(m := "scene") -> void: sc = m; calme = true; G.ui.lache_tout(); G.ui.montre = false; G.ui.bandes = 1; H.actif = false; H.fige(); traits.vide_autour(H.centre(), 9000)
func _fin_scene(d_ := 1.0) -> void:
	if not vivant: return
	sc = "libre"; calme = false; G.ralenti = 1.0; G.ui.montre = true; G.ui.bandes = 0; (cam as CamVol).place(H.cap, 0.0); cam.rends(d_); H.libere(); H.invuln = 1.5; _objectif()
func _ouvert(m: Monde) -> void:
	dit("l_traverse", "Il est fendu. Traverse-le."); G.ui.astuce_("%s est fendu. Fonce dedans à pleine vitesse." % m.nom, 5); G.sauve(); G.tremble(.8, 120); _objectif()
func _detruit(m: Monde) -> void:
	G.ui.astuce_("", 0); var L := liste(G.sv.mondes.get(str(u), [])); if not m.id in L: L.append(m.id)
	G.sv.mondes[str(u)] = L; G.sv.force = float(G.sv.force) + .06; G.sauve(); gain(30, m.centre(), 8)
	for g in get_tree().get_nodes_in_group("frappable"): if g.etat != "mort" and not (g is Juge) and g.centre().distance_to(m.centre()) < m.R * 2.3: g.frappe(900, m.centre(), "lourd")
	for i in rocs.dans(m.centre(), m.R * 2.2): rocs.casse(i, (rocs.P[i] - m.centre()).normalized(), false)
	_objectif(); if sc == "libre": _suite(4.2)
func _suite(s: float) -> void:
	# un monde vient de mourir : que se passe-t-il ?
	await attend(s); if not vivant or H.etat == "mort" or sc != "libre": return
	var n := morts_n(); if u == 1 and n >= 1 and not "rayon" in G.sv.pouv: _cine("f3"); return
	if n >= (3 if u < 4 else 5) and not fini and juge == null: _juge_arrive()
func _traverse(m: Monde, w: Vector3) -> void:
	_debut_scene("traverse"); G.ui.astuce_("", 0); H.chute_auto = true; H.vol.pose = "poing"; H.vol.pose_net("poing"); var c := m.centre(); var R := m.R; var lat := w.cross(Vector3.UP if absf(w.y) < .9 else Vector3.RIGHT).normalized(); var haut_ := lat.cross(w); H.velocity = w * 200; G.arret(.09); G.tremble(1.2, 200); G.son("bang", null, 3, .7); G.ui.eclair(Color(1, .95, .86), .5); H.cap = atan2(-w.x, -w.z); H.rotation.y = H.cap; await attends_reel(.12); if not vivant: return
	# de loin : il entre d'un côté, le monde s'ouvre de l'autre
	m.explose(c - w * R, w); H.global_position = c - w * R * .3; H.velocity = w * R * 1.5; H.sil.larg = R * .05; H.sil.pts.clear(); G.ralenti = .55; var t := 0.0; var a0 := lat * R * 4.4 + haut_ * R * 1.0 + w * R * .4
	while t < 1.75 and vivant: t += _dr(); H.sil.on = true; H.sil.larg = R * .05; cam.plan(c + a0 * (1.0 + t * .10), c + w * R * (.2 + t * .5), 52, .05); await get_tree().process_frame
	if not vivant: return
	# de près : il sort de la lumière
	G.ralenti = .8; H.velocity = w * 78; H.sil.pts.clear(); H.global_position = c + w * R * 2.4; t = 0.0; CosFx.eclair(self, c, R * 5, Monde.G_.get(m.type, Monde.G_.verre)[2], 3.0, .3)
	while t < 2.5 and vivant: t += _dr(); H.sans_sil = true; H.sil.on = false; H.sil.pts.clear(); var q := H.get_global_transform_interpolated().origin + Vector3(0, 1.75 * H.taille_v, 0); cam.plan(q + (w * (7.5 - t * .5) + lat * (2.6 - t * 1.1) - haut_ * .5) * H.taille_v, q + w * 1.2 * H.taille_v, 46, -.06 + t * .03); await get_tree().process_frame
	if not vivant: return
	H.sans_sil = false; H.velocity = w * 60; _fin_scene(1.1); H.velocity = w * 50; _suite(1.6)
func _dr() -> float: return get_process_delta_time()
func abattu(q: String) -> void: morts[q] += 1
func phase_juge(j: Juge) -> void:
	if j.phase == 2: G.voix({"jardiniere": "jard_2", "orfevre": "orf_2", "greffiere": "gref_2", "aube": "aube_5"}[j.qui], {"jardiniere": "Mes racines vont plus loin que ta nuit.", "orfevre": "Frappe. C'est ainsi qu'on forge.", "greffiere": "Je raye ton nom.", "aube": "Encore. Debout. Encore."}[j.qui])
	for i in 2: if j.qui != "aube": _aile(j.centre() + Vector3(randf_range(-60, 60), randf_range(-20, 40), randf_range(-60, 60)), true)
func _aile(p: Vector3, e := false) -> void: if get_tree().get_nodes_in_group("frappable").filter(func(x: Node) -> bool: return x is Ennemis.Aile).size() < [4, 5, 7][int(G.rg.qualite)]: var x := Ennemis.Aile.new(self, p, e); add_child(x); x.global_position = p
func _juge_arrive() -> void:
	_debut_scene(); G.musique("", 1.0); for g in get_tree().get_nodes_in_group("frappable"): if g is Ennemis.Aile: g.queue_free()
	var s: Vector3 = d.astre.normalized() if u < 4 else Vector3(0, .1, -1); var hp := H.centre(); var f := Vector3(s.x, 0, s.z).normalized(); H.cap = atan2(-f.x, -f.z); H.rotation.y = H.cap; juge = Juge.new(self, d.juge); var E := juge.E; add_child(juge); var p1 := hp + f * E * 4.0 - Vector3(0, E * 1.1, 0); var m := dans_monde(p1, E * 1.5); if m: p1 = hp - (m.centre() - hp).normalized() * E * 4.0; f = (p1 - hp); f.y = 0; f = f.normalized(); H.cap = atan2(-f.x, -f.z); H.rotation.y = H.cap
	juge.global_position = p1 + f * 260 + Vector3(0, 60, 0); juge.rotation.y = atan2(f.x, f.z); juge.vaincu.connect(_juge_meurt); var tw := create_tween(); tw.tween_property(juge, "global_position", p1, 3.4).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	var lat := f.cross(Vector3.UP); G.son("corne_drakkar", null, 2, .6); G.tremble(.5, 200); CosFx.eclair(self, juge.global_position, 260, d.ca, 3.0, 1.3); G.musique("mus_juge", 1.2); var kt := H.taille_v; var t := 0.0
	while t < 3.6 and vivant: t += _dr(); cam.plan(hp - f * (8.5 + t * .4) * kt + lat * (3.4 - t * .3) * kt - Vector3(0, 1.6 * kt, 0), hp + f * 40 + Vector3(0, 9 + t * 1.6, 0), 54, .04); await get_tree().process_frame
	if not vivant: return
	var v: Array = {"jardiniere": ["jard_1", "Tu as brisé mes mondes. Ils fleurissaient."], "orfevre": ["orf_1", "J'ai forgé tes chaînes. J'en ai d'autres."], "greffiere": ["gref_1", "Ici, tout est écrit. Même ta défaite."], "aube": ["aube_4", "Je suis l'Aube. Il faut bien quelqu'un après toi."]}[d.juge]; var dv := G.voix(v[0], v[1], 3.4); G.ui.lieu(Juge.D[d.juge].nom); t = 0.0
	while t < dv + .3 and vivant: t += _dr(); var te := juge.tete(); cam.plan(te - f * E * (1.15 - t * .06) + lat * E * .45 - Vector3(0, E * .16, 0), te - Vector3(0, E * .05, 0), 44, -.03); await get_tree().process_frame
	if not vivant: return
	_fin_scene(1.2); juge.commence(); cam.cadre = juge
func _juge_meurt() -> void:
	var j := juge; _debut_scene(); G.musique("", .5); G.ralenti = .35; G.tremble(1.3, 400); var c := j.centre(); var hp := H.centre(); var w := (c - hp).normalized(); var lat := w.cross(Vector3.UP).normalized(); var E := j.E; j.vol.pose = "freine"; j.h.set_p("lisere", 2.2); G.son("ancre_brise", null, 4, .5); H.chute_auto = true; H.vol.pose_net("poing"); var a := hp; var t := 0.0
	# il traverse le juge
	while t < 1.15 and vivant: t += _dr() / .35 * .9; var k := pow(clampf(t / 1.0, 0, 1), 3.0); H.velocity = w * 80; H.global_position = a.lerp(c + w * E * 1.6, k) - Vector3(0, 1.75 * H.taille_v, 0); H.cap = atan2(-w.x, -w.z); H.rotation.y = H.cap; cam.plan(c + lat * E * 3.0 + Vector3(0, E * .3, 0) - w * E * .4, c + w * E * .2, 50, .05); await get_tree().process_frame
	if not vivant: return
	G.arret(.12); G.ui.eclair(Color(1, .95, .86), .6); CosFx.choc(self, c, E * 6, 1.6, j.coul, 0, 1.6, 2.2); CosFx.disque(self, c, w, E * 7, 1.8, j.coul, 2.2); CosFx.eclair(self, c, E * 6, j.coul, 1.4, 1.5); for i in 3: CosFx.gerbe(self, c, Vector3.ZERO, j.coul, 80, E * (1 + i * 1.4), E * .05, 2.6)
	Fx.eclats(self, c, 40, "or", 60, E * .07); G.son("monde_explose", null, 2, 1.2); H.velocity = w * 30; var ts := create_tween(); ts.tween_method(func(k: float) -> void: j.h.set_p("dissol", k), 0.0, 1.0, 2.4 * .5); G.ralenti = .5; t = 0.0
	if d.juge == "jardiniere": G.voix("jard_mort", "Qui arrosera les étoiles ?")
	while t < 1.4 and vivant: t += _dr(); cam.plan(c + lat * E * (3.0 + t * .3) + Vector3(0, E * .3, 0) - w * E * .4, c + w * E * .3, 50, .05); await get_tree().process_frame
	if not vivant: return
	j.queue_free(); G.ralenti = 1.0; cam.cadre = null; H.vol.pose = "porte"; H.velocity = Vector3.ZERO; H.chute_auto = false
	if u < 4: # le soleil du juge s'éteint
		var s: Vector3 = d.astre.normalized(); H.cap = atan2(-s.x, -s.z); H.rotation.y = H.cap; var q := H.centre(); cam.plan(q - s * 8.5 * H.taille_v + s.cross(Vector3.UP) * 2.4 - Vector3(0, .6, 0), q + s * 40, 50); await attend(1.3); if not vivant: return
		G.son("soleil_eteint", null, 5); await attend(1.6); var tw := create_tween(); tw.tween_method(_eteint, 0.0, 1.0, 1.5).set_trans(Tween.TRANS_EXPO); G.tremble(1.0, 400); await attend(1.9); if not vivant: return
		G.musique("mus_victoire", .3, false); H.h.set_lueur(4); create_tween().tween_method(H.h.set_lueur, 4.0, 1.0, 3.5); await attend(2.0)
	if not vivant: return
	var L := liste(G.sv.juges); if not u in L: L.append(u)
	G.sv.juges = L; G.sv.pv_max = float(G.sv.pv_max) + 30; G.sv.force = float(G.sv.force) + .25; G.sauve(); _cine({1: "f4", 2: "f5", 3: "f6", 4: "f7"}[u])
func _eteint(k: float) -> void: ciel.set_shader_parameter("astre", Vector4(d.astre.x, d.astre.y, d.astre.z, 1.0 - k)); soleil.light_energy = lerpf(d.se, d.se * .38, k); env.ambient_light_energy = lerpf(d.ae, d.ae * .75, k); ciel.set_shader_parameter("neb", lerpf(d.neb, d.neb * .7, k)); ciel.set_shader_parameter("fissure", k * .8)
func _eteint_net() -> void: _eteint(1.0)
func _cine(f: String) -> void: sc = "cine"; G.ui.montre = false; G.sv.cine = f; G.sauve(); get_parent().aller("cine")
# ------------------------------------------------ failles et souvenirs
func _faille(p: Vector3, c: String, ha: float) -> Node3D: var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(ha * .75, ha); m.mesh = q; m.material_override = CosFx.mat("faille", {"ciel": load("res://assets/tex/%s.jpg" % c), "lum": 1.6}); m.cast_shadow = 0; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(m); m.global_position = p; return m
func _ouvre_faille(net := false) -> void:
	if u >= 4: return
	var p := Vector3(0, 60, -60); var m := dans_monde(p, 60); if m: p = m.centre() + Vector3(0, m.R + 90, 0)
	faille = _faille(p, U[u + 1].ciel, 90)
	if not net: G.son("faille", null, 3); dit("l_faille", "La faille est ouverte. Un ciel de moins."); (faille.material_override as ShaderMaterial).set_shader_parameter("ouverture", 0.0); create_tween().tween_method(func(k: float) -> void: (faille.material_override as ShaderMaterial).set_shader_parameter("ouverture", k), 0.0, 1.0, 2.5).set_trans(Tween.TRANS_BACK)
func _passe(n: int) -> void:
	_debut_scene("passe"); H.chute_auto = true; H.vol.pose = "file"; var f := faille if n > u else faille_r; var w := (f.global_position - H.centre()).normalized(); H.velocity = w * 60; G.son("faille", null, 3); G.son("bang", null, 0, .7); G.sv.univ = n; G.sv.arrivee = n not in liste(G.sv.vus); G.sauve(); G.ui.eclair(Color(.95, .88, .74), 1.2); await attend(.35); if vivant: get_parent().aller("univers")
func _memoire(p: Vector3) -> void: mem = lueur(p, 5.0); G.son("lueur_souffle", p, -4)
func _prend_memoire() -> void:
	mem.queue_free(); mem = null; var L := liste(G.sv.memoires); L.append(u - 1); G.sv.memoires = L; G.sv.pv_max = float(G.sv.pv_max) + 15; H.pv = float(G.sv.pv_max); H.souffle = 100; G.son("lueur_absorption", null, 2, .8); H.h.set_lueur(4); create_tween().tween_method(H.h.set_lueur, 4.0, 1.0, 3.0); CosFx.choc(self, H.centre(), 22, .9, Color(.95, .88, .74), .8)
	if u < 4: G.voix("mem_%d" % u, ["Je viens d'un ciel que tu as fermé avant celui-ci.", "J'avais des océans. Tu les as trouvés beaux.", "Nous ne t'en voulons pas. Nous t'attendions."][u - 1], 5)
	G.ui.lieu("Lueur d'un autre ciel"); G.sauve()
func donne(p: String) -> void:
	# un pouvoir revient : le corps change
	if not p in G.sv.pouv: G.sv.pouv.append(p)
	H.pouv = (G.sv.pouv as Array).duplicate(); G.sauve()
	_debut_scene("pouvoir"); H.vol.pose = "serre"; var f := -H.global_basis.z; var lat := f.cross(Vector3.UP); var q := H.centre(); G.son("pouvoir", null, 2); var t := 0.0; var fait := false; var st := H.stade; G.voix(PV[p][2], {"main": "Prends. Jette.", "rayon": "Regarde-les. Cela suffit.", "pas": "Ton pas. Traverse.", "ombre": "Ton ombre a faim.", "nom": "Dis ton nom."}[p])
	while t < 4.4 and vivant:
		t += _dr(); q = H.centre(); var a := lerpf(-.9, .55, smoothstep(0, 4.4, t)); var dd := lerpf(6.4, 5.0, smoothstep(0, 2.2, t)) if t < 2.25 else lerpf(5.0, 7.4, 1.0 - pow(2.0, -4 * (t - 2.25))); cam.plan(q + (f.rotated(Vector3.UP, a) * dd - Vector3(0, .7, 0)) * H.taille_v, q + Vector3(0, .35, 0) * H.taille_v, 46, a * .06)
		if t < 2.25:
			H.h.set_lueur(1 + t * 2)
			if Engine.get_process_frames() % 4 == 0: CosFx.fumee_noire(self, q, 3, 2.0 * H.taille_v, .8, 2.5 * H.taille_v, 2.4 * H.taille_v)
			G.tremble(t * .12)
		elif not fait: fait = true; H.vol.pose = "ouvre"; H.apparence(clampi(STADE.find_key(p) if STADE.values().has(p) else st, 0, 4), .5); G.sv.stade = H.stade; G.arret(.08); G.tremble(1.1, 200); CosFx.choc(self, q, 26 * H.taille_v, .9, Color(1, .93, .80), .5, 1.3); CosFx.disque(self, q, Vector3(.1, 1, .15), 34 * H.taille_v, 1.1, Color(.95, .88, .74), 1.8); Fx.eclats(self, q, 26, "basalte", 11, .2 * H.taille_v); H.h.set_lueur(4); create_tween().tween_method(H.h.set_lueur, 4.0, 1.0, 2.0); G.ui.lieu(PV[p][0])
		await get_tree().process_frame
	if not vivant: return
	G.sauve(); _boutons(); _fin_scene(1.0); G.ui.astuce_(PV[p][1], 6)
# ------------------------------------------------ arrivée, objectifs, musique
func arrivee() -> void:
	var L := liste(G.sv.vus); var neuf := not u in L; if neuf: L.append(u); G.sv.vus = L
	_debut_scene("arrivee"); H.chute_auto = true; H.vol.pose_net("file"); var dep := depart(); H.global_position = dep + Vector3(0, 6, 150); H.velocity = Vector3(0, -2, -70); var f := _faille(dep + Vector3(0, 10, 165), "ciel_trame" if u == 1 else U[u - 1].ciel, 60); G.son("faille", null, 0); G.son("bang", null, 0, .8); var t := 0.0
	while t < 2.6 and vivant: t += _dr(); var q := H.get_global_transform_interpolated().origin + Vector3(0, 1.7 * H.taille_v, 0); cam.plan(q + Vector3(3.2 - t * .8, -.4 + t * .5, -8.5 + t * .4) * H.taille_v, q, 48, .08 - t * .03); await get_tree().process_frame
	if not vivant: return
	var tf := create_tween(); tf.tween_method(func(k: float) -> void: (f.material_override as ShaderMaterial).set_shader_parameter("ouverture", k), 1.0, 0.0, 1.2); tf.tween_callback(f.queue_free); H.vol.pose = "porte"; H.velocity = Vector3(0, 0, -16); t = 0.0; G.ui.lieu(d.nom)
	while t < 3.4 and vivant: t += _dr(); H.velocity = H.velocity.lerp(Vector3.ZERO, _dr() * .8); var q := H.get_global_transform_interpolated().origin + Vector3(0, 1.7 * H.taille_v, 0); cam.plan(q + Vector3(-3.0 + t * .5, 1.6 + t * .2, 10.5 - t * .6) * H.taille_v, q + Vector3(14, 6, -70) * H.taille_v, 60, -.03); await get_tree().process_frame
	if not vivant: return
	if neuf and u == 1: donne("main"); while sc == "pouvoir" and vivant: await get_tree().process_frame
	else: _fin_scene(1.2)
	if not vivant: return
	_apprend()
func _apprend() -> void:
	if u != 1 or morts_n() > 0: return
	for x in [["Pousse vers le haut : tu tombes là où tu regardes.", 5.5], ["Garde le doigt au bord : la chute s'emballe.", 5.5], ["Frapper te jette sur la cible. Maintiens, puis lâche : tu traverses.", 6.0]]:
		while (sc != "libre" or G.ui._as_t > 0) and vivant: await get_tree().process_frame
		if not vivant: return
		G.ui.astuce_(x[0], x[1]); await attend(x[1] + .6); if not vivant: return
	dit("l_ancres", "Trois ancres tiennent ce monde. Casse-les.")
func depart_normal() -> void: _suite(3.5)
func _objectif() -> void:
	var n := morts_n(); var s := ""
	if fini: s = "Passe la faille" if u < 4 else "Il n'y a plus rien à finir"
	elif juge and juge.etat != "mort": s = "Finis-en avec " + Juge.D[d.juge].nom.replace("La ", "la ").replace("L'", "l'")
	elif u == 4: s = "Referme les ciels  %d / 5" % mini(n, 5)
	else: s = "Mondes détruits  %d / 3" % mini(n, 3)
	G.ui.objectif_(s)
func _process(dt: float) -> void:
	if H == null or not is_instance_valid(H): return
	_hor += dt; _tl += dt; if sc != "libre": G.ui.reperes = []; return
	if Engine.get_process_frames() % 6 == 0: _reperes()
	if Engine.get_process_frames() % 20 == 0: _escouades()
	# musique : le combat monte, l'univers respire
	var boss_: bool = juge != null and is_instance_valid(juge) and juge.etat not in ["mort", "fige"]; if boss_: return
	var pres := 0; for g in get_tree().get_nodes_in_group("cible"): if g.etat != "mort" and not (g is Monde.Ancre) and g.centre().distance_to(H.centre()) < 150: pres += 1
	_mus_t = minf(6.0, _mus_t + dt * 2) if pres > 0 and H.dernier_combat < 5 else maxf(0, _mus_t - dt)
	if _mus_t > 1.6 and G.mus_nom != "mus_cosmos_combat" and G.mus_nom != "mus_mort": G.musique("mus_cosmos_combat", .8)
	elif _mus_t <= 0 and G.mus_nom != d.mus and G.mus_nom != "mus_mort": G.musique(d.mus, 3.0)
func _escouades() -> void:
	if fini or u >= 4: return
	var n := 0; for m in mondes:
		if m.etat == "clos" and m.centre().distance_to(H.centre()) < m.R + 210:
			if not vus.has(m): vus[m] = 0; _tl = 99; dit("aube_1" if vus.size() == 1 else "aube_2", "À toutes les ailes : il vole !" if vus.size() == 1 else "Protégez les ancres !")
			n = get_tree().get_nodes_in_group("cible").filter(func(x: Node) -> bool: return x is Ennemis.Aile).size()
			if n == 0 and vus[m] < 3 and _tl > 9: _tl = 0; vus[m] += 1; for i in 2 + mini(u, 2) + int(vus[m] > 1): var q: Vector3 = m.centre() + ((H.centre() - m.centre()).normalized() + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * .5).normalized() * (m.R + 30); _aile(q, u >= 3 and i == 0); CosFx.eclair(self, q, 14, Color(1, .8, .5), .5, 1.2)
func _reperes() -> void:
	var R := []; var or_ := Color("c9973f")
	if faille: R.append({"p": faille.global_position, "min": 40.0, "n": U[u + 1].nom})
	if juge and juge.etat != "mort": R.append({"p": juge.centre(), "c": or_, "min": 150.0, "n": Juge.D[d.juge].nom})
	else:
		var pro: Monde = null; var pd := 1e9
		for m in vivants():
			var l: float = m.centre().distance_to(H.centre()) - m.R
			if l < pd: pd = l; pro = m
		for m in vivants():
			if m.etat == "clos" and m.centre().distance_to(H.centre()) < m.R + 260:
				for a in m.ancres: R.append({"p": a.centre(), "c": or_, "min": 20.0, "bord": m.ancres.size() < 2})
			else: R.append({"p": m.centre(), "c": or_ if m.etat == "clos" else Color("ede3cf"), "min": m.R + 30, "n": m.nom, "bord": m == pro})
	if mem and mem.global_position.distance_to(H.centre()) < 260: R.append({"p": mem.global_position, "c": Color("3f8f83"), "min": 9.0})
	G.ui.reperes = R
func journal() -> Array:
	var a := [[d.nom, 1], ["Mondes détruits : %d / %d" % [morts_n(), mondes.size()], 0], ["Lueurs trouvées : %d / 4" % G.sv.memoires.size(), 0], ["Éclats d'étoile : %d" % int(G.sv.eclats), 0]]
	for p in H.pouv: a.append([PV[p][0], 1]); a.append([PV[p][1], 2])
	return a
func but_bot() -> Dictionary:
	# joueur automatique : quoi viser, et comment
	if juge and is_instance_valid(juge) and juge.etat not in ["mort", "fige"]: return {"p": juge.centre(), "k": "juge", "r": juge.rayon}
	if fini and faille and is_instance_valid(faille): return {"p": faille.global_position, "k": "faille", "r": 0.0}
	var b: Monde = null; var bd := 1e9
	for m in vivants():
		var l: float = m.centre().distance_to(H.centre()) - m.R
		if l < bd: bd = l; b = m
	if b == null: return {}
	if b.etat == "clos":
		var x: Node3D = null; var xd := 1e9
		for a in b.ancres:
			var l: float = a.centre().distance_to(H.centre())
			if l < xd: xd = l; x = a
		if x: return {"p": x.centre(), "k": "ancre", "r": 2.0, "m": b}
	return {"p": b.centre(), "k": "monde", "r": b.R, "m": b}
# ================================================ un univers entier, vu de la Trame
class Bulle extends Monde:
	var flash := 0.0; var vie := 1.0
	func _ready() -> void: etat = "fendu"; m = CosFx.mat("bulle", {"ciel": load("res://assets/tex/ciel_%s.jpg" % ["verre", "forge", "blanc", "trame", "verre", "d"][id]), "graine": id * .17, "lum": .42 if id == 2 else 1.0}); corps_ = MeshInstance3D.new(); corps_.mesh = CosFx.sphere(); corps_.material_override = m; corps_.scale = Vector3.ONE * R; corps_.cast_shadow = 0; add_child(corps_)
	func habille() -> void: pass
	func rase(_p: Vector3, _r: float, _u: Vector3, _m := 4) -> int: return 0
	func brule(_p: Vector3, _t := .1) -> void: pass
	func choc_bouclier(_p: Vector3) -> void: pass
	func blesse(x: float, p: Vector3, w: Vector3) -> void:
		if etat != "fendu": return
		pv -= x * .8; flash = .8; if pv <= 0: explose(p, w)
	func explose(_p: Vector3, _u: Vector3, vite := false) -> void:
		if etat == "mort": return
		etat = "mort"; if vite: visible = false; return
		# un ciel ne brûle pas : il se referme
		var c := global_position; G.son("la_fin", null, -2, 1.2); create_tween().tween_property(corps_, "scale", Vector3.ONE * .01, 1.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN); CosFx.choc(niv, c, R * 1.3, 1.0, Color(1, .9, .72), .3, 1.2); var N := niv; var rr := R; niv.get_tree().create_timer(1.25, false).timeout.connect(func() -> void:
			if is_instance_valid(N): CosFx.choc(N, c, rr * 4, 1.6, Color(.95, .88, .74), 1.0, 1.4, 2.2); CosFx.disque(N, c, Vector3(.2, 1, .1), rr * 6, 2.0, Color(1, .9, .74), 2.2); CosFx.eclair(N, c, rr * 3, Color(1, .95, .86), .5, 1.6); CosFx.gerbe(N, c, Vector3.ZERO, Color(1, .88, .64), 90, rr * 2.4, rr * .07, 2.8); G.tremble(1.2, 300); G.son("monde_explose", null, 0, 1.3))
		detruit.emit(self)
	func _process(dt: float) -> void: rotate_y(.01 * dt); vie = lerpf(vie, .25 + .75 * pv / 100.0 if etat != "mort" else 0.0, dt * 3); flash = maxf(0, flash - dt * 3); m.set_shader_parameter("vie", vie if pv < 99 else 1.1); m.set_shader_parameter("flash", flash * .25)
