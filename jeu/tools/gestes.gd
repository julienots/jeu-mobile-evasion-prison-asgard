extends SceneTree
# Construit res://assets/chars/gestes.res : coups et prises dessinés à la main, pose par pose. godot --headless -s tools/gestes.gd
# Repère du corps : +Z devant, +Y haut, gauche = +X. Angles en degrés [penche avant, tourne à gauche, couche à gauche].
# pel : bassin déplacé (m) ; rot : bassin ; dos : buste ; tete ; bg/bd : bras gauche/droit [haut, avant] en directions, x vers l'extérieur ; pg/pd : chevilles (m)
const GARDE := {"pel": [0, -.07, 0], "rot": [0, -12, 0], "dos": [10, -8, 0], "tete": [0, 14], "bg": [[.38, -.78, .50], [-.22, .62, .75]], "bd": [[.42, -.84, .34], [-.25, .66, .70]], "pg": [.17, .09, .16], "pd": [-.19, .10, -.22], "ig": 0.0, "id": 12.0}
const G_ := {
	"Uppercut": [.80, false, [
		[0.0, {}],
		[.15, {"pel": [-.03, -.30, .02], "rot": [6, -34, 0], "dos": [30, -34, -8], "tete": [-22, 50], "bg": [[.40, -.55, .72], [-.35, .45, .82]], "bd": [[.40, -.90, -.18], [.10, -.45, .88]], "pg": [.18, .09, .22], "pd": [-.22, .11, -.24], "id": 22.0}],
		[.255, {"pel": [.03, .02, .16], "rot": [-6, 20, 0], "dos": [-10, 34, 4], "tete": [-16, -34], "bg": [[.62, -.76, -.20], [.10, -.10, .98]], "bd": [[.10, .20, .97], [.02, .97, .22]], "pg": [.17, .09, .26], "pd": [-.15, .19, -.10], "id": 48.0}],
		[.38, {"pel": [.03, .09, .18], "rot": [-10, 30, 0], "dos": [-20, 38, 6], "tete": [-30, -36], "bg": [[.70, -.66, -.30], [.40, -.30, .86]], "bd": [[.16, .90, .40], [-.10, .99, .05]], "pg": [.17, .13, .27], "pd": [-.15, .24, -.02], "ig": 20.0, "id": 56.0}],
		[.80, {}]]],
	"Air_pied": [.52, true, [
		[0.0, {"pel": [0, 0, 0], "pg": [.12, .22, -.12], "pd": [-.14, .30, -.22], "ig": 40.0, "id": 40.0}],
		[.09, {"pel": [0, .04, 0], "rot": [8, -70, 0], "dos": [16, -30, 0], "tete": [0, 60], "bg": [[.75, -.45, .45], [-.30, .30, .90]], "bd": [[.80, -.50, -.30], [.20, .10, .97]], "pg": [.12, .24, -.16], "pd": [-.24, .56, -.10], "ig": 40.0, "id": 50.0}],
		[.185, {"pel": [0, .08, 0], "rot": [-14, 70, 26], "dos": [4, -26, -14], "tete": [6, -50], "bg": [[.80, -.40, -.42], [.60, -.60, .50]], "bd": [[.95, -.05, -.30], [.80, .20, -.55]], "pg": [.16, .20, -.18], "pd": [-.86, .98, .22], "ig": 46.0, "id": 62.0}],
		[.27, {"pel": [0, .07, 0], "rot": [-8, 175, 16], "dos": [6, 20, -6], "tete": [4, 20], "bg": [[.70, -.60, -.38], [.30, -.10, .94]], "bd": [[.80, -.30, .50], [.10, .20, .97]], "pg": [.14, .22, -.20], "pd": [-.60, .74, .10], "ig": 46.0, "id": 56.0}],
		[.52, {"rot": [0, 348, 0], "pel": [0, 0, 0], "pg": [.12, .20, -.10], "pd": [-.14, .28, -.22], "ig": 40.0, "id": 40.0}]]],
	"Air_poing": [.50, true, [
		[0.0, {"pel": [0, 0, 0], "pg": [.12, .22, -.12], "pd": [-.14, .30, -.22], "ig": 40.0, "id": 40.0}],
		[.10, {"pel": [0, .02, -.04], "rot": [-6, -36, 0], "dos": [-6, -40, 0], "tete": [4, 64], "bg": [[.45, -.20, .87], [-.10, .30, .95]], "bd": [[.72, -.30, -.62], [-.05, .35, .93]], "pg": [.14, .46, .14], "pd": [-.14, .24, -.30], "ig": 20.0, "id": 50.0}],
		[.175, {"pel": [0, .02, .10], "rot": [16, 26, 0], "dos": [14, 36, 0], "tete": [-14, -48], "bg": [[.72, -.55, -.42], [.05, -.05, .99]], "bd": [[-.06, .02, 1.0], [-.05, -.02, 1.0]], "pg": [.14, .22, -.30], "pd": [-.15, .52, .10], "ig": 56.0, "id": 30.0}],
		[.28, {"pel": [0, .02, .10], "rot": [16, 30, 0], "dos": [14, 40, 0], "tete": [-14, -52], "bg": [[.72, -.55, -.42], [.05, -.05, .99]], "bd": [[-.10, -.02, 1.0], [-.10, -.06, 1.0]], "pg": [.14, .22, -.32], "pd": [-.15, .52, .08], "ig": 56.0, "id": 30.0}],
		[.50, {"pel": [0, 0, 0], "pg": [.12, .22, -.12], "pd": [-.14, .30, -.22], "ig": 40.0, "id": 40.0}]]],
	"Air_marteau": [.72, true, [
		[0.0, {"pel": [0, 0, 0], "pg": [.12, .22, -.12], "pd": [-.14, .30, -.22], "ig": 40.0, "id": 40.0}],
		[.17, {"pel": [0, .08, -.04], "rot": [-26, 0, 0], "dos": [-38, 0, 0], "tete": [30, 0], "bg": [[.26, .90, -.34], [-.40, .50, -.76]], "bd": [[.26, .90, -.34], [-.40, .50, -.76]], "pg": [.15, .30, -.42], "pd": [-.15, .26, -.48], "ig": 62.0, "id": 62.0}],
		[.255, {"pel": [0, .06, .06], "rot": [20, 0, 0], "dos": [30, 0, 0], "tete": [-24, 0], "bg": [[-.02, .16, .98], [-.20, -.30, .93]], "bd": [[-.02, .16, .98], [-.20, -.30, .93]], "pg": [.14, .44, -.18], "pd": [-.14, .38, -.26], "ig": 40.0, "id": 40.0}],
		[.34, {"pel": [0, .06, .06], "rot": [42, 0, 0], "dos": [48, 0, 0], "tete": [-46, 0], "bg": [[.02, -.90, .42], [-.14, -.98, .10]], "bd": [[.02, -.90, .42], [-.14, -.98, .10]], "pg": [.14, .50, -.10], "pd": [-.14, .46, -.18], "ig": 30.0, "id": 30.0}],
		[.72, {"pel": [0, 0, 0], "pg": [.12, .22, -.12], "pd": [-.14, .30, -.22], "ig": 40.0, "id": 40.0}]]],
	"Ach_traverse": [1.55, false, [
		[0.0, {}],
		[.26, {"pel": [-.04, -.20, -.12], "rot": [0, -44, 0], "dos": [8, -40, 0], "tete": [0, 76], "bg": [[.20, -.06, .98], [-.05, .12, .99]], "bd": [[.66, -.20, -.72], [.02, .20, .97]], "pg": [.18, .09, .26], "pd": [-.24, .10, -.34], "id": 14.0}],
		[.355, {"pel": [.02, -.20, .24], "rot": [10, 34, 0], "dos": [12, 38, 0], "tete": [-10, -58], "bg": [[.70, -.60, -.38], [.10, -.20, .97]], "bd": [[-.10, .06, .99], [-.06, .10, .99]], "pg": [.18, .09, .44], "pd": [-.18, .16, -.34], "id": 44.0}],
		[.95, {"pel": [.02, -.14, .25], "rot": [6, 36, 0], "dos": [4, 40, 0], "tete": [-2, -62], "bg": [[.66, -.68, -.32], [.10, -.30, .95]], "bd": [[-.10, .16, .98], [-.06, .22, .97]], "pg": [.18, .09, .44], "pd": [-.18, .15, -.32], "id": 40.0}],
		[1.12, {"pel": [0, -.10, .06], "rot": [0, -24, 0], "dos": [4, -30, 0], "tete": [6, 44], "bg": [[.50, -.76, .40], [-.10, .20, .97]], "bd": [[.80, -.45, -.40], [.70, -.30, .64]], "pg": [.17, .09, .32], "pd": [-.20, .10, -.24]}],
		[1.55, {"pel": [0, -.04, 0], "dos": [4, -4, 0], "bg": [[.30, -.94, .10], [.10, -.92, .38]], "bd": [[.30, -.94, .10], [.10, -.92, .38]]}]]],
	"Ach_ecrase": [1.35, false, [
		[0.0, {}],
		[.34, {"pel": [.06, .02, .02], "rot": [-6, 0, 6], "dos": [-6, 0, -6], "tete": [26, 0], "bg": [[.76, -.60, -.10], [.50, -.30, .80]], "bd": [[.80, -.52, -.20], [.55, -.20, .80]], "pg": [.10, .09, 0], "pd": [-.15, .78, .34], "id": -8.0}],
		[.44, {"pel": [.02, -.16, .10], "rot": [12, 0, 0], "dos": [26, 0, 0], "tete": [20, 0], "bg": [[.66, -.66, -.36], [.40, -.60, .68]], "bd": [[.70, -.60, -.38], [.44, -.56, .70]], "pg": [.12, .11, -.10], "pd": [-.10, .10, .42], "ig": 10.0}],
		[.95, {"pel": [.02, -.12, .12], "rot": [10, 0, 0], "dos": [30, 0, 0], "tete": [26, 0], "bg": [[.50, -.86, .02], [.20, -.80, .56]], "bd": [[.40, -.60, .69], [-.30, -.60, .74]], "pg": [.12, .10, -.10], "pd": [-.10, .10, .42], "ig": 8.0}],
		[1.35, {"pel": [0, -.04, 0], "dos": [4, 0, 0], "bg": [[.30, -.94, .10], [.10, -.92, .38]], "bd": [[.30, -.94, .10], [.10, -.92, .38]]}]]],
	"Ach_souleve": [2.05, false, [
		[0.0, {}],
		[.20, {"pel": [0, -.12, .12], "rot": [8, 20, 0], "dos": [10, 24, 0], "tete": [-4, -34], "bg": [[.60, -.76, -.20], [.10, -.30, .95]], "bd": [[-.02, -.05, .99], [-.04, .08, .99]], "pg": [.18, .09, .30], "pd": [-.18, .11, -.22], "id": 20.0}],
		[.62, {"pel": [0, -.02, .02], "rot": [-4, 14, 0], "dos": [-8, 20, 0], "tete": [-22, -28], "bg": [[.42, -.88, -.10], [.18, -.80, .56]], "bd": [[.06, .66, .75], [-.02, .74, .67]], "pg": [.17, .09, .20], "pd": [-.19, .10, -.18]}],
		[1.05, {"pel": [0, 0, .01], "rot": [-4, 14, 0], "dos": [-10, 20, 0], "tete": [-24, -28], "bg": [[.40, -.90, -.10], [.16, -.84, .50]], "bd": [[.06, .72, .69], [-.02, .80, .60]], "pg": [.17, .09, .20], "pd": [-.19, .10, -.18]}],
		[1.18, {"pel": [0, .04, -.04], "rot": [-12, -6, 0], "dos": [-22, -10, 0], "tete": [-10, 14], "bg": [[.60, -.70, .30], [.30, -.20, .92]], "bd": [[.20, .97, .10], [.04, .96, -.20]], "pg": [.17, .09, .20], "pd": [-.19, .12, -.18], "id": 20.0}],
		[1.30, {"pel": [.02, -.38, .20], "rot": [26, 24, 0], "dos": [46, 26, 0], "tete": [-30, -36], "bg": [[.80, -.30, -.50], [.60, .10, .78]], "bd": [[.04, -.72, .69], [-.02, -.80, .60]], "pg": [.20, .09, .40], "pd": [-.18, .14, -.26], "id": 46.0}],
		[1.62, {"pel": [.02, -.36, .20], "rot": [24, 22, 0], "dos": [42, 24, 0], "tete": [-26, -34], "bg": [[.70, -.60, -.38], [.40, -.40, .82]], "bd": [[.04, -.76, .65], [-.02, -.84, .54]], "pg": [.20, .09, .40], "pd": [-.18, .14, -.26], "id": 44.0}],
		[2.05, {"pel": [0, -.04, 0], "dos": [4, -4, 0], "bg": [[.30, -.94, .10], [.10, -.92, .38]], "bd": [[.30, -.94, .10], [.10, -.92, .38]]}]]],
	"Million": [2.60, false, [
		[0.0, {}],
		[.55, {"pel": [-.05, -.20, -.10], "rot": [0, -46, 0], "dos": [6, -40, 0], "tete": [0, 78], "bg": [[.16, -.04, .98], [-.02, .10, .99]], "bd": [[.70, -.34, -.62], [-.02, .30, .95]], "pg": [.20, .09, .32], "pd": [-.27, .10, -.40], "id": 10.0}],
		[1.25, {"pel": [-.08, -.30, -.18], "rot": [2, -56, 0], "dos": [12, -48, 0], "tete": [2, 88], "bg": [[.18, .02, .98], [.02, .16, .98]], "bd": [[.74, -.20, -.64], [.10, .34, .93]], "pg": [.20, .09, .34], "pd": [-.29, .10, -.44], "id": 12.0}],
		[1.335, {"pel": [.04, -.28, .34], "rot": [14, 40, 0], "dos": [14, 44, 0], "tete": [-12, -70], "bg": [[.74, -.42, -.52], [.20, -.10, .97]], "bd": [[-.12, .02, .99], [-.08, .02, .99]], "pg": [.20, .09, .58], "pd": [-.20, .17, -.42], "id": 50.0}],
		[2.05, {"pel": [.04, -.26, .35], "rot": [12, 42, 0], "dos": [12, 46, 0], "tete": [-10, -72], "bg": [[.72, -.48, -.50], [.22, -.20, .95]], "bd": [[-.12, .0, .99], [-.08, .0, .99]], "pg": [.20, .09, .58], "pd": [-.20, .16, -.42], "id": 48.0}],
		[2.60, {"pel": [0, -.04, 0], "dos": [4, -4, 0], "bg": [[.30, -.94, .10], [.10, -.92, .38]], "bd": [[.30, -.94, .10], [.10, -.92, .38]]}]]],
	"Etoiles": [2.10, false, [
		[0.0, {}],
		[.30, {"pel": [0, -.24, 0], "rot": [6, 0, 0], "dos": [30, 0, 0], "tete": [10, 0], "bg": [[.40, -.90, .16], [.10, -.80, .60]], "bd": [[.40, -.90, .16], [.10, -.80, .60]], "pg": [.22, .09, .06], "pd": [-.22, .09, -.06]}],
		[.80, {"pel": [0, .02, 0], "rot": [-4, 0, 0], "dos": [-16, 0, 0], "tete": [-26, 0], "bg": [[.80, .52, .24], [.50, .84, .18]], "bd": [[.80, .52, .24], [.50, .84, .18]], "pg": [.22, .09, .06], "pd": [-.22, .09, -.06]}],
		[1.25, {"pel": [0, .03, 0], "rot": [-5, 0, 0], "dos": [-18, 0, 0], "tete": [-28, 0], "bg": [[.74, .62, .20], [.42, .90, .12]], "bd": [[.74, .62, .20], [.42, .90, .12]], "pg": [.22, .09, .06], "pd": [-.22, .09, -.06]}],
		[1.42, {"pel": [0, -.34, .06], "rot": [14, 0, 0], "dos": [38, 0, 0], "tete": [-38, 0], "bg": [[.36, -.84, .40], [-.10, -.56, .82]], "bd": [[.36, -.84, .40], [-.10, -.56, .82]], "pg": [.24, .09, .14], "pd": [-.24, .09, -.06]}],
		[2.10, {"pel": [0, -.06, 0], "dos": [8, 0, 0], "bg": [[.34, -.92, .16], [.10, -.86, .50]], "bd": [[.34, -.92, .16], [.10, -.86, .50]]}]]],
	"Arret": [1.55, false, [
		[0.0, {}],
		[.34, {"pel": [0, -.06, -.04], "rot": [0, -24, 0], "dos": [-4, -20, 0], "tete": [0, 40], "bg": [[.30, -.90, .20], [.0, -.60, .80]], "bd": [[.62, -.30, -.40], [.20, .60, .76]], "pg": [.20, .09, .12], "pd": [-.20, .09, -.20]}],
		[.62, {"pel": [0, -.08, .10], "rot": [4, 16, 0], "dos": [4, 20, 0], "tete": [-2, -32], "bg": [[.40, -.88, -.20], [.10, -.70, .70]], "bd": [[.02, .10, .99], [.02, .20, .98]], "pg": [.20, .09, .24], "pd": [-.20, .10, -.20]}],
		[1.10, {"pel": [0, -.07, .10], "rot": [4, 16, 0], "dos": [2, 20, 0], "tete": [-2, -32], "bg": [[.40, -.88, -.20], [.10, -.70, .70]], "bd": [[.04, .12, .99], [.02, .24, .97]], "pg": [.20, .09, .24], "pd": [-.20, .10, -.20]}],
		[1.55, {"pel": [0, -.05, 0], "dos": [4, -4, 0], "bg": [[.30, -.94, .10], [.10, -.92, .38]], "bd": [[.30, -.94, .10], [.10, -.92, .38]]}]]],
	"Montagne": [2.50, false, [
		[0.0, {}],
		[.42, {"pel": [0, -.50, .04], "rot": [20, 10, 0], "dos": [46, 14, 0], "tete": [6, -10], "bg": [[.50, -.70, .50], [.10, -.90, .42]], "bd": [[.24, -.86, .44], [.04, -.96, .28]], "pg": [.22, .09, .30], "pd": [-.18, .18, -.30], "id": 52.0}],
		[1.10, {"pel": [0, -.52, .04], "rot": [20, 10, 0], "dos": [50, 14, 0], "tete": [16, -10], "bg": [[.50, -.70, .50], [.10, -.90, .42]], "bd": [[.24, -.86, .44], [.04, -.96, .28]], "pg": [.22, .09, .30], "pd": [-.18, .18, -.30], "id": 52.0}],
		[1.62, {"pel": [0, 0, 0], "rot": [-5, 0, 0], "dos": [-22, 0, 0], "tete": [-16, 0], "bg": [[.92, -.10, -.36], [.60, .56, .56]], "bd": [[.92, -.10, -.36], [.60, .56, .56]], "pg": [.28, .09, .10], "pd": [-.28, .09, -.10]}],
		[2.10, {"pel": [0, -.02, 0], "rot": [-4, 0, 0], "dos": [-20, 0, 0], "tete": [-14, 0], "bg": [[.92, -.12, -.36], [.62, .54, .56]], "bd": [[.92, -.12, -.36], [.62, .54, .56]], "pg": [.28, .09, .10], "pd": [-.28, .09, -.10]}],
		[2.50, {"pel": [0, -.06, 0], "dos": [6, 0, 0], "bg": [[.42, -.88, .16], [.20, -.86, .46]], "bd": [[.42, -.88, .16], [.20, -.86, .46]]}]]],
	"Projete": [.90, true, [
		[0.0, {"pel": [0, 0, 0], "rot": [-10, 0, 0], "dos": [30, 0, 0], "tete": [-30, 0], "bg": [[.50, .30, .80], [.30, .50, .80]], "bd": [[.50, .30, .80], [.30, .50, .80]], "pg": [.14, .30, .30], "pd": [-.14, .24, .34]}],
		[.16, {"pel": [0, 0, 0], "rot": [-52, 8, 0], "dos": [-24, 6, 0], "tete": [-34, 0], "bg": [[.70, .30, .64], [.50, .60, .62]], "bd": [[.80, .10, .58], [.60, .40, .68]], "pg": [.16, .26, .26], "pd": [-.18, .46, .34]}],
		[.55, {"pel": [0, 0, 0], "rot": [-80, 14, 6], "dos": [-16, 10, 0], "tete": [-20, 14], "bg": [[.86, .20, .46], [.70, .50, .50]], "bd": [[.80, -.10, .58], [.70, .20, .68]], "pg": [.18, .20, .06], "pd": [-.20, .12, .20]}],
		[.90, {"pel": [0, 0, 0], "rot": [-88, 18, 8], "dos": [-10, 10, 0], "tete": [-16, 14], "bg": [[.90, .10, .42], [.80, .40, .44]], "bd": [[.84, -.10, .52], [.80, .10, .60]], "pg": [.18, .16, .04], "pd": [-.20, .12, .14]}]]],
	"Pris": [1.20, true, [
		[0.0, {"pel": [0, 0, 0], "rot": [-6, 0, 0], "dos": [-6, 0, 0], "tete": [-26, 0], "bg": [[.40, .10, .90], [-.50, .74, .44]], "bd": [[.40, .10, .90], [-.50, .74, .44]], "pg": [.12, .14, -.06], "pd": [-.12, .24, -.20], "ig": 40.0, "id": 44.0}],
		[.30, {"pel": [0, 0, 0], "rot": [-4, 6, 4], "dos": [-4, 0, 6], "tete": [-26, 6], "bg": [[.44, .14, .88], [-.46, .78, .42]], "bd": [[.40, .06, .90], [-.50, .72, .46]], "pg": [.12, .30, -.22], "pd": [-.12, .12, .02], "ig": 44.0, "id": 40.0}],
		[.60, {"pel": [0, 0, 0], "rot": [-8, -4, -4], "dos": [-6, 0, -6], "tete": [-28, -6], "bg": [[.40, .08, .90], [-.50, .72, .46]], "bd": [[.44, .14, .88], [-.46, .78, .42]], "pg": [.12, .12, .02], "pd": [-.12, .32, -.24], "ig": 40.0, "id": 46.0}],
		[1.20, {"pel": [0, 0, 0], "rot": [-6, 0, 0], "dos": [-6, 0, 0], "tete": [-26, 0], "bg": [[.40, .10, .90], [-.50, .74, .44]], "bd": [[.40, .10, .90], [-.50, .74, .44]], "pg": [.12, .14, -.06], "pd": [-.12, .24, -.20], "ig": 40.0, "id": 44.0}]]],
	"Transperce": [1.00, false, [
		[0.0, {"pel": [0, -.02, -.10], "rot": [26, 0, 0], "dos": [44, 0, 0], "tete": [30, 0], "bg": [[.36, -.10, .92], [.20, -.20, .95]], "bd": [[.36, -.10, .92], [.20, -.20, .95]], "pg": [.16, .12, .10], "pd": [-.16, .14, .02]}],
		[.12, {"pel": [0, .02, -.18], "rot": [30, 0, 0], "dos": [50, 0, 0], "tete": [10, 0], "bg": [[.40, -.30, .86], [.10, -.40, .90]], "bd": [[.40, -.30, .86], [.10, -.40, .90]], "pg": [.16, .16, .04], "pd": [-.16, .18, -.06], "ig": 30.0, "id": 30.0}],
		[.60, {"pel": [0, .02, -.18], "rot": [24, 0, 4], "dos": [38, 0, 6], "tete": [30, 0], "bg": [[.24, -.94, .22], [.08, -.96, .22]], "bd": [[.24, -.94, .22], [.08, -.96, .22]], "pg": [.14, .16, -.06], "pd": [-.14, .18, -.16], "ig": 36.0, "id": 36.0}],
		[1.0, {"pel": [0, .02, -.18], "rot": [24, 0, 4], "dos": [38, 0, 6], "tete": [34, 0], "bg": [[.22, -.96, .16], [.06, -.98, .16]], "bd": [[.22, -.96, .16], [.06, -.98, .16]], "pg": [.14, .16, -.06], "pd": [-.14, .18, -.16], "ig": 36.0, "id": 36.0}]]]}
