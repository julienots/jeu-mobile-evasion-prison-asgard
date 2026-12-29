extends Node3D
# fabrique les gardes figés et allégés de l'armée du film : assets/chars/armee_N.res + armee.json
func _ready() -> void:
	var P := [["Idle_Shield_Loop", .5], ["Sword_Idle", .8], ["Hit_Knockback", .35], ["Death01", 2.35]]; var J := []
	for k in P.size():
		var s: Node3D = load("res://assets/chars/garde_l.glb").instantiate(); add_child(s); s.rotation.y = PI
		var sk: Skeleton3D = s.find_children("*", "Skeleton3D", true, false)[0]; var mi: MeshInstance3D = s.find_children("*", "MeshInstance3D", true, false)[0]
		var ap := AnimationPlayer.new(); s.add_child(ap); ap.root_node = NodePath(".."); ap.add_animation_library("", load("res://assets/chars/anims.res")); ap.play(P[k][0]); ap.seek(P[k][1], true); ap.pause()
		for i in 4: await get_tree().process_frame
		var bk := mi.bake_mesh_from_current_skeleton_pose(); var st := SurfaceTool.new(); st.append_from(bk, 0, mi.global_transform); st.generate_tangents(); st.optimize_indices_for_cache(); var out := st.commit(); ResourceSaver.save(out, "res://assets/chars/armee_%d.res" % k)
		var o := {}
		for b in ["hand_r", "lowerarm_l"]: var T := sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)); o[b] = [T.basis.x.x, T.basis.x.y, T.basis.x.z, T.basis.y.x, T.basis.y.y, T.basis.y.z, T.basis.z.x, T.basis.z.y, T.basis.z.z, T.origin.x, T.origin.y, T.origin.z]
		J.append(o); print(k, " tris ", out.surface_get_array_index_len(0) / 3, " ", out.get_aabb()); s.queue_free()
	FileAccess.open("res://assets/chars/armee.json", FileAccess.WRITE).store_string(JSON.stringify(J)); get_tree().quit()
