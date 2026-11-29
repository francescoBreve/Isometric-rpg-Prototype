class_name ModuleEffect
extends Resource
## Cosa fa un'arma quando è inserita come modulo in un'altra.
##
## Il cuore è la "traduzione" del potere dell'arma nei quattro linguaggi d'attacco:
## una regola per ciascuna forma (MELEE, PROJECTILE, AREA, CHANNEL). Siccome ogni
## ospite ha un mix diverso di forme, ogni coppia produce un risultato diverso,
## e una nuova arma funziona subito con tutte le altre scrivendo solo 4 regole.
##
## Estensioni previste (non ancora usate): livelli o varianti del modulo si
## possono aggiungere come più ModuleEffect su WeaponData; regole che dipendono da
## un altro modulo si possono aggiungere come nuovo criterio dell'AttackSelector.

@export var display_name: String = "Modulo"
## Tinta di base del modulo per archi e proiettili (alpha = forza).
@export var tint: Color = Color(1, 1, 1, 0.0)

## Applicata a ogni attacco dell'ospite (opzionale). Se ha un selector, solo agli
## attacchi selezionati (es. Carapace: solo i pesanti).
@export var global_rule: ModuleRule

@export_group("Regole di forma (obbligatorie)")
@export var melee_rule: ModuleRule
@export var projectile_rule: ModuleRule
@export var area_rule: ModuleRule
@export var channel_rule: ModuleRule

@export_group("Regole per tag")
@export var tag_rules: Array[ModuleRule] = []

@export_group("Comportamento")
## Script che estende FusionBehavior, per ciò che i dati non esprimono (opzionale).
@export var behavior: Script
## Parametri passati al behavior (FusionBehavior.params).
@export var behavior_params: Dictionary = {}


func get_form_rule(form: AttackData.Form) -> ModuleRule:
	match form:
		AttackData.Form.PROJECTILE:
			return projectile_rule
		AttackData.Form.AREA:
			return area_rule
		AttackData.Form.CHANNEL:
			return channel_rule
	return melee_rule


func get_missing_forms() -> PackedStringArray:
	var missing: PackedStringArray = []
	for form: AttackData.Form in AttackData.Form.values():
		if get_form_rule(form) == null:
			missing.append(AttackData.get_form_name(form))
	return missing
