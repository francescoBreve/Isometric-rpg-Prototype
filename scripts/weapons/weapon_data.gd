class_name WeaponData
extends Resource
## Un'arma di biomassa: il suo moveset (due alberi di combo) e cosa fa quando
## viene inserita come modulo in un'altra arma (module_effect).

enum GrowthShape { NONE, BLOB, SPIKE, SAC, CHAIN, HOOK, KNOB, ORB, QUILL, TENDRIL, PLATE, POD }

@export var id: StringName = &"weapon"
@export var display_name: String = "Arma"
@export_multiline var description: String = ""
@export var root_light: AttackData
@export var root_heavy: AttackData
## Cosa fa quest'arma quando è inserita in uno slot di un'altra.
@export var module_effect: ModuleEffect
@export_range(0, 4, 1) var module_slots: int = 2
## Icona per l'interfaccia (opzionale: se manca viene disegnata dai colori e dalle forme qui sotto).
@export var icon: Texture2D

@export_group("Aspetto impugnata")
@export var arm_color: Color = Color(0.62, 0.1, 0.12)
@export var arm_emission: Color = Color(0.45, 0.02, 0.05)
@export_range(0.0, 4.0, 0.05) var arm_emission_energy: float = 0.6
@export var rest_form: AttackData.ArmForm = AttackData.ArmForm.BLADE
@export var rest_scale: Vector3 = Vector3(1.0, 1.0, 0.55)
## Escrescenza sull'avambraccio quando l'arma è impugnata (es. la sacca della ghiandola).
@export var attachment_shape: GrowthShape = GrowthShape.NONE
@export var attachment_color: Color = Color(1.0, 0.45, 0.1)
@export var attachment_pulse: bool = true

@export_group("Aspetto come modulo")
## Escrescenza che compare sul braccio dell'ospite quando quest'arma è in uno slot.
@export var growth_shape: GrowthShape = GrowthShape.BLOB
@export var growth_color: Color = Color(1.0, 1.0, 1.0)


## Un nodo dell'albero delle combo con il percorso che lo raggiunge.
class AttackEntry:
	var attack: AttackData
	var kind: AttackData.Kind
	## Es. "L-L-H"; i contrattacchi dopo una parata perfetta sono "H-cL" / "H-cH".
	var path: String


## Tutti gli attacchi dei due alberi, in ordine di visita (profondità).
func get_attack_entries() -> Array[AttackEntry]:
	var result: Array[AttackEntry] = []
	_collect(root_light, AttackData.Kind.LIGHT, "L", result)
	_collect(root_heavy, AttackData.Kind.HEAVY, "H", result)
	return result


func find_attack(attack_id: StringName) -> AttackData:
	for entry: AttackEntry in get_attack_entries():
		if entry.attack.id == attack_id:
			return entry.attack
	return null


func _collect(attack: AttackData, kind: AttackData.Kind, path: String, result: Array[AttackEntry]) -> void:
	if attack == null or path.length() > 40:
		return
	for existing: AttackEntry in result:
		if existing.attack == attack:
			return
	var entry := AttackEntry.new()
	entry.attack = attack
	entry.kind = kind
	entry.path = path
	result.append(entry)
	_collect(attack.next_light, AttackData.Kind.LIGHT, path + "-L", result)
	_collect(attack.next_heavy, AttackData.Kind.HEAVY, path + "-H", result)
	_collect(attack.counter_light, AttackData.Kind.LIGHT, path + "-cL", result)
	_collect(attack.counter_heavy, AttackData.Kind.HEAVY, path + "-cH", result)
