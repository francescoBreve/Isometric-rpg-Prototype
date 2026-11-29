extends SceneTree
## Genera docs/fusion_matrix.md: tabella ospite × modulo con le fusioni firmate e
## le regole risolte, più il dettaglio attacco per attacco di ogni coppia.
## Esecuzione: godot --headless --path . -s tools/generate_fusion_matrix.gd
## Da rigenerare dopo ogni modifica ai dati di armi, moduli o fusioni.

const WEAPONS_DIR := "res://data/weapons"
const FUSIONS_DIR := "res://data/fusions"
const OUTPUT := "res://docs/fusion_matrix.md"


func _initialize() -> void:
	var weapons := _load_weapons()
	var registry := FusionRegistry.new()
	registry.load_directory(FUSIONS_DIR)
	var lines: PackedStringArray = []
	lines.append("# Matrice delle fusioni")
	lines.append("")
	lines.append("Generata da `tools/generate_fusion_matrix.gd` il %s. **Non modificarla a mano**: rigenerala dopo ogni modifica ai dati." % Time.get_datetime_string_from_system(false, true))
	lines.append("")
	lines.append("Righe = arma **ospite** (impugnata), colonne = arma inserita come **modulo** (da sola, nello slot 1). Ogni cella elenca la fusione firmata (se c'è) e le regole del modulo che si attivano, con il numero di attacchi dell'ospite su cui agiscono.")
	lines.append("")

	var header := "| Ospite \\ Modulo |"
	var separator := "|---|"
	for module: WeaponData in weapons:
		header += " %s (%s) |" % [module.display_name, module.module_effect.display_name if module.module_effect != null else "?"]
		separator += "---|"
	lines.append(header)
	lines.append(separator)
	for host: WeaponData in weapons:
		var row := "| **%s** |" % host.display_name
		for module: WeaponData in weapons:
			row += " %s |" % (_summary_cell(module, host, registry) if module != host else "—")
		lines.append(row)

	lines.append("")
	lines.append("## Dettaglio per coppia")
	for host: WeaponData in weapons:
		for module: WeaponData in weapons:
			if module == host:
				continue
			lines.append("")
			lines.append("### %s → dentro %s" % [module.display_name, host.display_name])
			lines.append("")
			for line: String in FusionResolver.describe_module_on_host(module, host, registry):
				lines.append("- " + line)

	lines.append("")
	lines.append("## Fusioni firmate")
	lines.append("")
	for override: FusionOverride in registry.overrides:
		var behavior := " · behavior `%s`" % override.behavior.resource_path.get_file() if override.behavior != null else ""
		lines.append("- **%s** (%s): %s → %s. %s%s" % [override.fusion_name, FusionOverride.Mode.keys()[override.mode],
			override.module_weapon.display_name, override.host_weapon.display_name, override.description, behavior])

	lines.append("")
	lines.append("## Validazione")
	lines.append("")
	var problems := FusionValidator.validate(weapons, registry, false)
	if problems.is_empty():
		lines.append("Nessun problema.")
	for problem: String in problems:
		lines.append("- " + problem)
	lines.append("")

	var file := FileAccess.open(OUTPUT, FileAccess.WRITE)
	if file == null:
		push_error("Impossibile scrivere %s" % OUTPUT)
		quit(1)
		return
	file.store_string("\n".join(lines))
	file.close()
	print("Scritto %s (%d armi, %d fusioni firmate, %d problemi)" % [OUTPUT, weapons.size(), registry.overrides.size(), problems.size()])
	quit(0)


func _load_weapons() -> Array[WeaponData]:
	var weapons: Array[WeaponData] = []
	for file: String in ResourceLoader.list_directory(WEAPONS_DIR):
		if file.ends_with(".tres"):
			var weapon := ResourceLoader.load(WEAPONS_DIR.path_join(file)) as WeaponData
			if weapon != null:
				weapons.append(weapon)
	return weapons


## Regole attivate, raggruppate per etichetta, con quanti attacchi coinvolgono.
func _summary_cell(module: WeaponData, host: WeaponData, registry: FusionRegistry) -> String:
	var instance := WeaponInstance.new(host)
	instance.insert(WeaponInstance.new(module), 0)
	var counts := {}
	var order: PackedStringArray = []
	var replaced: PackedStringArray = []
	for entry: WeaponData.AttackEntry in host.get_attack_entries():
		var resolved := FusionResolver.resolve(instance, entry.attack, entry.kind, registry)
		if resolved.replaced:
			replaced.append("%s → %s" % [entry.path, resolved.attack.display_name])
		for line: String in resolved.applied:
			var cut := line.find(" · ")
			var key := line.substr(cut + 3) if cut >= 0 else line
			key = key.substr(0, key.find(":")) if key.find(":") > 0 else key
			if not counts.has(key):
				counts[key] = 0
				order.append(key)
			counts[key] = int(counts[key]) + 1
	var parts: PackedStringArray = []
	for name: String in FusionResolver.get_fusion_names(module, host, registry):
		parts.append("**★ %s**" % name)
	for key: String in order:
		parts.append("%s ×%d" % [key, counts[key]])
	for text: String in replaced:
		parts.append("sostituito: " + text)
	return "<br>".join(parts).replace("|", "/")
