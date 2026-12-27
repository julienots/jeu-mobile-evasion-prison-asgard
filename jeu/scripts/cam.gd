class_name Cam extends Node3D
# Caméra à l'épaule : orbite au doigt, évite les murs, secousses, plans de film
var cible: Node3D; var lacet := 0.0; var tangage := -.18; var dist := 6.4; var haut := 2.75; var c3: Camera3D; var bras: SpringArm3D
var cine := false; var cp := Vector3.ZERO; var cl := Vector3.ZERO; var cf := 55.0; var croul := 0.0; var fov := 62.0; var cadre: Node3D = null; var plonge := -.16; var melee := false
var _pos := Vector3.ZERO; var _repos := 0.0; var _t := 0.0; var melange := 1.0; var _dt := Transform3D(); var _df := 60.0; var dist_v := 6.4; var decal := .75; var gros := 1.0; var gros_vise := 1.0; var serre := 0.0; var _ser := 0.0; var pousse := 0.0
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	bras = SpringArm3D.new(); var s := SphereShape3D.new(); s.radius = .32; bras.shape = s; bras.collision_mask = 1; bras.margin = .1; add_child(bras)
	c3 = Camera3D.new(); c3.fov = fov; c3.near = .08; c3.far = 1400; add_child(c3); c3.current = true; G.cam = self
	if cible: _pos = cible.global_position
func place(yaw: float, tg := -.18) -> void:
	lacet = yaw; tangage = tg
	if cible: _pos = cible.global_position + Vector3(0, haut, 0)
func tourne(v: Vector2) -> void:
	lacet -= v.x * .0052 * float(G.rg.sensib); tangage = clampf(tangage - v.y * .0040 * float(G.rg.sensib), -1.15, .62); _repos = 1.6
func plan(p: Vector3, l: Vector3, f := 45.0, roulis := 0.0) -> void:
	cine = true; cp = p; cl = l; cf = f; croul = roulis; melange = 1.0
func rends(duree := 1.4) -> void:
	# rend la main sans coupe
	_dt = c3.global_transform; _df = c3.fov; cine = false; melange = 0.0; create_tween().tween_property(self, "melange", 1.0, duree).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
func _process(d: float) -> void:
	_t += d; var sh := Vector3.ZERO; var s := pow(G.secousse, 1.6)
	if s > .001: sh = Vector3(sin(_t * 61) + sin(_t * 37), sin(_t * 53 + 1) + sin(_t * 29), sin(_t * 47 + 2)) * s
	if cine:
		c3.global_position = cp + sh * .10; if cp.distance_to(cl) > .01: c3.look_at(cl, Vector3.UP if absf((cl - cp).normalized().y) < .99 else Vector3.FORWARD)
		c3.rotate_object_local(Vector3.BACK, croul + sh.z * .012); c3.fov = cf; return
	if cible == null or not is_instance_valid(cible): return
	gros = lerpf(gros, gros_vise, 1.0 - exp(-d * 5.0)); _ser = lerpf(_ser, serre, 1.0 - exp(-G.reel * 9.0)); pousse = lerpf(pousse, 0.0, 1.0 - exp(-G.reel * 7.0))
	var but: Vector3 = cible.get_global_transform_interpolated().origin + Vector3(0, haut * gros - _ser * .7, 0); var vit := Vector3.ZERO
	if cible is CharacterBody3D: vit = cible.velocity
	if _pos.distance_to(but) > 14.0: _pos = but
	_pos.x = lerpf(_pos.x, but.x, 1.0 - exp(-d * 13)); _pos.z = lerpf(_pos.z, but.z, 1.0 - exp(-d * 13)); _pos.y = lerpf(_pos.y, but.y, 1.0 - exp(-d * 8))
	_repos -= d; var hv := Vector2(vit.x, vit.z).length()
	if cadre and is_instance_valid(cadre):
		var v := cadre.global_position - _pos; lacet = lerp_angle(lacet, atan2(-v.x, -v.z), 1.0 - exp(-d * (2.6 if _repos < .6 else .4)))
		if _repos < .6: tangage = lerpf(tangage, -.20, 1.0 - exp(-d * 1.6))
	elif _repos < 0.0 and hv > 2.5:
		var av := atan2(-vit.x, -vit.z); var e := angle_difference(lacet, av)
		if absf(e) < 2.3: lacet += e * (1.0 - exp(-d * .95)) * clampf(hv / 9.0, 0, 1)
		tangage = lerpf(tangage, plonge, 1.0 - exp(-d * .7))
	elif melee and _repos < 0.0: tangage = lerpf(tangage, plonge, 1.0 - exp(-d * 1.4))
	dist_v = lerpf(dist_v, (dist + clampf(hv - 7.0, 0, 5) * .16) * gros * (1.0 - .42 * _ser), 1.0 - exp(-d * (3 + 9 * _ser))); var b := Basis.from_euler(Vector3(tangage, lacet, 0)); bras.global_transform = Transform3D(b, _pos + b.x * decal * .0); bras.spring_length = dist_v
	var l := bras.get_hit_length() if bras.get_hit_length() > 0 else dist_v; var pc := _pos + b.x * decal * clampf(l / dist_v, 0, 1) + b.z * maxf(l, .7)
	var f := fov + clampf(hv - 8.0, 0, 6) * 1.2 - 9.0 * _ser + pousse; var T := Transform3D(b, pc + b * (sh * .11)); T.basis = T.basis.rotated(T.basis.z.normalized(), sh.x * .012)
	if melange < 1.0: T = _dt.interpolate_with(T, melange); f = lerpf(_df, f, melange)
	c3.global_transform = T; c3.fov = lerpf(c3.fov, f, minf(1, d * 6)) if melange >= 1.0 else f
