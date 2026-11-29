class_name AttackSelector
extends Resource
## Sceglie a quali attacchi si applica una regola o un override, guardando solo
## i dati dell'attacco (tag, forma, tipo L/H, id). Campi vuoti = nessun vincolo.

enum KindFilter { ANY, LIGHT, HEAVY }

## Basta uno di questi tag.
@export var tags_any: Array[StringName] = []
## Servono tutti questi tag.
@export var tags_all: Array[StringName] = []
## Basta una di queste forme.
@export var forms: Array[AttackData.Form] = []
@export var kind: KindFilter = KindFilter.ANY
## Solo questi id di attacco.
@export var attack_ids: Array[StringName] = []


func matches(attack: AttackData, attack_kind: AttackData.Kind) -> bool:
	if attack == null:
		return false
	if kind == KindFilter.LIGHT and attack_kind != AttackData.Kind.LIGHT:
		return false
	if kind == KindFilter.HEAVY and attack_kind != AttackData.Kind.HEAVY:
		return false
	if not attack_ids.is_empty() and not attack_ids.has(attack.id):
		return false
	if not forms.is_empty() and not forms.has(attack.form):
		return false
	for tag: StringName in tags_all:
		if not attack.has_tag(tag):
			return false
	if not tags_any.is_empty():
		var found := false
		for tag: StringName in tags_any:
			if attack.has_tag(tag):
				found = true
				break
		if not found:
			return false
	return true


func describe() -> String:
	var parts: PackedStringArray = []
	if not tags_any.is_empty():
		parts.append("tag " + FusionText.join(tags_any, "/"))
	if not tags_all.is_empty():
		parts.append("tag " + FusionText.join(tags_all, "+"))
	if not forms.is_empty():
		var names: PackedStringArray = []
		for f: AttackData.Form in forms:
			names.append(AttackData.get_form_name(f))
		parts.append("forma " + "/".join(names))
	if kind != KindFilter.ANY:
		parts.append(KindFilter.keys()[kind])
	if not attack_ids.is_empty():
		parts.append("id " + FusionText.join(attack_ids, "/"))
	return ", ".join(parts) if not parts.is_empty() else "tutti"
