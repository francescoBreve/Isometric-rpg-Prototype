class_name StatusEffectComponent
extends Node
## Status attivi su un bersaglio (manichini, giocatore): durata, cariche, danno
## nel tempo, modificatori (danno subito, velocità, velocità d'attacco),
## stordimento/immobilizzazione e trabocco. I FusionBehavior e gli HitEffect
## possono leggere e consumare uno status.

signal statuses_changed
signal status_consumed(status_id: StringName, stacks: int)
## Uno status è traboccato in un altro (es. Shock -> Stordimento).
signal status_overflowed(from_id: StringName, to_id: StringName)

@export var health: HealthComponent


## Uno status attivo sul bersaglio.
class ActiveStatus:
	var data: StatusEffectData
	var stacks: int = 1
	var remaining: float = 0.0
	var intensity: float = 1.0
	var tick_timer: float = 0.0
	var source: Node


## id -> ActiveStatus
var _active: Dictionary = {}


func _physics_process(delta: float) -> void:
	if _active.is_empty():
		return
	var expired: Array[StringName] = []
	for key: StringName in _active.keys():
		# Un tick può cambiare gli status (es. il bersaglio muore e chiama clear_all(),
		# oppure una reazione ne consuma uno): si salta ciò che non c'è più.
		var active: ActiveStatus = _active.get(key)
		if active == null:
			continue
		active.remaining -= delta
		if active.data.tick_interval > 0.0 and active.data.tick_damage > 0.0:
			active.tick_timer -= delta
			while active.tick_timer <= 0.0 and active.remaining > -delta and _active.get(key) == active:
				active.tick_timer += active.data.tick_interval
				_tick(active)
		if active.remaining <= 0.0:
			expired.append(key)
	var changed := false
	for key: StringName in expired:
		changed = _active.erase(key) or changed
	if changed:
		statuses_changed.emit()


func apply(effect: ResolvedHitEffect, source: Node = null) -> void:
	apply_status(effect.status, effect.stacks, effect.duration, effect.intensity, source)


## Applica uno status senza passare da un HitEffect (parate, trabocchi, consumi).
func apply_status(data: StatusEffectData, stacks: int, duration: float, intensity: float = 1.0, source: Node = null) -> void:
	if data == null or stacks <= 0:
		return
	var active: ActiveStatus = _active.get(data.id)
	if active == null:
		active = ActiveStatus.new()
		active.data = data
		active.stacks = mini(stacks, data.max_stacks)
		active.tick_timer = data.tick_interval
		_active[data.id] = active
	elif data.stack_mode == StatusEffectData.StackMode.STACK:
		active.stacks = mini(active.stacks + stacks, data.max_stacks)
	else:
		active.stacks = mini(maxi(active.stacks, stacks), data.max_stacks)
	active.remaining = maxf(active.remaining, duration if duration > 0.0 else data.duration)
	active.intensity = maxf(active.intensity, intensity) if active.stacks > 1 else intensity
	active.source = source
	if data.overflow_at_stacks > 0 and active.stacks >= data.overflow_at_stacks and data.overflow_status != null:
		if data.consume_on_overflow:
			_active.erase(data.id)
		status_overflowed.emit(data.id, data.overflow_status.id)
		apply_status(data.overflow_status, 1, data.overflow_status.duration, 1.0, source)
		return
	statuses_changed.emit()


func has_status(status_id: StringName) -> bool:
	return _active.has(status_id)


func get_stacks(status_id: StringName) -> int:
	var active: ActiveStatus = _active.get(status_id)
	return active.stacks if active != null else 0


## Rimuove lo status e restituisce quante cariche aveva (0 se assente).
func consume(status_id: StringName) -> int:
	var active: ActiveStatus = _active.get(status_id)
	if active == null:
		return 0
	_active.erase(status_id)
	status_consumed.emit(status_id, active.stacks)
	statuses_changed.emit()
	return active.stacks


func clear_all() -> void:
	if _active.is_empty():
		return
	_active.clear()
	statuses_changed.emit()


## Toglie gli status che si azzerano con la combo (es. Frenesia).
func clear_combo_statuses() -> void:
	var changed := false
	for key: StringName in _active.keys():
		var active: ActiveStatus = _active[key]
		if active.data.clears_on_combo_reset:
			_active.erase(key)
			changed = true
	if changed:
		statuses_changed.emit()


## Moltiplicatore del danno subito (somma dei bonus, anche negativi; minimo 10%).
func get_damage_taken_multiplier() -> float:
	var bonus := 0.0
	for active: ActiveStatus in _active.values():
		bonus += active.data.damage_taken_bonus * active.stacks
	return maxf(1.0 + bonus, 0.1)


func get_move_speed_multiplier() -> float:
	var multiplier := 1.0
	for active: ActiveStatus in _active.values():
		multiplier = minf(multiplier, active.data.move_speed_multiplier)
	return multiplier


func get_attack_speed_multiplier() -> float:
	var bonus := 0.0
	for active: ActiveStatus in _active.values():
		bonus += active.data.attack_speed_bonus * active.stacks
	return 1.0 + bonus


func is_stunned() -> bool:
	for active: ActiveStatus in _active.values():
		if active.data.stuns:
			return true
	return false


func is_rooted() -> bool:
	for active: ActiveStatus in _active.values():
		if active.data.roots:
			return true
	return false


func get_active() -> Array[ActiveStatus]:
	var result: Array[ActiveStatus] = []
	for active: ActiveStatus in _active.values():
		result.append(active)
	return result


## Testo breve per le etichette (es. "Bruciatura x2 1.4s").
func get_display_text() -> String:
	var lines: PackedStringArray = []
	for active: ActiveStatus in _active.values():
		var text := active.data.display_name
		if active.stacks > 1:
			text += " x%d" % active.stacks
		lines.append("%s %.1fs" % [text, maxf(active.remaining, 0.0)])
	return "\n".join(lines)


## Colore dello status più recente (trasparente se nessuno).
func get_tint() -> Color:
	var tint := Color(0, 0, 0, 0)
	for active: ActiveStatus in _active.values():
		tint = active.data.color
	return tint


func _tick(active: ActiveStatus) -> void:
	if health == null:
		return
	var amount := active.data.tick_damage * active.stacks * active.intensity * get_damage_taken_multiplier()
	health.take_damage(amount, active.data.tick_damage_type)
