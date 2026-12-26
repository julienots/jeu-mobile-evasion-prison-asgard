extends SceneTree
# fond les éclats de monde en un seul maillage : CUSTOM0 = centre du morceau + hasard (l'explosion se joue dans le shader)
func _init() -> void:
	var s: Node3D = (load("res://assets/env/monde_eclats.glb") as PackedScene).instantiate(); var am := ArrayMesh.new(); var R := RandomNumberGenerator.new(); R.seed = 3; var parts := []
	for n in s.find_children("*", "MeshInstance3D", true, false): parts.append([n, R.randf()])
	for su in 2:
		var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var U2 := PackedVector2Array(); var C := PackedFloat32Array(); var I := PackedInt32Array()
		for p in parts:
			var mi: MeshInstance3D = p[0]; var c := mi.position
			for k in mi.mesh.get_surface_count():
				var nm := mi.mesh.surface_get_material(k).resource_name; if (su == 0) != ("croute" in nm): continue
				var a := mi.mesh.surface_get_arrays(k); var b := V.size()
				for v in a[Mesh.ARRAY_VERTEX]: V.append(v + c); C.append_array([c.x, c.y, c.z, p[1]])
				N.append_array(a[Mesh.ARRAY_NORMAL]); U.append_array(a[Mesh.ARRAY_TEX_UV]); U2.append_array(a[Mesh.ARRAY_TEX_UV2]); for i in a[Mesh.ARRAY_INDEX]: I.append(i + b)
		var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_TEX_UV2] = U2; A[Mesh.ARRAY_CUSTOM0] = C; A[Mesh.ARRAY_INDEX] = I
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); print("surface ", su, " sommets ", V.size(), " tris ", I.size() / 3)
	ResourceSaver.save(am, "res://assets/env/monde_eclats.res", ResourceSaver.FLAG_COMPRESS)
	# roche d'astéroïde : icosaèdre subdivisé, facettes adoucies
	for g in 3:
		var sp := SphereMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(0); var no := FastNoiseLite.new(); no.seed = 4 + g; no.frequency = .55; no.fractal_octaves = 3; var pl := []; R.seed = 40 + g; for i in 9: pl.append([Vector3(R.randfn(), R.randfn(), R.randfn()).normalized(), R.randf_range(.55, 1.0)])
		var f := 1.618; var P := [Vector3(-1, f, 0), Vector3(1, f, 0), Vector3(-1, -f, 0), Vector3(1, -f, 0), Vector3(0, -1, f), Vector3(0, 1, f), Vector3(0, -1, -f), Vector3(0, 1, -f), Vector3(f, 0, -1), Vector3(f, 0, 1), Vector3(-f, 0, -1), Vector3(-f, 0, 1)].map(func(v: Vector3) -> Vector3: return v.normalized()); var T := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]].map(func(t: Array) -> Array: return [P[t[0]], P[t[1]], P[t[2]]])
		T = _sub(_sub(T))
		for t in T:
			for i in [0, 2, 1]:
				var v: Vector3 = t[i]; var q := 1.0
				for p in pl:
					var d: float = v.dot(p[0]); if d > p[1]: q = minf(q, p[1] / d)
				q *= 1.0 + .30 * no.get_noise_3dv(v * 3.0); st.set_color(Color.WHITE * (.72 + .5 * no.get_noise_3dv(v * 6.0 + Vector3.ONE * 9))); st.add_vertex(v * q * Vector3(1, .8, .9))
		st.index(); st.generate_normals(); ResourceSaver.save(st.commit(), "res://assets/env/roc_%d.res" % g, ResourceSaver.FLAG_COMPRESS); print("roc ", g, " ", T.size())
	quit()
func _sub(T: Array) -> Array:
	var T2 := []
	for t in T:
		var a: Vector3 = (t[0] + t[1]).normalized(); var b: Vector3 = (t[1] + t[2]).normalized(); var c: Vector3 = (t[2] + t[0]).normalized(); T2.append_array([[t[0], a, c], [a, t[1], b], [c, b, t[2]], [a, b, c]])
	return T2
