class_name Air extends Node3D
# Ce qui bouge dans l'air : fumée des cheminées qui reprennent, neige qui file au ras du sol, haleine des passants
const CH := {"v_maison_1": [Vector3(2.05, 11.5, 3.26)], "v_maison_2": [Vector3(-1.32, 9.3, 3.6)], "v_maison_3": [Vector3(-2.35, 13.1, 4.9)], "v_maison_4": [Vector3(2.35, 16.3, 3.7)], "v_maison_5": [Vector3(3.4, 10.1, 2.9)], "v_maison_6": [Vector3(-1.0, 10.3, 5.4)]}
var N: Node3D; var ou: PackedVector3Array = []; var pan: Array[CPUParticles3D] = []; var tient: PackedInt32Array = []; var file: CPUParticles3D; var hal: Array[CPUParticles3D] = []; var _t := 0.0; var _h := 0; var vent := Vector3(1.7, 0, 1.0)
func _init(niv: Node3D, objets: Array) -> void:
	N = niv
	for e in objets: for p: Vector3 in CH.get(e[0], []): ou.append(Vector3(e[1], e[2], e[3]) + Basis(Vector3.UP, e[4]) * (p * float(e[5])))
func _part(n: int, vie: float, taille: float, c: Color, a: float) -> CPUParticles3D:
	var q := CPUParticles3D.new(); q.amount = n; q.lifetime = vie; q.local_coords = false; q.emitting = false; var m := QuadMesh.new(); m.size = Vector2.ONE * taille; m.material = Fx.mat_part(0.0); q.mesh = m; q.lifetime_randomness = .3; q.angle_max = 360; q.angular_velocity_min = -9; q.angular_velocity_max = 9
	var g := Gradient.new(); g.set_color(0, Color(c, 0)); g.set_color(1, Color(c, 0)); g.add_point(.12, Color(c, a)); g.add_point(.5, Color(c, a * .55)); q.color_ramp = g; q.cast_shadow = 0; add_child(q); return q
func _ready() -> void:
	var k := int(G.rg.qualite)
	for i in [3, 6, 8][k]:
		var q := _part([12, 18, 26][k], 7.5, 1.9, Color(.66, .64, .63), .95); q.gravity = Vector3(.16, .14, .09); q.direction = Vector3(.25, 1, .15); q.spread = 9; q.initial_velocity_min = 1.0; q.initial_velocity_max = 1.7; q.damping_min = .05; q.damping_max = .12; q.scale_amount_min = .7; q.scale_amount_max = 1.2
		var cu := Curve.new(); cu.max_value = 4.0; cu.add_point(Vector2(0, .5)); cu.add_point(Vector2(1, 3.3)); q.scale_amount_curve = cu; q.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; q.emission_sphere_radius = .18; pan.append(q); tient.append(-1)
	file = _part([10, 22, 40][k], 2.6, 3.4, Color(.84, .88, .93), .24); file.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; file.emission_box_extents = Vector3(16, .25, 16); file.direction = vent.normalized(); file.spread = 6; file.initial_velocity_min = 5; file.initial_velocity_max = 9; file.gravity = Vector3.ZERO; file.preprocess = 2; file.emitting = true
	for i in 3: var q := _part(5, 1.5, .34, Color(.90, .93, .97), .55); q.one_shot = true; q.explosiveness = .55; q.gravity = Vector3(.15, .18, .1); q.spread = 9; q.initial_velocity_min = .5; q.initial_velocity_max = .8; q.damping_min = .4; q.damping_max = .6; hal.append(q)
func _process(dt: float) -> void:
	if N.cam == null or N.cam.c3 == null or N.heros == null: return
	var c: Vector3 = N.cam.c3.global_position; var av: Vector3 = -N.cam.c3.global_basis.z; var f := c + Vector3(av.x, 0, av.z).normalized() * 11.0; var y: float = N.v.h(f.x, f.z)
	file.global_position = Vector3(f.x, y + .45, f.z) - vent * 3.0; file.visible = c.y - y < 14.0 and N.v.chaud(f) < .5
	_t -= dt; if _t > 0: return
	_t = .5; _souffle(c); if ou.is_empty(): return
	# les cheminées les plus proches, devant la caméra, là où il fait de nouveau bon
	var l := []
	for i in ou.size(): var d := ou[i] - c; var q := d.length(); if q < 170.0 and N.v.chaud(ou[i]) > .35: l.append([q * (1.0 if d.dot(av) > 0 else 3.0), i])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); l.resize(mini(l.size(), pan.size())); var voulu := l.map(func(e: Array) -> int: return e[1])
	for j in pan.size():
		if tient[j] in voulu: voulu.erase(tient[j])
		elif tient[j] >= 0: tient[j] = -1; pan[j].emitting = false
	for j in pan.size():
		if tient[j] < 0 and not voulu.is_empty(): tient[j] = voulu.pop_front(); pan[j].global_position = ou[tient[j]]; pan[j].restart(); pan[j].emitting = true
func _souffle(c: Vector3) -> void:
	if G.rg.qualite == 0 or N.foule == null: return
	var q := hal[_h % 3]; if q.emitting: return
	var pr: Dictionary = {}; var dm := 10.0
	for g: Dictionary in N.foule.gens:
		if g.is_empty() or g.get("mort", false): continue
		var d := c.distance_to(g.p) + randf() * 3.0; if d < dm: dm = d; pr = g
	if pr.is_empty() or N.v.chaud(pr.p) > .5: return
	_h += 1; var d := Basis(Vector3.UP, pr.y) * Vector3.FORWARD; q.global_position = pr.p + Vector3(0, 1.62 * pr.e, 0) + d * .26; q.direction = d + Vector3(0, .15, 0); q.restart(); q.emitting = true
