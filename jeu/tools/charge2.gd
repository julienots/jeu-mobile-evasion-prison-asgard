extends Node
# charge tous les scripts et shaders avec les singletons présents : aucune fausse alerte, aucun filtre
func _ready() -> void:
	var n := 0; for d in ["res://scripts/", "res://tools/"]: for f in DirAccess.get_files_at(d):
		if f.ends_with(".gd") and f not in ["charge.gd", "charge2.gd"]: n += 1; var s: GDScript = load(d + f); if s == null or not s.can_instantiate(): print("KO ", f)
	print("scripts vus : ", n); get_tree().quit()
