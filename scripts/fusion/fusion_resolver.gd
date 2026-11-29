class_name FusionResolver
extends RefCounted
## Il cuore del sistema di fusione. Logica PURA: niente nodi, niente scena,
## nessuna modifica ai Resource. Dato l'ospite impugnato, un suo attacco e il
## registro degli override, produce un ResolvedAttack.
##
## Ordine di risoluzione (per ogni modulo, nell'ordine degli slot):
##   0. override REPLACE che selezionano l'attacco: l'attacco base diventa il
##      sostituto (se c'è) e per QUEL modulo si saltano i passi 1-3;
##   1. regola globale del modulo (solo se il suo selector, se c'è, corrisponde);
##   2. regola della forma dell'attacco;
##   3. regole per tag che corrispondono;
##   4. override della coppia (regola EXTEND/REPLACE e behavior).
## Infine le modifiche accumulate vengono applicate a hitbox e spawn.
##
## Quando: all'avvio di ogni attacco (vedi PlayerCombat), e di nuovo al rilascio
## di una carica con la copia caricata dell'attacco. Costa pochissimo ed è sempre
## coerente con armi e moduli correnti, senza cache da invalidare.


## Modifiche accumulate da tutte le regole applicate.
class Accumulator:
	var damage_add: float = 0.0
	var damage_multiplier: float = 1.0
	var knockback_multiplier: float = 1.0
	var hitbox_scale: float = 1.0
	var pierce_add: int = 0
	var area_radius_multiplier: float = 1.0
	var area_duration_multiplier: float = 1.0
	var range_multiplier: float = 1.0
	var projectile_speed_multiplier: float = 1.0
	var projectile_radius_multiplier: float = 1.0
	var hit_interval_multiplier: float = 1.0
	var attack_speed_multiplier: float = 1.0
	var sweet_spot_add: float = 0.0
	var sweet_spot_multiplier: float = 1.0
	var displacement: AttackData.Displacement = AttackData.Displacement.NONE
	var displacement_strength: float = 0.0
	var wall_slam_damage: float = 0.0
	var super_armor: bool = false
	var damage_taken_multiplier: float = 1.0
	var area_protection_multiplier: float = 1.0
	var lifesteal: float = 0.0
	var destroys_enemy_projectiles: bool = false
	var override_detonation_type: bool = false
	var detonation_type: DamageType.Type = DamageType.Type.PHYSICAL
	var detonation_status: StatusEffectData
	var extra_spawns: Array[ResolvedSpawn] = []


static func resolve(weapon: WeaponInstance, attack: AttackData, kind: AttackData.Kind, registry: FusionRegistry, charged: AttackData = null) -> ResolvedAttack:
	var modules: Array[WeaponInstance] = []
	if weapon != null:
		modules = weapon.get_modules()
	var host_data: WeaponData = weapon.data if weapon != null else null

	# 0. Sostituzioni (REPLACE). Una copia caricata parte dai valori della carica.
	var effective := charged if charged != null else attack
	var replaced_by: Array[WeaponInstance] = []
	for module: WeaponInstance in modules:
		for override: FusionOverride in _get_overrides(registry, module.data, host_data):
			if override.mode != FusionOverride.Mode.REPLACE or not override.selects(attack, kind):
				continue
			if not replaced_by.has(module):
				replaced_by.append(module)
			var replacement := override.get_replacement(attack.id)
			if replacement != null and effective.id == attack.id:
				effective = replacement

	var host := compute_host_metrics(effective)
	var result := ResolvedAttack.from_attack(effective, attack, kind, host)
	var acc := Accumulator.new()
	var primary_tint := Color(0, 0, 0, 0)

	for slot_index in modules.size():
		var module := modules[slot_index]
		var effect := module.data.module_effect
		var prefix := module.get_display_name()
		var tint := effect.tint if effect != null else Color(0, 0, 0, 0)
		if effect != null and not replaced_by.has(module):
			var global := effect.global_rule
			if global != null and (global.selector == null or global.selector.matches(effective, kind)):
				tint = _apply_rule(result, acc, global, host, "%s · globale" % prefix, tint)
			var form_rule := effect.get_form_rule(effective.form)
			var form_label := "%s · forma %s" % [prefix, AttackData.get_form_name(effective.form)]
			if form_rule != null and form_rule.label != "":
				form_label += " (%s)" % form_rule.label
			tint = _apply_rule(result, acc, form_rule, host, form_label, tint)
			for rule: ModuleRule in effect.tag_rules:
				if rule != null and (rule.selector == null or rule.selector.matches(effective, kind)):
					var rule_label := rule.label if rule.label != "" else rule.selector.describe() if rule.selector != null else "tag"
					tint = _apply_rule(result, acc, rule, host, "%s · %s" % [prefix, rule_label], tint)
			if effect.behavior != null:
				result.add_behavior(effect.behavior, effect.behavior_params, prefix)
		for override: FusionOverride in _get_overrides(registry, module.data, host_data):
			if not override.selects(attack, kind):
				continue
			if not result.fusion_names.has(override.fusion_name):
				result.fusion_names.append(override.fusion_name)
			result.overrides_applied.append("%s (%s, %s)" % [override.fusion_name, FusionOverride.Mode.keys()[override.mode], prefix])
			tint = _apply_rule(result, acc, override.rule, host, "%s · %s" % [prefix, override.fusion_name], tint)
			if override.behavior != null:
				result.add_behavior(override.behavior, override.behavior_params, override.fusion_name)
		# Aspetto: prevale lo slot 1, lo slot 2 dà un dettaglio secondario.
		if slot_index == 0:
			primary_tint = tint
		elif result.secondary_color.a <= 0.0:
			result.secondary_color = Color(tint.r, tint.g, tint.b, maxf(tint.a, 0.6)) if tint.a > 0.0 else Color(0, 0, 0, 0)

	_finalize(result, acc, primary_tint)
	return result


