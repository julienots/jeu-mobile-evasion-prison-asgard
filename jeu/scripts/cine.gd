class_name Cine extends Niveau
# Les mini-films du chapitre II, joués en temps réel avec les vrais personnages. Un toucher maintenu les passe.
signal fini(f)
var film := "f1"
var T := 0.0
var fin := false
var pret := false
var choisit := false; var saut := false
var H: Fin
var aube: Juge
var juges := {}
var P := {}
var monde_: Monde
var vitesse: CosFx.Vitesse
var _p := {}
var _maj: Array[Callable] = []
var _ls: Array = []
var contre: DirectionalLight3D

func _init(n := "f1") -> void:
	film = n if n != "" else "f1"

func _ready() -> void:
	G.ambiance(""); G.ui.mode = "film"; G.ui.montre = false; G.ui.bandes = 1; G.ui._bandes_v = 1; G.ui.noir.color.a = 1; y_mort = -9999
	G.niveau = self
	await (Callable(self, "_prep_" + film)).call()
	for k in 4: await get_tree().process_frame
	G.ui.passer_ok = true; G.ui.passe.connect(_passe); pret = true
	await (Callable(self, "_" + film)).call()
	_passe()

func _passe() -> void:
	if fin or choisit: return
	if film == "f7" and G.ui.menu == null and not saut: saut = true; G._voix.stop(); G.sous_titre.emit("", 0.0); return
	fin = true; G.ralenti = 1.0; G.sous_titre.emit("", 0.0); G._voix.stop(); AudioServer.set_bus_mute(AudioServer.get_bus_index("Effets"), false)
	await G.ui.fondu(1, .4)
	if vivant: fini.emit(film)

func _exit_tree() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Effets"), false)

func _process(d: float) -> void:
	if not pret: return
	T += d; _joue_plan(d)
	for f in _maj: f.call(d)

# ------------------------------------------------ outils de mise en scène
func s(d: float) -> void:
	var but := T + d
	while T < but and not fin and not saut and vivant: await get_tree().process_frame
	if fin or not vivant: await get_tree().create_timer(9999.0).timeout

func dit(k: String, tx: String) -> float: return G.voix(k, tx)

func plan(p0: Vector3, l0: Vector3, f0: float, p1: Vector3, l1: Vector3, f1: float, dur: float, roul := 0.0, suit: Node3D = null) -> void:
	_p = {"p0": p0, "l0": l0, "f0": f0, "p1": p1, "l1": l1, "f1": f1, "d": dur, "t": 0.0, "r": roul, "s": suit}; _joue_plan(0)

func _joue_plan(d: float) -> void:
	if _p.is_empty() or cam == null: return
	_p.t += d; var k: float = clampf(_p.t / _p.d, 0, 1); k = lerpf(k, smoothstep(0, 1, k), .6)
	var dist: float = (_p.p0 as Vector3).distance_to(_p.l0); var o := Vector3(sin(T * .9), sin(T * 1.23 + 1), sin(T * .7 + 2)) * .0022 * minf(dist, 60)
	var b := Vector3.ZERO
	if _p.s != null and is_instance_valid(_p.s): b = (_p.s as Node3D).global_position
	cam.plan(b + (_p.p0 as Vector3).lerp(_p.p1, k) + o, b + (_p.l0 as Vector3).lerp(_p.l1, k) + o * 1.3, lerpf(_p.f0, _p.f1, k), _p.r)

func noirci(d := .3) -> void: G.ui.fondu(1, d)
func clair(d := .4) -> void: G.ui.fondu(0, d)

func va(f: Callable, a: Variant, b: Variant, d: float, tr := Tween.TRANS_SINE, ea := Tween.EASE_IN_OUT) -> Tween:
	var tw := create_tween(); tw.tween_method(f, a, b, d).set_trans(tr).set_ease(ea); return tw

func spot(p: Vector3, l: Vector3, c: Color, e: float, r: float, ang: float) -> SpotLight3D:
	var x := SpotLight3D.new(); x.light_color = c; x.light_energy = e; x.spot_range = r; x.spot_angle = ang; add_child(x)
	x.look_at_from_position(p, l, Vector3.UP if absf((l - p).normalized().y) < .98 else Vector3.FORWARD); return x

func _camera() -> void:
	cam = CamVol.new(); cam.cible = H; add_child(cam); cam.cine = true

func ciel_de(u: int, eteint := 0.0) -> void:
	# le même ciel que l'univers joué
	var d: Dictionary = NivUnivers.U[u]
	if env == null:
		var w := WorldEnvironment.new(); env = Environment.new(); env.background_mode = Environment.BG_SKY; var sk := Sky.new(); ciel = CosFx.mat("cosmos"); sk.sky_material = ciel; sk.radiance_size = Sky.RADIANCE_SIZE_64; sk.process_mode = Sky.PROCESS_MODE_QUALITY; env.sky = sk
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = 5.0; env.glow_enabled = int(G.rg.qualite) > 0; env.glow_intensity = .6; env.glow_bloom = .05; env.glow_hdr_threshold = 1.05; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE; env.adjustment_enabled = true; env.adjustment_contrast = 1.06; env.adjustment_saturation = 1.04
		w.environment = env; add_child(w); soleil = DirectionalLight3D.new(); add_child(soleil); contre = DirectionalLight3D.new(); add_child(contre)
	expo = d.expo; lumiere()
	var v := {"pano": load("res://assets/tex/%s.jpg" % d.ciel), "inverse": d.get("inv", 0.0), "neb": lerpf(d.neb, d.neb * .6, eteint), "etoiles": 1.0, "astre": Vector4(d.astre.x, d.astre.y, d.astre.z, 1.0 - eteint), "c_astre": d.ca, "r_astre": d.ra, "c_disque": d.cd, "disque_n": d.dn, "disque": 1.0 if u < 4 else .6, "fissure": eteint * .8}
	for k in v: ciel.set_shader_parameter(k, v[k])
	env.ambient_light_color = d.amb; env.ambient_light_energy = lerpf(d.ae, d.ae * .6, eteint)
	contre.look_at_from_position(Vector3(-d.astre.x, -.2, -d.astre.z), Vector3.ZERO); contre.light_color = Color(d.amb).lerp(Color.WHITE, .4); contre.light_energy = .6
	soleil.look_at_from_position(d.astre, Vector3.ZERO); soleil.light_color = d.sol; soleil.light_energy = lerpf(d.se, d.se * .3, eteint)

func fais_fin(st: int, p: Vector3, yaw := 0.0, pose := "plane") -> void:
	H = Fin.new(); heros = H; H.niveau = self; H.N = self; H.stade = st; H.actif = false; add_child(H); H.global_position = p; H.cap = yaw; H.rotation.y = yaw; H.fige(); H.vol.pose_net(pose); H.reset_physics_interpolation(); G.heros = H

func debout(f: Fin, an: String, vit := .6) -> void:
	f.pied = true; f.vol.poids = 0.0; f.h.joue(an, 0, vit)

func bulle_(p: Vector3, r: float, i: int) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = CosFx.sphere(); m.material_override = CosFx.mat("bulle", {"ciel": load("res://assets/tex/ciel_%s.jpg" % ["verre", "forge", "blanc", "trame", "verre", "d"][i % 6]), "graine": i * .17, "vie": 1.1, "lum": .42 if i % 6 == 2 else 1.0}); m.cast_shadow = 0; m.scale = Vector3.ONE * r; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(m); m.global_position = p
	_maj.append(func(d: float) -> void: if is_instance_valid(m): m.rotate_y(.05 * d)); return m

func fais_aube(ech: float, p: Vector3, yaw: float, pose := "") -> Juge:
	aube = Juge.new(null, "aube"); aube.E = ech; add_child(aube); aube.global_position = p; aube.rotation.y = yaw
	if pose == "": aube.vol.poids = 0.0
	else: aube.vol.pose_net(pose)
	aube.halo.visible = pose != ""; for x: Node3D in aube.ail: x.scale = Vector3.ONE * (.001 if pose == "" else 1.0)
	return aube

func lueur_n(p: Vector3, t := 1.0) -> MeshInstance3D:
	var l := lueur(p, t); l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; var b := {"p": p, "a": randf() * TAU}; l.set_meta("b", b)
	_maj.append(func(_d: float) -> void:
		if is_instance_valid(l): l.global_position = (b.p as Vector3) + Vector3(sin(T * .8 + b.a), sin(T * 1.1 + b.a * 2) * .8, cos(T * .7 + b.a)) * .16 * t)
	return l

func foule(me: Mesh, N: int, tf: Callable, mt: Material, col := false) -> MultiMeshInstance3D:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = col; m.mesh = me; m.instance_count = N
	for i in N: m.set_instance_transform(i, tf.call(i))
	var i := MultiMeshInstance3D.new(); i.multimesh = m; i.cast_shadow = 0; i.custom_aabb = AABB(Vector3.ONE * -9000, Vector3.ONE * 18000); i.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if mt: i.material_override = mt
	add_child(i); return i

