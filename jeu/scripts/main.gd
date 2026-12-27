extends Node
# Déroulé : studio, chargement, titre, film, geôle, île
const LORE := ["Il y a un million d'hivers, une étoile s'est éteinte sans bruit.", "Les juges n'ont jamais prononcé son nom depuis.", "Une chaîne d'os d'étoile ne casse pas. Elle cède.", "Quatre soleils brillent sur Asgard. Aucun n'était là avant toi.", "La pierre se souvient de la main qui l'a frappée."]
var ui: Ui; var niv: Node; var _ch: Control; var _pr := 0.0; var _lore := ""; var _pret := false; var bot: Node; var film: Node
const LORE3 := ["Ils se sont serrés contre toi pour ne pas geler. Ils ne savaient pas qui tu étais.", "Une lampe au col veut dire que quelqu'un attend encore.", "À la Ville, on ne dit pas adieu. On dit : garde la chaleur.", "La dernière étoile a un nom. Personne n'ose le prononcer trop fort.", "Il faut cinq foyers pour tenir une nuit. Il en restait zéro."]
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; ui = Ui.new(); add_child(ui); ui.choix.connect(_choix); var a := OS.get_cmdline_user_args(); var et := ""
	for x in a: if x.begins_with("--etape="): et = x.trim_prefix("--etape=")
	for x in a: if x.begins_with("--point="): G.sv.point = int(x.trim_prefix("--point="))
	for x in a: if x.begins_with("--balises="): G.sv.balises = range(int(x.trim_prefix("--balises=")))
	for x in a: if x.begins_with("--pos="): G.sv.pos = Array(x.trim_prefix("--pos=").split_floats(","))
	for x in a: if x.begins_with("--univ="): G.sv.univ = int(x.trim_prefix("--univ=")); G.sv.pouv = ["main", "rayon", "pas", "ombre"].slice(0, G.sv.univ + 1) if G.sv.univ < 4 else ["main", "rayon", "pas", "ombre", "nom"]; G.sv.stade = int(G.sv.univ); G.sv.vus = [1, 2, 3, 4]; G.sv.arrivee = false; G.sv.boss = true; G.sv.force = 1.4
	for x in a: if x.begins_with("--m3="): G.sv.m3 = int(x.trim_prefix("--m3=")); G.sv.chap3 = true; G.sv.foy = range([0, 0, 1, 2, 3, 4, 5, 5][clampi(int(G.sv.m3), 0, 7)]); G.sv.force = 1.5; G.sv.pv_max = 130.0 + 15 * G.sv.foy.size(); G.sv.regard = 10.0 + 12 * int(G.sv.m3); G.sv.fini3 = int(G.sv.m3) >= 7
	for x in a: if x.begins_with("--faits="): G.sv.adieux = range(int(x.trim_prefix("--faits=")))
	for x in a: if x.begins_with("--cine="): G.sv.cine = x.trim_prefix("--cine=")
	for x in a: if x.begins_with("--souv="): G.sv.souvenirs = range(int(x.trim_prefix("--souv="))); G.sv.defis = range(5)
	if "--boss" in a: G.sv.boss = true; G.sv.balises = [0, 1, 2]
	if "--essai" in a or "--bot" in a: bot = load("res://tools/bot.gd").new(); add_child(bot)
	if "--duel" in a: var du: Node = load("res://tools/duel.gd").new(); du.ui = ui; add_child(du)
	if "--bot2" in a: var b2: Node = load("res://tools/bot2.gd").new(); b2.ui = ui; b2.main = self; add_child(b2)
	if "--bot3" in a: var b3: Node = load("res://tools/bot3.gd").new(); b3.ui = ui; b3.main = self; add_child(b3)
	if et != "": await _charge(true); G.sv.etape = et; aller(et); return
	await _studio(); await _charge(false); titre()