## Applica una regola; restituisce la tinta corrente del modulo (eventualmente cambiata).
static func _apply_rule(result: ResolvedAttack, acc: Accumulator, rule: ModuleRule, host: HostMetrics, label: String, tint: Color) -> Color:
	if rule == null:
		return tint
	var values := {}
	var damage_add := ScaledValue.resolve_or(rule.damage_add, host, 0.0)
	acc.damage_add += damage_add
	acc.damage_multiplier *= rule.damage_multiplier
	acc.knockback_multiplier *= rule.knockback_multiplier
	acc.hitbox_scale *= rule.hitbox_scale
	acc.pierce_add += rule.pierce_add
	acc.area_radius_multiplier *= rule.area_radius_multiplier
	acc.area_duration_multiplier *= rule.area_duration_multiplier
	acc.range_multiplier *= rule.range_multiplier
	acc.projectile_speed_multiplier *= rule.projectile_speed_multiplier
	acc.projectile_radius_multiplier *= rule.projectile_radius_multiplier
	acc.hit_interval_multiplier *= rule.hit_interval_multiplier
	acc.attack_speed_multiplier *= rule.attack_speed_multiplier
	acc.sweet_spot_add += rule.sweet_spot_add
	acc.sweet_spot_multiplier = maxf(acc.sweet_spot_multiplier, rule.sweet_spot_multiplier)
	var pull := ScaledValue.resolve_or(rule.displacement_strength, host, 0.0)
	if rule.displacement != AttackData.Displacement.NONE:
		acc.displacement = rule.displacement
		acc.displacement_strength += pull
	var wall_slam := ScaledValue.resolve_or(rule.wall_slam_damage, host, 0.0)
	acc.wall_slam_damage += wall_slam
	acc.super_armor = acc.super_armor or rule.grants_super_armor
	acc.damage_taken_multiplier *= rule.damage_taken_multiplier_during_attack
	acc.area_protection_multiplier *= rule.source_damage_taken_multiplier_in_areas
	acc.lifesteal += rule.lifesteal
	acc.destroys_enemy_projectiles = acc.destroys_enemy_projectiles or rule.destroys_enemy_projectiles
	if rule.override_detonation_damage_type:
		acc.override_detonation_type = true
		acc.detonation_type = rule.detonation_damage_type
	if rule.detonation_status_per_stack != null:
		acc.detonation_status = rule.detonation_status_per_stack
	values["damage"] = damage_add
	values["hitbox"] = (rule.hitbox_scale - 1.0) * 100.0
	values["pierce"] = rule.pierce_add
	values["area"] = (rule.area_radius_multiplier - 1.0) * 100.0
	values["area_time"] = (rule.area_duration_multiplier - 1.0) * 100.0
	values["knockback"] = (rule.knockback_multiplier - 1.0) * 100.0
	values["range"] = (rule.range_multiplier - 1.0) * 100.0
	values["proj_speed"] = (rule.projectile_speed_multiplier - 1.0) * 100.0
	values["proj_radius"] = (rule.projectile_radius_multiplier - 1.0) * 100.0
	values["hit_rate"] = (1.0 - rule.hit_interval_multiplier) * 100.0
	values["attack_speed"] = (rule.attack_speed_multiplier - 1.0) * 100.0
	values["sweet_spot"] = rule.sweet_spot_add * 100.0
	values["sweet_mult"] = rule.sweet_spot_multiplier
	values["pull"] = pull
	values["wall_slam"] = wall_slam
	values["damage_reduction"] = (1.0 - rule.damage_taken_multiplier_during_attack) * 100.0
	values["area_protection"] = (1.0 - rule.source_damage_taken_multiplier_in_areas) * 100.0
	values["lifesteal"] = rule.lifesteal * 100.0
	for effect: HitEffect in rule.on_hit_effects:
		if effect == null:
			continue
		var resolved_effect := ResolvedHitEffect.from_effect(effect, host)
		result.on_hit_effects.append(resolved_effect)
		if not values.has("stacks"):
			values["bonus"] = resolved_effect.bonus_damage
			values["stacks"] = resolved_effect.stacks
			values["intensity"] = resolved_effect.intensity
			values["effect_duration"] = resolved_effect.duration
			values["chance"] = resolved_effect.chance * 100.0
			values["effect_n"] = resolved_effect.every_n_hits
			values["per_stack"] = resolved_effect.damage_per_consumed_stack
			values["heal"] = resolved_effect.heal_per_consumed_stack
			var named_status: StatusEffectData = resolved_effect.status if resolved_effect.status != null else resolved_effect.consume_status
			if named_status != null:
				values["status"] = named_status.display_name
				values["status_bonus"] = named_status.damage_taken_bonus * 100.0
	for spawn: AttackSpawn in rule.extra_spawns:
		if spawn == null:
			continue
		var resolved_spawn := ResolvedSpawn.from_data(spawn, host)
		resolved_spawn.secondary = true
		resolved_spawn.origin_label = label
		acc.extra_spawns.append(resolved_spawn)
		if not values.has("radius"):
			values["radius"] = resolved_spawn.radius
			values["spawn_damage"] = resolved_spawn.damage
			values["duration"] = resolved_spawn.duration
			values["n"] = resolved_spawn.every_n_hits
			values["count"] = resolved_spawn.count
			values["jumps"] = resolved_spawn.chain_jumps
			values["chain_factor"] = resolved_spawn.chain_damage_factor * 100.0
			values["chain_radius"] = resolved_spawn.chain_radius
	var text := FusionText.fill(rule.description, values)
	for missing: String in FusionText.find_placeholders(text):
		result.missing_placeholders.append("%s: {%s}" % [label, missing])
	result.applied.append("%s: %s" % [label, text if text != "" else "(senza descrizione)"])
	return rule.tint if rule.tint.a > 0.0 else tint


