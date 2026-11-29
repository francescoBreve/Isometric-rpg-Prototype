class_name FusionOverride
extends Resource
## Una "fusione firmata": comportamento unico per una coppia modulo -> ospite.
## Si carica da solo se il file sta in res://data/fusions/ (vedi FusionRegistry).
##
##   EXTEND  si somma al risultato generico (regole del modulo).
##   REPLACE per gli attacchi selezionati salta global/forma/tag del modulo e,
##           se c'è una AttackReplacement per l'attacco, ne usa statistiche e aspetto.

enum Mode { EXTEND, REPLACE }

@export var fusion_name: String = "Fusione"
@export_multiline var description: String = ""
@export var module_weapon: WeaponData
@export var host_weapon: WeaponData
@export var mode: Mode = Mode.EXTEND
## Attacchi dell'ospite coinvolti (null = tutti; per REPLACE vale anche l'elenco delle sostituzioni).
@export var selector: AttackSelector
## Regola aggiuntiva applicata agli attacchi selezionati (opzionale).
@export var rule: ModuleRule
@export var replacements: Array[AttackReplacement] = []
## Script che estende FusionBehavior (opzionale).
@export var behavior: Script
@export var behavior_params: Dictionary = {}


func selects(attack: AttackData, kind: AttackData.Kind) -> bool:
	if get_replacement(attack.id) != null:
		return true
	if selector == null:
		# Un REPLACE senza selettore agisce solo sugli attacchi che sostituisce.
		return mode == Mode.EXTEND
	return selector.matches(attack, kind)


func get_replacement(attack_id: StringName) -> AttackData:
	for replacement: AttackReplacement in replacements:
		if replacement != null and replacement.original_id == attack_id:
			return replacement.attack
	return null
