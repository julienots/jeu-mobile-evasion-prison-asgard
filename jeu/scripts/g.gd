extends Node
# État global : sauvegarde, réglages, audio, secousses, temps
signal sous_titre(t: String, duree: float)
const VERSION := 1
var sv := {}
const DEF := {"version": VERSION, "etape": "film", "pos": [], "pv_max": 100.0, "force": 1.0, "eclats": 0, "souvenirs": [], "defis": [], "balises": [], "camps": [], "boss": false, "aide": 0, "film_vu": false, "intro_vue": false, "pont": 0, "temps": 0.0, "univ": 0, "vus": [], "mondes": {}, "juges": [], "pouv": [], "stade": 0, "memoires": [], "cine": "", "arrivee": true, "fin": -1, "m3": 0, "foy": [], "regard": 8.0, "braises": 0, "rangs": {}, "lant": [], "beff": [], "adieux": [], "courses": {}, "tenu": "", "fini3": false, "aide_halvar": 0, "aide_colosse": 0, "urg": 0, "chap3": false, "ult": "eruption", "ult_vus": [], "maree": 0}
var rg := {"musique": 0.8, "effets": 1.0, "vibration": true, "sensib": 1.0, "sous_titres": true, "lumiere": 1.0, "qualite": 1, "ips": 60, "gaucher": false, "flou": true, "eclats": true, "palier": 0}
var _cle := ""
var heros: Node3D; var cam: Node; var ui: Node; var niveau: Node
var _sons := {}; var _pool: Array[AudioStreamPlayer] = []; var _pool3: Array[AudioStreamPlayer3D] = []
var _mus: Array[AudioStreamPlayer] = []; var _mi := 0; var mus_nom := ""; var _amb: AudioStreamPlayer; var _voix: AudioStreamPlayer
var secousse := 0.0; var _arret := 0.0; var test := false
var ralenti := 1.0; var reel := .016   # durée réelle de l'image, ralenti et arrêts sur impact déduits
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	test = "--bot" in OS.get_cmdline_user_args() or "--essai" in OS.get_cmdline_user_args()
	for b in ["Musique", "Effets", "Voix"]:
		AudioServer.add_bus(); var i := AudioServer.bus_count - 1; AudioServer.set_bus_name(i, b); AudioServer.set_bus_send(i, "Master")
	var lim := AudioEffectHardLimiter.new(); lim.ceiling_db = -1.0; lim.pre_gain_db = -3.0; AudioServer.add_bus_effect(0, lim)
	for b in ["Musique", "Effets"]: # la voix passe devant : musique et fracas s'effacent sous elle
		var cp := AudioEffectCompressor.new(); cp.sidechain = "Voix"; cp.threshold = -34.0; cp.ratio = 3.0 if b == "Musique" else 2.0; cp.attack_us = 15000.0; cp.release_ms = 450.0; AudioServer.add_bus_effect(AudioServer.get_bus_index(b), cp)
	var pb := AudioEffectLowPassFilter.new(); pb.cutoff_hz = 260.0; AudioServer.add_bus_effect(AudioServer.get_bus_index("Musique"), pb); AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index("Musique"), AudioServer.get_bus_effect_count(AudioServer.get_bus_index("Musique")) - 1, false)
	var rv := AudioEffectReverb.new(); rv.room_size = .75; rv.wet = .16; rv.dry = 1.0; rv.damping = .6; AudioServer.add_bus_effect(AudioServer.get_bus_index("Effets"), rv)
	for i in 14: var p := AudioStreamPlayer.new(); p.bus = "Effets"; add_child(p); _pool.append(p)
	for i in 18: var p3 := AudioStreamPlayer3D.new(); p3.bus = "Effets"; p3.unit_size = 9.0; p3.max_distance = 90.0; add_child(p3); _pool3.append(p3)
	for i in 2: var m := AudioStreamPlayer.new(); m.bus = "Musique"; m.volume_db = -60; add_child(m); _mus.append(m)
	_amb = AudioStreamPlayer.new(); _amb.bus = "Effets"; add_child(_amb)
	_voix = AudioStreamPlayer.new(); _voix.bus = "Voix"; add_child(_voix)
	for f in ResourceLoader.list_directory("res://assets/audio"):
		if not (f.ends_with(".wav") or f.ends_with(".ogg")): continue
		var n := f.get_basename(); var c := n; var u := n.rfind("_")
		if u > 0 and n.substr(u + 1).is_valid_int() and not n.begins_with("voix"): c = n.substr(0, u)
		if not _sons.has(c): _sons[c] = []
		_sons[c].append("res://assets/audio/" + f)
	charge(); _puce(); applique()
func charge() -> void:
	sv = DEF.duplicate(true)
	for f in ["user://partie.json", "user://partie.bak"]:
		if FileAccess.file_exists(f):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(f))
			if d is Dictionary and d.get("version", 0) == VERSION and d.has("etape"):
				for k in d: sv[k] = d[k]
				break
	if FileAccess.file_exists("user://reglages.json"):
		var r: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://reglages.json"))
		if r is Dictionary:
			for k in r:
				if rg.has(k): rg[k] = r[k]
