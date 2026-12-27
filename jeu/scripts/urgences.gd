class_name Urgences extends Node
# La rue appelle : une urgence à la fois, près de toi, et le temps court
const ROUGE := Color("d9683f")
var N: NivVille; var t := 34.0; var cur := {}; var _der := ""; var force := ""
func _physics_process(dt: float) -> void:
	if N == null or N.D_ == null or N.his == null: return
	if not cur.is_empty():
		(Callable(self, "_t_" + cur.ty)).call(dt); return
	if N.his.occupe or N.cote.course_en or N.cote.en_cours >= 0 or N._etat != "libre" or int(G.sv.m3) < 2: return
	t -= dt; if t > 0: return
	t = randf_range(60, 110); var L := ["froid", "attaque", "chute", "braise", "attaque"]; if int(G.sv.m3) >= 3 and int(G.sv.urg) >= int(G.sv.get("maree", 0)) * 6 + 4: L = ["maree"]
	L.erase(_der); var ty: String = force if force != "" else L.pick_random(); _der = ty; lance(ty)
func reperes(R: Array, _hp: Vector3) -> void: if not cur.is_empty(): R.append({"p": cur.p + Vector3(0, 2.6, 0), "n": cur.nom, "c": ROUGE, "min": 3.0})
func _ou(d0: float, d1: float) -> Vector3:
	var h := N.D_.global_position; for e in 30:
		var a := randf() * TAU; var d := randf_range(d0, d1); var p := Vector3(h.x + cos(a) * d, 0, h.z + sin(a) * d); if Vector2(p.x, p.z).length() > 390 or N.v.h(p.x, p.z) < -20: continue
		return N.libre_pres(p, 1.8)
	return Vector3.INF
func lance(ty: String) -> void:
	var p := _ou(45, 95) if ty != "chute" else _toit(); if p == Vector3.INF: t = 8; return
	cur = {"ty": ty, "p": p, "t": 0.0, "g": [], "k": 0.0}; G.son("urgence_corne" if G.a_son("urgence_corne") else "corne_drakkar", p, 6)
	match ty:
		"froid":
			cur.nom = "Pris par le givre"; N.dit("u_froid"); for i in 3: var g := N.foule.acteur([0, 1, 3][i], N.libre_pres(p + Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * 1.5, .4), randf() * TAU, "froid"); if g: N.cote.mm_gel(g); N.foule.joue(g, "froid", .05); cur.g.append(g)
		"attaque":
			cur.nom = "Le Froid est dans la rue"; N.dit("u_attaque"); for i in 4: cur.g.append(N.foule.acteur([0, 1, 2, 0][i], N.libre_pres(p + Vector3(cos(i * 1.6), 0, sin(i * 1.6)) * 2.0, .4), randf() * TAU, "peur"))
			cur.L = N.ombres(p, ["ombre", "ombre", "ronce"] if int(G.sv.m3) < 4 else ["ombre", "ombre", "bloc", "ronce"], 7.0)
		"maree": cur.nom = "La Marée"; cur.v = 0; cur.L = []; cur.pause = 0.0; N.dit("u_mur")
		"chute": cur.nom = "Il glisse !"; N.dit("u_chute"); var g := N.foule.acteur(2, p, randf() * TAU, "peur"); if g: g.fixe_y = true; cur.g.append(g)
		"braise":
			cur.nom = "La braise"; N.dit("u_braise"); cur.o = N.feu(p + Vector3(0, 1.2, 0), .8); var r := Vector2(p.x, p.z).length(); var br := 60.0; for c in N.v.L.rues: if absf(float(c[0]) - r) < absf(br - r): br = float(c[0])
			cur.R = br; cur.th = atan2(p.z, p.x); cur.s = [-1.0, 1.0].pick_random()
	if ty != "attaque" and G.ui.astuce == "" or ty == "froid": G.ui.astuce_({"froid": "Reste contre eux. Ta chaleur suffit.", "chute": "Rattrape-le avant qu'il tombe.", "braise": "Touche la braise.", "attaque": "", "maree": "Trois vagues. Va les briser."}[ty], 3.5)
func _toit() -> Vector3:
	# un vrai toit, assez haut, pas trop loin
	var h := N.D_.global_position; var sp := N.get_world_3d().direct_space_state; for e in 60:
		var a := randf() * TAU; var d := randf_range(35, 85); var p := Vector3(h.x + cos(a) * d, 0, h.z + sin(a) * d); if Vector2(p.x, p.z).length() > 390: continue
		var g := N.v.h(p.x, p.z); if g < -20: continue
		var r := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(p.x, g + 70, p.z), Vector3(p.x, g, p.z), 1)); if r and r.position.y > g + 9 and r.position.y < g + 40 and r.normal.y > .35: return r.position
	return Vector3.INF
func _reussi(txt := "") -> void:
	G.sv.urg = int(G.sv.urg) + maxi(1, cur.g.size()); N.regard(3 if float(G.sv.regard) < 60 else 1); N.braises(2, cur.p + Vector3(0, 1.5, 0)); G.son("foule_joie" if G.a_son("foule_joie") else "souvenir", cur.p, 0); if N._etat == "libre": N.dit(txt if txt != "" else ["u_merci_1", "u_merci_2", "u_merci_3"].pick_random())
	_ferme(); G.sauve()
