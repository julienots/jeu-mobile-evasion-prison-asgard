extends SceneTree
# glissement du pied porteur mesuré dans la texture cuite : sommets les plus bas, déplacement monde entre deux images à la vitesse annoncée
func _init() -> void:
	var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/chars/foule.json"))
	for N in J: for c in ["marche", "court"]:
		var im: Image = load("res://assets/chars/foule_%s_pos.res" % N).get_image(); var q: Array = J[N].clips[c]; var v: float = J[N]["v_" + c]; var n := int(q[1]); var dt: float = q[2] / n; var g := []; var app := 0; var bas0 := 1e9; var bas1 := -1e9
		for k in n:
			var mn := 1e9; var b := 0; for i in im.get_width(): var y := im.get_pixel(i, int(q[0]) + k).g; if y < mn: mn = y; b = i
			bas0 = minf(bas0, mn); bas1 = maxf(bas1, mn)
			var a := im.get_pixel(b, int(q[0]) + k); var d := im.get_pixel(b, int(q[0]) + (k + 1) % n); if d.g < bas0 + .03: g.append(absf((d.b - a.b) - v * dt)); app += 1
		g.sort(); print(N, " ", c, " v=", v, " glissement median cm/image ", snappedf(g[g.size() / 2] * 100, .01) if g.size() else -1, " sur pas ", snappedf(v * dt * 100, .1), " cm ; point le plus bas ", snappedf(bas0, .001), " a ", snappedf(bas1, .001), " n ", app)
	quit()
