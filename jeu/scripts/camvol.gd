class_name CamVol extends Cam
# Caméra de chute libre : suit le corps, s'ouvre avec la vitesse, cadre la cible sans arracher la main
var k_t := 1.0; var _v := Vector3.ZERO; var _off := Vector3.ZERO; var roul := 0.0; var recule := 0.0; var auto := 0.0; var monde_c: Variant = null; var _rouv := 62.0
func _ready() -> void: super(); c3.far = 6000; c3.near = .2; dist = 7.4; bras.process_mode = Node.PROCESS_MODE_DISABLED
func tourne(v: Vector2) -> void: lacet -= v.x * .0050 * float(G.rg.sensib); tangage = clampf(tangage - v.y * .0042 * float(G.rg.sensib), -1.42, 1.42); _repos = 2.2
func place(yaw: float, tg := -.18) -> void:
	lacet = yaw; tangage = tg; _off = Vector3.ZERO
	if cible: _v = cible.velocity
func _process(d: float) -> void:
	if cine or cible == null or not is_instance_valid(cible): super(d); return
	_t += d; _repos -= d; var F := cible as Fin; var kt := F.taille_v; var s := pow(G.secousse, 1.6); var sh := Vector3.ZERO
	if s > .001: sh = Vector3(sin(_t * 61) + sin(_t * 37), sin(_t * 53 + 1) + sin(_t * 29), sin(_t * 47 + 2)) * s
	var vit: Vector3 = F.velocity; var sp := vit.length(); var acc := (vit - _v) / maxf(d, .001); _v = _v.lerp(vit, 1.0 - exp(-d * 5.0)); var cs: Vector3 = F.get_global_transform_interpolated().origin + Vector3(0, 1.75 * kt, 0)
	# le corps devance la caméra à l'accélération, elle le rattrape
	_off = _off.lerp((_v - vit) * .035 * kt + -vit * .006, 1.0 - exp(-d * 7.0)).limit_length(5.0 * kt)
	if cadre and is_instance_valid(cadre):
		var v: Vector3 = (cadre.viser() if cadre.has_method("viser") else cadre.global_position) - cs; var k := 1.0 - exp(-d * (2.2 if _repos < .8 else .25)); lacet = lerp_angle(lacet, atan2(-v.x, -v.z), k); tangage = lerpf(tangage, clampf(atan2(v.y, Vector2(v.x, v.z).length()) - .10, -1.2, 1.2), k)
	elif _repos < 0.0 and sp > 12.0:
		var av := atan2(-vit.x, -vit.z); var e := angle_difference(lacet, av); if absf(e) < 2.2 and Vector2(vit.x, vit.z).length() > sp * .3: lacet += e * (1.0 - exp(-d * .8))
	roul = lerpf(roul, clampf(-F.vire * .16, -.24, .24), 1.0 - exp(-d * 3.0)); dist_v = lerpf(dist_v, (dist + clampf(sp * .012, 0, 2.6) + recule) * kt, 1.0 - exp(-d * 3.2)); var b := Basis.from_euler(Vector3(tangage, lacet, 0)); var pc := cs + _off + b.x * .9 * kt + b.y * (.95 * kt) + b.z * dist_v
	# ne jamais entrer dans un monde
	if G.niveau and G.niveau.has_method("hors_monde"): pc = G.niveau.hors_monde(pc, .8 * kt)
	var T := Transform3D(b * Basis(Vector3.BACK, roul + sh.x * .010), pc + b * (sh * .13 * kt)); _rouv = lerpf(_rouv, 60.0 + clampf(sp * .11, 0, 24), 1.0 - exp(-d * 4.0)); var f := _rouv
	if melange < 1.0: T = _dt.interpolate_with(T, melange); f = lerpf(_df, f, melange)
	c3.global_transform = T; c3.fov = f
