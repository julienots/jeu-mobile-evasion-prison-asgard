class_name Ik extends SkeletonModifier3D
# Pieds posés sur le terrain, bras tendus vers une cible (chaînes), regard
var pieds := false; var poids_pieds := 0.0; var bras := {}   # "l"/"r" -> {cible: Vector3 monde, w: float}
var regard: Variant = null; var w_regard := 0.0; var corps: CharacterBody3D
var _off := {"l": 0.0, "r": 0.0}; var _n := {"l": Vector3.UP, "r": Vector3.UP}; var _bas := 0.0
func _process_modification_with_delta(dt: float) -> void:
	var sk := get_skeleton(); if sk == null: return
	if poids_pieds > .01 or pieds or _tas > .004: _pieds(sk, dt)
	for s in bras:
		if bras[s].w > .01: _bras(sk, s, bras[s].cible, bras[s].w)
	if w_regard > .01 and regard is Vector3: _regard(sk)
func _deux(sk: Skeleton3D, a: int, b: int, c: int, but: Vector3, pole: Vector3, w: float) -> void:
	var A := sk.get_bone_global_pose(a); var B := sk.get_bone_global_pose(b); var C := sk.get_bone_global_pose(c)
	var but2 := C.origin.lerp(but, w); var l1 := A.origin.distance_to(B.origin); var l2 := B.origin.distance_to(C.origin); var v := but2 - A.origin; var d := clampf(v.length(), .02, (l1 + l2) * .997); var u := v.normalized()
	var pj := (B.origin - A.origin) + pole * .001; if w > .5: pj = pj.lerp(pole, .35)
	pj = pj - u * pj.dot(u); if pj.length() < .0001: pj = pole - u * pole.dot(u)
	pj = pj.normalized(); var x := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d); var h := sqrt(maxf(0.0, l1 * l1 - x * x)); var B2 := A.origin + u * x + pj * h; var C2 := A.origin + u * d
	var q := Quaternion((B.origin - A.origin).normalized(), (B2 - A.origin).normalized()); sk.set_bone_global_pose(a, Transform3D(Basis(q) * A.basis, A.origin))
	var Bn := sk.get_bone_global_pose(b); var Cn := sk.get_bone_global_pose(c); var q2 := Quaternion((Cn.origin - Bn.origin).normalized(), (C2 - Bn.origin).normalized()); sk.set_bone_global_pose(b, Transform3D(Basis(q2) * Bn.basis, Bn.origin))
func _bras(sk: Skeleton3D, s: String, but: Vector3, w: float) -> void:
	var a := sk.find_bone("upperarm_" + s); var b := sk.find_bone("lowerarm_" + s); var c := sk.find_bone("hand_" + s); var loc := sk.global_transform.affine_inverse() * but; var cote := 1.0 if s == "l" else -1.0
	# l'épaule suit
	var cl := sk.find_bone("clavicle_" + s); var K := sk.get_bone_global_pose(cl); var dv := (loc - K.origin).normalized(); var dc := (sk.get_bone_global_pose(a).origin - K.origin).normalized(); var qk := Quaternion.IDENTITY.slerp(Quaternion(dc, dc.slerp(dv, .22).normalized()), w); sk.set_bone_global_pose(cl, Transform3D(Basis(qk) * K.basis, K.origin))
	_deux(sk, a, b, c, loc, Vector3(cote * .3, -.8, -.5), w)
	var H := sk.get_bone_global_pose(c); var ax := H.basis.y.normalized(); var d2 := (loc - sk.get_bone_global_pose(b).origin).normalized(); sk.set_bone_global_pose(c, Transform3D(Basis(Quaternion.IDENTITY.slerp(Quaternion(ax, d2), w)) * H.basis, H.origin))
func _regard(sk: Skeleton3D) -> void:
	for e in [["neck_01", .35], ["Head", .6]]:
		var i := sk.find_bone(e[0]); var T := sk.get_bone_global_pose(i); var but := sk.global_transform.affine_inverse() * (regard as Vector3); var d := (but - T.origin).normalized(); d = Vector3(0, 0, 1).slerp(d, clampf(1.0 - Vector3(0, 0, 1).angle_to(d) / 2.6, 0, 1)).normalized() if d.z > -.95 else Vector3(0, 0, 1)
		var q := Quaternion.IDENTITY.slerp(Quaternion(Vector3(0, 0, 1), d), e[1] * w_regard); sk.set_bone_global_pose(i, Transform3D(Basis(q) * T.basis, T.origin))
