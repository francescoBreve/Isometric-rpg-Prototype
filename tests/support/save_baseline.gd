extends SceneTree
## Salva le impronte di riferimento delle 3 armi originali (prima del prototipo 03).
## Esecuzione (una volta sola): godot --headless --path . -s tests/support/save_baseline.gd

const LegacyFingerprint := preload("res://tests/support/legacy_fingerprint.gd")
const OUTPUT := "res://tests/data/baseline_v02.json"


func _initialize() -> void:
	var registry := FusionRegistry.new()
	registry.load_directory("res://data/fusions")
	var weapons: Array[WeaponData] = []
	for path: String in ["res://data/weapons/blade_arm.tres", "res://data/weapons/flame_gland.tres", "res://data/weapons/acid_sac.tres"]:
		weapons.append(load(path) as WeaponData)
	var fingerprints := LegacyFingerprint.collect(weapons, registry)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT.get_base_dir()))
	var file := FileAccess.open(OUTPUT, FileAccess.WRITE)
	file.store_string(JSON.stringify(fingerprints, "\t", true))
	file.close()
	print("Salvate %d impronte in %s" % [fingerprints.size(), OUTPUT])
	quit(0)
