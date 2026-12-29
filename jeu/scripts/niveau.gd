class_name Niveau extends Node3D
# Base des lieux : lumière, ciel, règles de combat, outils de scène
var dome: Rendu.Dome; var heros: Heros; var cam: Cam; var env: Environment; var soleil: DirectionalLight3D; var ciel: ShaderMaterial; var c_poussiere := Color(.50, .45, .38); var y_mort := -60.0; var gardes: Array = []; var jetons := 0; var jetons_max := 2; var calme := false; var sauve_pos := false; var vivant := true; var expo := 1.0
func monde(amb: Color, amb_e: float, brume: Color, densite: float, sol_dir: Vector3, sol_c: Color, sol_e: float) -> void:
	G.niveau = self; var w := WorldEnvironment.new(); env = Environment.new(); env.background_mode = Environment.BG_SKY; var s := Sky.new(); ciel = ShaderMaterial.new(); ciel.shader = load("res://shaders/ciel.gdshader"); ciel.set_shader_parameter("pano", load("res://assets/tex/ciel_d.jpg")); s.sky_material = ciel; s.radiance_size = Sky.RADIANCE_SIZE_64; s.process_mode = Sky.PROCESS_MODE_QUALITY; env.sky = s
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR;  env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = 5.0
	env.fog_enabled = densite > 0; env.fog_light_color = brume; env.fog_density = densite; env.fog_sky_affect = 0.0; env.glow_enabled = true; env.glow_intensity = .55; env.glow_strength = 1.0; env.glow_bloom = .04; env.glow_hdr_threshold = 1.05; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.adjustment_enabled = true; env.adjustment_contrast = 1.05; env.adjustment_saturation = 1.04; w.environment = env; add_child(w)
	dome = Rendu.Dome.new(env); add_child(dome); soleil = DirectionalLight3D.new(); add_child(soleil); soleil.look_at_from_position(sol_dir, Vector3.ZERO); soleil.light_color = sol_c; soleil.light_energy = sol_e; soleil.shadow_enabled = true; soleil.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; soleil.directional_shadow_max_distance = 70; soleil.shadow_blur = 1.2; soleil.directional_shadow_split_1 = .22; soleil.directional_shadow_blend_splits = true; soleil.directional_shadow_fade_start = .72; soleil.shadow_bias = .06; soleil.shadow_normal_bias = 1.6; lumiere(); env.ambient_light_color = amb; env.ambient_light_energy = amb_e; qualite(int(G.rg.qualite))
func soleils(d: Array) -> void: for i in 4: _ciel_met("s%d" % i, d[i])
# Toucher au ciel oblige le moteur à recalculer toute sa carte de reflets : on n'y touche que si l'écart se voit
var _cv := {}
func _ciel_met(k: String, v: Variant) -> void:
	var o: Variant = _cv.get(k); var e := 1.0
	if o != null:
		if v is Vector4: e = (v - o).length() * 1.6
		elif v is Color: e = maxf(absf(v.r - o.r), maxf(absf(v.g - o.g), absf(v.b - o.b))) * 2.0
		elif v is float: e = absf(v - o)
	if e > .012: _cv[k] = v; ciel.set_shader_parameter(k, v)
func ambiance(haut: Color, e_haut: float, bas: Color, e_bas: float, fond: Color, e_fond: float) -> void:
	dome.suit = false; dome.haut.light_color = haut; dome.haut.light_energy = e_haut; dome.bas.light_color = bas; dome.bas.light_energy = e_bas; env.ambient_light_color = fond; env.ambient_light_energy = e_fond
func lumiere() -> void: if env: env.tonemap_exposure = expo * float(G.rg.lumiere)
func qualite(q: int) -> void:
	if soleil: soleil.directional_shadow_max_distance = [38.0, 70.0, 110.0][q]
	if env: Rendu.regle(env, q); Rendu.contact(self, q)
	if has_node("miroir"): get_node("miroir").qualite(q)
