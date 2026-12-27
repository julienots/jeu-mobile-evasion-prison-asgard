class_name Rendu
# Réglages d'image communs aux trois chapitres : courbe de film, ombres de contact, halo discret, lumière du ciel
static func regle(env: Environment, q: int) -> void:
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_agx_contrast = 1.32; env.tonemap_agx_white = 12.0
	env.adjustment_enabled = true; env.adjustment_contrast = 1.05; env.adjustment_saturation = 1.05
	env.glow_enabled = q > 0; env.glow_intensity = .42; env.glow_bloom = .02; env.glow_hdr_threshold = 1.25
static func contact(n: Node, q: int, rayon := .9, force := 1.0, loin := 70.0) -> void:
	var m: MeshInstance3D = n.get_node_or_null("contact")
	if m == null:
		m = MeshInstance3D.new(); m.name = "contact"; var k := QuadMesh.new(); k.size = Vector2.ONE; m.mesh = k; m.custom_aabb = AABB(Vector3.ONE * -9000, Vector3.ONE * 18000); m.cast_shadow = 0; m.layers = Miroir.C_SANS
		var s := ShaderMaterial.new(); s.shader = load("res://shaders/contact.gdshader"); s.render_priority = -128; m.material_override = s; n.add_child(m)
	var s: ShaderMaterial = m.material_override; m.visible = q > 0 and not G.allege; s.set_shader_parameter("paires", 3 if q < 2 else 6); s.set_shader_parameter("rayon", rayon); s.set_shader_parameter("force", force); s.set_shader_parameter("loin", loin)
# le ciel éclaire par le haut, le sol renvoie un peu par le bas : sans ombre portée, donc presque gratuit.
# Par défaut il suit l'ambiante du niveau (les films la font varier) ; la ville le règle elle-même
class Dome extends Node3D:
	var env: Environment; var suit := true; var haut: DirectionalLight3D; var bas: DirectionalLight3D; var fh := .62; var fb := .16
	func _init(e: Environment) -> void:
		env = e; haut = _l(Vector3(.12, 1, .22)); bas = _l(Vector3(-.2, -1, .1)); process_priority = 90
	func _l(d: Vector3) -> DirectionalLight3D:
		var l := DirectionalLight3D.new(); l.shadow_enabled = false; l.light_specular = 0.0; l.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY; add_child(l); l.basis = Basis.looking_at(-d.normalized(), Vector3.RIGHT); return l
	func _process(_dt: float) -> void:
		if suit: haut.light_color = env.ambient_light_color; haut.light_energy = env.ambient_light_energy * fh; bas.light_color = env.ambient_light_color; bas.light_energy = env.ambient_light_energy * fb