func mat_garde() -> ShaderMaterial:
	var mt := ShaderMaterial.new(); mt.shader = load("res://shaders/perso.gdshader")
	for k in [["alb", "d"], ["orm", "orm"], ["nrm", "n"]]: mt.set_shader_parameter(k[0], load("res://assets/chars/garde_%s.png" % k[1]))
	mt.set_shader_parameter("lisere", .5); return mt

func faille_(p: Vector3, c: String, h: float, o := 0.0) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(h * .75, h); m.mesh = q; m.material_override = CosFx.mat("faille", {"ciel": load("res://assets/tex/%s.jpg" % c), "lum": 1.6, "ouverture": o}); m.cast_shadow = 0; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(m); m.global_position = p; return m

func ouvre(m: MeshInstance3D, a: float, b: float, d: float) -> void:
	va(func(k: float) -> void: (m.material_override as ShaderMaterial).set_shader_parameter("ouverture", k), a, b, d, Tween.TRANS_CUBIC, Tween.EASE_OUT)

func rocs_(L: Array, m := "falaise") -> CosFx.Rocs:
	var r := CosFx.Rocs.new(L, m); r.niv = self; add_child(r); return r

func fixe(n: String, p: Vector3, yaw := 0.0, e := 1.0, rot := Vector3.ZERO) -> Node3D:
	var o: Node3D = (load("res://assets/env/%s.glb" % n) as PackedScene).instantiate(); add_child(o); o.transform = Transform3D(Basis.from_euler(rot + Vector3(0, yaw, 0)).scaled(Vector3.ONE * e), p)
	for mi: MeshInstance3D in Mats.maillages(o):
		mi.cast_shadow = 0; if n.begins_with("ph_"): continue
		for k in mi.mesh.get_surface_count(): mi.set_surface_override_material(k, NivUnivers.matiere(mi.mesh.surface_get_material(k).resource_name))
	return o

# ================================================ 1. Le soleil manque
var _S := [1.0, 1.0, 1.0, 1.0]
const DS := [Vector3(-.62, .34, -1), Vector3(-.22, .47, -1), Vector3(.22, .47, -1), Vector3(.62, .34, -1)]
var _tr: Array
func _prep_f1() -> void:
	monde(Color(.36, .38, .42), .42, Color(.12, .09, .06), .0015, Vector3(.1, .55, -.85), Color(1, .80, .54), .9); expo = 1.12; lumiere(); ciel.set_shader_parameter("anneau", 0.0); ciel.set_shader_parameter("jour", .06)
	_camera(); Mats.pose("tribunal", self, Vector3.ZERO, 0, 1, false); _tr = Mats.json("tribunal").trones
	for i in [1, 2, 3]:
		var h := Humain.new("juge%d" % (i + 1), 6.0); add_child(h); h.set_p("lisere", .35); juges[i] = h; var t: Dictionary = _tr[i]
		h.position = Mats.v(t.assise) - Vector3(0, 2.95, 0); h.rotation.y = deg_to_rad(t.rotation_y_deg) + PI; h.joue("Sitting_Idle_Loop", 0, .45); h.ap.seek(i * .5)
	fais_aube(1.8, Vector3(0, .02, 1.5), 0); aube.h.joue("Crouch_Idle_Loop", 0, .35)
	P.cle = spot(Vector3(0, 20, 22), Vector3(0, 7, -16), Color(1, .86, .66), 60.0, 70, 34); P.puits = spot(Vector3(0, 24, 3), Vector3(0, 0, 1), Color(.95, .93, .88), 12, 34, 10)
	omni(Vector3(2, 3, 5), Color(1, .84, .62), 1.4, 9); omni(Vector3(-2.6, 2.6, -1.0), Color(.6, .72, .8), 1.6, 7)
	poussieres(Vector3(0, 5, 0), Vector3(12, 6, 12), 90)
	var a := Mats.v(_tr[0].assise); P.l = lueur_n(a + _av(0) * 1.0 + Vector3(0, 2.4, 0), 1.5)
	_maj.append(func(_d: float) -> void:
		var L := []
		for i in 4: L.append(Vector4(DS[i].x, DS[i].y, DS[i].z, _S[i]) if _S[i] > .01 else Vector4(0, -1, .01 * i, 1))
		soleils(L))

func _av(i: int) -> Vector3:
	var y := deg_to_rad(_tr[i].rotation_y_deg); return Vector3(sin(y), 0, cos(y))

func _cadre(i: int, c: float, d: float, h := 0.0) -> void:
	# portrait d'un juge assis, vu d'en bas
	var t: Vector3 = (juges[i] as Humain).os_monde("Head"); var f := _av(i); var l := f.cross(Vector3.UP) * c
	_visage(t, f, l); plan(t + f * 8.6 + l * 2.6 - Vector3(0, 1.4 - h, 0), t + Vector3(0, .35, 0), 34, t + f * 7.2 + l * 1.9 - Vector3(0, 1.1 - h, 0), t + Vector3(0, .45, 0), 31, d, .02 * c)

func _f1() -> void:
	G.musique("mus_recit", 1.0); G.ambiance("amb_espace", -10)
	plan(Vector3(0, 5, 26), Vector3(-6, 17, -14), 52, Vector3(0, 4.2, 21), Vector3(-5, 15, -14), 48, 5.6); clair(1.6); await s(2.4)
	G.son("soleil_eteint", null, 4); va(func(k: float) -> void: _S[0] = k, 1.0, 1.25, .8); await s(.8)
	va(func(k: float) -> void: _S[0] = k, 1.25, 0.0, .5, Tween.TRANS_EXPO, Tween.EASE_IN); await s(.5); G.tremble(.6, 200); create_tween().tween_property(soleil, "light_energy", .55, 1.0); create_tween().tween_property(env, "ambient_light_energy", .33, 1.0); G.son("cloche_grave", null, 0, .6); await s(1.9)
	# le trône vide du Sonneur
	var a := Mats.v(_tr[0].assise); var f := _av(0); var l := f.cross(Vector3.UP)
	plan(a + f * 13 + l * 3 + Vector3(0, .5, 0), a + Vector3(0, 2.6, 0), 42, a + f * 9 + l * 1.8 + Vector3(0, 1.0, 0), a + Vector3(0, 2.8, 0), 38, 5.0); G.son("lueur_souffle", null, -2); await s(.8); dit("f1_a", "Un soleil s'est éteint. En un million d'hivers, cela n'était jamais arrivé."); await s(4.2)
	_cadre(3, 1.0, 5.4); await s(5.0)
	_cadre(1, -1.0, 4.6); await s(.3); dit("f1_b", "Le rocher marche."); await s(3.9)
	# l'Orfèvre se lève
	var o: Humain = juges[2]; var t2: Dictionary = _tr[2]; var y0 := o.position; var y1 := Mats.v(t2.sol).lerp(Mats.v(t2.devant), .62) + Vector3(0, 1.25, 0)
	o.joue("Idle_Loop", .8, .5); create_tween().tween_property(o, "position", y1, 1.5).from(y0 + Vector3(0, -.4, 0)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); G.son("impact_pierre", null, 0, .5); G.tremble(.35)
	var fo := _av(2); _visage(y1 + Vector3(0, 11.0, 0), fo, Vector3(-1, 0, 0)); plan(y1 + fo * 12 + Vector3(-3.4, 2.6, 0), y1 + Vector3(0, 8.2, 0), 42, y1 + fo * 10.4 + Vector3(-2.4, 3.0, 0), y1 + Vector3(0, 9.2, 0), 38, 8.8); await s(.7); dit("f1_c", "Alors partons. Un univers chacun. Il ne pourra pas nous suivre."); await s(8.6)
	# l'Aube, minuscule devant eux
	plan(Vector3(1.2, 1.1, 8.2), Vector3(0, 6.4, -14), 50, Vector3(.8, 1.3, 6.4), Vector3(0, 6.0, -14), 48, 4.0); await s(.5); dit("f1_d", "J'étais de garde à la Geôle. J'ai vu ce qui l'a réveillé."); await s(3.3)
	plan(Vector3(-1.9, 2.6, -2.9), Vector3(.25, 2.95, 1.5), 36, Vector3(-1.2, 2.9, -2.0), Vector3(.25, 3.15, 1.5), 33, 9.0); aube.h.joue("Idle_Loop", 1.4, .5); G.son("impact_armure", null, -8, .8); await s(3.8)
	# derrière elle, quelque chose écoute
	(P.l.get_meta("b") as Dictionary).p = Vector3(1.6, 3.0, 6.2); dit("f1_e", "Une lueur noire. Et elle avait sa voix."); G.son("lueur_souffle", null, 0, .8); va(func(k: float) -> void: (P.l.get_meta("b") as Dictionary).p = Vector3(1.6 - k * .5, 3.0 + k * .4, 6.2 - k * 2.2), 0.0, 1.0, 5.0); await s(5.4)
	(P.l as Node3D).visible = false
	var g := _av(3); var tg: Vector3 = (juges[3] as Humain).os_monde("Head"); _visage(tg, g, g.cross(Vector3.UP)); plan(tg + g * 6.4 - Vector3(0, .8, 0) + g.cross(Vector3.UP) * .8, tg + Vector3(0, .4, 0), 30, tg + g * 5.2 - Vector3(0, .6, 0), tg + Vector3(0, .45, 0), 27, 4.6); await s(.3); dit("f1_f", "Tu n'as rien vu."); await s(4.2)
	# trois failles, trois départs
	var fa := []; for i in 3: fa.append(faille_(Vector3((i - 1) * 15.0, 15.0, -25.0 - absf(i - 1) * -5.0), ["ciel_verre", "ciel_forge", "ciel_blanc"][i], 17))
	plan(Vector3(0, 1.5, 12), Vector3(0, 8, -14), 58, Vector3(0, 2.2, 15), Vector3(0, 9, -14), 60, 7.5); for i in 3: _debout_f1(i + 1)
	await s(.5); for i in 3: ouvre(fa[i], 0, 1, 1.2); G.son("faille", null, 0, 1.0 + i * .08); G.tremble(.4, 80); await s(.45)
	for i in 3:
		var h: Humain = juges[i + 1]; var p: Vector3 = fa[i].global_position - Vector3(0, 5.5, 0); create_tween().tween_property(h, "position", p, 1.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN); create_tween().tween_property(h, "scale", Vector3.ONE * .15, 1.7).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN); await s(.35)
	await s(1.5); for i in 3: juges[i + 1].visible = false; ouvre(fa[i], 1, 0, .7); G.son("bang", null, -4, .8 + i * .1); CosFx.eclair(self, fa[i].global_position, 14, Color(1, .86, .6), .5, .8); await s(.16)
	await s(1.0); (P.cle as Light3D).light_energy = 0; va(func(k: float) -> void: for i in 4: if i > 0: _S[i] = k, 1.0, .35, 1.4); plan(Vector3(2.6, 1.2, 7.6), Vector3(-.2, 2.7, 0), 42, Vector3(3.2, 1.3, 8.8), Vector3(-.2, 3.0, -2), 44, 3.6); await s(2.8); noirci(.7); await s(.8)

