extends RefCounted
## Impronta "congelata" del ResolvedAttack nel formato del prototipo 02.
## Serve al test di neutralità: le 3 armi originali devono risolvere esattamente
## come prima delle armi del prototipo 03. Non va aggiornata quando cambia
## ResolvedAttack.fingerprint(): è volutamente una copia ferma nel tempo.


static func compute(r: ResolvedAttack) -> String:
	var parts: PackedStringArray = [
		"atk=%s" % r.attack.id, "dmg=%s" % _num(r.damage), "type=%d" % r.damage_type,
		"kb=%s" % _num(r.knockback), "hb=%s" % str(r.hitbox_size.snapped(Vector3.ONE * 0.01)),
		"hi=%s" % _num(r.hit_interval), "col=%s" % r.slash_color.to_html()]
	for effect: ResolvedHitEffect in r.on_hit_effects:
		parts.append("eff[%s]" % _effect(effect))
	for spawn: ResolvedSpawn in r.spawns:
		parts.append("sp{%s}" % _spawn(spawn))
	for fusion: String in r.fusion_names:
		parts.append("fusion=%s" % fusion)
	return " ".join(parts)


static func _spawn(s: ResolvedSpawn) -> String:
	var parts: PackedStringArray = [
		"%s@%d" % [s.get_label(), s.anchor], "n%d" % s.count, "d%s" % _num(s.damage),
		"t%d" % s.damage_type, "r%s" % _num(s.radius), "p%d" % s.pierce,
		"dur%s" % _num(s.duration), "c%s" % s.color.to_html()]
	for effect: ResolvedHitEffect in s.effects:
		parts.append("e[%s]" % _effect(effect))
	for child: ResolvedSpawn in s.end_spawns:
		parts.append("end{%s}" % _spawn(child))
	for child: ResolvedSpawn in s.path_spawns:
		parts.append("path{%s}" % _spawn(child))
	return " ".join(parts)


static func _effect(e: ResolvedHitEffect) -> String:
	var parts: PackedStringArray = []
	if e.bonus_damage > 0.0:
		parts.append("+%s %s" % [_num(e.bonus_damage), ["fisico", "fuoco", "acido"][e.bonus_damage_type] if e.bonus_damage_type < 3 else "altro"])
	if e.status != null:
		parts.append("%s x%d (%s s, int. %s)" % [e.status.display_name, e.stacks, _num(e.duration), _num(e.intensity)])
	return ", ".join(parts)


static func _num(value: float) -> String:
	if is_equal_approx(value, roundf(value)):
		return str(int(roundf(value)))
	return "%.1f" % value


## Tutte le configurazioni da confrontare: ogni arma originale da sola, con ogni
## altro modulo e con i due moduli in entrambi gli ordini. Chiave -> impronta.
static func collect(weapons: Array[WeaponData], registry: FusionRegistry) -> Dictionary:
	var result := {}
	for host: WeaponData in weapons:
		var loadouts: Array = [[]]
		for module: WeaponData in weapons:
			if module != host:
				loadouts.append([module])
		for a: WeaponData in weapons:
			for b: WeaponData in weapons:
				if a != host and b != host and a != b:
					loadouts.append([a, b])
		for loadout: Array in loadouts:
			var instance := WeaponInstance.new(host)
			var names: PackedStringArray = []
			for i in loadout.size():
				instance.insert(WeaponInstance.new(loadout[i] as WeaponData), i)
				names.append(str((loadout[i] as WeaponData).id))
			for entry: WeaponData.AttackEntry in host.get_attack_entries():
				var key := "%s[%s]/%s" % [host.id, "+".join(names), entry.attack.id]
				result[key] = compute(FusionResolver.resolve(instance, entry.attack, entry.kind, registry))
	return result
