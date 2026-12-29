extends SceneTree
# temps de construction de la ville
func _init() -> void: _go.call_deferred()
func _go() -> void:
	var t := Time.get_ticks_msec(); var L: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/env/ville.json")); print("json ", Time.get_ticks_msec() - t); t = Time.get_ticks_msec()
	var V = load("res://scripts/ville.gd").new(); print("init ", Time.get_ticks_msec() - t); t = Time.get_ticks_msec(); get_root().add_child(V); print("ready ", Time.get_ticks_msec() - t); t = Time.get_ticks_msec(); V.tout(Vector3.ZERO); print("tout ", Time.get_ticks_msec() - t); V.queue_free(); await process_frame; quit()