func _visage(t: Vector3, f: Vector3, l: Vector3) -> void:
	# une lumière basse qui entre sous la capuche
	if not P.has("vis"): P.vis = omni(Vector3.ZERO, Color(1, .84, .60), 3.4, 11)
	(P.vis as Node3D).position = t + f * 5.0 + l * 2.4 - Vector3(0, .8, 0)

func _debout_f1(i: int) -> void:
	var h: Humain = juges[i]; var t: Dictionary = _tr[i]; h.position = Mats.v(t.sol).lerp(Mats.v(t.devant), .62) + Vector3(0, 1.25, 0); h.joue("Idle_Loop", .3, .5)

# ================================================ 2. La Chute
func _prep_f2() -> void:
	ciel_de(4, .35); ciel.set_shader_parameter("r_astre", .0001); ciel.set_shader_parameter("neb", 1.45); env.ambient_light_energy = .75; soleil.look_at_from_position(Vector3(-.5, .35, -.7), Vector3.ZERO); soleil.light_energy = 1.5; _camera()
	fixe("pont_chaine", Vector3(0, 0, 20.6), 0, 1); P.bout = fixe("ph_falaise_b", Vector3(-1, -9, 44), .4, 2.2); fixe("ph_falaise_a", Vector3(-16, -13, 52), 1.9, 2.6); fixe("ph_falaise_b", Vector3(15, -14, 56), 2.6, 2.8); omni(Vector3(-9, 7, 26), Color(.92, .84, .70), 5.0, 40)
	fais_fin(0, Vector3(0, .55, 1.2), 0); debout(H, "Idle_Loop"); cam.cible = H
	for i in 6: bulle_([Vector3(-90, -170, -210), Vector3(120, -330, -120), Vector3(-150, -430, 60), Vector3(70, -120, -330), Vector3(-30, -560, -330), Vector3(190, -240, 130)][i], [46.0, 62.0, 40.0, 54.0, 70.0, 38.0][i], i)
	vitesse = CosFx.Vitesse.new(260, Color(1, .92, .78), 1.0); add_child(vitesse); vitesse.visible = false
	var L := []; for i in 90: L.append([Vector3(randf_range(-60, 60), -40 - i * 9.0, randf_range(-60, 60) - 20), randf_range(1.0, 5.0)])
	rocs_(L.filter(func(e: Array) -> bool: return Vector2(e[0].x, e[0].z + 25).length() > 14), "basalte"); poussieres(Vector3(0, 2, 2), Vector3(8, 4, 10), 50)
	P.l = lueur_n(Vector3(2.4, 2.8, -1.8), .9); P.f = faille_(Vector3(0, -640, -160), "ciel_verre", 190); (P.f as Node3D).rotation = Vector3(-PI / 2 + .3, 0, 0)

func _f2() -> void:
	G.musique("mus_souvenir", 1.2); G.ambiance("amb_vent_ile", -6)
	plan(Vector3(-15, -3.0, -16), Vector3(0, 3.0, 8), 46, Vector3(-11, -1.2, -12), Vector3(0, 2.4, 5), 42, 6.0); clair(1.4); await s(1.6); dit("f2_a", "Ils ont fui là où il n'y a plus de sol."); await s(4.3)
	plan(Vector3(1.3, 2.5, -4.2), Vector3(0, 3.35, 1.2), 34, Vector3(.7, 2.7, -3.5), Vector3(0, 3.45, 1.2), 31, 5.6); (P.l.get_meta("b") as Dictionary).p = Vector3(-1.2, 3.9, 2.4); G.son("lueur_souffle", null, 0); await s(.6); dit("f2_b", "Tu n'as jamais eu besoin de sol. Tombe."); await s(4.8)
	# il se penche, il tombe
	plan(Vector3(2.6, 4.8, 7.2), Vector3(0, 1.8, -3), 52, Vector3(1.4, 6.2, 5.4), Vector3(0, -4, -4), 58, 2.6); H.pied = false; H.vol.pose_net("ouvre"); va(func(k: float) -> void: H.vol.poids = k, 0.0, 1.0, 1.0); await s(1.1); H.vol.pose = "file"; H.chute_auto = true; H.sans_sil = true
	var p0 := H.global_position; var c := {"v": 0.0, "p": p0}; G.son("saut", null, 2, .6); G.son("ruee", null, 0, .6); G.ambiance("vol_vent", -8)
	_maj.append(func(d: float) -> void:
		c.v = minf(130.0, c.v + 38 * d); var w := Vector3(0, -1, -.22 - .1 * sin(T)).normalized(); c.p += w * c.v * d; H.velocity = w * c.v; H.global_position = c.p; vitesse.m.set_shader_parameter("vel", H.velocity))
	await s(1.4); vitesse.visible = true; H.sans_sil = false; plan(Vector3(2.4, 7.0, 3.6), Vector3(0, -1.0, -.6), 58, Vector3(-1.8, 6.0, 4.4), Vector3(0, -3, -1), 66, 2.6, .10, H); G.tremble(.4); G.musique("mus_cosmos_combat", .5); await s(2.4)
	plan(Vector3(-2.6, -6.6, -1.6), Vector3(0, 1.6, 0), 44, Vector3(-1.6, -5.4, -2.2), Vector3(0, 1.8, 0), 40, 2.0, -.12, H); H.vol.pose = "poing"; await s(1.7)
	(P.f as Node3D).global_position = c.p + Vector3(0, -470, -150); ouvre(P.f, 0, 1, 1.4); G.son("faille", null, 4, .8); plan(Vector3(1.6, 7.8, 3.4), Vector3(0, -6, -2.0), 60, Vector3(0, 6.4, 2.6), Vector3(0, -8, -2.6), 76, 2.8, .05, H); await s(2.5)
	G.son("bang", null, 4, .7); G.tremble(1.2, 300); G.ui.eclair(Color(.95, .90, .78), 1.0); noirci(.12); await s(.7)

