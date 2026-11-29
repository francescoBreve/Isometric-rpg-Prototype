class_name ResolvedAttack
extends RefCounted
## Il risultato della fusione per un attacco: statistiche effettive, effetti,
## spawn, tinta, fusioni attive e l'elenco di cosa è stato applicato (debug).
## È un oggetto di runtime: gli AttackData originali non vengono mai toccati.


## Un behavior da istanziare all'avvio dell'attacco.
class BehaviorEntry:
	var behavior_script: Script
	var params: Dictionary
	var label: String


## L'AttackData usato per statistiche, tempi e aspetto (il sostituto se REPLACE,
## o la copia caricata se CHARGE).
var attack: AttackData
## Il nodo dell'albero delle combo dell'ospite: i collegamenti next_* vengono da qui.
var combo_source: AttackData
var kind: AttackData.Kind = AttackData.Kind.LIGHT
var host_metrics: HostMetrics

var damage: float = 0.0
var damage_type: DamageType.Type = DamageType.Type.PHYSICAL
var knockback: float = 0.0
var knockback_mode: AttackData.KnockbackMode = AttackData.KnockbackMode.FORWARD
var hitstop: float = 0.0
var screen_shake: float = 0.0
var melee_enabled: bool = true
var hit_interval: float = 0.0
var hitbox_shape: AttackData.HitboxShape = AttackData.HitboxShape.BOX
var hitbox_size: Vector3 = Vector3.ONE
var hitbox_offset: Vector3 = Vector3.ZERO
var on_hit_effects: Array[ResolvedHitEffect] = []
var spawns: Array[ResolvedSpawn] = []

var sweet_spot_fraction: float = 0.0
var sweet_spot_multiplier: float = 1.0
var attack_speed_multiplier: float = 1.0
var displacement: AttackData.Displacement = AttackData.Displacement.NONE
var displacement_strength: float = 0.0
var displacement_max_targets: int = 0
var wall_slam_damage: float = 0.0
var launch_hit_damage: float = 0.0
var lifesteal: float = 0.0
var super_armor: bool = false
var damage_taken_multiplier: float = 1.0

var slash_color: Color = Color.WHITE
## Colore del modulo nello slot 2 (dettaglio secondario; alpha 0 = nessuno).
var secondary_color: Color = Color(0, 0, 0, 0)

var fusion_names: PackedStringArray = []
## Regole applicate, già compilate: "Ghiandola · forma MELEE: +3 danni da fuoco...".
var applied: PackedStringArray = []
var overrides_applied: PackedStringArray = []
## Segnaposto rimasti senza valore (per la validazione).
var missing_placeholders: PackedStringArray = []
var behaviors: Array[BehaviorEntry] = []
## true se un override REPLACE ha sostituito l'attacco.
var replaced: bool = false


static func from_attack(effective: AttackData, original: AttackData, attack_kind: AttackData.Kind, host: HostMetrics) -> ResolvedAttack:
	var r := ResolvedAttack.new()
	r.attack = effective
	r.combo_source = original
	r.kind = attack_kind
	r.host_metrics = host
	# Una copia caricata (stesso id) non è una sostituzione.
	r.replaced = effective != original and effective.id != original.id
	r.damage = effective.damage
	r.damage_type = effective.damage_type
	r.knockback = effective.knockback
	r.knockback_mode = effective.knockback_mode
	r.hitstop = effective.hitstop
	r.screen_shake = effective.screen_shake
	r.melee_enabled = effective.melee_hitbox_enabled
	r.hit_interval = effective.hit_interval
	r.hitbox_shape = effective.hitbox_shape
	r.hitbox_size = effective.hitbox_size
	r.hitbox_offset = effective.hitbox_offset
	r.slash_color = effective.slash_color
	r.sweet_spot_fraction = effective.sweet_spot_fraction
	r.sweet_spot_multiplier = effective.sweet_spot_multiplier
	r.displacement = effective.displacement
	r.displacement_strength = effective.displacement_strength
	r.displacement_max_targets = effective.displacement_max_targets
	r.wall_slam_damage = effective.wall_slam_damage
	r.launch_hit_damage = effective.launch_hit_damage
	r.lifesteal = effective.lifesteal
	r.super_armor = effective.super_armor
	r.damage_taken_multiplier = effective.damage_taken_multiplier
	for effect: HitEffect in effective.on_hit_effects:
		r.on_hit_effects.append(ResolvedHitEffect.from_effect(effect, host))
	for spawn: AttackSpawn in effective.spawns:
		r.spawns.append(ResolvedSpawn.from_data(spawn, host))
	return r


func get_next(next_kind: AttackData.Kind) -> AttackData:
	return combo_source.get_next(next_kind)


## Distanza dal giocatore al bordo più lontano della hitbox (zona critica).
func get_melee_reach() -> float:
	if hitbox_shape == AttackData.HitboxShape.SPHERE:
		return absf(hitbox_offset.z) + hitbox_size.x
	return absf(hitbox_offset.z) + hitbox_size.z * 0.5


func add_behavior(behavior_script: Script, params: Dictionary, label: String) -> void:
	var entry := BehaviorEntry.new()
	entry.behavior_script = behavior_script
	entry.params = params
	entry.label = label
	behaviors.append(entry)


## Impronta testuale: due ResolvedAttack con la stessa impronta si comportano uguale.
func fingerprint() -> String:
	var parts: PackedStringArray = [
		"atk=%s" % attack.id, "dmg=%s" % FusionText.num(damage), "type=%d" % damage_type,
		"kb=%s" % FusionText.num(knockback), "hb=%s" % str(hitbox_size.snapped(Vector3.ONE * 0.01)),
		"ho=%s" % str(hitbox_offset.snapped(Vector3.ONE * 0.01)),
		"hi=%s" % FusionText.num(hit_interval), "col=%s" % slash_color.to_html(),
		"ss=%s:%s" % [FusionText.num(sweet_spot_fraction), FusionText.num(sweet_spot_multiplier)],
		"as=%s" % FusionText.num(attack_speed_multiplier),
		"disp=%d:%s:%d" % [displacement, FusionText.num(displacement_strength), displacement_max_targets],
		"ws=%s" % FusionText.num(wall_slam_damage), "lh=%s" % FusionText.num(launch_hit_damage),
		"ls=%s" % FusionText.num(lifesteal), "sa=%s" % str(super_armor), "dt=%s" % FusionText.num(damage_taken_multiplier)]
	for effect: ResolvedHitEffect in on_hit_effects:
		parts.append("eff[%s]" % effect.describe())
	for spawn: ResolvedSpawn in spawns:
		parts.append("sp{%s}" % spawn.fingerprint())
	for fusion: String in fusion_names:
		parts.append("fusion=%s" % fusion)
	for entry: BehaviorEntry in behaviors:
		parts.append("bh=%s" % entry.label)
	return " ".join(parts)
