class_name Miroir extends Node
# Reflet plan : la scène revue depuis l'autre côté du sol, en petit, posée sur les flaques, la glace et le marbre.
# Le reflet est retrouvé par la position du point dans le monde : il reste juste même s'il n'est redessiné qu'une image sur deux.
const C_REFLET := 1 << 17     # couche 18 : n'existe que dans le reflet
const C_SANS := 1 << 16       # couche 17 : n'apparaît jamais dans le reflet
var niveau: Niveau; var mats: Array[ShaderMaterial] = []; var murs: ShaderMaterial; var plan := 0.0; var actif := false; var veut := true; var portee := 130.0; var hauteur := Callable(); var utile := Callable()
var vue: SubViewport; var c: Camera3D; var env: Environment; var sol: DirectionalLight3D; var _k := 0; var _plan_lu := false; var _force := 0.0
func _init(n: Niveau) -> void:
	niveau = n; name = "miroir"; process_priority = 95
	vue = SubViewport.new(); vue.size = Vector2i(320, 144); vue.render_target_update_mode = SubViewport.UPDATE_DISABLED; vue.msaa_3d = Viewport.MSAA_DISABLED; vue.mesh_lod_threshold = 6.0; vue.positional_shadow_atlas_size = 0; vue.gui_disable_input = true; vue.handle_input_locally = false; add_child(vue)
	c = Camera3D.new(); c.near = .15; c.cull_mask = 0xFFFFF & ~C_SANS; vue.add_child(c); c.current = true
	env = Environment.new(); env.background_mode = Environment.BG_SKY; env.tonemap_mode = Environment.TONE_MAPPER_LINEAR; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED; c.environment = env
	# le soleil sans ombre : le reflet ne recalcule pas les ombres de la ville
	sol = DirectionalLight3D.new(); sol.shadow_enabled = false; sol.layers = C_REFLET; sol.light_specular = .3; sol.visible = false; add_child(sol)
func ajoute(m: ShaderMaterial) -> void:
	if m in mats: return
	mats.append(m); m.set_shader_parameter("miroir", vue.get_texture()); m.set_shader_parameter("mir", 0.0)
func qualite(q: int) -> void:
	veut = q > 0; portee = [0.0, 105.0, 170.0][q]
func _marche(o: bool) -> void:
	if o == actif: return
	actif = o; sol.visible = o; get_tree().call_group("reflet", "set_visible", o)
	if niveau.soleil: niveau.soleil.layers = C_SANS if o else 1
	if not o: vue.render_target_update_mode = SubViewport.UPDATE_DISABLED