# ================================================ 3. Vu d'en bas
func _prep_f3() -> void:
	ciel_de(1); _camera(); var g := RandomNumberGenerator.new(); g.seed = 12
	var R := 260.0; monde_ = Monde.new({"r": R, "nom": "", "type": "jardin", "id": 9, "p": Vector3(0, -R, 0), "rot": Vector3(.4, 1.1, .2)}, self); add_child(monde_); monde_.rot = 0.0; monde_.m.set_shader_parameter("rayon", R); monde_.m.set_shader_parameter("teinte", Color(.30, .36, .30)); monde_.m.set_shader_parameter("air", .15); monde_.m.set_shader_parameter("lave", 0.0)
	P.y = func(x: float, z: float) -> float: return sqrt(R * R - x * x - z * z) - R
	var pose := func(x: float, z: float, e: float, yaw: float, dy := 0.0) -> Transform3D: var n := Vector3(x, R + P.y.call(x, z), z).normalized(); var b := Basis(Quaternion(Vector3.UP, n)) * Basis(Vector3.UP, yaw); return Transform3D(b.scaled(Vector3.ONE * e), Vector3(x, P.y.call(x, z) + dy, z))
	P.pose = pose
	# clairière : arbres de verre autour, cristaux, foule tournée vers le ciel
	for sorte in [["arbre_verre", 46, .55, 1.15], ["cristal", 44, .16, .42], ["fleche", 9, .7, 1.2]]:
		var T_: Array[Transform3D] = []
		for i in sorte[1]:
			var an := g.randf() * TAU; var r := g.randf_range(24, 105) if sorte[0] != "fleche" else g.randf_range(62, 120); var x := cos(an) * r; var z := sin(an) * r
			if absf(x) < 9 + absf(z) * .16 and z < 25: x += 20 * signf(x + .01)
			T_.append(pose.call(x, z, g.randf_range(sorte[2], sorte[3]), g.randf() * TAU, -.3))
		for mi: MeshInstance3D in Mats.maillages((load("res://assets/env/%s.glb" % sorte[0]) as PackedScene).instantiate()):
			var ms: ArrayMesh = mi.mesh.duplicate(); for k in ms.get_surface_count(): ms.surface_set_material(k, NivUnivers.matiere(ms.surface_get_material(k).resource_name, "jardin" if sorte[0] == "cristal" else ""))
			var t0 := mi.transform; foule(ms, T_.size(), func(i: int) -> Transform3D: return T_[i] * t0, null)
	var mt := mat_garde(); _ls = [];
	for k in 2:
		var Q: Array[Transform3D] = []
		for i in 34: var x := g.randf_range(-17, 17); var z := g.randf_range(-24, -9) + absf(x) * .30; Q.append(pose.call(x, z, 1.62 * g.randf_range(.92, 1.06), g.randf_range(-.35, .35) + PI * 0.0, .06))
		_ls.append(foule(load("res://assets/chars/armee_%d.res" % k), 34, func(i: int) -> Transform3D: return Q[i], mt))
	P.v = Monde.new({"r": 92.0, "nom": "Tessel", "type": "verre", "id": 0, "p": Vector3(-40, 215, -470), "rot": Vector3(.2, 2.0, .1)}, self); add_child(P.v); P.v.habille(); P.v.arme(3); contre.look_at_from_position(Vector3(.5, .4, .8), Vector3.ZERO); contre.light_energy = 1.0
	fais_aube(1.95, Vector3(3.4, P.y.call(3.4, -2.0) + .05, -2.0), .1); aube.h.joue("Idle_Loop", 0, .5)
	P.ailes = []
	for i in 6:
		var h := Humain.new("garde", 1.62); add_child(h); h.set_p("lisere", .6); h.joue("Idle_Loop", 0); var v := Vol.new(); v.poids = 0.0; h.sk.add_child(v); var b := h.attache("spine_03"); var o: Node3D = (load("res://assets/env/ailes_or.glb") as PackedScene).instantiate(); b.add_child(o); o.basis = h.sk.get_bone_global_rest(h.sk.find_bone("spine_03")).basis.inverse() * Basis(Vector3.UP, PI); var L := []
		for mi: MeshInstance3D in Mats.maillages(o): mi.material_override = CosFx.mat("or_vif", {"force": 1.1}); mi.cast_shadow = 0; L.append(mi)
		var x := [-7.0, -9.6, -12.4, 9.6, 12.6, 15.4][i] as float; var z := [-4.0, -1.5, -5.5, -5.0, -1.8, -4.2][i] as float; h.position = Vector3(x, P.y.call(x, z), z); P.ailes.append({"h": h, "v": v, "a": L, "p": h.position, "t": -1.0, "ph": i * .9})
	poussieres(Vector3(0, 4, -4), Vector3(18, 5, 18), 90, Color(.8, 1, .92, .6)); omni(Vector3(6, 5, 3), Color(1, .86, .64), 2.2, 16)
	_maj.append(func(d: float) -> void:
		for e in P.ailes:
			for i in 2: e.a[i].rotation.y = (sin(T * (9.0 if e.t >= 0 else 1.2) + e.ph) * (.45 if e.t >= 0 else .06) + .2) * (1.0 if i == 0 else -1.0)
			if e.t >= 0: e.t += d; e.h.position = e.p + Vector3(0, 10 * e.t + 9 * e.t * e.t, -8 * e.t * e.t); e.v.poids = minf(1, e.t * 2.5); e.v.pose = "file" if e.t > .9 else "plane"; e.h.rotation.x = -clampf(e.t - .6, 0, 1) * .5)
	fais_fin(1, Vector3(-40, 190, -430), PI, "porte"); H.visible = false; cam.cible = H

func _f3() -> void:
	G.musique("mus_recit", 1.4); G.ambiance("amb_espace", -14); var V: Monde = P.v; var vc := V.position
	plan(Vector3(-1.5, 1.6, 15), Vector3(-3, 12, -40), 50, Vector3(-.6, 2.3, 11), Vector3(-3, 14, -40), 46, 6.4); clair(1.4); await s(1.6); dit("f3_a", "Au début, nous avons cru à une éclipse."); await s(2.2)
	# la lumière s'en va
	create_tween().tween_property(soleil, "light_energy", .45, 2.4); create_tween().tween_property(env, "ambient_light_energy", .5, 2.4); va(func(k: float) -> void: ciel.set_shader_parameter("astre", Vector4(-.55, .32, -.78, k)), 1.0, .25, 2.4); await s(2.6)
	var t := aube.global_position + Vector3(0, 2.0, 0); var te := aube.tete(); omni(te + Vector3(-1.2, -.4, -2.2), Color(1, .88, .68), 1.4, 5); plan(te + Vector3(-1.6, -.1, -3.2), te + Vector3(0, .1, 0), 34, te + Vector3(-1.1, 0, -2.6), te + Vector3(0, .15, 0), 31, 3.4); await s(3.0)
	# le ciel casse, sans un bruit
	G.musique("", .3); G.ambiance(""); plan(Vector3(2, 2.0, 9), vc + Vector3(0, -20, 0), 34, Vector3(1.2, 2.4, 8), vc, 28, 8.4); await s(.7); AudioServer.set_bus_mute(AudioServer.get_bus_index("Effets"), true)
	for x in V.ancres.duplicate(): V.ancres.erase(x); x.queue_free()
	V._ouvre(); V.fissure = .8; V.m.set_shader_parameter("impact", Vector3(.2, .3, 1).normalized()); va(func(k: float) -> void: V.m.set_shader_parameter("impact_r", k), 0.0, 3.8, 1.8); await s(1.8)
	V.explose(vc + Vector3(20, 10, 90), Vector3(-.2, .1, -1).normalized()); G.secousse = 0; await s(.9); dit("f3_b", "Puis le ciel s'est cassé, sans un bruit."); await s(4.6)
	# le souffle arrive en retard
	plan(Vector3(-3.5, 2.4, -7.5), Vector3(3.4, 2.4, -1), 46, Vector3(-2.6, 2.7, -6.6), Vector3(3.4, 2.6, -1), 42, 2.6); await s(.9); AudioServer.set_bus_mute(AudioServer.get_bus_index("Effets"), false); G.son("monde_explose", null, 5, .8); G.son("onde_choc", null, 3, .6); G.tremble(1.3, 400); G.ui.eclair(Color(.8, 1, .92), .35)
	for i in 7: Fx.fumee(self, Vector3(-15 + i * 5, .8, -13 + randf() * 3), 9, 5.0, Color(.55, .60, .52), 2.2, 20, 3, .2, 0, .5); Fx.eclats(self, Vector3(-12 + i * 4, 5, -14), 10, "os", 22, .16, Vector3(0, .1, 1))
	for i in 6: G.son("verre_casse", null, 0, .7 + i * .1); await s(.11)
	await s(1.0); G.musique("mus_combat", .6)
	# l'Aube ouvre ses ailes
	aube.halo.visible = true; va(func(k: float) -> void: for x: Node3D in aube.ail: x.scale = Vector3.ONE * k, .02, 1.0, .9, Tween.TRANS_BACK, Tween.EASE_OUT); va(func(k: float) -> void: (aube.halo.material_override as ShaderMaterial).set_shader_parameter("force", k), 0.0, .9, 1.0); aube.vol.pose_net("ouvre"); va(func(k: float) -> void: aube.vol.poids = k, 0.0, 1.0, .7); G.son("aile", null, 4, .7); plan(t + Vector3(2.2, -1.6, -5.4), t + Vector3(0, .3, 0), 46, t + Vector3(1.4, -1.8, -6.4), t + Vector3(0, 1.0, 0), 50, 4.4); await s(.6); dit("f3_c", "À toutes les ailes. Il arrive."); await s(2.7)
	create_tween().tween_property(aube, "global_position", aube.global_position + Vector3(-6, 70, -60), 2.6).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN); for e in P.ailes: e.t = 0.0; G.son("aile", null, -2, 1.0 + randf() * .2); await s(.13)
	plan(Vector3(0, .9, 9), Vector3(0, 6, -10), 58, Vector3(0, .8, 9.6), Vector3(-6, 42, -70), 56, 2.4, .05); await s(2.2)
	# lui, au milieu des débris
	H.visible = true; H.global_position = vc + Vector3(0, -6, 60); H.reset_physics_interpolation(); H.h.set_lueur(2.5); V.lum.light_energy = 5
	var q := H.centre(); for i in 5: lueur_n(q + Vector3(cos(i * 1.3) * 3.4, sin(i * 2.1) * 2.0, sin(i * 1.3) * 2.0), .8)
	aube.visible = false; omni(q + Vector3(-3, 3, 5), Color(1, .92, .78), 5.0, 14); plan(q + Vector3(4, -1.4, 12), q, 38, q + Vector3(1.4, -.8, 6.6), q + Vector3(0, .5, 0), 32, 4.4, .03); G.son("lueur_souffle", null, 2, .6); await s(3.6); noirci(.6); await s(.7)

