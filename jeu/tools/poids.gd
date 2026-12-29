extends SceneTree
# triangles des mailles de la foule et des gens
func _init() -> void:
	for n in ["foule_1", "foule_2", "foule_3", "foule_4", "foule_5"]:
		var m: Mesh = load("res://assets/chars/%s.res" % n); var k := 0; for i in m.get_surface_count(): var a: PackedInt32Array = m.surface_get_arrays(i)[Mesh.ARRAY_INDEX]; k += a.size() / 3
		print(n, " tri ", k, " aabb ", m.get_aabb())
	quit()