func _rate(m: String) -> void: G.ui.astuce_(m, 3.0); N.regard(-3); _ferme()
func _ferme() -> void:
	var g: Array = cur.g; for x in g: if not x.is_empty(): N.foule.joue(x, "salue")
	if cur.has("o") and is_instance_valid(cur.o): cur.o.queue_free()
	cur = {}; t = randf_range(60, 110); await N.attend(7.0); if N.vivant: for x in g: N.foule.renvoie(x)
func _t_froid(dt: float) -> void:
	cur.t += dt; var d: float = N.D_.global_position.distance_to(cur.p); if d < 4.2 and N._etat == "libre":
		cur.k += dt / 4.0; N.D_.h.set_lueur(1.0 + 2.0 * sin(clampf(cur.k, 0, 1) * PI)); var c := Color(.55, .72, .86).lerp(Color(1, .95, .88), cur.k); for g in cur.g: N.foule.teinte(g, c)
		if Engine.get_physics_frames() % 14 == 0: Fx.fumee(N, cur.p + Vector3(0, 1, 0), 3, 1.0, Color(.9, .92, .95), 1.2, 1, .8, .6, .1, .3)
		if cur.k >= 1.0: N.D_.h.set_lueur(1.0); _reussi("u_merci_2")
	elif cur.t > 75: _rate("Le givre les a gardés.")
const VAGUES := [["ombre", "ombre", "ombre", "ombre"], ["ombre", "ronce", "ombre", "ronce", "ombre"], ["bloc", "ombre", "ronce", "ombre", "bloc"]]
func _t_maree(dt: float) -> void:
	# le Froid revient trois fois au même endroit ; entre deux vagues, il rend du souffle
	cur.t += dt; var d := N.D_.global_position.distance_to(cur.p)
	if cur.v == 0 and d > 26: if cur.t > 120: _rate("La Marée s'est retirée.")
	if cur.is_empty() or cur.v == 0 and d > 26: return
	if NivVille.vifs(cur.L) > 0:
		if cur.t > 260 and d > 80: for g in cur.L: if is_instance_valid(g): N.gardes.erase(g); g.queue_free()
		if cur.t > 260 and d > 80: _rate("La Marée s'est retirée.")
		return
	if cur.v >= 3: cur.g = []; G.sv["maree"] = int(G.sv.get("maree", 0)) + 1; N.braises(6, cur.p + Vector3(0, 1.5, 0)); N.regard(3); G.ui.lieu("La Marée est brisée"); _reussi(); return
	cur.pause -= dt; if cur.pause > 0 or N._etat != "libre": return
	if cur.v > 0 and not cur.get("souf", false): cur.souf = true; cur.pause = 2.2; N.D_.souffle = minf(100, N.D_.souffle + 45); return
	cur.souf = false; cur.v += 1; G.ui.lieu(["", "Première vague", "Deuxième vague", "Dernière vague"][cur.v]); G.son("onde_choc", cur.p, 2, .6); cur.L = N.ombres(cur.p, VAGUES[cur.v - 1], 8.0); cur.pause = 1.0
func _t_attaque(dt: float) -> void:
	cur.t += dt; if NivVille.vifs(cur.L) == 0: _reussi(); return
	if cur.t > 110 and N.D_.global_position.distance_to(cur.p) > 70: for g in cur.L: if is_instance_valid(g): N.gardes.erase(g); g.queue_free()
	if cur.t > 110 and N.D_.global_position.distance_to(cur.p) > 70: _rate("Le Froid est reparti avec eux.")
func _t_chute(dt: float) -> void:
	cur.t += dt; var g: Dictionary = cur.g[0] if not cur.g.is_empty() else {}; if g.is_empty(): cur = {}; return
	var d: float = N.D_.centre().distance_to(cur.p + Vector3(0, .6, 0)); if d < 4.4 and N._etat == "libre":
		var q := N.libre_pres(Vector3(cur.p.x, 0, cur.p.z), .6); CosFx.fumee_noire(N, g.p, 8, 1.4); g.p = q; cur.p = q; N.foule.pose(g); G.son("souvenir", null, -2); _reussi(); return
	if cur.t > 26: # il tombe
		cur.v = float(cur.get("v", 0.0)) + 14 * dt; g.p.y -= cur.v * dt; cur.p = g.p; N.foule.pose(g)
		if g.p.y < N.v.h(g.p.x, g.p.z): N.foule.joue(g, "allonge"); g.p.y = N.v.h(g.p.x, g.p.z) + .1; N.foule.pose(g); G.son("foule_peur", g.p, 2); _rate_dur(g)
func _rate_dur(g: Dictionary) -> void: G.ui.astuce_("Trop tard.", 3.0); N.regard(-4); cur = {}; t = randf_range(60, 110); await N.attend(9.0); if N.vivant: N.foule.renvoie(g)
func _t_braise(dt: float) -> void:
	cur.t += dt; var vit := 13.0 if cur.t < 14 else maxf(6.0, 13.0 - (cur.t - 14) * .5); cur.th += cur.s * vit * dt / cur.R; var a: float = cur.th; var p := Vector3(cos(a) * cur.R, 0, sin(a) * cur.R); p.y = N.v.h(p.x, p.z); if p.y < -16: cur.s = -cur.s; cur.th += cur.s * .06; return
	cur.p = p; var n: Node3D = cur.o; n.global_position = p + Vector3(0, 1.3 + absf(sin(cur.t * 5)) * .9, 0); if N.D_.centre().distance_to(n.global_position) < 3.4: G.son("braise_prise", null, 2); _reussi("u_merci_3")
	elif cur.t > 80: _rate("La braise est morte dans la neige.")