# ================================================ 4. L'Aube, dans les débris
func _prep_f4() -> void:
	ciel_de(1, 1.0); _camera(); contre.look_at_from_position(Vector3(.6, .5, .6), Vector3.ZERO); contre.light_energy = 1.0
	monde_ = Monde.new({"r": 92.0, "nom": "", "type": "verre", "id": 0, "p": Vector3(-70, -20, -230)}, self); add_child(monde_); monde_.explose(monde_.position, Vector3(.3, .2, -1).normalized(), true)
	var L := [[Vector3(0, -7.4, 0), 7.6]]; for i in 70: var a := randf() * TAU; var r := randf_range(16, 120); L.append([Vector3(cos(a) * r, randf_range(-26, 30), sin(a) * r - 30), randf_range(.6, 5.0)])
	var ro := rocs_(L, "falaise"); ro.W[0] = Vector3(.0001, 0, 0); ro.B[0] = Basis(); ro._pose(0)
	fais_aube(1.8, Vector3(0, -1.0, .4), 0.0); P.sol = _haut_roc(ro); aube.global_position.y = P.sol; aube.h.joue("Crouch_Idle_Loop", 0, .4)
	for x: Node3D in aube.ail: x.scale = Vector3.ONE * .55; x.rotation.x = .5
	fais_fin(2, Vector3(.6, P.sol + 5.5, -34), PI, "file"); cam.cible = H; H.sans_sil = true
	P.l = lueur_n(Vector3(1.8, P.sol + 4.5, -10), 1.2); (P.l as Node3D).visible = false; poussieres(Vector3(0, P.sol + 2, 0), Vector3(12, 6, 12), 90, Color(.8, 1, .92, .5))
	P.k = omni(Vector3(-2.4, P.sol + 3.2, -3.0), Color(1, .90, .72), 1.8, 9)

func _haut_roc(ro: CosFx.Rocs) -> float:
	# sommet du rocher sous les pieds, à l'aplomb
	var m := CosFx.Rocs.maille(0); var T_ := Transform3D(ro.B[0].scaled(Vector3.ONE * ro.R[0]), ro.P[0]); var y := -99.0
	for v in m.get_faces(): var p: Vector3 = T_ * v; if Vector2(p.x, p.z - .4).length() < 1.1: y = maxf(y, p.y)
	return y - .12

func _f4() -> void:
	G.musique("mus_souvenir", 1.0); G.ambiance("amb_espace", -10); var y: float = P.sol; var te := Vector3(0, y + 2.4, 0)
	plan(Vector3(-13, y + 1.0, 17), Vector3(0, y + 2.5, -14), 46, Vector3(-8, y + 1.8, 13), Vector3(0, y + 2.2, -10), 42, 5.2); clair(1.4); await s(2.4)
	# il descend devant elle
	H.vol.pose = "plane"; create_tween().tween_property(H, "global_position", Vector3(.5, y + 1.3, -6.0), 3.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); G.son("ruee", null, -6, .5); await s(2.6)
	plan(Vector3(1.8, y + 1.1, 3.8), Vector3(.2, y + 3.2, -6), 44, Vector3(1.4, y + 1.3, 3.2), Vector3(.2, y + 3.4, -6), 41, 4.0); await s(1.2)
	te = aube.tete(); (P.k as Node3D).position = te + Vector3(-1.4, .3, -2.4); plan(te + Vector3(-1.5, .1, -3.2), te + Vector3(0, .05, 0), 34, te + Vector3(-1.0, .15, -2.5), te + Vector3(0, .1, 0), 31, 7.4); dit("f4_a", "Tu pouvais me tuer. Pourquoi tu ne le fais pas ?"); await s(4.0)
	var c := H.centre() + Vector3(0, 1.3, 0); plan(c + Vector3(.9, -.5, 4.4), c, 34, c + Vector3(.5, -.4, 3.5), c + Vector3(0, .05, 0), 30, 3.2); await s(2.9)
	# la lueur se montre
	(P.l as Node3D).visible = true; (P.l.get_meta("b") as Dictionary).p = H.centre() + Vector3(-1.7, 1.2, -1.8); G.son("lueur_souffle", null, 1, .7); plan(te + Vector3(1.9, .5, 2.2), H.centre() + Vector3(0, .6, 0), 42, te + Vector3(1.5, .6, 1.8), H.centre() + Vector3(-.4, .8, 0), 38, 6.4); await s(.4); dit("f4_b", "Cette lueur, derrière toi. Elle te ressemble."); await s(4.0)
	# elle a deux yeux, un instant
	va(func(k: float) -> void: (P.l as Node3D).scale = Vector3.ONE * k, 1.0, 1.35, 2.0); await s(1.9)
	var l: Vector3 = (P.l as Node3D).global_position; plan(l + Vector3(1.5, .1, 7.2), l + Vector3(.95, .1, 0), 38, l + Vector3(1.2, .1, 6.2), l + Vector3(.95, .12, 0), 34, 4.8); await s(.2); dit("f4_c", "Ne l'écoute pas. Pas encore."); await s(4.2)
	# il se détourne et tombe vers le ciel
	(P.l as Node3D).visible = false; H.chute_auto = true; H.sans_sil = false; H.vol.pose = "file"; var w := Vector3(.25, .55, -1).normalized(); var e := {"v": 0.0}; _maj.append(func(d: float) -> void: e.v = minf(120, e.v + 60 * d); H.velocity = w * e.v; H.global_position += H.velocity * d)
	G.son("ruee", null, 2, .7); G.tremble(.4); plan(te + Vector3(1.6, -.6, 4.4), te + Vector3(.4, 1.8, -6), 50, te + Vector3(1.8, -.7, 5.0), te + Vector3(1.4, 4.0, -9), 52, 3.0); await s(2.8)
	# elle regarde sa lame : il y reste un peu de noir
	aube.h.joue("Idle_Loop", 1.2, .5); (P.l as Node3D).visible = true; (P.l as Node3D).scale = Vector3.ONE * .45; te.y = y + 2.75; var g := aube.h.os_monde("hand_r"); (P.l.get_meta("b") as Dictionary).p = g + Vector3(-.25, .5, -.6); plan(te + Vector3(-1.9, -.1, -3.6), te + Vector3(0, -.25, 0), 36, te + Vector3(-1.3, 0, -2.9), te + Vector3(-.1, -.15, 0), 32, 4.0); G.son("lueur_souffle", null, -4, 1.1); await s(3.2); noirci(.7); await s(.8)