func _studio() -> void:
	# carton du studio : texte sobre tant que le logo officiel n'est pas fourni (assets/ui/logo_studio.png est utilisé s'il existe)
	var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); ui.add_child(c); var S := ui.hud.size; ui.noir.color.a = 0; var f := ColorRect.new(); f.color = Color.BLACK; f.set_anchors_preset(Control.PRESET_FULL_RECT); c.add_child(f); var el: Control
	if ResourceLoader.exists("res://assets/ui/logo_studio.png"): var t := TextureRect.new(); t.texture = load("res://assets/ui/logo_studio.png"); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.size = Vector2(620, 140); el = t
	else: var l := ui._lab("Super Essence Studio", 52, ui.F, Color.WHITE); l.size = Vector2(900, 90); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; el = l
	el.position = (S - el.size) / 2; el.pivot_offset = el.size / 2; el.modulate.a = 0; c.add_child(el); var tw := create_tween(); tw.tween_interval(.15); tw.tween_property(el, "modulate:a", 1.0, .35); tw.parallel().tween_property(el, "scale", Vector2.ONE, .5).from(Vector2.ONE * .9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_callback(func() -> void: G.son("cloche_moyenne", null, -8)); tw.tween_interval(1.35); tw.tween_property(el, "modulate:a", 0.0, .35); await tw.finished; ui.noir.color.a = 1; c.queue_free()
var _lot := 0
func _charge(vite: bool, lot := 1) -> void:
	# lot 1 : chapitres I et II ; lot 3 : la ville. Un seul lot en mémoire à la fois
	_garde.clear(); _lot = lot; _pr = 0.0
	_ch = Control.new(); _ch.set_anchors_preset(Control.PRESET_FULL_RECT); ui.add_child(_ch); _lore = LORE.pick_random(); _ch.draw.connect(_dessine_ch); var L := ["res://assets/chars/anims.res", "res://assets/tex/ciel_d.jpg"]
	for n in (["heros", "vrai", "garde", "sonneur", "juge2", "juge3", "juge4", "aube"] if lot == 1 else ["heros", "vrai", "garde", "aube", "halvar", "givre", "colosse_g", "maud", "orm", "hab_1", "hab_3", "hab_4"]): L.append("res://assets/chars/%s.glb" % n); for k in ["d", "n", "orm"]: L.append("res://assets/chars/%s_%s.png" % [n, k])
	for f in ResourceLoader.list_directory("res://assets/env"): if f.ends_with(".glb") and f.begins_with("v_") == (lot == 3): L.append("res://assets/env/" + f)
	for f in ResourceLoader.list_directory("res://assets/tex"): if f.get_extension() in ["jpg", "png"] and (f.begins_with("ville_") == (lot == 3)): L.append("res://assets/tex/" + f)
	if lot == 3: L.append_array(["res://assets/env/couronne_nuit.glb", "res://assets/chars/marteau.glb"]); for f in ResourceLoader.list_directory("res://assets/chars"): if f.begins_with("foule_") and f.get_extension() in ["res", "png"]: L.append("res://assets/chars/" + f)
	var LL := LORE3 if lot == 3 else LORE; _lore = LL.pick_random()
	var i := 0; var tl := 0.0
	for r in L:
		_garde.append(load(r)); i += 1; _pr = i / float(L.size()); _ch.queue_redraw()
		if not vite: await get_tree().process_frame
		if i % 24 == 0: _lore = LL[(LL.find(_lore) + 1) % LL.size()]
	_pret = true; _ch.queue_redraw(); if not vite: await get_tree().process_frame
	_ch.queue_free(); _ch = null
var _garde := []
func _dessine_ch() -> void:
	if _ch == null: return
	var S := ui.hud.size; _ch.draw_rect(Rect2(Vector2.ZERO, S), Color("0b0908")); var p := Vector2(S.x / 2, S.y * .43); var r := S.y * .15; var a0 := -PI / 2 + .42; var L := TAU - .84; _ch.draw_arc(p, r, a0, a0 + L, 80, Color(Ui.IVO, .16), 10, true); if _pr > .01: _ch.draw_arc(p, r, a0, a0 + L * _pr, 80, Ui.IVO, 10, true)
	_ch.draw_string(ui.F, Vector2(0, S.y * .76), _lore, HORIZONTAL_ALIGNMENT_CENTER, S.x, 28, Color(Ui.IVO, .85)); _ch.draw_string(ui.F, Vector2(0, p.y + 10), "%d %%" % int(_pr * 100), HORIZONTAL_ALIGNMENT_CENTER, S.x, 30, Ui.IVO)
func _vide() -> void:
	G.ralenti = 1.0; get_tree().paused = false; ui.lache_tout(); ui.boss = null; ui.ctx = ""; ui.reperes = []; ui.objectif = ""; ui.titre_lieu = ""; ui.st_t = 0; ui.montre = false; ui.mode = "jeu"; ui.boutons_vus = ["frappe", "esquive", "parade", "saut"]; ui.jauge = {}
	for s in [ui.ctx_appui, ui.ctx_relache, ui.passe]: for c in s.get_connections(): s.disconnect(c.callable)
	if niv: if "vivant" in niv: niv.vivant = false
	if niv: niv.queue_free(); niv = null; G.heros = null; G.niveau = null; await get_tree().process_frame
var _trajet := 0  # un retour au titre pendant un chargement annule la suite de ce chargement
func titre() -> void:
	_trajet += 1; await ui.fondu(1, .01); await _vide(); G.sv.etape_titre = true; var et: String = G.sv.etape; G.sv.etape = "cellule"; niv = NivGeole.new(); niv.name = "Titre"; add_child(niv); G.sv.etape = et; await get_tree().process_frame; await get_tree().process_frame
	niv.plan(Vector3(-1.2, .9, -6.6), Vector3(2.5, 2.45, 0), 48, .6, true); niv.heros.h.set_p("lueur", .5); G.musique("mus_titre", 2); ui.bandes = 0; ui.titre(et not in ["film"]); ui.fondu(0, 1.6)
func _choix(c: String) -> void:
	match c:
		"titre": titre()
		"nouvelle": G.nouvelle(); aller("film")
		"continuer", "relever", "suite":
			if int(G.sv.fin) >= 0 and not G.sv.chap3: chapitre3()
			else: aller(G.sv.etape)
		"chap3":
			G.echange()
			if G.sv.etape == "ville": aller("ville")
			else: chapitre3()
		"chap12": G.echange(); aller(G.sv.etape)
func aller(et: String) -> void:
	_trajet += 1; var tr := _trajet; await ui.fondu(1, .5 if niv else .01)
	if tr != _trajet: return
	await _vide()
	if et == "cine" and G.sv.cine == "": et = "univers"
	if _lot == 3 and et != "ville": await _charge(false)
	if tr != _trajet: return
	match et:
		"film": film = Film.new(); niv = film; add_child(film); film.fini.connect(func() -> void: _geole(true))
		"cellule": _geole(false)
		"prison":
			niv = NivGeole.new(); add_child(niv); await _prechauffe()
			if tr != _trajet: return
			ui.fondu(0, 1.2)
		"ile", "nuit":
			niv = load("res://scripts/niv_ile.gd").new(); add_child(niv); await _prechauffe()
			if tr != _trajet: return
			ui.fondu(0, 1.4)
		"univers":
			niv = NivUnivers.new(clampi(int(G.sv.univ), 1, 4)); add_child(niv); await _prechauffe()
			if tr != _trajet: return
			ui.fondu(0, .8); _entre(niv)
		"ville":
			if _lot != 3: await _charge("--bot3" in OS.get_cmdline_user_args(), 3)
			if tr != _trajet: return
			var vi := NivVille.new(); niv = vi; add_child(vi); await _prechauffe()
			if tr != _trajet: return
			await vi.pret_()
			if tr != _trajet: return
			ui.fondu(0, 1.0); vi.commence()
		"cine": niv = Cine.new(G.sv.cine); add_child(niv); niv.fini.connect(_apres_cine)
func _entre(n: NivUnivers) -> void:
	var p: String = G.sv.get("don", ""); var neuf: bool = G.sv.arrivee or not n.u in NivUnivers.liste(G.sv.vus); G.sv.arrivee = false; G.sv.etape = "univers"; G.sauve()
	if neuf: n.arrivee(); return
	if p != "": G.sv.don = ""; await n.donne(p); if is_instance_valid(n) and n.vivant: n._objectif()
	if is_instance_valid(n) and n.vivant: n.depart_normal()
func _apres_cine(f: String) -> void:
	# chaque film rend la main là où l'histoire l'a laissée
	G.sv.cine = ""; match f:
		"f1": G.sv.cine = "f2"; G.sauve(); aller("cine")
		"f2": G.sv.univ = 1; G.sv.arrivee = true; G.sv.etape = "univers"; G.sauve(); aller("univers")
		"f3": G.sv.don = "rayon"; G.sauve(); aller("univers")
		"f4": G.sv.don = "pas"; G.sauve(); aller("univers")
		"f5": G.sv.don = "ombre"; G.sauve(); aller("univers")
		"f6": G.sv.don = "nom"; G.sauve(); aller("univers")
		_: chapitre3()
func chapitre3() -> void:
	# après les deux fins : le rocher, et la ville qui se chauffe contre lui
	G.reprend_ville(); G.sv.etape = "ville"; G.sv.pos = []; G.sv.chap3 = true; if int(G.sv.m3) == 0: G.sv.force = maxf(1.35, float(G.sv.force)); G.sv.pv_max = maxf(130.0, float(G.sv.pv_max))
	G.sauve(); aller("ville")
func _geole(depuis: bool) -> void:
	ui.noir.color.a = 1; await _vide(); G.sv.etape = "cellule"; niv = NivGeole.new(); add_child(niv); await _prechauffe(); niv.film_fin(depuis)
func _prechauffe() -> void:
	# compile les matières et effets derrière le noir pour éviter les à-coups
	for k in 3: await get_tree().process_frame
	if not (niv is Niveau) or niv.heros == null: await get_tree().process_frame; return
	var p: Vector3 = niv.cam.c3.global_position - niv.cam.c3.global_basis.z * 6
	Fx.impact(niv, p, Vector3.UP); Fx.onde(niv, p); Fx.fumee(niv, p, 4); Fx.eclats(niv, p, 3); Fx.gerbe(niv, p, .5); Fx.poudre(niv, p, Vector3.UP, .5); Fx.braises(niv, p, .5, 8, .8); Fx.etincelles(niv, p, 6)
	var fx := [FxU.plein("encre", 122), FxU.plein("arret", 118)]; for m in fx: (m.material_override as ShaderMaterial).set_shader_parameter("bruit", Fx.bruit()); niv.add_child(m)
	FxU.arc(niv, p, p + Vector3(1, .5, 0), .1, .3); FxU.fissure(niv, niv.heros.global_position, -niv.cam.c3.global_basis.z, 9, 2, .1, .5); CosFx.disque(niv, p, Vector3.UP, 1, .2, Color.WHITE, .5); CosFx.choc(niv, p, 1, .2, Color.WHITE, 0, .5); var cm := FxU.Comete.new(); cm.a = p + Vector3(2, 3, 0); cm.b = p; cm.d = .3; niv.add_child(cm)
	var vu := niv.get_node_or_null("vitesse") as Rendu.Vue; if vu: vu.essai = .5
	var o: Node3D = niv.lueur(p); var n := niv
	for k in 5: await get_tree().process_frame
	for m in fx: if is_instance_valid(m): m.queue_free()
	if is_instance_valid(vu): vu.essai = 0.0; vu._f = 0.0
	if is_instance_valid(n) and is_instance_valid(o): o.queue_free()
