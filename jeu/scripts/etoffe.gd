class_name Etoffe extends RefCounted
# Cape, crinière et pagne du héros : 42 points simulés en monde (poids, air, longueur, jambes), le shader « voile » déforme le maillage autour.
# Ordre des décalages : cape 5 x 5, crinière 3 rangs x 3, pagne 8 pointes.
const OS_ := ["spine_03", "spine_01", "pelvis", "thigh_l", "thigh_r", "Head"]
const RAIDE := [0.0, 110.0, 52.0, 26.0, 16.0]; const RAIDE_C := [0.0, 170.0, 85.0, 48.0]
var sk: Skeleton3D; var m: ShaderMaterial; var vent_monde := Vector3(.5, 0, .3); var vif := 0.0
var _b := PackedInt32Array(); var _ri: Array[Transform3D] = []; var _p := PackedVector3Array(); var _w: Array = []; var _x := PackedVector3Array(); var _v := PackedVector3Array(); var _q := PackedVector3Array(); var _l := PackedFloat32Array(); var _pr := false; var _t := 0.0; var _jl: Array = []; var _d := PackedVector3Array(); var _vm := Vector3.ZERO
# points : 0..24 cape, 25..36 crinière (4 rangs dont racines), 37..44 attaches du pagne, 45..52 pointes du pagne
func _init(s: Skeleton3D, mat: ShaderMaterial) -> void:
	sk = s; m = mat; _d.resize(42)
	for o in OS_: var i := sk.find_bone(o); _b.append(i); _ri.append(sk.get_bone_global_rest(i).affine_inverse())
	var js: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/chars/voile.json"))
	for n: Dictionary in js.cape: _p.append(Vector3(n.p[0], n.p[1], n.p[2])); _w.append(_poids(n.w))
	for r in 4:
		for c in 3: var x := (c - 1) * .085; _p.append([Vector3(x, 1.72, -.08), Vector3(x * 1.3, 1.745, -.22), Vector3(x * 1.6, 1.55, -.27), Vector3(x * 1.8, 1.22, -.25)][r]); var t := r / 3.0; _w.append(_poids({"Head": maxf(0, 1 - t * 1.25), "spine_03": minf(1, t * 1.25)}))
	for k in 8: var a := k * TAU / 8; _p.append(Vector3(cos(a) * .165, 1.02, -(.03 + sin(a) * .13))); _w.append(_poids({"pelvis": 1.0}))
	for k in 8: var a := k * TAU / 8; var s_ := .5 + .5 * clampf(cos(a) * 1.8, -1, 1); _p.append(Vector3(cos(a) * .235, .44, -(.03 + sin(a) * .20))); _w.append(_poids({"pelvis": .28, "thigh_l": .72 * s_, "thigh_r": .72 * (1 - s_)}))
	for i in _p.size(): var h := _haut(i); _l.append(_p[i].distance_to(_p[h]) if h >= 0 else 0.0)
	for o in [["thigh_l", "calf_l", .115], ["calf_l", "foot_l", .085], ["thigh_r", "calf_r", .115], ["calf_r", "foot_r", .085]]: _jl.append([sk.find_bone(o[0]), sk.find_bone(o[1]), o[2]])
	_x.resize(_p.size()); _v.resize(_p.size()); _q.resize(_p.size())
func _poids(d: Dictionary) -> Array:
	var r := []
	for k in d: if float(d[k]) > .01: r.append([OS_.find(k), float(d[k])])
	return r
func _haut(i: int) -> int:
	if i < 25: return i - 5
	if i < 37: return i - 3 if i > 27 else -1
	return i - 8 if i > 44 else -1
