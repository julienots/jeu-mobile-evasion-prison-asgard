extends Node
# fige le Rocher enchaîné (à genoux, bras tirés) en un maillage simple → glb pour Blender
func _ready() -> void:
	var h := Humain.new("heros", 1.0); add_child(h); h.joue("Crouch_Idle_Loop", 0); h.ap.seek(.5, true); h.ap.pause(); await get_tree().process_frame; await get_tree().process_frame
	var v := Vol.new()
	for o in ["spine_01", "spine_02", "spine_03"]: v._tourne(h.sk, o, Quaternion(Vector3.RIGHT, -.24))
	v._tourne(h.sk, "neck_01", Quaternion(Vector3.RIGHT, -.10)); v._tourne(h.sk, "Head", Quaternion(Vector3.RIGHT, .12))
	for c in 2:
		var s: String = ["l", "r"][c]; var g := 1.0 if c == 0 else -1.0
		v._vise(h.sk, "clavicle_" + s, Vector3(g, .25, 0), .5); v._vise(h.sk, "upperarm_" + s, Vector3(g * .92, .30, -.1), 1); v._vise(h.sk, "lowerarm_" + s, Vector3(g * .86, .52, .05), 1); v._vise(h.sk, "hand_" + s, Vector3(g * .8, .3, .5), .8)
	v.free()
	var me: Mesh = h.mi.mesh; var ar := me.surface_get_arrays(0); var vs: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var ns: PackedVector3Array = ar[Mesh.ARRAY_NORMAL]; var bo = ar[Mesh.ARRAY_BONES]; var we = ar[Mesh.ARRAY_WEIGHTS]; var n: int = bo.size() / vs.size(); var sk := h.mi.skin; var M := []
	for i in sk.get_bind_count():
		var b := sk.get_bind_bone(i)
		if b < 0: b = h.sk.find_bone(sk.get_bind_name(i))
		M.append(h.sk.get_bone_global_pose(b) * sk.get_bind_pose(i))
	for i in vs.size():
		var p := Vector3.ZERO; var q := Vector3.ZERO
		for k in n:
			var w: float = we[i * n + k]
			if w > 0.0:
				var T: Transform3D = M[bo[i * n + k]]; p += (T * vs[i]) * w; q += (T.basis * ns[i]) * w
		vs[i] = p; ns[i] = q.normalized()
	ar[Mesh.ARRAY_VERTEX] = vs; ar[Mesh.ARRAY_NORMAL] = ns; ar[Mesh.ARRAY_BONES] = null; ar[Mesh.ARRAY_WEIGHTS] = null; ar[Mesh.ARRAY_TANGENT] = null
	var r := Node3D.new(); var mi := MeshInstance3D.new(); mi.name = "Rocher"; var a := ArrayMesh.new(); a.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); mi.mesh = a; r.add_child(mi); add_child(r); mi.owner = r
	var d := GLTFDocument.new(); var st := GLTFState.new(); d.append_from_scene(r, st); print("export ", d.write_to_filesystem(st, OS.get_cmdline_user_args()[0]), " ", mi.mesh.get_aabb(), " tris ", mi.mesh.surface_get_array_index_len(0) / 3); get_tree().quit()
