class_name FusionValidator
extends RefCounted
## Controlli sui dati delle armi e delle fusioni. Eseguito all'avvio in debug
## (PlayerArsenal), nei test e dalla matrice delle fusioni.


## Restituisce i problemi trovati; con emit_warnings li segnala anche con push_warning.
static func validate(weapons: Array[WeaponData], registry: FusionRegistry, emit_warnings: bool = true) -> PackedStringArray:
	var problems: PackedStringArray = []
	var ids := {}
	for weapon: WeaponData in weapons:
		ids[weapon.id] = weapon
		if weapon.module_effect == null:
			problems.append("%s: manca il ModuleEffect." % weapon.id)
		else:
			for form: String in weapon.module_effect.get_missing_forms():
				problems.append("%s: al ModuleEffect manca la regola di forma %s." % [weapon.id, form])
		for entry: WeaponData.AttackEntry in weapon.get_attack_entries():
			for problem: String in check_attack_form(entry.attack):
				problems.append("%s/%s: %s" % [weapon.id, entry.attack.id, problem])

	if registry != null:
		for problem: String in registry.load_errors:
			problems.append(problem)
		for override: FusionOverride in registry.overrides:
			problems.append_array(_check_override(override, ids))

	# Segnaposto senza valore: si risolve ogni modulo su ogni ospite.
	var reported := {}
	for host: WeaponData in weapons:
		for module: WeaponData in weapons:
			if host == module:
				continue
			var instance := WeaponInstance.new(host)
			instance.insert(WeaponInstance.new(module), 0)
			for entry: WeaponData.AttackEntry in host.get_attack_entries():
				var resolved := FusionResolver.resolve(instance, entry.attack, entry.kind, registry)
				for missing: String in resolved.missing_placeholders:
					var text := "Segnaposto senza valore (%s su %s): %s" % [module.id, host.id, missing]
					if not reported.has(text):
						reported[text] = true
						problems.append(text)

	if emit_warnings:
		for problem: String in problems:
			push_warning("[Fusione] " + problem)
	return problems


## Coerenza tra forma dichiarata e ciò che l'attacco fa davvero.
static func check_attack_form(attack: AttackData) -> PackedStringArray:
	var problems: PackedStringArray = []
	var has_projectile := false
	var has_area := false
	var has_interval_area := false
	for spawn: AttackSpawn in attack.spawns:
		if spawn == null:
			problems.append("spawn vuoto.")
			continue
		if spawn.kind == AttackSpawn.Kind.PROJECTILE:
			has_projectile = true
		elif spawn.kind == AttackSpawn.Kind.CHAIN:
			has_projectile = true
		else:
			# Aree, esplosioni ed evocazioni (una "covata" è una zona che genera alleati).
			has_area = true
			if spawn.hit_interval > 0.0 and spawn.kind != AttackSpawn.Kind.MINION:
				has_interval_area = true
	match attack.form:
		AttackData.Form.MELEE:
			if not attack.melee_hitbox_enabled:
				problems.append("forma MELEE ma la hitbox del braccio è disattivata.")
		AttackData.Form.PROJECTILE:
			if not has_projectile:
				problems.append("forma PROJECTILE ma nessuno spawn PROJECTILE.")
		AttackData.Form.AREA:
			if not has_area:
				problems.append("forma AREA ma nessuno spawn HIT_AREA/EXPLOSION/MINION.")
		AttackData.Form.CHANNEL:
			if not ((attack.melee_hitbox_enabled and attack.hit_interval > 0.0) or has_interval_area):
				problems.append("forma CHANNEL ma né hit_interval sulla hitbox né aree a intervalli.")
	return problems


static func _check_override(override: FusionOverride, ids: Dictionary) -> PackedStringArray:
	var problems: PackedStringArray = []
	var name := override.fusion_name
	if override.module_weapon == null or not ids.has(override.module_weapon.id):
		problems.append("Override \"%s\": module_weapon mancante o inesistente." % name)
	if override.host_weapon == null or not ids.has(override.host_weapon.id):
		problems.append("Override \"%s\": host_weapon mancante o inesistente." % name)
		return problems
	var host := override.host_weapon
	for replacement: AttackReplacement in override.replacements:
		if replacement == null or replacement.attack == null:
			problems.append("Override \"%s\": sostituzione senza attacco." % name)
		elif host.find_attack(replacement.original_id) == null:
			problems.append("Override \"%s\": l'attacco %s non esiste in %s." % [name, replacement.original_id, host.id])
	if override.selector != null:
		for attack_id: StringName in override.selector.attack_ids:
			if host.find_attack(attack_id) == null:
				problems.append("Override \"%s\": il selettore cita %s, che non esiste in %s." % [name, attack_id, host.id])
	if override.mode == FusionOverride.Mode.REPLACE and override.selector == null and override.replacements.is_empty():
		problems.append("Override \"%s\": REPLACE senza selettore né sostituzioni non agisce su nulla." % name)
	if override.behavior != null and not _extends_behavior(override.behavior):
		problems.append("Override \"%s\": lo script di comportamento non estende FusionBehavior." % name)
	return problems


static func _extends_behavior(behavior_script: Script) -> bool:
	var current := behavior_script
	while current != null:
		if current.get_global_name() == &"FusionBehavior":
			return true
		current = current.get_base_script()
	return false
