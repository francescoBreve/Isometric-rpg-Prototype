class_name ResolvedHitEffect
extends RefCounted
## HitEffect con i valori già calcolati sull'attacco ospite (oggetto di runtime).

var bonus_damage: float = 0.0
var bonus_damage_type: DamageType.Type = DamageType.Type.PHYSICAL
var status: StatusEffectData
var stacks: int = 1
var intensity: float = 1.0
var duration: float = 0.0
var apply_to_source: bool = false
var chance: float = 1.0
var every_n_hits: int = 0
var bonus_vs_status: StatusEffectData
var bonus_vs_status_multiplier: float = 1.0
var consume_status: StatusEffectData
var consume_from_source: bool = false
var damage_per_consumed_stack: float = 0.0
var consumed_damage_type: DamageType.Type = DamageType.Type.PHYSICAL
var heal_per_consumed_stack: float = 0.0
var status_per_consumed_stack: StatusEffectData
var consume_spawn: AttackSpawn
var consume_spawn_per_stack: bool = false


static func from_effect(effect: HitEffect, host: HostMetrics) -> ResolvedHitEffect:
	var r := ResolvedHitEffect.new()
	r.bonus_damage = ScaledValue.resolve_or(effect.bonus_damage, host, 0.0)
	r.bonus_damage_type = effect.bonus_damage_type
	r.status = effect.status
	r.stacks = effect.stacks
	r.intensity = ScaledValue.resolve_or(effect.intensity, host, 1.0)
	r.duration = ScaledValue.resolve_or(effect.duration, host, effect.status.duration if effect.status != null else 0.0)
	r.apply_to_source = effect.apply_to_source
	r.chance = effect.chance
	r.every_n_hits = effect.every_n_hits
	r.bonus_vs_status = effect.bonus_vs_status
	r.bonus_vs_status_multiplier = effect.bonus_vs_status_multiplier
	r.consume_status = effect.consume_status
	r.consume_from_source = effect.consume_from_source
	r.damage_per_consumed_stack = ScaledValue.resolve_or(effect.damage_per_consumed_stack, host, 0.0)
	r.consumed_damage_type = effect.consumed_damage_type
	r.heal_per_consumed_stack = ScaledValue.resolve_or(effect.heal_source_per_consumed_stack, host, 0.0)
	r.status_per_consumed_stack = effect.status_per_consumed_stack
	r.consume_spawn = effect.consume_spawn as AttackSpawn
	r.consume_spawn_per_stack = effect.consume_spawn_per_stack
	return r


## Copia (le regole dei moduli possono modificarla senza toccare l'originale).
func copy() -> ResolvedHitEffect:
	var r := ResolvedHitEffect.new()
	for property: Dictionary in get_property_list():
		if int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			r.set(property["name"], get(property["name"]))
	return r


func describe() -> String:
	var parts: PackedStringArray = []
	if bonus_damage > 0.0:
		parts.append("+%s %s" % [FusionText.num(bonus_damage), DamageType.get_display_name(bonus_damage_type)])
	if status != null:
		parts.append("%s x%d%s (%s s, int. %s)" % [status.display_name, stacks, " a sé" if apply_to_source else "",
			FusionText.num(duration), FusionText.num(intensity)])
	if every_n_hits > 0:
		parts.append("ogni %d colpi" % every_n_hits)
	if chance < 1.0:
		parts.append("prob. %s%%" % FusionText.num(chance * 100.0))
	if bonus_vs_status != null:
		parts.append("x%s vs %s" % [FusionText.num(bonus_vs_status_multiplier), bonus_vs_status.display_name])
	if consume_status != null:
		parts.append("consuma %s%s: %s %s/carica, cura %s/carica%s%s" % [consume_status.display_name,
			" (proprio)" if consume_from_source else "", FusionText.num(damage_per_consumed_stack),
			DamageType.get_display_name(consumed_damage_type), FusionText.num(heal_per_consumed_stack),
			", +%s/carica" % status_per_consumed_stack.display_name if status_per_consumed_stack != null else "",
			", spawn %s" % consume_spawn.get_display_label() if consume_spawn != null else ""])
	return ", ".join(parts)
