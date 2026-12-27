class_name Givre extends Garde
# Ombres du Froid : les morts gelés. Ils ne veulent pas te tuer, ils veulent ta chaleur.
const G_ := {"ombre": [40.0, 1.22, 2.7, 11.0], "ronce": [30.0, 1.12, 14.0, 9.0], "bloc": [105.0, 1.62, 3.8, 15.0]}
static func nait(ty: String, p: Vector3, yaw: float, niv: Niveau) -> Givre:
	var g := Givre.new(); g.type = "lanceur" if ty == "ronce" else ("colosse" if ty == "bloc" else "ombre"); g.niveau = niv; var d: Array = G_[ty]; g.pv = d[0]; g.pvm = d[0]; g.ech = d[1]; g.portee = d[2]; g.deg = d[3]; g.poste = p; g.vue = 24.0; niv.add_child(g); g.global_position = p; g.rotation.y = yaw; g.reset_physics_interpolation(); niv.gardes.append(g); g.tombe.connect(niv._tombe)
	Fx.fumee(niv, p + Vector3(0, .8, 0), 9, 1.7, Color(.72, .82, .90), 1.1, 3, .6, .5, .15, .6); Fx.eclats(niv, p, 8, "marbre", 5, .12); return g
func _ready() -> void:
	mat_i = "marbre"; son_i = "glace_casse" if G.a_son("glace_casse") else "verre_casse"; son_m = "givre_mort" if G.a_son("givre_mort") else "verre_casse"; son_a = "givre_cri" if G.a_son("givre_cri") else "lueur_souffle"; c_ecl = Color(.62, .85, 1.0); lueur_v = 9.0
	collision_layer = 4; collision_mask = 1 | 2 | 4; floor_snap_length = .5; floor_max_angle = deg_to_rad(52); add_to_group("frappable"); add_to_group("cible"); add_to_group("givre"); var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); rayon = .42 * ech; s.radius = rayon; s.height = 1.8 * ech; c.shape = s; c.position.y = .9 * ech; add_child(c)
	h = Humain.new("givre", ech); add_child(h); h.set_p("lisere", .3); h.set_p("c_lueur", Color(.55, .80, 1.0)); _cote = [-1.0, 1.0].pick_random(); arme = Node3D.new(); add_child(arme); h.joue("Idle_Loop", 0); h.ap.seek(randf() * 1.5); _dc = randf_range(.4, 1.5); vmul = 1.08
func _attaque() -> void:
	jeton = true; niveau.jetons += 1; etat = "attaque"; t = 0.0; _porte = false
	match type:
		"lanceur": _an = "OverhandThrow"
		"colosse": _an = ["Sword_Attack", "Melee_Hook"].pick_random()
		_: _an = ["Punch_Cross", "Melee_Hook", "Sword_Dash"].pick_random()
	_prep = {"Punch_Cross": .60, "Melee_Hook": .72, "Sword_Dash": .74, "OverhandThrow": .85, "Sword_Attack": 1.0}[_an]; _im = {"Punch_Cross": .20, "Melee_Hook": .24, "Sword_Dash": .32, "OverhandThrow": .37, "Sword_Attack": .38}[_an]; h.joue(_an, .16, 1.0, true); _eclat()
func _anime(hv: Vector3, _u: Vector3) -> void:
	var s := hv.length(); if s < .3: h.joue("Idle_Loop", .25); return
	var a := "Walk_Loop" if s < 3.4 else "Jog_Fwd_Loop"; h.joue(a, .22, clampf(s / ((1.05 if s < 3.4 else 4.4) * ech), .6, 1.6))
func _lance(av: Vector3, l: float) -> void:
	var j := Pique.new(); j.niveau = niveau; j.deg = deg; niveau.add_child(j); var p := h.os_monde("hand_r"); j.global_position = p; var H := G.heros as Heros; var but := H.global_position + Vector3(0, 1.6, 0) + H.velocity * clampf(l / 24.0, 0, .6) * .5; j.v = (but - p).normalized() * 24.0; G.son("fleche", p, -2, 1.3)
func _lueurs() -> void:
	# ce qui restait de quelqu'un
	var o := Garde.Orbe.new(); o.v = lueur_v * (2.4 if type == "colosse" else 1.0); niveau.add_child(o); o.global_position = global_position + Vector3(0, .8, 0); Fx.eclats(niveau, global_position + Vector3(0, .8, 0), 14, "marbre", 6, .13); Fx.fumee(niveau, global_position + Vector3(0, .6, 0), 8, 1.4, Color(.75, .85, .92), 1.2, 2.4, .5, .5, .1, .5); G.son("glace_casse" if G.a_son("glace_casse") else "verre_casse", global_position, -4)
class Pique extends Node3D:
	func _enter_tree() -> void: add_to_group("arretable")
	var v := Vector3.ZERO; var niveau: Node; var deg := 9.0; var t := 0.0
	func _ready() -> void: physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.0; c.bottom_radius = .13; c.height = 1.1; c.radial_segments = 6; m.mesh = c; var s := StandardMaterial3D.new(); s.albedo_color = Color(.66, .82, .92); s.roughness = .1; s.emission_enabled = true; s.emission = Color(.35, .55, .7); s.emission_energy_multiplier = .8; m.material_override = s; m.rotation.x = -PI / 2; add_child(m)
	func _physics_process(dt: float) -> void:
		t += dt; var a := global_position; var b := a + v * dt; look_at(b + v * .01, Vector3.UP if absf(v.normalized().y) < .98 else Vector3.RIGHT); var H := G.heros as Heros; if H and is_instance_valid(H) and (b - (H.global_position + Vector3(0, 1.6, 0))).length() < 1.35 and H.recoit(deg, a, "leger", null) != "esquive": _brise(); return
		if t > 4 or not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1)).is_empty(): _brise(); return
		global_position = b
	func _brise() -> void: Fx.eclats(niveau, global_position, 6, "marbre", 4, .08); G.son("verre_casse", global_position, -8, 1.3); queue_free()
