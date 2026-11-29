class_name FusionRegistry
extends RefCounted
## Raccolta degli override di coppia ("fusioni firmate"), indicizzati per coppia
## modulo -> ospite. Non è un autoload: lo possiede il PlayerArsenal (che lo crea
## all'avvio) e i test/strumenti ne creano uno proprio; così il resolver resta puro
## e testabile senza scena.

var overrides: Array[FusionOverride] = []
var load_errors: PackedStringArray = []

## "modulo>ospite" -> Array[FusionOverride]
var _by_pair: Dictionary = {}


## Carica tutti i FusionOverride (.tres/.res) di una cartella. Usa
## ResourceLoader.list_directory(), che funziona anche nei build esportati
## (DirAccess su res:// vedrebbe i file .remap).
func load_directory(path: String) -> int:
	var loaded := 0
	for file: String in ResourceLoader.list_directory(path):
		if file.ends_with("/") or not (file.ends_with(".tres") or file.ends_with(".res")):
			continue
		var full_path := path.path_join(file)
		var override := ResourceLoader.load(full_path) as FusionOverride
		if override == null:
			load_errors.append("%s non è un FusionOverride." % full_path)
			continue
		add(override)
		loaded += 1
	return loaded


func add(override: FusionOverride) -> void:
	overrides.append(override)
	if override.module_weapon == null or override.host_weapon == null:
		return
	var key := pair_key(override.module_weapon, override.host_weapon)
	if not _by_pair.has(key):
		var empty: Array[FusionOverride] = []
		_by_pair[key] = empty
	var list: Array[FusionOverride] = _by_pair[key]
	list.append(override)


func get_overrides(module: WeaponData, host: WeaponData) -> Array[FusionOverride]:
	var key := pair_key(module, host)
	if _by_pair.has(key):
		return _by_pair[key]
	return []


static func pair_key(module: WeaponData, host: WeaponData) -> String:
	return "%s>%s" % [module.id, host.id]