# ================================================ 5. La galerie des rochers
func _prep_f5() -> void:
	ciel_de(2, .8); _camera(); ciel.set_shader_parameter("neb", .42); contre.look_at_from_position(Vector3(-.6, .7, .5), Vector3.ZERO); contre.light_color = Color(.92, .92, .96); contre.light_energy = 1.1; env.ambient_light_color = Color(.50, .50, .54); env.ambient_light_energy = .8; soleil.light_color = Color(1, .90, .78); contre.light_energy = 1.7
	var me := (Mats.maillages((load("res://assets/env/rocher_l.glb") as PackedScene).instantiate())[0] as MeshInstance3D).mesh; var N: int = [120, 220, 340][int(G.rg.qualite)]
	# une spirale sans fin de socles ; sur chacun, le même rocher
	var T_: Array[Transform3D] = []
	for i in N: var a := i * .185; var r := 17.0 + i * .22; var p := Vector3(cos(a) * r, i * .20 - 6.0, sin(a) * r); T_.append(Transform3D(Basis(Vector3.UP, atan2(-p.x, -p.z)).scaled(Vector3.ONE * 2.1), p))
	P.T = T_; P.vide = 9; var v: int = P.vide
	var mt := CosFx.Rocs.matiere("basalte").duplicate() as StandardMaterial3D; mt.vertex_color_use_as_albedo = false; mt.albedo_color = Color(.95, .90, .84); mt.uv1_scale = Vector3.ONE * .8; mt.rim_enabled = true; mt.rim = .5; mt.rim_tint = .3
	foule(me, N, func(i: int) -> Transform3D: return T_[i] if i != v else Transform3D(Basis().scaled(Vector3.ONE * .0001), T_[i].origin), mt)
	var so := CosFx.Rocs.maille(1); var dessus := so.get_aabb().end.y; foule(so, N, func(i: int) -> Transform3D: return Transform3D(Basis(Vector3.UP, i * 1.7).scaled(Vector3(2.5, 1.5, 2.5)), T_[i].origin - Vector3(0, dessus * 1.5 - .28, 0)), CosFx.Rocs.matiere("basalte"))
	# deux chaînes d'or par rocher, tendues vers le haut
	var ch := (Mats.maillages((load("res://assets/env/maillon.glb") as PackedScene).instantiate())[0] as MeshInstance3D).mesh; var nm := 9; var K: Array[Transform3D] = []
	for i in mini(N, 90):
		if i == v: continue
		for c in 2:
			var p0: Vector3 = T_[i] * Vector3((1.0 if c == 0 else -1.0) * .98, .98, .05); var w: Vector3 = (T_[i].basis * Vector3((1.0 if c == 0 else -1.0) * .55, 1.0, -.1)).normalized()
			for k in nm: var b := Basis(w.cross(Vector3.UP).normalized(), w, w.cross(w.cross(Vector3.UP)).normalized()) * Basis(Vector3.UP, PI * .5 * (k % 2)) * Basis(Vector3.BACK, PI * .5); K.append(Transform3D(b.scaled(Vector3.ONE * .85), p0 + w * (.55 * k)))
	foule(ch, K.size(), func(i: int) -> Transform3D: return K[i], NivUnivers.matiere("or"))
	fais_fin(3, Vector3(0, -4.0, 2.0), 0.0, "plane"); cam.cible = H; P.l = lueur_n(Vector3(1.8, -1.6, 1.2), .9); poussieres(Vector3(0, 0, 0), Vector3(24, 10, 24), 120, Color(1, .74, .42, .6))
	_ls = [omni(Vector3.ZERO, Color(1, .90, .74), 3.0, 14)]

func _f5() -> void:
	G.musique("mus_souvenir", 1.2); G.ambiance("amb_cellule", -8); var T_: Array[Transform3D] = P.T; var lp: OmniLight3D = _ls[0]
	var de := func(i: int, av: float, lat: float, h: float) -> Vector3: var p := T_[i].origin; var f := -T_[i].basis.z.normalized() * -1.0; var u := Vector3(-p.x, 0, -p.z).normalized(); return p + u * av + u.cross(Vector3.UP) * lat + Vector3(0, h, 0)
	# un visage de pierre. le sien.
	lp.position = de.call(3, 4.0, 2.6, 3.2); plan(de.call(3, 4.6, 1.8, 1.7), de.call(3, .3, 0, 2.0), 34, de.call(3, 3.7, .9, 1.8), de.call(3, .3, 0, 2.05), 30, 5.4); clair(1.6); G.son("chaine_cliquetis", null, -4, .7); await s(2.0); dit("f5_a", "Tu crois être le premier ? Compte-les."); await s(3.1)
	# puis un autre. puis tous.
	lp.position = de.call(5, 6.0, 0, 3.6); lp.omni_range = 22; plan(de.call(4, 5.4, 5.0, 2.0), de.call(7, 0, 0, 1.8), 46, de.call(7, 6.4, 3.0, 2.6), de.call(12, 0, 0, 2.0), 52, 5.6); for i in 4: get_tree().create_timer(i * 1.1, false).timeout.connect(func() -> void: if vivant and not fin: G.son("chaine_tension", null, -8, .6 + i * .05))
	await s(5.2)
	(P.l as Node3D).visible = true; plan(Vector3(2, 3.0, 7), Vector3(0, -1, -8), 58, Vector3(7, 34, 44), Vector3(0, 12, 0), 62, 8.2, .06); await s(.6); G.tremble(.3); G.son("cloche_grave", null, 0, .5); await s(1.2); dit("f5_b", "Un rocher par univers. Un seul s'est levé."); await s(5.9)
	# le socle vide
	var v: int = P.vide; H.global_position = de.call(v, 5.2, .4, .3); var u: Vector3 = (T_[v].origin - H.global_position); H.cap = atan2(-u.x, -u.z); H.rotation.y = H.cap; H.reset_physics_interpolation(); lp.position = de.call(v, 3.0, 2.5, 4.0); (P.l.get_meta("b") as Dictionary).p = de.call(v, .4, 0, 2.2)
	plan(de.call(v, 10.4, 2.6, 2.6), de.call(v, 0, 0, 1.3), 46, de.call(v, 8.8, 1.9, 2.9), de.call(v, 0, 0, 1.3), 42, 5.0); G.son("lueur_souffle", null, 1, .6); await s(1.0); dit("f5_c", "Ils sont tous le même. Ils sont tous lui."); await s(3.8)
	var c := H.centre() + Vector3(0, 1.3, 0); var av := (T_[v].origin - H.global_position).normalized(); av.y = 0; plan(c + av * 4.2 + av.cross(Vector3.UP) * 1.1 - Vector3(0, .3, 0), c, 34, c + av * 3.2 + av.cross(Vector3.UP) * .6 - Vector3(0, .2, 0), c + Vector3(0, .05, 0), 29, 3.8); lp.position = c + av * 3.0 + Vector3(1, 1, 1); await s(3.4)
	# dans la rangée, une fissure
	lp.position = de.call(20, 4.0, 1.5, 3.4); plan(de.call(20, 3.4, .8, 1.9), de.call(20, .3, 0, 2.1), 30, de.call(20, 2.6, .4, 2.0), de.call(20, .3, 0, 2.15), 26, 3.2); var x := lueur_n(de.call(20, .95, .05, 2.05), .28); x.scale = Vector3.ONE * .01; await s(1.2); create_tween().tween_property(x, "scale", Vector3.ONE, .5); G.son("roche_craque", null, 4, .7); G.tremble(.35, 60); await s(1.5); noirci(.12); await s(.6)

# ================================================ 6. Le dormeur
func _prep_f6() -> void:
	ciel_de(3, .55); _camera(); contre.look_at_from_position(Vector3(.7, .5, .5), Vector3.ZERO); contre.light_energy = 1.0
	# un colosse de pierre, endormi ; autour, des univers qu'il a déjà respirés
	var h := Humain.new("heros", 46.0); add_child(h); h.position = Vector3(0, -34, -120); h.rotation.y = PI; h.joue("Crouch_Idle_Loop", 0, .12); h.set_p("lisere", .5); P.col = h; h.mi.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 7, 6)); P.b = []
	for i in 11: var a := i * TAU / 11; var r := 95.0 + 22 * sin(i * 2.3); var m := bulle_(Vector3.ZERO, 7.0 + 6.0 * absf(sin(i * 1.7)), i); P.b.append({"m": m, "a": a, "r": r, "y": 26 * sin(i * 1.9)})
	_maj.append(func(d: float) -> void:
		for e in P.b: e.a += d * .045; e.m.global_position = Vector3(cos(e.a) * e.r, 18 + e.y, sin(e.a) * e.r - 120))
	fais_fin(4, Vector3(0, 0, 6), 0.0, "plane"); cam.cible = H
	var g := Humain.new("juge4", 6.0); add_child(g); g.position = Vector3(-15, -10, -12); g.rotation.y = -2.0; g.set_p("lisere", .3); g.joue("Idle_Loop", 0, .4); P.g = g; omni(Vector3(-9, 2.5, -7), Color(1, .86, .62), 3.2, 16)
	P.n = []; for i in 14: var l := lueur_n(Vector3(cos(i * .9) * 9, 2 + sin(i * 1.7) * 5, sin(i * .9) * 9 - 4), .9); l.visible = false; P.n.append(l)
	poussieres(Vector3(0, 2, 0), Vector3(16, 8, 16), 110, Color(.9, .84, .7, .6)); P.k = omni(Vector3(2, 4, 2), Color(1, .93, .80), 3.0, 12)
	# la lueur, quand elle prend forme : le même corps, sans la pierre, tout noir
	var d := Humain.new("heros", 1.75); add_child(d); d.set_pierre(1); d.set_armure(1); d.joue("Idle_Loop", 0, .5); d.visible = false; P.d = d
	for m in [d.m_corps, d.m_arm]: m.set_shader_parameter("lisere", 1.6); m.set_shader_parameter("brillance", 2.4)

