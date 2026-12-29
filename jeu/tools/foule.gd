extends SceneTree
# cuit la foule : positions et normales de chaque image dans des textures. godot --headless --path . --script res://tools/foule.gd -- <dossier des foule_N.glb>
const IM := 24
const H := {"1": 1.75, "2": 1.75, "3": 1.15, "4": 1.66, "5": 1.85}
const PIED := .13
var sk: Skeleton3D; var ap: AnimationPlayer
func trouve(n: Node, c: String) -> Node: var a := n.find_children("*", c, true, false); return a[0] if a.size() else null
func b(n: String) -> int: return sk.find_bone(n)
func vers(os: String, fils: String, d: Vector3, w := 1.0) -> void:
	# oriente un os pour que son fils soit dans la direction d (repère du squelette : +Z devant, +X sa gauche)
	var P := sk.get_bone_global_pose(b(os)); var c := sk.get_bone_global_pose(b(fils)).origin; var q := Quaternion.IDENTITY.slerp(Quaternion((c - P.origin).normalized(), d.normalized()), w); sk.set_bone_global_pose(b(os), Transform3D(Basis(q) * P.basis, P.origin))
func plie(os: String, ang: float, ax := Vector3.RIGHT) -> void: var P := sk.get_bone_global_pose(b(os)); sk.set_bone_global_pose(b(os), Transform3D(Basis(ax, ang) * P.basis, P.origin))
func pose(nm: String, u: float, N: String) -> void:
	var T := TAU * u; var vieux := N == "4"
	var src: Array = {"calme": ["Idle_Loop", 1.0], "marche": ["Walk_Loop", 1.0], "court": ["Jog_Fwd_Loop", 1.0], "peur": ["Crouch_Idle_Loop", 1.0], "froid": ["Idle_FoldArms_Loop", 1.0], "salue": ["Idle_Loop", 1.0], "incline": ["Idle_Loop", 1.0], "assis": ["Sitting_Idle_Loop", 1.0], "porte": ["Idle_Loop", 1.0], "genou": ["Fixing_Kneeling", -1.0], "allonge": ["Death01", -2.0], "attaque": ["Zombie_Scratch", 1.0]}[nm]
	if N == "5" and nm == "calme": src = ["Zombie_Idle_Loop", 1.0]
	if N == "5" and nm == "marche": src = ["Zombie_Walk_Fwd_Loop", 1.0]
	var L := ap.get_animation(src[0]).length; ap.play(src[0]); ap.seek(L * u if src[1] > 0 else (2.0 if src[1] == -1.0 else L - .01), true); ap.advance(0)
	if vieux and nm not in ["assis", "allonge", "peur"]: plie("spine_01", .10); plie("spine_02", .10); plie("spine_03", .12); plie("Head", -.16)
	match nm:
		"peur":
			var tr := sin(T * 7.0) * .012; plie("spine_02", .28 + tr); plie("spine_03", .22); plie("Head", .30 + tr * 2)
			for s in ["l", "r"]: var q := 1.0 if s == "l" else -1.0; vers("upperarm_" + s, "lowerarm_" + s, Vector3(q * .50, .58, .62)); vers("lowerarm_" + s, "hand_" + s, Vector3(-q * .52, .62, -.38 + tr)); vers("hand_" + s, "middle_01_" + s, Vector3(-q * .8, -.1, -.5))
		"froid":
			var tr := sin(T * 9.0) * .010; plie("spine_02", .10 + tr); plie("Head", .18 - tr); var f := sin(T * 4.0)
			for s in ["l", "r"]: var q := 1.0 if s == "l" else -1.0; vers("upperarm_" + s, "lowerarm_" + s, Vector3(q * .38, -.90, .34 + .05 * f * q)); vers("lowerarm_" + s, "hand_" + s, Vector3(-q * .84, .22 + .16 * f * q, .46 + (.10 if s == "l" else 0.0))); vers("hand_" + s, "middle_01_" + s, Vector3(-q * .85, .22, -.15))
		"salue": var f := sin(T * 2.0); plie("spine_03", .05 * f, Vector3.BACK); vers("upperarm_r", "lowerarm_r", Vector3(-.62, .66, .26)); vers("lowerarm_r", "hand_r", Vector3(-.12 + .34 * f, .92, .16)); vers("hand_r", "middle_01_r", Vector3(-.1 + .5 * f, .9, .1))
		"incline":
			var k := smoothstep(.0, .30, u) * (1.0 - smoothstep(.66, .98, u)); plie("spine_01", .30 * k); plie("spine_02", .28 * k); plie("spine_03", .20 * k); plie("Head", .26 * k); var pt := k * .9 + .1
			vers("upperarm_r", "lowerarm_r", Vector3(-.42, -.80, .30 + .25 * k), pt); vers("lowerarm_r", "hand_r", Vector3(.66, .30 - .35 * k, .62), pt); vers("upperarm_l", "lowerarm_l", Vector3(.30, -.94, .15 + .30 * k), pt)
		"porte": var f := sin(T) * .03; vers("upperarm_r", "lowerarm_r", Vector3(-.42, -.18, .88)); vers("lowerarm_r", "hand_r", Vector3(.02, .86 + f, .46)); vers("hand_r", "middle_01_r", Vector3(.1, .55, .8))