func _process(dt: float) -> void:
	var p := get_viewport().get_camera_3d(); if p == null or niveau.env == null: return
	if p.cull_mask & C_REFLET: p.cull_mask &= ~C_REFLET
	var y: float = hauteur.call() if hauteur.is_valid() else 0.0
	if not _plan_lu or absf(y - plan) > .8: plan = y; _plan_lu = true
	else: plan = lerpf(plan, y, 1 - exp(-dt * 6))
	var h := p.global_position.y - plan; var ok: bool = veut and G.peut("miroir") and h > .05 and h < 42.0 and (not utile.is_valid() or utile.call())
	_force = move_toward(_force, 1.0 if ok else 0.0, dt * 3.0); _marche(_force > .01)
	for m in mats: m.set_shader_parameter("mir", _force); m.set_shader_parameter("mir_y", plan); m.set_shader_parameter("mir_c", niveau.env.fog_light_color.srgb_to_linear() * 1.15)
	if not actif: return
	_k += 1; var pas := 1 if G.rg.qualite == 2 and G.palier == 0 else (3 if not G.peut("miroir_fin") else 2)
	if _k % pas != 0: vue.render_target_update_mode = SubViewport.UPDATE_DISABLED; return
	var ec := Vector2(get_viewport().get_visible_rect().size); var ht: float = ([0, 216, 432][int(G.rg.qualite)] as int) * (.75 if not G.peut("miroir_fin") else 1.0); var t := Vector2i(int(ht * ec.x / maxf(ec.y, 1.0)), int(ht)); if vue.size != t: vue.size = t
	# même œil, de l'autre côté du plan
	var g := p.global_transform; var o := g.origin; o.y = 2.0 * plan - o.y; var av := -g.basis.z; av.y = -av.y; var ha := g.basis.y; ha.y = -ha.y
	c.global_transform = Transform3D(Basis.looking_at(av, ha), o); c.fov = minf(p.fov + 6.0, 110.0); c.far = portee
	var e := niveau.env; env.sky = e.sky; env.sky_rotation = e.sky_rotation; env.ambient_light_color = e.ambient_light_color; env.ambient_light_energy = e.ambient_light_energy; env.fog_enabled = e.fog_enabled; env.fog_light_color = e.fog_light_color; env.fog_density = e.fog_density; env.fog_sky_affect = e.fog_sky_affect; env.tonemap_exposure = 1.0
	if niveau.soleil: var s := niveau.soleil; sol.global_basis = s.global_basis; sol.light_color = s.light_color; sol.light_energy = s.light_energy
	if murs: murs.set_shader_parameter("mir_g", plan - .02)
	var vp := c.get_camera_projection() * Projection(c.global_transform.affine_inverse()); for m in mats: m.set_shader_parameter("mir_vp", vp)
	vue.render_target_update_mode = SubViewport.UPDATE_ONCE
func _exit_tree() -> void: for m in mats: m.set_shader_parameter("mir", 0.0)
# remplace la pierre des intérieurs par sa version humide ou polie ; les murs partagent la même matière
static var _dalles := {}
func dalles(n: Node, eau: float, poli: Dictionary = {}) -> void:
	for q: MeshInstance3D in Mats.maillages(n):
		for i in q.mesh.get_surface_count():
			var o := q.get_surface_override_material(i); if o == null or not (o.resource_name in ["basalte", "marbre"]): continue
			var k := "%s/%s/%s" % [o.resource_name, eau, poli.get(o.resource_name, 0.0)]
			if not _dalles.has(k):
				var m := ShaderMaterial.new(); m.shader = load("res://shaders/dalle.gdshader"); m.resource_name = o.resource_name; m.set_shader_parameter("alb", Mats.tex(o.resource_name + "_d")); m.set_shader_parameter("nrm", Mats.tex(o.resource_name + "_n")); m.set_shader_parameter("arm", Mats.tex(o.resource_name + "_arm")); m.set_shader_parameter("bruit", Fx.bruit()); m.set_shader_parameter("eau", eau); m.set_shader_parameter("poli", poli.get(o.resource_name, 0.0)); _dalles[k] = m
			ajoute(_dalles[k]); q.set_surface_override_material(i, _dalles[k])
		# le reflet montre une copie légère de la salle, coupée au niveau du sol
		var r := MeshInstance3D.new(); r.mesh = q.mesh; r.layers = C_REFLET; r.cast_shadow = 0; r.visible = actif; r.add_to_group("reflet"); q.layers = C_SANS
		for i in q.mesh.get_surface_count(): r.set_surface_override_material(i, _refl(q.mesh.surface_get_material(i)))
		q.add_child(r)
static var _refs := {}
func _refl(o: Material) -> ShaderMaterial:
	var n := (o.resource_name if o else "basalte").trim_prefix("M_").split(".")[0]
	if not _refs.has(n):
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/reflet.gdshader"); var t := Mats.tex(n + "_d"); if t: m.set_shader_parameter("alb", t)
		if n == "or": m.set_shader_parameter("lueur", Vector3(.030, .018, .006))
		elif n == "lumiere": m.set_shader_parameter("lueur", Vector3(3.0, 2.1, 1.0))
		elif n == "fissure": m.set_shader_parameter("teinte", Vector3(.02, .02, .02))
		_refs[n] = m
	if not _refs[n] in mats: mats.append(_refs[n])
	return _refs[n]
