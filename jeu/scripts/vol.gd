class_name Vol extends SkeletonModifier3D
# Corps en chute : des poses clés mélangées, avec l'inertie des membres. Repère du squelette : +Z devant, +Y tête, gauche = +X
const P := {
	"plane": {"ua": [Vector3(.42, -.86, .06), Vector3(.50, -.82, -.02)], "la": [Vector3(.26, -.78, .50), Vector3(.30, -.88, .34)], "cu": [Vector3(.13, -.98, .12), Vector3(.15, -.86, .50)], "mo": [Vector3(.05, -.97, -.28), Vector3(.06, -.84, -.54)], "pi": Vector3(0, -.80, .60), "dos": -.05, "tete": -.06},
	"file": {"ua": [Vector3(.36, -.90, -.24), Vector3(.40, -.88, -.28)], "la": [Vector3(.24, -.95, -.10), Vector3(.28, -.94, -.12)], "cu": [Vector3(.07, -.99, -.04), Vector3(.09, -.98, .10)], "mo": [Vector3(.03, -.99, -.12), Vector3(.03, -.96, -.30)], "pi": Vector3(0, -.99, .10), "dos": .16, "tete": .95},
	"poing": {"ua": [Vector3(.40, -.88, -.26), Vector3(.13, .96, .22)], "la": [Vector3(.30, -.94, .02), Vector3(-.02, .99, .10)], "cu": [Vector3(.06, -.98, .16), Vector3(.05, -.99, -.06)], "mo": [Vector3(.02, -.92, -.40), Vector3(.02, -.99, -.08)], "pi": Vector3(0, -.99, .08), "dos": .22, "tete": 1.05},
	"freine": {"ua": [Vector3(.86, -.28, .40), Vector3(.84, -.34, .40)], "la": [Vector3(.62, .20, .75), Vector3(.60, .12, .78)], "cu": [Vector3(.20, -.72, .66), Vector3(.16, -.84, .50)], "mo": [Vector3(.10, -.94, -.30), Vector3(.10, -.88, -.46)], "pi": Vector3(0, -.62, .78), "dos": -.20, "tete": -.12},
	"rayon": {"ua": [Vector3(.34, -.10, .93), Vector3(.30, .02, .95)], "la": [Vector3(-.20, .06, .97), Vector3(-.14, .06, .98)], "cu": [Vector3(.14, -.96, -.18), Vector3(.18, -.92, .34)], "mo": [Vector3(.05, -.90, -.42), Vector3(.06, -.90, -.42)], "pi": Vector3(0, -.86, .50), "dos": .12, "tete": -.04},
	"tire": {"ua": [Vector3(.36, .30, .88), Vector3(.72, -.62, -.30)], "la": [Vector3(.12, .52, .84), Vector3(.50, -.62, .60)], "cu": [Vector3(.14, -.97, .12), Vector3(.20, -.86, .44)], "mo": [Vector3(.05, -.94, -.34), Vector3(.06, -.80, -.60)], "pi": Vector3(0, -.80, .60), "dos": -.10, "tete": -.10},
	"porte": {"ua": [Vector3(.80, -.52, .16), Vector3(.80, -.52, .16)], "la": [Vector3(.60, .42, .68), Vector3(.60, .42, .68)], "cu": [Vector3(.13, -.98, .12), Vector3(.15, -.88, .46)], "mo": [Vector3(.05, -.97, -.28), Vector3(.06, -.84, -.54)], "pi": Vector3(0, -.80, .60), "dos": -.12, "tete": -.10},
	"trou": {"ua": [Vector3(.58, .78, .28), Vector3(.58, .78, .28)], "la": [Vector3(.02, .98, .22), Vector3(.02, .98, .22)], "cu": [Vector3(.12, -.99, -.10), Vector3(.14, -.92, .36)], "mo": [Vector3(.05, -.94, -.34), Vector3(.06, -.88, -.48)], "pi": Vector3(0, -.90, .44), "dos": -.24, "tete": -.34},
	"serre": {"ua": [Vector3(.30, -.66, .68), Vector3(.30, -.66, .68)], "la": [Vector3(-.70, .50, .50), Vector3(-.70, .44, .56)], "cu": [Vector3(.12, -.70, .70), Vector3(.14, -.76, .62)], "mo": [Vector3(.05, -.80, -.60), Vector3(.05, -.86, -.50)], "pi": Vector3(0, -.86, .50), "dos": .42, "tete": .30},
	"ouvre": {"ua": [Vector3(.93, .10, -.30), Vector3(.93, .10, -.30)], "la": [Vector3(.90, .34, .10), Vector3(.90, .34, .10)], "cu": [Vector3(.16, -.98, -.10), Vector3(.18, -.96, .16)], "mo": [Vector3(.08, -.96, -.26), Vector3(.08, -.94, -.32)], "pi": Vector3(0, -.95, .30), "dos": -.36, "tete": -.30}}