static func _finalize(result: ResolvedAttack, acc: Accumulator, primary_tint: Color) -> void:
	result.damage = (result.damage + acc.damage_add) * acc.damage_multiplier
	result.knockback *= acc.knockback_multiplier
	result.hitbox_size *= acc.hitbox_scale
	result.hitbox_offset.z *= acc.hitbox_scale
	if result.attack.form == AttackData.Form.CHANNEL and not is_equal_approx(acc.range_multiplier, 1.0):
		result.hitbox_size.z *= acc.range_multiplier
		result.hitbox_offset.z *= acc.range_multiplier
	result.hit_interval *= acc.hit_interval_multiplier
	result.attack_speed_multiplier *= acc.attack_speed_multiplier
	if acc.sweet_spot_add > 0.0 or result.sweet_spot_fraction > 0.0:
		result.sweet_spot_fraction = clampf(result.sweet_spot_fraction + acc.sweet_spot_add, 0.0, 0.9)
		result.sweet_spot_multiplier = maxf(result.sweet_spot_multiplier, acc.sweet_spot_multiplier)
	if result.displacement == AttackData.Displacement.NONE and acc.displacement != AttackData.Displacement.NONE:
		result.displacement = acc.displacement
		result.displacement_strength = acc.displacement_strength
	result.wall_slam_damage += acc.wall_slam_damage
	result.super_armor = result.super_armor or acc.super_armor
	result.damage_taken_multiplier *= acc.damage_taken_multiplier
	result.lifesteal += acc.lifesteal
	if acc.override_detonation_type or acc.detonation_status != null:
		for i in result.on_hit_effects.size():
			result.on_hit_effects[i] = _modify_detonation(result.on_hit_effects[i], acc)
	if primary_tint.a > 0.0:
		var c := result.slash_color.lerp(primary_tint, primary_tint.a)
		result.slash_color = Color(c.r, c.g, c.b, result.slash_color.a)

	var base_spawns := result.spawns.duplicate()
	for spawn: ResolvedSpawn in base_spawns:
		_finalize_spawn(spawn, result, acc, primary_tint, true)
	for spawn: ResolvedSpawn in acc.extra_spawns:
		_finalize_spawn(spawn, result, acc, Color(0, 0, 0, 0), false)

	# Gli spawn dei moduli ancorati a proiettili/aree si agganciano ai "portatori"
	# dell'attacco; se l'attacco non ne ha, ripiegano su WEAPON_TIP.
	for spawn: ResolvedSpawn in acc.extra_spawns:
		var carriers: Array[ResolvedSpawn] = []
		match spawn.anchor:
			AttackSpawn.Anchor.PROJECTILE_END, AttackSpawn.Anchor.PROJECTILE_PATH:
				for base: ResolvedSpawn in base_spawns:
					if base.kind == AttackSpawn.Kind.PROJECTILE:
						carriers.append(base)
			AttackSpawn.Anchor.AREA_END:
				for base: ResolvedSpawn in base_spawns:
					if base.is_area():
						carriers.append(base)
			_:
				result.spawns.append(spawn)
				continue
		if carriers.is_empty():
			spawn.anchor = AttackSpawn.Anchor.WEAPON_TIP
			result.spawns.append(spawn)
			continue
		for carrier: ResolvedSpawn in carriers:
			if spawn.anchor == AttackSpawn.Anchor.PROJECTILE_PATH:
				carrier.path_spawns.append(spawn)
			else:
				carrier.end_spawns.append(spawn)


