extends SceneTree
# Construit res://assets/chars/anims.res : 86 animations UAL (CC0) transférées sur le squelette du jeu
const SKIP := ["Pistol","Dance","Driving","Swim","TalkingPhone","Farm","Consume","Torch","Lantern","A_TPose"]
func skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D: return n
	for c in n.get_children():
		var s := skel(c)
		if s: return s
	return null
func load_glb(p: String) -> Node:
	var d := GLTFDocument.new(); var st := GLTFState.new()
	d.append_from_file(p, st); return d.generate_scene(st, 30)
func _init() -> void:
	var tgt := skel(load_glb(ProjectSettings.globalize_path("res://assets/chars/heros.glb")))
	var lib := AnimationLibrary.new(); var maxd := 0.0
	for f in ["/opt/tk/src/UAL1_Standard.glb","/opt/tk/src/UAL2_Standard.glb"]:
		var sc := load_glb(f); var src := skel(sc)
		var ap: AnimationPlayer = sc.find_children("*","AnimationPlayer",true,false)[0]
		for an in ap.get_animation_list():
			var bad := false
			for k in SKIP:
				if k in an: bad = true
			if bad or lib.has_animation(an): continue
			var a: Animation = ap.get_animation(an); var o := Animation.new(); o.length = a.length; o.step = a.step
			if "_Loop" in an: o.loop_mode = Animation.LOOP_LINEAR
			var nb := src.get_bone_count(); var rt := {}; var pt := -1
			for t in a.get_track_count():
				var bn := String(a.track_get_path(t).get_concatenated_subnames())
				if a.track_get_type(t) == Animation.TYPE_ROTATION_3D: rt[src.find_bone(bn)] = t
				elif a.track_get_type(t) == Animation.TYPE_POSITION_3D and bn == "pelvis": pt = t
			var trk := {}
			for ti in tgt.get_bone_count():
				if src.find_bone(tgt.get_bone_name(ti)) < 0 or tgt.get_bone_name(ti) == "root" or "leaf" in tgt.get_bone_name(ti): continue
				var n := o.add_track(Animation.TYPE_ROTATION_3D); o.track_set_path(n, "Armature/Skeleton3D:" + tgt.get_bone_name(ti)); trk[ti] = n
			var pi := src.find_bone("pelvis"); var pn := o.add_track(Animation.TYPE_POSITION_3D); o.track_set_path(pn, "Armature/Skeleton3D:pelvis")
			var tpi := tgt.find_bone("pelvis"); var ratio := tgt.get_bone_global_rest(tpi).origin.y / src.get_bone_global_rest(pi).origin.y
			var fr := int(ceil(a.length * 30.0))
			for f_ in fr + 1:
				var tm := minf(f_ / 30.0, a.length); var sg := []; sg.resize(nb)
				for i in nb:
					var q: Quaternion = a.rotation_track_interpolate(rt[i], tm) if rt.has(i) else src.get_bone_rest(i).basis.get_rotation_quaternion()
					var p := src.get_bone_parent(i); sg[i] = (sg[p] * q if p >= 0 else q)
				var tg := []; tg.resize(tgt.get_bone_count())
				for ti in tgt.get_bone_count():
					var p2 := tgt.get_bone_parent(ti); var si := src.find_bone(tgt.get_bone_name(ti)); var pr: Quaternion = tg[p2] if p2 >= 0 else Quaternion.IDENTITY
					if trk.has(ti):
						var g: Quaternion = sg[si] * src.get_bone_global_rest(si).basis.get_rotation_quaternion().inverse() * tgt.get_bone_global_rest(ti).basis.get_rotation_quaternion()
						tg[ti] = g; o.rotation_track_insert_key(trk[ti], tm, (pr.inverse() * g).normalized())
					else: tg[ti] = pr * tgt.get_bone_rest(ti).basis.get_rotation_quaternion()
				if pt >= 0:
					var d: Vector3 = (a.position_track_interpolate(pt, tm) - src.get_bone_rest(pi).origin) * ratio
					o.position_track_insert_key(pn, tm, tgt.get_bone_rest(tpi).origin + d)
				elif f_ == 0: o.position_track_insert_key(pn, 0.0, tgt.get_bone_rest(tpi).origin)
			o.optimize(); lib.add_animation(an, o)
	ResourceSaver.save(lib, "res://assets/chars/anims.res", ResourceSaver.FLAG_COMPRESS)
	print("anims ", lib.get_animation_list().size(), " ecart repos max (deg) ", rad_to_deg(maxd))
	for an in lib.get_animation_list(): printraw(an, ":", snappedf(lib.get_animation(an).length,.01), " ")
	print()
	for i in tgt.get_bone_count():
		if tgt.get_bone_name(i) in ["pelvis","hand_r","upperarm_l","Head","foot_l"]: print(tgt.get_bone_name(i)," ",tgt.get_bone_global_rest(i))
	quit()
