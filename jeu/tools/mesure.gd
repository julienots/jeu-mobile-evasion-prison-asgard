extends SceneTree
func skel(n):
	if n is Skeleton3D: return n
	for c in n.get_children():
		var s = skel(c)
		if s: return s
	return null
func _init():
	var d := GLTFDocument.new(); var st := GLTFState.new(); d.append_from_file(ProjectSettings.globalize_path("res://assets/chars/heros.glb"), st); var sk: Skeleton3D = skel(d.generate_scene(st)); var lib: AnimationLibrary = load("res://assets/chars/anims.res")
	var ids := {}; for b in ["foot_l","foot_r","hand_l","hand_r","pelvis"]: ids[b] = sk.find_bone(b)
	for an in lib.get_animation_list():
		var a := lib.get_animation(an); var loco: bool = an in ["Walk_Loop","Walk_Formal_Loop","Jog_Fwd_Loop","Sprint_Loop","Zombie_Walk_Fwd_Loop","Crouch_Fwd_Loop","Walk_Carry_Loop"]; var att: bool = "Punch" in an or "Melee" in an or "Sword" in an or "Tree" in an or "Throw" in an or "Shield" in an or "Zombie_Scratch" in an or "Shoot" in an or "Jump" in an or an in ["Roll","LayToIdle","Death01"]
		if not (loco or att): continue
		var n := int(a.length*60); var P := {}; for b in ids: P[b] = []
		for f in n+1:
			var t := f/60.0
			for tr in a.get_track_count():
				var bi := sk.find_bone(String(a.track_get_path(tr).get_concatenated_subnames()))
				if a.track_get_type(tr) == Animation.TYPE_ROTATION_3D: sk.set_bone_pose_rotation(bi, a.rotation_track_interpolate(tr,t))
				else: sk.set_bone_pose_position(bi, a.position_track_interpolate(tr,t))
			var gl := []
			for i in sk.get_bone_count():
				var lt := Transform3D(Basis(sk.get_bone_pose_rotation(i)), sk.get_bone_pose_position(i)); var pa := sk.get_bone_parent(i); gl.append(gl[pa]*lt if pa>=0 else lt)
			for b in ids: P[b].append(gl[ids[b]].origin)
		if loco:
			var v := 0.0; var c := 0
			for b in ["foot_l","foot_r"]:
				var lo := 9.0; for p in P[b]: lo = minf(lo,p.y)
				for i in n: if P[b][i].y < lo+.025 and P[b][i+1].y < lo+.025: v += (P[b][i].z-P[b][i+1].z)*60; c += 1
			print(an," vitesse ",snappedf(v/maxi(c,1),.01)," duree ",snappedf(a.length,.01))
		else:
			var s := str(an," L",snappedf(a.length,.01))
			for b in ["hand_l","hand_r"]:
				var mv := 0.0; var it := 0; var mz := -9.0; var iz := 0
				for i in n:
					var sp: float = P[b][i].distance_to(P[b][i+1])*60
					if sp > mv: mv = sp; it = i
					if P[b][i].z > mz: mz = P[b][i].z; iz = i
				s += str(" | ",b[-1]," vmax ",snappedf(mv,.1)," @",snappedf(it/60.0,.01)," loin ",snappedf(mz,.01)," @",snappedf(iz/60.0,.01))
			var py := []; for k in 5: py.append(snappedf(P["pelvis"][int(k*n/4.0)].y,.01))
			s += str(" bassin y ",py," z ",snappedf(P["pelvis"][n].z,.01)); print(s)
	quit()