func _init() -> void: _go()
func _go() -> void:
	await process_frame
	var dos: String = OS.get_cmdline_user_args()[0]; var J := {}
	for N in H:
		var f := dos.path_join("foule_%s.glb" % N); if not FileAccess.file_exists(f): print("absent ", f); continue
		var d := GLTFDocument.new(); var st := GLTFState.new(); d.append_from_file(f, st); var s: Node3D = d.generate_scene(st, 30); root.add_child(s); sk = trouve(s, "Skeleton3D"); var mi: MeshInstance3D = trouve(s, "MeshInstance3D"); ap = AnimationPlayer.new(); s.add_child(ap); ap.root_node = NodePath(".."); ap.add_animation_library("", load("res://assets/chars/anims.res")); ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL; await process_frame
		var A := mi.mesh.surface_get_arrays(0); var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var Nn: PackedVector3Array = A[Mesh.ARRAY_NORMAL]; var Bo: PackedInt32Array = A[Mesh.ARRAY_BONES]; var We: PackedFloat32Array = A[Mesh.ARRAY_WEIGHTS]; var ns := V.size(); var ni := Bo.size() / ns; var uni := {}; var idx := PackedInt32Array(); var rep := []; var nmo := PackedVector3Array(); var haut0 := 0.0
		for i in ns:
			var cle := (V[i] * 20000.0).round(); if not uni.has(cle): uni[cle] = rep.size(); rep.append(i); nmo.append(Vector3.ZERO)
			idx.append(uni[cle]); nmo[uni[cle]] += Nn[i]; haut0 = maxf(haut0, V[i].y)
		var nv := rep.size(); for i in nv: nmo[i] = nmo[i].normalized()
		if nv == 0: continue
		var sb := []
		for i in mi.skin.get_bind_count(): var bi := mi.skin.get_bind_bone(i); bi = bi if bi >= 0 else sk.find_bone(mi.skin.get_bind_name(i)); sb.append([bi, mi.skin.get_bind_pose(i)])
		var cl := ["calme", "marche", "court", "peur", "froid", "salue", "incline", "assis", "porte", "genou", "allonge"] if N != "5" else ["calme", "marche", "court", "attaque", "allonge"]; var tot := 0; for c in cl: tot += 2 if c in ["genou", "allonge"] else IM
		var PI_ := Image.create_empty(nv, tot, false, Image.FORMAT_RGBAH); var NI := Image.create_empty(nv, tot, false, Image.FORMAT_RGBA8); var R := Basis(Vector3.UP, PI); var ech := 1.0; var lig := 0; var o := {"clips": {}, "h": H[N], "larg": nv}; var bb := AABB()
		for c in cl:
			var n := 2 if c in ["genou", "allonge"] else IM; var an: String = {"calme": "Idle_Loop", "marche": "Walk_Loop", "court": "Jog_Fwd_Loop", "peur": "Crouch_Idle_Loop", "froid": "Idle_FoldArms_Loop", "assis": "Sitting_Idle_Loop", "attaque": "Zombie_Scratch"}.get(c, "Idle_Loop"); if N == "5" and c == "marche": an = "Zombie_Walk_Fwd_Loop"
			var du: float = {"salue": 1.7, "incline": 3.2, "peur": 2.4, "froid": 2.2}.get(c, ap.get_animation(an).length); if n == 2: du = 2.0
			o.clips[c] = [lig, n, snappedf(du, .001)]; var piedz := []
			for k in n:
				pose(c, k / float(n), N); var M := []; for e in sb: M.append(sk.get_bone_global_pose(e[0]) * e[1])
				var Q := PackedVector3Array(); Q.resize(nv); var Nq := PackedVector3Array(); Nq.resize(nv); var bas := 1e9; var haut := -1e9
				for i in nv:
					var p := Vector3.ZERO; var no := Vector3.ZERO; var tw := 0.0
					for j in ni:
						var w := We[rep[i] * ni + j]; if w < .001: continue
						var m: Transform3D = M[Bo[rep[i] * ni + j]]; p += (m * V[rep[i]]) * w; no += (m.basis * nmo[i]) * w; tw += w
					Q[i] = R * (p / tw); Nq[i] = (R * no).normalized(); bas = minf(bas, Q[i].y); haut = maxf(haut, Q[i].y)
				if c == "calme" and k == 0: ech = H[N] / haut0; o.ech = snappedf(ech, .0001)
				var dy := -bas if c in ["genou", "allonge"] else 0.0
				for i in nv: var p := Q[i] * ech; p.y = maxf(p.y + dy * ech, .004 + .012 * fposmod(i * .618, 1.0)); bb = AABB(p, Vector3.ZERO) if i == 0 and lig == 0 else bb.expand(p); PI_.set_pixel(i, lig, Color(p.x, p.y, p.z, 1)); var q := Nq[i] * .5 + Vector3.ONE * .5; NI.set_pixel(i, lig, Color(q.x, q.y, q.z, 1))
				piedz.append([sk.get_bone_global_pose(b("ball_l")).origin, sk.get_bone_global_pose(b("ball_r")).origin])
				if c == "porte" and k == 0: var m := R * sk.get_bone_global_pose(b("middle_01_r")).origin * ech; o.main = [snappedf(m.x, .001), snappedf(m.y, .001), snappedf(m.z, .001)]
				if c == "assis" and k == 0: o.siege = snappedf(sk.get_bone_global_pose(b("pelvis")).origin.y * ech - .10, .001)
				lig += 1
			if c in ["marche", "court"]:
				# vitesse naturelle : recul du pied porteur pendant l'appui
				var vs := []
				for sd in 2:
					var mn := 1e9; for z in piedz: mn = minf(mn, z[sd].y)
					for k in n: var z0: Vector3 = piedz[k][sd]; var z1: Vector3 = piedz[(k + 1) % n][sd]; if z0.y < mn + .025 and z1.y < mn + .025: vs.append((z0.z - z1.z) / (du / n))
				vs.sort(); o["v_" + c] = snappedf(vs[vs.size() / 2] * ech, .01) if vs.size() else 0.0
		var U2 := PackedVector2Array(); for i in ns: U2.append(Vector2((idx[i] + .5) / nv, 0))
		var B_ := []; B_.resize(Mesh.ARRAY_MAX); var V0 := PackedVector3Array(); var N0 := PackedVector3Array(); for i in ns: var c := PI_.get_pixel(idx[i], 0); V0.append(Vector3(c.r, c.g, c.b)); var q := NI.get_pixel(idx[i], 0); N0.append((Vector3(q.r, q.g, q.b) * 2 - Vector3.ONE).normalized())
		B_[Mesh.ARRAY_VERTEX] = V0; B_[Mesh.ARRAY_NORMAL] = N0; B_[Mesh.ARRAY_TEX_UV] = A[Mesh.ARRAY_TEX_UV]; B_[Mesh.ARRAY_TEX_UV2] = U2; B_[Mesh.ARRAY_INDEX] = A[Mesh.ARRAY_INDEX]
		var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, B_); am.custom_aabb = bb.grow(.05); ResourceSaver.save(am, "res://assets/chars/foule_%s.res" % N, ResourceSaver.FLAG_COMPRESS)
		ResourceSaver.save(ImageTexture.create_from_image(PI_), "res://assets/chars/foule_%s_pos.res" % N, ResourceSaver.FLAG_COMPRESS); ResourceSaver.save(ImageTexture.create_from_image(NI), "res://assets/chars/foule_%s_nrm.res" % N, ResourceSaver.FLAG_COMPRESS)
		J[N] = o; print("foule_", N, " sommets ", nv, " tris ", A[Mesh.ARRAY_INDEX].size() / 3, " lignes ", tot, " ", bb, " marche ", o.get("v_marche"), " court ", o.get("v_court"), " ech ", ech); s.queue_free()
	FileAccess.open("res://assets/chars/foule.json", FileAccess.WRITE).store_string(JSON.stringify(J, " ")); quit()
