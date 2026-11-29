class_name AttackReplacement
extends Resource
## In un FusionOverride REPLACE: quale attacco dell'ospite viene sostituito e da cosa.
## Del sostituto si usano statistiche e aspetto; next_light/next_heavy restano
## quelli dell'originale, quindi l'albero delle combo dell'ospite non cambia.

@export var original_id: StringName
@export var attack: AttackData
