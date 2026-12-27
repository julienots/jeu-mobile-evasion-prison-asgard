class_name Vie extends SkeletonModifier3D
# Le poids d'un corps, déduit de son propre déplacement : buste qui part avec l'élan, retient au freinage, se couche en virage ;
# tête qui précède le virage et reste droite ; souffle, plus court après l'effort. S'ajoute aux animations, avant l'Ik et le Vol.
var h: Humain; var k := 1.0; var vise := 0.0; var w_vise := 0.0; var penche := Vector2.ZERO   # x = vers la gauche, y = vers l'avant (rad)
var _p := Vector3.ZERO; var _cap := 0.0; var _v := Vector3.ZERO; var _a := Vector3.ZERO; var _dp := Vector2.ZERO; var _tl := 0.0; var _yaw := 0.0; var _eff := 0.0; var _ph := randf() * 6.0; var _t := randf() * 50.0; var _pret := false; var _im := 0.0; var _i := {}
func _init(x: Humain) -> void:
	h = x
func _b(sk: Skeleton3D, n: String) -> int:
	if not _i.has(n): _i[n] = sk.find_bone(n)
	return _i[n]
func _q(sk: Skeleton3D, n: String, q: Quaternion) -> void:
	var i := _b(sk, n); var T := sk.get_bone_global_pose(i); sk.set_bone_global_pose(i, Transform3D(Basis(q) * T.basis, T.origin))
func _libre() -> float:
	var a := h.actuel; var r := .45
	if a.ends_with("_Loop") or a.contains("Idle"): r = 1.0
	if a.begins_with("Sitting") or a in ["Roll", "Death01", "LayToIdle", "ClimbUp_1m", "Fixing_Kneeling"]: r = 0.0
	if h.ik and not h.ik.active: return 0.0
	for c in get_parent().get_children(): if c is Vol and (c as Vol).active: r *= 1.0 - clampf((c as Vol).poids * 1.6, 0, 1)
	return r
func _process_modification_with_delta(dt: float) -> void:
	var sk := get_skeleton(); if sk == null or dt <= 0.0: return
	var G_ := h.get_global_transform_interpolated(); var p := G_.origin; var cap := atan2(-G_.basis.z.x, -G_.basis.z.z)
	if not _pret: _pret = true; _p = p; _cap = cap
	var dp := p - _p; _p = p; var dc := wrapf(cap - _cap, -PI, PI); _cap = cap; var e := h.ech / 1.75
	if dp.length() > 2.5: dp = Vector3.ZERO; dc = 0.0
	var v := dp / dt; v.y = 0; var v0 := _v; _v = _v.lerp(v, 1 - exp(-dt * 16)); _a = _a.lerp(((_v - v0) / dt).limit_length(45), 1 - exp(-dt * 11)); _tl = lerpf(_tl, clampf(dc / dt, -9, 9), 1 - exp(-dt * 9))
	k = move_toward(k, _libre(), dt * 4.0); if k < .01: penche = Vector2.ZERO; _dp = Vector2.ZERO; return
	var av := -G_.basis.z.normalized(); var ga := -G_.basis.x.normalized(); var vf := _v.dot(av) / e; var sp := _v.length() / e
	var but := Vector2(clampf(_a.dot(ga) * .0105 / e, -.20, .20), clampf(_a.dot(av) * .0105 / e, -.24, .20) + clampf(vf * .0045, -.02, .05))
	# ressort lourd : le buste arrive un peu tard et dépasse un peu
	_dp += ((but - penche) * 62.0 - _dp * 9.5) * dt; penche += _dp * dt; penche = penche.limit_length(.34); var w := penche * k
	var qc := Quaternion(Vector3.RIGHT, w.y * .42) * Quaternion(Vector3.BACK, -w.x * .55); var pi := _b(sk, "pelvis"); var P := sk.get_bone_global_pose(pi); sk.set_bone_global_pose(pi, Transform3D(Basis(qc) * P.basis, qc * P.origin))
	var qs := Quaternion(Vector3.RIGHT, w.y * .22) * Quaternion(Vector3.BACK, -w.x * .20) * Quaternion(Vector3.UP, clampf(_tl * .018, -.10, .10) * k)
	for o in ["spine_01", "spine_02", "spine_03"]: _q(sk, o, qs)
	# souffle
	_eff = move_toward(_eff, clampf((sp - 3.0) / 6.0, 0, 1), dt * (.35 if sp > 3 else .13)); _t += dt; _ph += dt * lerpf(1.55, 4.2, _eff); var s := sin(_ph) * .5 + .5; s = s * s * (3 - 2 * s); var am := k * lerpf(1.0, 2.1, _eff) * (1.0 - .6 * clampf(sp / 5.0, 0, 1))
	_q(sk, "spine_03", Quaternion(Vector3.RIGHT, -.026 * s * am)); _q(sk, "clavicle_l", Quaternion(Vector3.BACK, .034 * s * am)); _q(sk, "clavicle_r", Quaternion(Vector3.BACK, -.034 * s * am)); _q(sk, "neck_01", Quaternion(Vector3.RIGHT, .018 * s * am))
	# tête : elle va la première, garde l'horizon, et jette un œil autour quand on s'arrête
	_im = _im + dt if sp < .3 else 0.0; var coup := smoothstep(1.5, 4.0, _im) * (smoothstep(.25, .8, absf(sin(_t * .23))) * signf(sin(_t * .23)) * .34 + sin(_t * .61) * .05); var lib := 1.0 - (clampf(h.ik.w_regard, 0, 1) if h.ik else 0.0)
	_yaw = lerpf(_yaw, clampf(lerpf(_tl * .13 + coup, vise, w_vise), -.95, .95) * lib, 1 - exp(-dt * 7.5)); var y := _yaw * k
	_q(sk, "spine_03", Quaternion(Vector3.UP, y * .12)); _q(sk, "neck_01", Quaternion(Vector3.UP, y * .33) * Quaternion(Vector3.RIGHT, -w.y * .45) * Quaternion(Vector3.BACK, w.x * .5)); _q(sk, "Head", Quaternion(Vector3.UP, y * .45) * Quaternion(Vector3.RIGHT, -w.y * .35) * Quaternion(Vector3.BACK, w.x * .4))
