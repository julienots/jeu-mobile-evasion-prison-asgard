class_name Casse extends StaticBody3D
# Décor destructible
var pv := 20.0; var rayon := .8; var mat := "marbre"; var taille := .5; var vol := Vector3(.6, 1, .6); var etat := "vif"; var niveau: Node; var gain := 0; var son := "impact_pierre"; var au_bris: Callable
static func cree(nom: String, p: Vector3, yaw: float, ech: float, niv: Node, pv_: float, r: float, mat_: String, vol_: Vector3, gain_ := 0) -> Casse:
	var c := Casse.new(); c.pv = pv_; c.rayon = r; c.mat = mat_; c.vol = vol_; c.niveau = niv; c.gain = gain_; niv.add_child(c); c.global_position = p; c.rotation.y = yaw; c.collision_layer = 1; c.collision_mask = 0; c.add_to_group("frappable")
	Mats.pose(nom, c, Vector3.ZERO, 0, ech, false)
	for f in Mats.formes(nom): var s := CollisionShape3D.new(); s.shape = f[0]; s.transform = Transform3D(Basis().scaled(Vector3.ONE * ech), Vector3.ZERO) * f[1]; c.add_child(s)
	return c
func frappe(d: float, de: Vector3, ty: String) -> bool:
	if etat == "mort": return false
	pv -= d; var u := (global_position - de); u.y = 0; u = u.normalized(); var p := global_position + Vector3(0, minf(vol.y, 1.8), 0) - u * rayon * .7; G.son(son, p, 0); Fx.eclats(niveau, p, 8, mat, 5, .14, -u + Vector3.UP); Fx.fumee(niveau, p, 5, 1.0, niveau.c_poussiere, .8, 2, .3, .3, 0, .45)
	if pv <= 0:
		etat = "mort"; var m := global_position + Vector3(0, vol.y * .5, 0); G.son("debris", m, 1); G.son("roche_craque", m, 0); Fx.debris(niveau, m, mat, 9, vol * .5, u * (6 if ty == "leger" else 11), taille); Fx.fumee(niveau, m, 14, 2.0, niveau.c_poussiere, 1.4, 3.6, maxf(vol.x, .6), .3, 0, .55); G.tremble(.3, 30)
		if gain > 0: for i in gain: var o := Garde.Orbe.new(); o.v = 6; niveau.add_child(o); o.global_position = m
		if au_bris.is_valid(): au_bris.call(self)
		queue_free()
	return true
