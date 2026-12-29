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
	var s: ShaderMaterial = m.material_override; m.visible = q > 0 and (G.peut("contact") or G.peut("rayons")); s.set_shader_parameter("paires", (3 if q < 2 else 6) if G.peut("contact") else 0); s.set_shader_parameter("pas", 12 if q < 2 else 20); s.set_shader_parameter("rayon", rayon); s.set_shader_parameter("force", force); s.set_shader_parameter("loin", loin)
	if not n.has_node("vitesse"): var v := Vue.new(n); v.name = "vitesse"; n.add_child(v)
# suit le soleil à l'écran (rayons) et la vitesse de la caméra (flou)
class Vue extends Node:
	var n: Node; var flou: MeshInstance3D; var mf: ShaderMaterial; var _p := Vector3.INF; var _f := 0.0; var _r := 0.0; var essai := 0.0; var v0 := 13.0; var v1 := 34.0; var _c: Camera3D
	func _init(x: Node) -> void: n = x; process_priority = 96
	func _ready() -> void:
		flou = MeshInstance3D.new(); var k := QuadMesh.new(); k.size = Vector2.ONE; flou.mesh = k; flou.custom_aabb = AABB(Vector3.ONE * -9000, Vector3.ONE * 18000); flou.cast_shadow = 0; flou.layers = Miroir.C_SANS; mf = ShaderMaterial.new(); mf.shader = load("res://shaders/flou.gdshader"); mf.render_priority = 120; flou.material_override = mf; flou.visible = false; add_child(flou)
	func _process(dt: float) -> void:
		var c := get_viewport().get_camera_3d(); if c == null or dt <= 0.0: return
		var T := Vector2(get_viewport().get_visible_rect().size); var o := c.global_position; var av := -c.global_basis.z
		# rayons : seulement face au soleil, et d'autant plus forts qu'il est bas
		var l: DirectionalLight3D = n.get("soleil"); var q: Node = n.get_node_or_null("contact"); var ft := 0.0
		if l and q and q.visible and G.peut("rayons") and l.visible and l.light_energy > .02:
			var d := l.global_basis.z; var fa := d.dot(av)
			if fa > .25:
				var e := c.unproject_position(o + d * 900.0) / T; var h := maxf(absf(e.x - .5), absf(e.y - .5)); ft = clampf(l.light_energy / 2.2, 0, 1) * (1.0 - smoothstep(.62, 1.05, h)) * lerpf(1.0, .45, smoothstep(.25, .8, d.y)) * float(n.get("rais") if n.get("rais") != null else .5); (q.material_override as ShaderMaterial).set_shader_parameter("c_rai", l.light_color.srgb_to_linear()); _r = lerpf(_r, ft, 1 - exp(-dt * 5)); (q.material_override as ShaderMaterial).set_shader_parameter("astre", Vector3(e.x, e.y, _r))
		if ft <= 0.0 and _r > 0.0: _r = 0.0; if q: (q.material_override as ShaderMaterial).set_shader_parameter("astre", Vector3.ZERO)
		# flou
		var v := (o - _p) / dt if _p != Vector3.INF and c == _c else Vector3.ZERO; _p = o; _c = c; var s := v.length(); if s > v1 * 12.0: s = 0.0
		var cine: bool = n is Niveau and n.cam and n.cam.cine; var g := smoothstep(v0, v1, s) if G.rg.get("flou", true) and G.peut("flou") and int(G.rg.qualite) > 0 and not cine and s > v0 else 0.0
		if essai > 0.0: g = essai
		_f = lerpf(_f, g, 1 - exp(-dt * 7)); flou.visible = _f > .03; if not flou.visible: return
		var u := v / maxf(s, .01); var b := Vector2(.5, .5); if u.dot(av) > .3: b = (c.unproject_position(o + u * 100.0) / T).clamp(Vector2(.1, .1), Vector2(.9, .9))
		mf.set_shader_parameter("but", b); mf.set_shader_parameter("force", _f); var hr: Node3D = n.get("heros"); if hr: mf.set_shader_parameter("net", c.unproject_position(hr.global_position + Vector3(0, 1.7, 0)) / T)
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