func fais_heros(p: Vector3, yaw: float) -> void:
	heros = Heros.new(); heros.niveau = self; add_child(heros); heros.global_position = p; heros.rotation.y = yaw; heros.cap = yaw; heros.reset_physics_interpolation(); heros.sur = p; cam = Cam.new(); cam.cible = heros; add_child(cam); cam.place(yaw); heros.mort.connect(_mort)
func _mort() -> void:
	G.musique("mus_mort", .6, false); await attend(2.6)
	if vivant: G.ui.mort()
func attend(s: float) -> Signal: return get_tree().create_timer(s, false).timeout
func garde(ty: String, p: Vector3, yaw := 0.0, ronde: Array = []) -> Garde: var g := Garde.cree(ty, p, yaw, self); g.ronde = ronde; gardes.append(g); g.tombe.connect(_tombe); return g
func _tombe(g: Garde) -> void: gardes.erase(g)
func sol_sur(p: Vector3) -> bool:
	for v in [Vector3(1.3, 0, 0), Vector3(-1.3, 0, 0), Vector3(0, 0, 1.3), Vector3(0, 0, -1.3)]: if vide(p + v): return false
	return true
func vide(p: Vector3) -> bool: return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.2, 0), p - Vector3(0, 2.6, 0), 1)).is_empty()
func sol(p: Vector3, h := 60.0) -> Vector3: var r := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, h, 0), p - Vector3(0, h, 0), 1)); return r.position if r else p
func omni(p: Vector3, c: Color, e: float, r: float, par: Node = null) -> OmniLight3D: var l := OmniLight3D.new(); l.light_color = c; l.light_energy = e; l.omni_range = r; l.omni_attenuation = 1.3; (par if par else self).add_child(l); l.position = p; return l
func rai(p: Vector3, l: float, L: float, rot: Vector3, f := .35, c := Color(1, .78, .42)) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(l, L); q.center_offset = Vector3(0, -L / 2, 0); m.mesh = q; var s := ShaderMaterial.new(); s.shader = load("res://shaders/rayon.gdshader"); s.set_shader_parameter("force", f); s.set_shader_parameter("couleur", c); s.set_shader_parameter("bruit", Fx.bruit()); m.material_override = s; m.cast_shadow = 0; add_child(m); m.position = p; m.rotation = rot; return m
func poussieres(c: Vector3, ext: Vector3, n := 60, col := Color(1, .85, .6, .5)) -> CPUParticles3D:
	var q := CPUParticles3D.new(); q.amount = int(n * [.4, .8, 1.0][int(G.rg.qualite)]) + 1; q.lifetime = 9; q.preprocess = 9; q.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; q.emission_box_extents = ext; var m := QuadMesh.new(); m.size = Vector2.ONE * .07; var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.vertex_color_use_as_albedo = true; s.albedo_texture = rond(); m.material = s; q.mesh = m; q.gravity = Vector3(0, -.02, 0); q.initial_velocity_min = .05; q.initial_velocity_max = .3; q.spread = 180; var g := Gradient.new(); g.set_color(0, Color(col, 0)); g.set_color(1, Color(col, 0)); g.add_point(.5, col); q.color_ramp = g; add_child(q); q.position = c; return q
static var _rond: GradientTexture2D
static func rond() -> Texture2D:
	if _rond == null:
		_rond = GradientTexture2D.new(); _rond.width = 64; _rond.height = 64; _rond.fill = GradientTexture2D.FILL_RADIAL; _rond.fill_from = Vector2(.5, .5); _rond.fill_to = Vector2(.5, 0); var g := Gradient.new(); g.set_color(0, Color.WHITE); g.set_color(1, Color(1, 1, 1, 0)); _rond.gradient = g
	return _rond
func lueur(p: Vector3, t := 1.0) -> MeshInstance3D: var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.0, 1.2) * t; m.mesh = q; var s := ShaderMaterial.new(); s.shader = load("res://shaders/lueur.gdshader"); s.set_shader_parameter("bruit", Fx.bruit()); m.material_override = s; m.cast_shadow = 0; add_child(m); m.position = p; return m
