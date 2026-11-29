class_name FusionBehavior
extends RefCounted
## Base per i comportamenti di fusione che i dati non riescono a esprimere.
## Un'istanza nuova viene creata a ogni attacco che la usa (stato per attacco).
## Si collega a un FusionOverride (o a un ModuleEffect) tramite il campo behavior:
## è l'unico punto in cui si scrive codice per una fusione specifica.
##
## Strumenti utili dall'AttackRun: run.resolved, run.source, run.direction,
## run.spawn_extra(spawn, posizione, direzione) per generare effetti.

## Parametri dal campo behavior_params dell'override/modulo.
var params: Dictionary = {}


func on_attack_started(_run: AttackRun) -> void:
	pass


## Dopo che un colpo dell'attacco (melee, proiettile o area) è andato a segno.
func on_hit(_run: AttackRun, _hurtbox: Hurtbox, _payload: HitPayload) -> void:
	pass


## Quando l'attacco genera un proiettile o un'area.
func on_spawn_created(_run: AttackRun, _node: Node3D) -> void:
	pass


func on_attack_finished(_run: AttackRun) -> void:
	pass


## Legge un parametro numerico con valore di riserva.
func get_param_float(key: String, fallback: float) -> float:
	return float(params.get(key, fallback))