var vitesse := 0.0; var _tas := 0.0; var _vt := 0.0; var _ver := {"l": Vector3.ZERO, "r": Vector3.ZERO}; var _wv := {"l": 0.0, "r": 0.0}; var _ap := {"l": Vector3.ZERO, "r": Vector3.ZERO}
func tasse(v: float) -> void: _vt = maxf(_vt, clampf(v * .16, 0, 4.2))   # réception : les genoux encaissent
func _pieds(sk: Skeleton3D, dt: float) -> void:
	# pied à la hauteur du sol, semelle couchée sur la pente quand il porte ; posé, il reste où il est (rien ne glisse)
	poids_pieds = move_toward(poids_pieds, 1.0 if pieds else 0.0, dt * 6.0); _vt += (-_tas * 130.0 - _vt * 15.0) * dt; _tas = clampf(_tas + _vt * dt, -.05, .42)
	var gt := sk.get_global_transform_interpolated(); var inv := gt.affine_inverse(); var ech := gt.basis.get_scale().y; var sol := gt.origin.y; var sp := corps.get_world_3d().direct_space_state; var cible := {}; var por := {}; var bouge := clampf(vitesse / 4.0, 0, 1); var lim := lerpf(.75, .42, bouge)
	for s in ["l", "r"]:
		var f := sk.get_bone_global_pose(sk.find_bone("foot_" + s)); var w := gt * f.origin; var q := PhysicsRayQueryParameters3D.create(Vector3(w.x, sol + 1.1, w.z), Vector3(w.x, sol - 1.0, w.z), 1); var r := sp.intersect_ray(q); var o := 0.0; var n := Vector3.UP
		if r: o = clampf(r.position.y - sol, -lim, lim); n = r.normal; if n.y < .55: n = Vector3.UP
		por[s] = 1.0 - smoothstep(.115, .24, f.origin.y); _off[s] = lerpf(_off[s], o, 1 - exp(-dt * 15.0)); _n[s] = (_n[s] as Vector3).lerp(n, 1 - exp(-dt * 12.0)).normalized(); cible[s] = f
		# verrou au sol
		var vp := Vector2(w.x - (_ap[s] as Vector3).x, w.z - (_ap[s] as Vector3).z).length() / maxf(dt, .001); _ap[s] = w; var tenu: bool = f.origin.y < .145 and pieds and vp < 1.0 + vitesse * .30; var ec := (_ver[s] as Vector3) - w; ec.y = 0
		if tenu and _wv[s] < .02: _ver[s] = w; ec = Vector3.ZERO
		_wv[s] = move_toward(_wv[s], 1.0 if tenu and ec.length() < .30 * ech / 1.75 else 0.0, dt * (14.0 if tenu else 7.0))
	_bas = lerpf(_bas, clampf(minf(_off.l, _off.r), -lim, 0.0), 1 - exp(-dt * 9.0)); var pi := sk.find_bone("pelvis"); var P := sk.get_bone_global_pose(pi); P.origin.y += (_bas * poids_pieds - _tas) / ech; sk.set_bone_global_pose(pi, P)
	for s in ["l", "r"]:
		var F: Transform3D = cible[s]; var ec := (_ver[s] as Vector3) - gt * F.origin; ec.y = 0; ec = ec.limit_length(.32 * ech / 1.75) * float(_wv[s]) * poids_pieds; var but := F.origin + inv.basis * ec + Vector3(0, float(_off[s]) * poids_pieds / ech, 0)
		_deux(sk, sk.find_bone("thigh_" + s), sk.find_bone("calf_" + s), sk.find_bone("foot_" + s), but, Vector3(0, 0, 1), 1.0)
		var nl := (inv.basis * (_n[s] as Vector3)).normalized(); var fi := sk.find_bone("foot_" + s); var T := sk.get_bone_global_pose(fi); sk.set_bone_global_pose(fi, Transform3D(Basis(Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, nl), poids_pieds * .85 * float(por[s]))) * F.basis, T.origin))