func echange() -> void:
	# deux parties côte à côte : l'une aux chapitres I et II, l'autre dans la ville
	var a := sv.duplicate(true); var o: Variant = a.get("autre"); a.erase("autre"); sv = DEF.duplicate(true)
	if o is Dictionary: sv.merge(o, true)
	else: sv.merge({"etape": "univers", "univ": 4, "vus": [1, 2, 3, 4], "juges": [1, 2, 3], "pouv": ["main", "rayon", "pas", "ombre", "nom"], "stade": 4, "fin": 0, "boss": true, "film_vu": true, "intro_vue": true, "arrivee": false, "pv_max": 130.0, "force": 1.35}, true)
	sv.autre = a; heros = null; sauve()
func reprend_ville() -> void:
	# la vraie fin du chapitre II rejoint une ville déjà commencée à part : rien n'est perdu
	var o: Variant = sv.get("autre"); if not (o is Dictionary) or not o.get("chap3", false): return
	for k in ["m3", "foy", "regard", "braises", "rangs", "lant", "beff", "adieux", "courses", "tenu", "fini3", "urg", "aide_halvar", "aide_colosse"]: if o.has(k): sv[k] = o[k]
	sv.pv_max = maxf(float(sv.pv_max), float(o.pv_max)); sv.force = maxf(float(sv.force), float(o.force)); sv.erase("autre")
func sauve() -> void:
	if heros and is_instance_valid(heros) and heros.is_inside_tree() and niveau and niveau.get("sauve_pos"): sv.pos = [heros.global_position.x, heros.global_position.y, heros.global_position.z]
	var t := JSON.stringify(sv); var f := FileAccess.open("user://partie.tmp", FileAccess.WRITE)
	if f == null: return
	f.store_string(t); f.close(); var d := DirAccess.open("user://")
	if d.file_exists("partie.json"): d.rename("partie.json", "partie.bak")
	d.rename("partie.tmp", "partie.json")
func nouvelle() -> void:
	var iv: bool = sv.intro_vue; var fv: bool = sv.film_vu; sv = DEF.duplicate(true); sv.intro_vue = iv; sv.film_vu = fv; sauve()
func sauve_rg() -> void: _ecris_rg(); applique()
func _ecris_rg() -> void:
	var f := FileAccess.open("user://reglages.json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(rg)); f.close()
# Fluidité : si le téléphone ne suit pas plusieurs secondes de suite, on descend d'un palier. Du moins visible au plus visible.
# chaque palier : [cadence, finesse 3D, effets coupés]. À 40, un écran 120 Hz reste parfaitement régulier : on garde les effets plutôt que de courir après 60.
const PALIERS := [[60, 1.0, ""], [60, .94, "flou"], [60, .87, "flou,contact"], [40, .94, "flou"], [40, .88, "flou,contact"], [40, .82, "flou,contact,miroir_fin"], [30, .90, "flou,contact,miroir_fin"], [30, .82, "flou,contact,miroir_fin"], [30, .76, "flou,contact,miroir_fin,miroir"], [30, .68, "flou,contact,miroir_fin,miroir,rayons"]]
var palier := 0; var puce := 1.0; var _moy := 0.0; var _lent := 0.0
func peut(e: String) -> bool: return not (e in (PALIERS[palier][2] as String).split(","))
func cadence() -> int:
	var c := int(PALIERS[palier][0]); if c == 40: var hz := DisplayServer.screen_get_refresh_rate(); c = 40 if hz > 110 else (45 if hz > 85 else 30)
	return mini(c, int(rg.ips))
func _souple(d: float) -> void:
	if test or get_tree().paused or niveau == null or d > .4 or DisplayServer.get_name() == "headless": _lent = 0.0; return
	juge(d)
func juge(d: float) -> void:
	var but := 1.0 / cadence(); _moy = lerpf(_moy, d, .05); _lent = _lent + d if _moy > 1.18 * but else maxf(0.0, _lent - d * 2.0)
	if _lent < 2.0 or palier >= PALIERS.size() - 1: return
	# très loin du compte : on saute plusieurs paliers d'un coup, sans faire subir la descente
	_lent = 0.0; palier = mini(palier + (3 if _moy > 1.9 * but else 1), PALIERS.size() - 1); _moy = 1.0 / cadence(); rg.palier = palier; _ecris_rg(); _paliers()
func _paliers() -> void:
	var q := int(rg.qualite); get_viewport().scaling_3d_scale = [.62, .8, 1.0][q] * puce * float(PALIERS[palier][1]); Engine.max_fps = cadence()
	if niveau and is_instance_valid(niveau) and niveau is Niveau: Rendu.contact(niveau, q)
func _puce() -> void:
	# réglage de départ d'après la puce graphique ; le joueur garde la main dans les réglages
	var n := RenderingServer.get_video_adapter_name().to_lower(); var neuf := not FileAccess.file_exists("user://reglages.json"); puce = 1.0
	for f in ["mali-g51", "mali-g52", "mali-g57", "mali-g71", "mali-g72", "adreno (tm) 5", "adreno (tm) 610", "adreno (tm) 612", "adreno (tm) 613", "adreno (tm) 616", "adreno (tm) 618", "adreno (tm) 619", "powervr"]: if f in n: puce = .9; if neuf: rg.qualite = 0
	for f in ["mali-g68", "mali-g76", "mali-g610", "mali-g615", "adreno (tm) 642", "adreno (tm) 644", "adreno (tm) 695", "adreno (tm) 710"]: if f in n: puce = .82
func applique() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Musique"), linear_to_db(maxf(.0001, rg.musique)))
	for b in ["Effets", "Voix"]: AudioServer.set_bus_volume_db(AudioServer.get_bus_index(b), linear_to_db(maxf(.0001, rg.effets)))
	var v := get_viewport(); var q := int(rg.qualite); var cl := "%s/%s" % [q, rg.ips]; if cl != _cle: palier = 0 if _cle != "" else clampi(int(rg.get("palier", 0)) - 1, 0, 9); _cle = cl
	_paliers()
	v.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][q]
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 4096][q], true)
	v.positional_shadow_atlas_size = [1024, 2048, 4096][q]; v.positional_shadow_atlas_quad_0 = Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1; v.positional_shadow_atlas_quad_1 = Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4
	v.mesh_lod_threshold = [3.0, 1.6, 1.0][q]
	if niveau and is_instance_valid(niveau) and niveau.has_method("qualite"): niveau.qualite(q)