var pose := "plane"; var w := {}; var poids := 1.0; var bras := 1.0; var vite := 7.0; var inertie := Vector3.ZERO; var t := 0.0; var _i := Vector3.ZERO; var regard: Variant = null; var agit := 1.0; var _os := {}
func _ready() -> void:
	for k in P: w[k] = 1.0 if k == pose else 0.0
func pose_net(p: String) -> void:
	pose = p
	for k in P: w[k] = 1.0 if k == p else 0.0
func _b(sk: Skeleton3D, n: String) -> int:
	if not _os.has(n): _os[n] = sk.find_bone(n)
	return _os[n]
func _mel(c: String, s: int) -> Vector3:
	var v := Vector3.ZERO
	for k in P: if w[k] > .003: v += (P[k][c][s] if P[k][c] is Array else P[k][c]) * float(w[k])
	return v
func _vise(sk: Skeleton3D, os: String, d: Vector3, k: float) -> void:
	var i := _b(sk, os); var T := sk.get_bone_global_pose(i); var y := T.basis.y.normalized(); d = d.normalized(); if y.dot(d) < -.998: d = (d + Vector3(.05, 0, .05)).normalized()
	sk.set_bone_global_pose(i, Transform3D(Basis(Quaternion.IDENTITY.slerp(Quaternion(y, d), k)) * T.basis, T.origin))
func _tourne(sk: Skeleton3D, os: String, q: Quaternion) -> void: var i := _b(sk, os); var T := sk.get_bone_global_pose(i); sk.set_bone_global_pose(i, Transform3D(Basis(q) * T.basis, T.origin))
func _process_modification_with_delta(dt: float) -> void:
	var sk := get_skeleton(); if sk == null or poids < .01: return
	t += dt; var s := 0.0
	for k in P: w[k] = lerpf(w[k], 1.0 if k == pose else 0.0, 1.0 - exp(-dt * vite)); s += w[k]
	for k in P: w[k] /= maxf(s, .001)
	_i = _i.lerp(inertie, 1.0 - exp(-dt * 6.0)); var dos := 0.0; var te := 0.0
	for k in P: dos += P[k].dos * w[k]; te += P[k].tete * w[k]
	dos += sin(t * 1.5) * .025 * agit; var q := Quaternion(Vector3.RIGHT, (dos + clampf(_i.z * .25, -.25, .25)) * poids / 3.0) * Quaternion(Vector3.BACK, clampf(-_i.x * .30, -.35, .35) * poids / 3.0)
	for o in ["spine_01", "spine_02", "spine_03"]: _tourne(sk, o, q)
	_tourne(sk, "neck_01", Quaternion(Vector3.RIGHT, -te * .45 * poids)); _tourne(sk, "Head", Quaternion(Vector3.RIGHT, -te * .50 * poids + sin(t * .9) * .02 * agit))
	for c in 2:
		var S := ["l", "r"][c] as String; var g := Vector3(1 if c == 0 else -1, 1, 1); var f := c * 2.1; var a := agit * .045
		var bu := Vector3(sin(t * 1.3 + f), sin(t * 1.7 + f * 2), cos(t * 1.1 + f)) * a; var mv := _i * .42
		var kb := poids * bras
		if kb > .01: _vise(sk, "clavicle_" + S, sk.get_bone_global_pose(_b(sk, "clavicle_" + S)).basis.y.normalized().lerp((_mel("ua", c) * g).normalized(), .16), kb); _vise(sk, "upperarm_" + S, _mel("ua", c) * g + bu + mv, kb); _vise(sk, "lowerarm_" + S, _mel("la", c) * g + bu * 1.6 + mv * 1.35, kb); var av := sk.get_bone_global_pose(_b(sk, "lowerarm_" + S)).basis.y.normalized(); _vise(sk, "hand_" + S, av + mv * .5 + Vector3(0, .12, .10) + bu * 2.0, kb * .8)
		_vise(sk, "thigh_" + S, _mel("cu", c) * g + bu * .7 + mv * .55, poids); _vise(sk, "calf_" + S, _mel("mo", c) * g + bu * 1.2 + mv * .95, poids); _vise(sk, "foot_" + S, _mel("pi", c) + mv * .4, poids * .85)