static func _finalize_spawn(spawn: ResolvedSpawn, result: ResolvedAttack, acc: Accumulator, tint: Color, is_base: bool) -> void:
	if spawn.kind == AttackSpawn.Kind.PROJECTILE:
		spawn.pierce += acc.pierce_add
		spawn.max_range *= acc.range_multiplier
		spawn.speed *= acc.projectile_speed_multiplier
		spawn.projectile_radius *= acc.projectile_radius_multiplier
		if is_base:
			spawn.destroys_enemy_projectiles = spawn.destroys_enemy_projectiles or acc.destroys_enemy_projectiles
			if result.sweet_spot_fraction > 0.0 and spawn.sweet_spot_fraction <= 0.0:
				spawn.sweet_spot_fraction = result.sweet_spot_fraction
				spawn.sweet_spot_multiplier = result.sweet_spot_multiplier
	elif spawn.is_area():
		spawn.radius *= acc.area_radius_multiplier
		spawn.duration *= acc.area_duration_multiplier
		spawn.hit_interval *= acc.hit_interval_multiplier
		if is_base:
			spawn.source_damage_taken_multiplier *= acc.area_protection_multiplier
	if is_base:
		spawn.damage = (spawn.damage + acc.damage_add) * acc.damage_multiplier
		spawn.lifesteal += result.lifesteal
		if spawn.displacement == AttackData.Displacement.NONE and acc.displacement != AttackData.Displacement.NONE:
			spawn.displacement = acc.displacement
			spawn.displacement_strength = acc.displacement_strength
		spawn.wall_slam_damage += acc.wall_slam_damage
	else:
		spawn.damage *= acc.damage_multiplier
	spawn.knockback *= acc.knockback_multiplier
	if acc.override_detonation_type or acc.detonation_status != null:
		for i in spawn.effects.size():
			spawn.effects[i] = _modify_detonation(spawn.effects[i], acc)
	if spawn.data.inherit_attack_effects:
		spawn.effects.append_array(result.on_hit_effects)
	if tint.a > 0.0:
		var c := spawn.color.lerp(tint, tint.a)
		spawn.color = Color(c.r, c.g, c.b, spawn.color.a)
	for child: ResolvedSpawn in spawn.end_spawns:
		child.secondary = spawn.secondary or not is_base
		_finalize_spawn(child, result, acc, tint, is_base)


