extends SceneTree
## Carica e compila tutti gli script del progetto in un solo processo, come fa il
## gioco. Con i warning GDScript promossi a errori nelle impostazioni del progetto,
## ogni warning compare come "Parse Error". Esce con codice 1 se uno script non si carica.
## Esecuzione: godot --headless --path . -s tools/check_scripts.gd
##
## Perché non `--check-only` file per file: caricando uno script isolato, i
## riferimenti incrociati tra classi (es. AttackData <-> AttackSpawn) vengono
## risolti in un ordine diverso da quello reale e Godot 4.5 può segnalare
## risorse trattenute all'uscita, o andare in crash, anche se gli script sono corretti.

const ROOTS := ["res://scripts", "res://tests", "res://tools"]


func _initialize() -> void:
	var paths: PackedStringArray = []
	for root_dir: String in ROOTS:
		_collect(root_dir, paths)
	var failed := 0
	for path: String in paths:
		var script := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REUSE) as GDScript
		if script == null or not script.can_instantiate():
			failed += 1
			printerr("Script non valido: " + path)
	print("Controllati %d script, %d non validi." % [paths.size(), failed])
	quit(1 if failed > 0 else 0)


func _collect(dir_path: String, paths: PackedStringArray) -> void:
	for entry: String in ResourceLoader.list_directory(dir_path):
		var full := dir_path.path_join(entry)
		if entry.ends_with("/"):
			_collect(full.trim_suffix("/"), paths)
		elif entry.ends_with(".gd"):
			paths.append(full)
