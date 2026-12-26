extends Node
# inondation : quelles zones de l'île sont atteignables depuis l'arrivée (pente et saut réels)
const PAS := 1.0; const SAUT := 2.1
func _ready() -> void:
	var ui := Ui.new(); add_child(ui); G.test = true; G.sv.etape = "ile"; var n: Node = load("res://scripts/niv_ile.gd").new(); add_child(n)
	for k in 12: await get_tree().physics_frame
	var sp: PhysicsDirectSpaceState3D = n.get_world_3d().direct_space_state; var H := {}
	for x in range(-210, 211): for z in range(-230, 231):
		var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 90, z), Vector3(x, -6, z), 1))
		if r: H[Vector2i(x, z)] = [r.position.y, r.normal.y]
	var cosm := cos(n.heros.floor_max_angle); var vu := {}; var a: Vector3 = Mats.v(n.P.arrivee); var f: Array = [Vector2i(int(a.x), int(a.z))]; vu[f[0]] = true; var i := 0
	while i < f.size():
		var c: Vector2i = f[i]; i += 1; var h: float = H[c][0]
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			# marche d'une case, ou saut par-dessus une pente raide jusqu'à 5 cases
			for L in [1, 2, 3, 4, 5]:
				var q: Vector2i = c + d * L; if not H.has(q): continue
				if vu.has(q) or H[q][1] < cosm: continue
				var dh: float = H[q][0] - h; if dh > (SAUT if L < 4 else 1.2): continue
				var libre := true
				for m in range(1, L): var w: Vector2i = c + d * m; if H.has(w) and H[w][0] > h + SAUT: libre = false
				if libre: vu[q] = true; f.append(q)
	print("cases ", H.size(), " atteignables ", vu.size())
	for k in ["souvenirs", "defis", "camps", "lieux"]:
		for j in n.P[k].size():
			var e: Variant = n.P[k][j]; var p := Mats.v(e if e is Array else e.p); var best := 99.0
			for x in range(-4, 5): for z in range(-4, 5): var q := Vector2i(int(p.x) + x, int(p.z) + z); if vu.has(q) and absf(H[q][0] - p.y) < 2.5: best = minf(best, Vector2(x, z).length())
			print(k, " ", j, " ", p, "  ", "atteignable à %.1f m" % best if best < 90 else "HORS D'ATTEINTE", "  sol=", H.get(Vector2i(int(p.x), int(p.z))))
	get_tree().quit()