## Le regole "Detonazioni" cambiano tipo di danno e status per carica degli
## effetti che consumano uno status (copiandoli: l'originale resta com'è).
static func _modify_detonation(effect: ResolvedHitEffect, acc: Accumulator) -> ResolvedHitEffect:
	if effect.consume_status == null:
		return effect
	var modified := effect.copy()
	if acc.override_detonation_type:
		modified.consumed_damage_type = acc.detonation_type
	if acc.detonation_status != null:
		modified.status_per_consumed_stack = acc.detonation_status
	return modified


static func _get_overrides(registry: FusionRegistry, module: WeaponData, host: WeaponData) -> Array[FusionOverride]:
	if registry == null or module == null or host == null:
		return []
	return registry.get_overrides(module, host)


## Grandezze dell'attacco ospite su cui scalano gli ScaledValue.
static func compute_host_metrics(attack: AttackData) -> HostMetrics:
	var m := HostMetrics.new()
	m.total_time = attack.get_total_time()
	var first_spawn: AttackSpawn = attack.spawns[0] if not attack.spawns.is_empty() else null
	if attack.melee_hitbox_enabled or first_spawn == null:
		m.damage = attack.damage
		if attack.hitbox_shape == AttackData.HitboxShape.SPHERE:
			m.hitbox_size = attack.hitbox_size.x
		else:
			m.hitbox_size = maxf(attack.hitbox_size.x, attack.hitbox_size.z) * 0.5
		m.hit_count = 1.0
		if attack.hit_interval > 0.0:
			m.hit_count = maxf(1.0, floorf(attack.active_time / attack.hit_interval))
	else:
		m.damage = first_spawn.damage
		m.hitbox_size = first_spawn.radius if first_spawn.kind != AttackSpawn.Kind.PROJECTILE else first_spawn.projectile_radius
		m.hit_count = 0.0
		for spawn: AttackSpawn in attack.spawns:
			if spawn.kind == AttackSpawn.Kind.CHAIN:
				m.hit_count += spawn.count * spawn.chain_jumps
			elif spawn.kind == AttackSpawn.Kind.PROJECTILE or spawn.hit_interval <= 0.0:
				m.hit_count += spawn.count
			else:
				m.hit_count += spawn.count * maxf(1.0, floorf(spawn.duration / spawn.hit_interval))
	return m


# --- Anteprime e descrizioni ------------------------------------------------

## Cosa farà module se inserito (da solo) in host: una riga per attacco dell'ospite.
static func describe_module_on_host(module: WeaponData, host: WeaponData, registry: FusionRegistry) -> PackedStringArray:
	var lines: PackedStringArray = []
	if module == null or host == null or module == host:
		return lines
	var host_instance := WeaponInstance.new(host)
	host_instance.insert(WeaponInstance.new(module), 0)
	for name: String in get_fusion_names(module, host, registry):
		lines.append("Fusione firmata: %s" % name)
	for entry: WeaponData.AttackEntry in host.get_attack_entries():
		var resolved := resolve(host_instance, entry.attack, entry.kind, registry)
		var parts: PackedStringArray = []
		for line: String in resolved.applied:
			# Toglie il prefisso "Modulo · " (c'è un solo modulo).
			var cut := line.find(" · ")
			parts.append(line.substr(cut + 3) if cut >= 0 else line)
		if resolved.replaced:
			parts.insert(0, "sostituito da \"%s\"" % resolved.attack.display_name)
		var header := "%s %s [%s]" % [entry.path, entry.attack.display_name, AttackData.get_form_name(entry.attack.form)]
		lines.append("%s — %s" % [header, "; ".join(parts) if not parts.is_empty() else "nessun effetto"])
	return lines


static func get_fusion_names(module: WeaponData, host: WeaponData, registry: FusionRegistry) -> PackedStringArray:
	var names: PackedStringArray = []
	for override: FusionOverride in _get_overrides(registry, module, host):
		if not names.has(override.fusion_name):
			names.append(override.fusion_name)
	return names