func _f6() -> void:
	G.musique("mus_recit", 1.0); G.ambiance("amb_espace", -10); var g: Humain = P.g; var tg := g.os_monde("Head"); var q := H.centre()
	plan(Vector3(3.6, 3.4, 16), Vector3(-5, 3, -14), 50, Vector3(2.4, 2.8, 13), Vector3(-7, 3, -14), 46, 5.4); clair(1.5); await s(1.4); dit("f6_a", "Ton nom, c'est la Fin."); await s(3.6)
	var f := (q - tg).normalized(); f.y = 0; f = f.normalized(); plan(tg + f * 8.0 - Vector3(0, 1.0, 0), tg + Vector3(0, .3, 0), 34, tg + f * 6.4 - Vector3(0, .8, 0), tg + Vector3(0, .4, 0), 30, 9.0); await s(.5); dit("f6_b", "On ne t'a pas enchaîné pour te punir. On t'a enchaîné pour durer."); await s(5.0)
	# elle se défait en pages d'or
	plan(q + Vector3(1.5, .9, 5.6), Vector3(-9, 2, -12), 48, q + Vector3(1.2, 1.0, 5.0), Vector3(-10, 3, -14), 46, 4.4); await s(1.6); va(func(k: float) -> void: g.set_p("dissol", k), 0.0, 1.0, 2.4); CosFx.gerbe(self, tg - Vector3(0, 4, 0), Vector3.ZERO, Color(1, .84, .5), 90, 9, .35, 3.0); G.son("lueur_absorption", null, 2, .6); await s(2.5); g.visible = false
	# le colosse
	plan(Vector3(0, 1.0, 13), Vector3(0, 4, -40), 40, Vector3(0, 5, 34), Vector3(0, 20, -120), 58, 8.0); G.son("cloche_grave", null, 4, .4); G.tremble(.5, 200); for l in P.n: l.visible = true
	await s(1.2); dit("f6_c", "Je suis ce qui reste du ciel d'avant. Et du ciel d'avant lui."); await s(6.3)
	# les lueurs se rassemblent et prennent sa forme
	var d: Humain = P.d; var pd := Vector3(0, .05, -.2); d.position = pd; d.rotation.y = PI; H.global_position = Vector3(0, 0, 6.4); H.reset_physics_interpolation(); (P.k as Node3D).position = Vector3(2.5, 4, 3)
	plan(Vector3(4.6, 2.2, 8.6), Vector3(0, 2.2, 1.6), 46, Vector3(3.4, 2.4, 9.6), Vector3(0, 2.4, 1.0), 42, 5.0); for i in P.n.size(): var b: Dictionary = P.n[i].get_meta("b"); var p0: Vector3 = b.p; va(func(k: float) -> void: b.p = p0.lerp(pd + Vector3(0, .6 + i * .2, 0), k), 0.0, 1.0, 1.8 + i * .05, Tween.TRANS_CUBIC, Tween.EASE_IN)
	G.son("lueur_souffle", null, 4, .5); await s(2.0); CosFx.fumee_noire(self, pd + Vector3(0, 1.8, 0), 26, 2.6, 1.8, 3.0, 1.6); G.son("pouvoir", null, 2, .8); G.tremble(.8, 200); d.visible = true; for l in P.n: l.visible = false
	CosFx.choc(self, pd + Vector3(0, 1.8, 0), 14, .9, Color(.95, .88, .74), .2, .8); await s(2.4)
	var te := d.os_monde("Head"); plan(te + Vector3(.9, -.1, 3.6), te, 34, te + Vector3(.35, 0, 2.6), te + Vector3(0, .05, 0), 29, 5.8); (P.k as Node3D).position = te + Vector3(-1.4, .6, 2.2); await s(.4); dit("f6_d", "C'est toi qui te réveilles. À chaque fois."); await s(5.0)
	# le colosse ouvre un œil
	d.visible = false; var o: Vector3 = (P.col as Humain).os_monde("Head"); G.musique("", .3); plan(o + Vector3(12, -6, 62), o, 38, o + Vector3(6, -4, 50), o, 33, 3.4); await s(1.2); G.son("roche_craque", null, 5, .4); G.tremble(1.0, 300); for x in [-1.0, 1.0]: CosFx.eclair(self, o + Vector3(x * 2.6, 1.6, 7.5), 5, Color(.95, .90, .78), 1.6, 2.2)
	await s(1.6); noirci(.1); await s(.6)

# ================================================ 7. La dernière étoile, et deux fins
func _prep_f7() -> void:
	ciel_de(4, 1.0); _camera(); ciel.set_shader_parameter("neb", .22); ciel.set_shader_parameter("etoiles", .15); ciel.set_shader_parameter("r_astre", .0001); ciel.set_shader_parameter("disque", 0.0); ciel.set_shader_parameter("fissure", 0.0); env.ambient_light_color = Color(.40, .40, .44); env.ambient_light_energy = .35; soleil.light_energy = 0.0; contre.light_energy = .45
	fais_fin(4, Vector3.ZERO, 0.0, "plane"); debout(H, "Idle_Loop", .5); cam.cible = H; var ik := H.h.ik; ik.active = true; ik.pieds = false; P.bras = {"cible": Vector3(.62, 2.05, -1.30), "w": 1.0}; ik.bras["r"] = P.bras; ik.regard = Vector3(.6, 2.6, -1.5); ik.w_regard = .8
	var ro := rocs_([[Vector3(0, -8.2, 0), 8.6]], "basalte"); ro.W[0] = Vector3(.0001, 0, 0); ro.B[0] = Basis(); ro._pose(0); var y := _haut_roc(ro); ro.P[0].y -= y; ro._pose(0)
	# l'étoile, comme au premier jour
	var m := MeshInstance3D.new(); var sp := SphereMesh.new(); sp.radius = 1; sp.height = 2; sp.radial_segments = 48; sp.rings = 32; m.mesh = sp; var q := CosFx.mat("etoile"); m.material_override = q; m.cast_shadow = 0; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(m); P.et = m; P.qe = q
	var c := MeshInstance3D.new(); var qd := QuadMesh.new(); qd.size = Vector2.ONE * 7.0; c.mesh = qd; c.material_override = CosFx.mat("couronne"); c.cast_shadow = 0; m.add_child(c); P.le = omni(Vector3.ZERO, Color(1, .76, .44), 5.0, 9.0, m); P.v = 1.0; P.libre = false; P.main = H.h.attache("hand_r")
	_maj.append(func(d: float) -> void:
		var v: float = P.v; if not P.libre: m.global_position = (P.main as Node3D).global_position + Vector3(-.02, .60 * clampf(v * 1.4, .2, 1), -.14)
		m.scale = Vector3.ONE * maxf(.001, .27 * v * (1 + .012 * sin(T * 9))); m.visible = v > .004; (P.le as OmniLight3D).light_energy = 5.0 * minf(v, 3.0) * (1 + .1 * sin(T * 13) * sin(T * 7.3)); m.rotation.y += d * .12)
	fais_aube(1.8, Vector3(3.3, .02, 1.0), .75); aube.h.joue("Crouch_Idle_Loop", 0, .35); P.l = lueur_n(Vector3(-2.2, 3.0, 1.0), 1.0); poussieres(Vector3(0, 2.4, -1.2), Vector3(4, 2.5, 4), 60, Color(1, .74, .42, .7)); G.heros = H