func pas(dt: float) -> void:
	if dt <= 0.0: return
	dt = minf(dt, .04); _t += dt; var G_ := sk.get_global_transform_interpolated(); var e := G_.basis.get_scale().y; var M: Array[Transform3D] = []
	for i in _b.size(): M.append(G_ * sk.get_bone_global_pose(_b[i]) * _ri[i])
	var P := PackedVector3Array(); P.resize(_p.size())
	for i in _p.size():
		var s := Vector3.ZERO
		for w: Array in _w[i]: s += (M[w[0]] * _p[i]) * float(w[1])
		P[i] = s
	if not _pr: _pr = true; _x = P.duplicate(); _q = P.duplicate(); _v.fill(Vector3.ZERO)
	# trop vite ou téléporté : l'étoffe suit, elle ne sent que ce que l'air peut faire
	var va := (P[2] - _q[2]) / dt; _vm = _vm.lerp(va.limit_length(40.0), 1 - exp(-dt * 10)); var trop := va - va.limit_length(11.0); if trop.length() > .01: for i in _x.size(): _x[i] += trop * dt
	var u: Variant = m.get_shader_parameter("vent"); var ve := G_.basis.orthonormalized() * (u as Vector3) if u is Vector3 else Vector3.ZERO
	var raf := .55 + .45 * sin(_t * .9) * sin(_t * .37 + 1.0); var air := vent_monde * raf + ve * 4.0; vif = lerpf(vif, clampf(_vm.length() / 15.0 + ve.length() * .8, 0, 1), 1 - exp(-dt * 5)); var kd := 1 - exp(-dt * .74); var kc := 1 - exp(-dt * .62); var fr := exp(-dt * 1.1)
	var dos := -(M[2].basis.z.normalized()); var dosh := -(M[0].basis.z.normalized()); var bas := G_.origin.y + .035 if G_.basis.y.normalized().y > .9 else -1e9
	var g := Vector3(0, -9.8, 0); var gh := g - M[0].basis.orthonormalized() * g; var gb := g - M[2].basis.orthonormalized() * g   # seule compte la pesanteur que la pose de repos n'a pas déjà
	var X0 := _x.duplicate(); var haut := clampf(-_vm.y * .035 - .10, 0.0, .8) if bas > -1e8 else 1.5   # rien ne se dresse au-dessus de l'attache, sauf en tombant
	for i in _x.size():
		var h := _haut(i)
		if h < 0: _x[i] = P[i]; _v[i] = (P[i] - _q[i]) / dt; continue
		var ra := 0.0
		if i < 25: ra = RAIDE[i / 5]
		elif i < 37: ra = RAIDE_C[(i - 25) / 3]
		else: ra = 120.0
		var v := _v[i] * (fr if i < 37 else fr * fr * fr); v += (air - v) * (kc if i > 24 else kd); v += (gh if (i < 10 or i > 24 and i < 37) else gb) * dt; v += (P[i] - _x[i]) * ra * dt; var a := _x[i]; var x := a + v * dt
		# longueur : jamais étirée
		var f := x - _x[h]; var L := _l[i] * e; var n := f.length(); if n > L: x = _x[h] + f * (L / n)
		elif n < L * .72: x = _x[h] + f * (L * .72 / maxf(n, .001))
		if i < 25:
			var r := i / 5
			# derrière le dos, puis derrière les jambes
			var ce := (M[0] if r < 2 else M[2]) * (Vector3(0, 1.3, 0) if r < 2 else Vector3(0, .95, 0)); var dd := dosh if r < 2 else dos; var pr := (x - ce).dot(dd); var mi := (.15 if r < 3 else .06) * e; if pr < mi and r < 4: x += dd * (mi - pr)
			if r > 1: x = _jambes(x, G_, dos, e, .045)
		elif i < 37:
			var c3 := M[5] * Vector3(0, 1.68, -.02); var dte := -(M[5].basis.z.normalized()); var pr3 := (x - c3).dot(dte); if pr3 < .07 * e: x += dte * (.07 * e - pr3)
			var c2 := M[0] * Vector3(0, 1.42, -.02); var pr2 := (x - c2).dot(dosh); if pr2 < .13 * e and x.y < c2.y + .1: x += dosh * (.13 * e - pr2)
		else: x = _jambes(x, G_, (x - M[2] * Vector3(0, .8, -.03)).normalized(), e, .035)
		if x.y < bas: x.y = bas
		if i < 37: var ht := _x[i % 5 if i < 25 else 25 + (i - 25) % 3].y + (.04 if i < 25 else .10) * e + haut; if x.y > ht: x.y = lerpf(x.y, ht, .6)
		_x[i] = x
	# largeur : les colonnes voisines se tiennent, sans préférer un côté
	for r in range(1, 5):
		for c in 4:
			var i := r * 5 + c; var ec := _x[i + 1] - _x[i]; var n := ec.length(); var g0 := P[i].distance_to(P[i + 1]); var k := clampf(n, g0 * .82, g0 * 1.12); if absf(k - n) > .0005: var co := ec * ((n - k) / maxf(n, .001) * .5); _x[i] += co; _x[i + 1] -= co
		for c in range(1, 4): var i := r * 5 + c; _x[i] = _x[i].lerp((_x[i - 1] + _x[i + 1] + P[i] * 2 - P[i - 1] - P[i + 1]) * .5, .25)
	for i in _x.size(): if _haut(i) >= 0: _v[i] = ((_x[i] - X0[i]) / dt).limit_length(26.0)
	var inv := G_.basis.inverse()
	for i in 25: _d[i] = (inv * (_x[i] - P[i])).limit_length(1.3)
	for i in 9: _d[25 + i] = (inv * (_x[28 + i] - P[28 + i])).limit_length(.8)
	for i in 8: _d[34 + i] = (inv * (_x[45 + i] - P[45 + i])).limit_length(.6)
	_q = P; m.set_shader_parameter("dec", _d); m.set_shader_parameter("vif", vif)
func _jambes(x: Vector3, G_: Transform3D, d: Vector3, e: float, marge: float) -> Vector3:
	for j: Array in _jl:
		var a := G_ * sk.get_bone_global_pose(j[0]).origin; var b := G_ * sk.get_bone_global_pose(j[1]).origin; var ab := b - a; var k := clampf((x - a).dot(ab) / maxf(ab.length_squared(), .0001), 0, 1); var c := a + ab * k; var f := x - c; var r: float = (float(j[2]) + marge) * e
		if f.length() < r: f = (f + d * r * .8); x = c + f.normalized() * r
	return x