var sk: Skeleton3D; var B := {}; var doigts := {}
func _v(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
func plat(d: Dictionary) -> PackedFloat64Array:
	var o := PackedFloat64Array()
	for k in ["pel", "rot", "dos", "tete", "bg", "bd", "pg", "pd", "ig", "id"]:
		var x: Variant = d.get(k, GARDE[k])
		if not (x is Array): o.append(x); continue
		for e in x:
			if e is Array: o.append_array(e)
			else: o.append(e)
	return o
func courbe(K: Array, t: float) -> PackedFloat64Array:
	# interpolation sans dépassement : le bras arrive net, sans flotter autour de la pose
	var i := 0
	while i < K.size() - 2 and t > K[i + 1][0]: i += 1
	var a: PackedFloat64Array = K[i][1]; var b: PackedFloat64Array = K[i + 1][1]; var h: float = K[i + 1][0] - K[i][0]; var u := clampf((t - K[i][0]) / h, 0, 1); var o := PackedFloat64Array()
	for j in a.size():
		var d := (b[j] - a[j]) / h; var m0 := 0.0; var m1 := 0.0
		if i > 0: var p: float = (a[j] - K[i - 1][1][j]) / (K[i][0] - K[i - 1][0]); m0 = 2 * p * d / (p + d) if p * d > 0 else 0.0
		if i < K.size() - 2: var q: float = (K[i + 2][1][j] - b[j]) / (K[i + 2][0] - K[i + 1][0]); m1 = 2 * q * d / (q + d) if q * d > 0 else 0.0
		o.append((2 * u * u * u - 3 * u * u + 1) * a[j] + (u * u * u - 2 * u * u + u) * h * m0 + (-2 * u * u * u + 3 * u * u) * b[j] + (u * u * u - u * u) * h * m1)
	return o
func eul(x: float, y: float, z: float) -> Quaternion: return Quaternion(Vector3.UP, deg_to_rad(y)) * Quaternion(Vector3.RIGHT, deg_to_rad(x)) * Quaternion(Vector3.BACK, deg_to_rad(-z))
func tourne(os: String, q: Quaternion) -> void: var i := sk.find_bone(os); var T := sk.get_bone_global_pose(i); sk.set_bone_global_pose(i, Transform3D(Basis(q) * T.basis, T.origin))
func vise(os: String, d: Vector3, rap: Quaternion) -> void:
	# part du repos tourné avec le corps : pas de vrille qui s'accumule
	var i := sk.find_bone(os); var T := sk.get_bone_global_pose(i); var R := Basis(rap) * sk.get_bone_global_rest(i).basis; d = d.normalized(); var y := R.y.normalized()
	if y.dot(d) < -.995: d = (d + Vector3(.08, .02, .08)).normalized()
	sk.set_bone_global_pose(i, Transform3D((Basis(Quaternion(y, d)) * R).orthonormalized(), T.origin))
func pose(p: PackedFloat64Array, rel: bool) -> void:
	sk.reset_bone_poses(); var pi := sk.find_bone("pelvis"); var q := eul(p[3], p[4], p[5]); var R := sk.get_bone_global_rest(pi); sk.set_bone_global_pose(pi, Transform3D(Basis(q) * R.basis, R.origin + Vector3(p[0], p[1], p[2])))
	var qd := eul(p[6], p[7], p[8]); var tiers := Quaternion.IDENTITY.slerp(qd, 1.0 / 3.0)
	for o in ["spine_01", "spine_02", "spine_03"]: tourne(o, q * tiers * q.inverse())
	var te := q * qd * eul(p[9] * .5, p[10] * .5, 0) * (q * qd).inverse(); tourne("neck_01", te); tourne("Head", te)
	var yaw := Quaternion(Vector3.UP, deg_to_rad(p[4])) if rel else Quaternion.IDENTITY; var full := q * qd
	for c in 2:
		var S: String = ["l", "r"][c]; var g := 1.0 if c == 0 else -1.0; var o := 11 + c * 6; var ua := yaw * Vector3(p[o] * g, p[o + 1], p[o + 2]).normalized(); var la := yaw * Vector3(p[o + 3] * g, p[o + 4], p[o + 5]).normalized()
		var cl := sk.find_bone("clavicle_" + S); var T := sk.get_bone_global_pose(cl); var cy := T.basis.y.normalized(); sk.set_bone_global_pose(cl, Transform3D(Basis(Quaternion.IDENTITY.slerp(Quaternion(cy, ua), .20)) * T.basis, T.origin))
		vise("upperarm_" + S, ua, full); vise("lowerarm_" + S, la, full); vise("hand_" + S, la, full)
		var P := Vector3(p[23 + c * 3], p[24 + c * 3], p[25 + c * 3])
		if rel: P = q * (P - R.origin) + R.origin + Vector3(p[0], p[1], p[2])
		jambe(S, P, q, deg_to_rad(p[29 + c]), yaw if rel else Quaternion(Vector3.UP, deg_to_rad(p[4] * .35)))
	for n in doigts:
		var i := sk.find_bone(n)
		if i >= 0: sk.set_bone_pose_rotation(i, doigts[n])
func jambe(S: String, but: Vector3, q: Quaternion, inc: float, yaw: Quaternion) -> void:
	var A := sk.get_bone_global_pose(sk.find_bone("thigh_" + S)).origin; var l1 := .431; var l2 := .453; var v := but - A; var d := clampf(v.length(), .12, (l1 + l2) * .998); var u := v.normalized(); var pole := q * Vector3(.12 if S == "l" else -.12, 0, 1); pole = (pole - u * pole.dot(u))
	if pole.length() < .05: pole = q * Vector3.UP; pole = pole - u * pole.dot(u)
	pole = pole.normalized(); var x := (l1 * l1 - l2 * l2 + d * d) / (2 * d); var h := sqrt(maxf(0, l1 * l1 - x * x)); var K := A + u * x + pole * h; var F := A + u * d
	vise("thigh_" + S, K - A, q); vise("calf_" + S, F - K, q); var i := sk.find_bone("foot_" + S); var T := sk.get_bone_global_pose(i); var or_ := Basis(yaw * Quaternion(Vector3.UP, .22 if S == "l" else -.22)) * Basis(Vector3.RIGHT, inc) * sk.get_bone_global_rest(i).basis; sk.set_bone_global_pose(i, Transform3D(or_, T.origin))
func _init() -> void:
	var s: Node = load("res://assets/chars/heros.glb").instantiate(); sk = s.find_children("*", "Skeleton3D", true, false)[0]; root.add_child(s); var lib: AnimationLibrary = load("res://assets/chars/anims.res"); var pg: Animation = lib.get_animation("Punch_Cross")
	for t in pg.get_track_count():
		var n := String(pg.track_get_path(t).get_concatenated_subnames())
		if pg.track_get_type(t) == Animation.TYPE_ROTATION_3D and ("index" in n or "middle" in n or "ring" in n or "pinky" in n or "thumb" in n): doigts[n] = pg.rotation_track_interpolate(t, .20)
	var out := AnimationLibrary.new(); var os := []
	for i in sk.get_bone_count():
		if sk.get_bone_name(i) != "root" and not "leaf" in sk.get_bone_name(i): os.append(i)
	for nom in G_:
		var L: float = G_[nom][0]; var K := []
		for k in G_[nom][2]: K.append([k[0], plat(k[1])])
		var a := Animation.new(); a.length = L; a.step = 1.0 / 60
		if nom == "Pris": a.loop_mode = Animation.LOOP_LINEAR
		var tr := {}
		for i in os: var n := a.add_track(Animation.TYPE_ROTATION_3D); a.track_set_path(n, "Armature/Skeleton3D:" + sk.get_bone_name(i)); tr[i] = n
		var pn := a.add_track(Animation.TYPE_POSITION_3D); a.track_set_path(pn, "Armature/Skeleton3D:pelvis"); var pi := sk.find_bone("pelvis"); var nf := int(round(L * 60)); var der := {}
		for f in nf + 1:
			var t := f / 60.0; pose(courbe(K, t), G_[nom][1]); a.position_track_insert_key(pn, minf(t, L), sk.get_bone_pose_position(pi))
			for i in os:
				var q := sk.get_bone_pose_rotation(i).normalized()
				if der.has(i) and q.dot(der[i]) < 0: q = -q
				der[i] = q; a.rotation_track_insert_key(tr[i], minf(t, L), q)
		a.optimize(); out.add_animation(nom, a)
	ResourceSaver.save(out, "res://assets/chars/gestes.res", ResourceSaver.FLAG_COMPRESS); print("gestes ", out.get_animation_list()); quit()
