class_name HealthComponent
extends Node
## Salute minima riutilizzabile: danno, cura, morte e rigenerazione opzionale.

signal health_changed(current: float, maximum: float)
signal damaged(amount: float, current: float, damage_type: DamageType.Type, is_critical: bool)
signal healed(amount: float, current: float)
signal died

@export var max_health: float = 100.0
## Se true i colpi vengono ignorati (i-frames del dash, ecc.).
@export var invulnerable: bool = false

@export_group("Rigenerazione")
## Secondi senza subire danni prima di iniziare a rigenerare. < 0 = mai.
@export var regen_delay: float = -1.0
## Punti vita al secondo durante la rigenerazione.
@export var regen_rate: float = 0.0

var current_health: float
var is_dead: bool = false

var _time_since_damage: float = 0.0


func _ready() -> void:
	current_health = max_health


func _process(delta: float) -> void:
	_time_since_damage += delta
	if is_dead or regen_delay < 0.0 or regen_rate <= 0.0:
		return
	if current_health < max_health and _time_since_damage >= regen_delay:
		heal(regen_rate * delta)


func take_damage(amount: float, damage_type: DamageType.Type = DamageType.Type.PHYSICAL, is_critical: bool = false) -> float:
	if invulnerable or is_dead or amount <= 0.0:
		return 0.0
	var applied := minf(amount, current_health)
	current_health -= applied
	_time_since_damage = 0.0
	damaged.emit(amount, current_health, damage_type, is_critical)
	health_changed.emit(current_health, max_health)
	if current_health <= 0.0:
		is_dead = true
		died.emit()
	return applied


func heal(amount: float) -> void:
	_heal(amount)


func _heal(amount: float) -> void:
	if is_dead or amount <= 0.0 or current_health >= max_health:
		return
	var before := current_health
	current_health = minf(current_health + amount, max_health)
	healed.emit(current_health - before, current_health)
	health_changed.emit(current_health, max_health)


## Riporta la salute al massimo (anche da morto).
func reset() -> void:
	is_dead = false
	current_health = max_health
	_time_since_damage = 0.0
	health_changed.emit(current_health, max_health)


func get_ratio() -> float:
	return current_health / max_health if max_health > 0.0 else 0.0
