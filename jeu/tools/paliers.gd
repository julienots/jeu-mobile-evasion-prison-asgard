extends Node
# essai de l'échelle de fluidité : téléphones imaginaires de vitesses différentes
func _ready() -> void:
	G.test = true; var ok := true
	for cas in [["rapide", 60.0], ["A26 bon", 50.0], ["A26 moyen", 38.0], ["lent", 24.0], ["très lent", 12.0]]:
		G.rg.qualite = 1; G.rg.ips = 60; G.palier = 0; G._paliers(); var t := 0.0; var der := 0.0; var p0 := 0
		while t < 90.0:
			# coût d'une image : la moitié dépend de la finesse, chaque effet coupé en rend un peu
			var f := float(G.PALIERS[G.palier][1]); var n := (G.PALIERS[G.palier][2] as String).split(",", false).size(); var cout: float = (1.0 / float(cas[1])) * (.45 + .55 * f * f) * (1.0 - .05 * n); var d := maxf(cout, 1.0 / G.cadence()); G.juge(d); t += d
			if G.palier != p0: p0 = G.palier; der = t
		var fin: float = maxf((1.0 / float(cas[1])) * (.45 + .55 * pow(float(G.PALIERS[G.palier][1]), 2)) * (1.0 - .05 * (G.PALIERS[G.palier][2] as String).split(",", false).size()), 1.0 / G.cadence())
		print("PALIER %s : arrêt au palier %d en %.1f s, visé %d, obtenu %.0f images/s, coupé : %s" % [cas[0], G.palier, der, G.cadence(), 1.0 / fin, G.PALIERS[G.palier][2]])
	G.palier = 0; G.rg.palier = 0; get_tree().quit()