func a_son(n: String) -> bool: return _sons.has(n)
func son(n: String, pos: Variant = null, db := 0.0, ton := 1.0, var_ton := .06) -> void:
	if not _sons.has(n): return
	var st: AudioStream = load(_sons[n].pick_random()); var pt := ton * randf_range(1.0 - var_ton, 1.0 + var_ton)
	if pos is Vector3:
		var best: AudioStreamPlayer3D = _pool3[0]
		for p in _pool3:
			if not p.playing: best = p; break
		best.stream = st; best.volume_db = db; best.pitch_scale = pt; best.global_position = pos; best.play()
	else:
		var b2: AudioStreamPlayer = _pool[0]
		for p in _pool:
			if not p.playing: b2 = p; break
		b2.stream = st; b2.volume_db = db; b2.pitch_scale = pt; b2.play()
func voix(n: String, texte := "", mini := 1.8) -> float:
	var d := mini
	if _sons.has("voix_" + n): _voix.stream = load(_sons["voix_" + n][0]); _voix.play(); d = maxf(mini, _voix.stream.get_length() + .5)
	if texte != "" and rg.sous_titres: sous_titre.emit(texte, d)
	return d
func musique(n: String, fondu := 2.0, boucle := true) -> void:
	if n == mus_nom: return
	mus_nom = n; var o := _mus[_mi]; _mi = 1 - _mi; var a := _mus[_mi]
	var t := create_tween().set_parallel(); t.tween_property(o, "volume_db", -60.0, fondu)
	t.chain().tween_callback(func() -> void: if o != _mus[_mi]: o.stop())
	if n != "" and _sons.has(n):
		var s: AudioStream = load(_sons[n][0]); if s is AudioStreamOggVorbis: s.loop = boucle
		a.stream = s; a.volume_db = -40.0 if fondu > .1 else 0.0; a.play(); create_tween().tween_property(a, "volume_db", 0.0, maxf(fondu, .05)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
func ambiance(n: String, db := -6.0) -> void:
	if n == "" or not _sons.has(n): _amb.stop(); return
	var s: AudioStream = load(_sons[n][0]); if s is AudioStreamOggVorbis: s.loop = true
	_amb.stream = s; _amb.volume_db = db; _amb.play()
func tremble(f: float, vib := 0) -> void:
	secousse = minf(1.4, maxf(secousse, f))
	if vib > 0 and rg.vibration: Input.vibrate_handheld(vib)
var _ln := 0
func lent(k: float, d: float) -> void:
	# ralenti minuté, en temps réel : seul le dernier demandé rend la main
	ralenti = k; _ln += 1; var n := _ln; get_tree().create_timer(d, true, false, true).timeout.connect(func() -> void: if n == _ln: ralenti = 1.0)
func arret(s: float) -> void: _arret = maxf(_arret, s)
func _process(d: float) -> void:
	reel = d / maxf(Engine.time_scale, .001)
	secousse = maxf(0.0, secousse - reel * 1.9 * (.35 + secousse))
	if _arret > 0.0: _arret -= reel; Engine.time_scale = .04
	else: Engine.time_scale = ralenti
	_souple(reel); if not get_tree().paused: sv.temps = float(sv.temps) + reel
func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_PAUSED or w == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if not sv.is_empty() and not test:
			sauve()
			if ui and is_instance_valid(ui): ui.pause_auto()
	elif w == NOTIFICATION_WM_GO_BACK_REQUEST and ui and is_instance_valid(ui): ui.retour()