func _f7() -> void:
	G.musique("mus_fin", 1.5); G.ambiance("amb_espace", -14); await get_tree().process_frame
	var c := (P.et as Node3D).global_position
	plan(c + Vector3(.10, .12, -.70), c, 34, c + Vector3(-1.3, 0, -3.2), c + Vector3(-.4, .05, .2), 42, 6.4); clair(1.8); await s(2.4); dit("f7_a", "Il n'en reste qu'une. Elle tient dans ta main."); await s(3.9)
	var te := aube.tete(); omni(te + Vector3(-1.4, .2, -1.8), Color(1, .86, .64), 1.5, 5); plan(te + Vector3(-2.2, .2, -2.6), te, 36, te + Vector3(-1.7, .2, -2.1), te + Vector3(0, .05, 0), 32, 6.0); await s(.4); dit("f7_b", "Tu n'es pas obligé de fermer."); await s(5.2)
	plan(Vector3(-1.0, 2.2, -5.4), Vector3(.2, 2.6, 0), 44, Vector3(-.4, 2.3, -4.9), Vector3(.2, 2.65, 0), 42, 9.0); await s(1.2)
	choisit = true; saut = false; G.ui.noir.color.a = 0; G._voix.stop(); G.sous_titre.emit("", 0.0); G.ui.passer_ok = false; var r := {"c": -1}
	if has_meta("choix"): r.c = int(get_meta("choix"))
	else: G.ui.choix_fin("Fermer la main", "Ouvrir la main", func(i: int) -> void: r.c = i)
	while r.c < 0 and vivant: await get_tree().process_frame
	if not vivant: return
	G.sv.fin = r.c; G.sauve(); await s(.4)
	if r.c == 0: await _fin_fermer()
	else: await _fin_ouvrir()
	await _generique(); choisit = false; saut = true

func _fin_fermer() -> void:
	G.son("soleil_eteint", null, 3); plan(Vector3(-1.5, 2.0, -4.4), Vector3(.3, 2.6, -.5), 40, Vector3(-1.0, 2.1, -3.6), Vector3(.5, 2.7, -.8), 34, 3.4); va(func(k: float) -> void: P.v = k, 1.0, 1.35, 1.6); await s(1.7); va(func(k: float) -> void: P.v = k, 1.35, 0.0, .45, Tween.TRANS_EXPO, Tween.EASE_IN); await s(.5); G.musique("", .2); G.tremble(1.0, 300); CosFx.eclair(self, (P.main as Node3D).global_position, 5, Color(1, .86, .6), .4, 1.6); create_tween().tween_property(env, "ambient_light_energy", .03, .8); create_tween().tween_property(contre, "light_energy", .10, .8); ciel.set_shader_parameter("neb", .03); ciel.set_shader_parameter("etoiles", 0.0)
	await s(2.4); plan(Vector3(-.6, 2.4, -7), Vector3(0, 2.0, 0), 42, Vector3(0, 4.0, -30), Vector3(0, 2.0, 0), 42, 5.0); await s(2.4); noirci(1.4); await s(2.6)
	# un million d'hivers plus tard : le rocher, la lueur
	H.visible = false; aube.visible = false; (P.l.get_meta("b") as Dictionary).p = Vector3(.3, 3.2, -4.2); var h := Humain.new("heros", 1.75); add_child(h); h.joue("Crouch_Idle_Loop", 0, .01); h.set_p("lisere", .3); var o := h.os_monde("Head"); omni(o + Vector3(-1.8, 1.6, -2.4), Color(.80, .84, .90), 2.4, 7); create_tween().tween_property(env, "ambient_light_energy", .12, 1.0); await get_tree().process_frame; o = h.os_monde("Head")
	va(func(k: float) -> void: (P.l.get_meta("b") as Dictionary).p = Vector3(.3, 3.2, -4.2).lerp(o + Vector3(.1, .1, -.9), k), 0.0, 1.0, 5.0); plan(o + Vector3(1.6, .3, -4.4), o, 36, o + Vector3(.7, .2, -3.0), o, 31, 6.0); clair(1.2); G.son("lueur_souffle", null, 2, .8); await s(3.0); dit("f7_c", "Réveille-toi."); await s(2.6); G.son("roche_craque", null, 5, .6); G.tremble(.6, 100); await s(.5); noirci(.06); await s(1.6)

func _fin_ouvrir() -> void:
	G.musique("mus_victoire", 1.2, false); (P.bras as Dictionary).cible = Vector3(.75, 2.5, -1.35); P.libre = true; var m: Node3D = P.et; var p0 := m.global_position; G.son("souvenir", null, 2); G.son("lueur_absorption", null, 0, 1.2)
	plan(Vector3(-1.6, 1.8, -4.6), p0 + Vector3(-.3, .3, 0), 42, Vector3(-2.2, 1.3, -5.2), p0 + Vector3(-.2, 3.2, 0), 50, 4.2); va(func(k: float) -> void: m.global_position = p0 + Vector3(0, 9.0 * k * k, -3.0 * k), 0.0, 1.0, 4.4); va(func(k: float) -> void: P.v = k, 1.0, 1.8, 4.4); await s(4.0)
	# elle grandit : le premier ciel d'une nouvelle nuit
	plan(Vector3(4.2, 1.6, 9.5), Vector3(.4, 5, -20), 50, Vector3(3.2, 1.9, 8.0), Vector3(.4, 5.4, -20), 46, 8.0); m.global_position = Vector3(-1, 13, -60); va(func(k: float) -> void: P.v = k, 3.0, 22.0, 5.0); (P.le as OmniLight3D).omni_range = 200; G.tremble(.4, 200); create_tween().tween_property(env, "ambient_light_energy", .6, 5.0); soleil.look_at_from_position(Vector3(0, .25, -1), Vector3.ZERO); soleil.light_color = Color(1, .84, .60); create_tween().tween_property(soleil, "light_energy", 1.15, 5.0)
	va(func(k: float) -> void: ciel.set_shader_parameter("neb", k), .22, 1.0, 6.0); va(func(k: float) -> void: ciel.set_shader_parameter("etoiles", k), .15, 1.0, 6.0); await s(4.6)
	# il redevient pierre. personne ne l'enchaîne.
	H.h.ik.w_regard = 0; var pi := H.h.chute; va(func(k: float) -> void: (P.bras as Dictionary).w = 1.0 - k, 0.0, 1.0, 1.5); H.h.joue("Crouch_Idle_Loop", 2.0, .3); aube.h.joue("Idle_Loop", 2.0, .4); G.son("roche_craque", null, 0, .6); var c := H.centre(); plan(c + Vector3(-2.4, .4, -4.8), c + Vector3(.5, -.1, 0), 42, c + Vector3(-1.5, .3, -3.9), c + Vector3(.4, -.2, 0), 38, 7.0); va(func(k: float) -> void: H.h.set_pierre(k), pi, 0.0, 4.0); va(func(k: float) -> void: H.h.set_armure(k), 1.0, 0.0, 3.0); H.couronne.visible = false; H.anneau2.visible = false; H.aura.emitting = false; for e in H.epaules: e.visible = false
	await s(1.8); G.son("roche_craque", null, 0, .5); await s(2.4); create_tween().tween_property(aube, "global_position", Vector3(1.9, .02, .5), 2.0); await s(1.0); dit("f7_d", "Je monte la garde. Dors."); plan(Vector3(2.5, 2.6, 9.0), Vector3(1.0, 2.6, -12), 48, Vector3(3.2, 3.4, 13.0), Vector3(1.0, 4.6, -20), 50, 7.5); (P.l.get_meta("b") as Dictionary).p = Vector3(-6, 5, -10); await s(6.4); noirci(1.6); await s(2.0)

func _generique() -> void:
	G.musique("mus_fin", 1.0); G.ui.bandes = 0; var L := CanvasLayer.new(); L.layer = 50; add_child(L); var S: Vector2 = G.ui.hud.size; var lignes := [["Le Millionième Hiver", 60], ["Chapitre II : La Fin", 36], ["", 30], ["Un jeu Super Essence Studio", 32], ["", 20], ["La Fin   ·   L'Aube", 28], ["La Jardinière   ·   L'Orfèvre   ·   La Greffière   ·   Le Sonneur", 28], ["", 20], ["Animations et corps de base : Quaternius, CC0", 24], ["Matières numérisées : Poly Haven, CC0", 24], ["Moteur : Godot Engine, MIT", 24], ["Polices : Uncial Antiqua, Alegreya Sans, OFL", 24], ["Voix de synthèse : Supertonic 3", 24], ["", 40], ["Il reste des ciels.", 34]]
	var y: float = S.y; var N: Array = []
	for l in lignes:
		if l[0] != "": var b: Label = G.ui._lab(l[0], l[1]); b.position = Vector2(0, y); b.size.x = S.x; b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; L.add_child(b); N.append([b, y])
		y += l[1] * 1.7
	var t := 0.0; G.ui.passer_ok = true; var stop := {"v": false}; var k := func() -> void: stop.v = true
	G.ui.passe.connect(k); var haut: float = y - S.y * .5
	while t * 62.0 < haut and not stop.v and vivant:
		t += get_process_delta_time()
		for n in N: n[0].position.y = n[1] - t * 62.0
		await get_tree().process_frame
	if not vivant: return
	if not stop.v: await get_tree().create_timer(2.5).timeout
	L.queue_free(); G.ui.passer_ok = false
