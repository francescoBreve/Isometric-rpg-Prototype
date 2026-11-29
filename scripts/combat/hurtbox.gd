class_name Hurtbox
extends Area3D
## Area che riceve i colpi. Unico punto in cui un HitPayload diventa danno.
## Ordine: intercettazione (parata) -> moltiplicatori (status, esterni, bonus
## contro status) -> danno -> effetti (con probabilità): danno bonus, consumi e
## detonazioni, status (al bersaglio o a chi colpisce) -> furto di vita.
## Spinte, attrazioni e lanci li gestisce il proprietario (KnockbackComponent).

signal hit_received(payload: HitPayload)

@export var health: HealthComponent
## Status del bersaglio (opzionale).
@export var status: StatusEffectComponent
## Il bersaglio "logico" del colpo (default: la radice della scena che contiene la hurtbox).
@export var target: Node
@export var debug_color: Color = Color(0.2, 0.6, 1.0, 0.25)

## Moltiplicatore aggiuntivo del danno subito (es. riduzione durante un attacco).
var external_damage_multiplier: float = 1.0
## Callable(payload) -> bool chiamata prima del danno: false annulla il colpo
## (parata perfetta), oppure modifica il payload (blocco). Vuota = nessuna.
var interceptor: Callable

var _debug_meshes: Array[MeshInstance3D] = []


func _ready() -> void:
	monitoring = false
	monitorable = true
	if target == null:
		target = owner if owner != null else get_parent()
	for child: Node in get_children():
		var collision := child as CollisionShape3D
		if collision == null or collision.shape == null:
			continue
		var debug_mesh := MeshInstance3D.new()
		debug_mesh.mesh = Hitbox.make_debug_mesh(collision.shape)
		debug_mesh.material_override = Hitbox.make_debug_material(debug_color)
		debug_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		debug_mesh.visible = false
		collision.add_child(debug_mesh)
		_debug_meshes.append(debug_mesh)


func _process(_delta: float) -> void:
	for debug_mesh: MeshInstance3D in _debug_meshes:
		debug_mesh.visible = Hitbox.debug_visible and monitorable


func can_be_hit() -> bool:
	if not monitorable:
		return false
	return health == null or (not health.invulnerable and not health.is_dead)


## Ritorna true se il colpo è stato effettivamente subito.
func receive_hit(payload: HitPayload) -> bool:
	if not can_be_hit():
		return false
	if interceptor.is_valid() and not bool(interceptor.call(payload)):
		return false
	var was_dead := health != null and health.is_dead
	var multiplier := external_damage_multiplier
	if status != null:
		multiplier *= status.get_damage_taken_multiplier()
	var damage := payload.damage
	for effect: ResolvedHitEffect in payload.effects:
		if effect.bonus_vs_status != null and status != null and status.has_status(effect.bonus_vs_status.id):
			damage *= effect.bonus_vs_status_multiplier
	var dealt := 0.0
	if health != null:
		dealt += health.take_damage(damage * multiplier, payload.damage_type, payload.is_critical)
	for effect: ResolvedHitEffect in payload.effects:
		if not CombatRng.roll(effect.chance):
			continue
		if effect.bonus_damage > 0.0 and health != null:
			dealt += health.take_damage(effect.bonus_damage * multiplier, effect.bonus_damage_type)
		if effect.consume_status != null:
			dealt += _consume(effect, payload, multiplier)
		if effect.status != null:
			if effect.apply_to_source:
				if payload.source_status != null:
					payload.source_status.apply(effect, payload.source)
			elif status != null and (health == null or not health.is_dead):
				status.apply(effect, payload.source)
	if payload.lifesteal > 0.0 and payload.source_health != null:
		payload.source_health.heal(dealt * payload.lifesteal)
	payload.damage_dealt = dealt
	payload.killed = health != null and health.is_dead and not was_dead
	hit_received.emit(payload)
	return true


## Consumo/detonazione: danno e cura per carica, status per carica, spawn sul bersaglio.
func _consume(effect: ResolvedHitEffect, payload: HitPayload, multiplier: float) -> float:
	var holder: StatusEffectComponent = payload.source_status if effect.consume_from_source else status
	if holder == null:
		return 0.0
	var stacks := holder.consume(effect.consume_status.id)
	if stacks <= 0:
		return 0.0
	var dealt := 0.0
	if effect.damage_per_consumed_stack > 0.0 and health != null:
		dealt = health.take_damage(effect.damage_per_consumed_stack * stacks * multiplier, effect.consumed_damage_type)
	if effect.heal_per_consumed_stack > 0.0 and payload.source_health != null:
		payload.source_health.heal(effect.heal_per_consumed_stack * stacks)
	if effect.status_per_consumed_stack != null and status != null and (health == null or not health.is_dead):
		status.apply_status(effect.status_per_consumed_stack, stacks, effect.status_per_consumed_stack.duration, 1.0, payload.source)
	if effect.consume_spawn != null and payload.run != null:
		var at := Vector3(global_position.x, payload.run.get_ground_y(), global_position.z)
		for i in (stacks if effect.consume_spawn_per_stack else 1):
			payload.run.spawn_extra(effect.consume_spawn, at, payload.run.direction, -1.0, false)
	return dealt
