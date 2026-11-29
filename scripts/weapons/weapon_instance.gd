class_name WeaponInstance
extends RefCounted
## Un'arma posseduta dal giocatore: un WeaponData (mai modificato) più i suoi slot.
## Ogni istanza è un oggetto unico e sta in un solo posto: impugnata, in uno slot
## di un'altra arma, oppure libera.
##
## Moduli annidati: RIFIUTATI. Un'arma con moduli non può entrare in uno slot
## (va prima svuotata), e un'arma che è a sua volta un modulo non accetta moduli.

var data: WeaponData
var slots: Array[WeaponInstance] = []
## Numero progressivo, per distinguere due copie della stessa arma nell'interfaccia.
var serial: int = 0

## L'arma che ci ospita (riferimento debole: evita cicli di RefCounted).
var _host: WeakRef

static var _next_serial: int = 1


func _init(weapon_data: WeaponData) -> void:
	data = weapon_data
	serial = _next_serial
	_next_serial += 1
	slots.resize(weapon_data.module_slots if weapon_data != null else 0)


func get_display_name() -> String:
	return data.display_name if data != null else "?"


func get_host() -> WeaponInstance:
	return _host.get_ref() as WeaponInstance if _host != null else null


func has_modules() -> bool:
	for slot: WeaponInstance in slots:
		if slot != null:
			return true
	return false


## Moduli inseriti, nell'ordine degli slot.
func get_modules() -> Array[WeaponInstance]:
	var result: Array[WeaponInstance] = []
	for slot: WeaponInstance in slots:
		if slot != null:
			result.append(slot)
	return result


func find_slot(module: WeaponInstance) -> int:
	return slots.find(module)


## "" se l'inserimento è possibile, altrimenti la ragione del rifiuto.
## allow_move: il modulo può trovarsi già in un altro slot (verrà spostato).
## allow_replace: lo slot può essere occupato (l'occupante verrà tolto).
func can_insert(module: WeaponInstance, slot: int, allow_move: bool = false, allow_replace: bool = false) -> String:
	if module == null:
		return "Nessun modulo selezionato."
	if slot < 0 or slot >= slots.size():
		return "Slot %d inesistente." % (slot + 1)
	if module == self:
		return "Un'arma non può stare in un proprio slot."
	if slots[slot] != null and not allow_replace:
		return "Lo slot %d è già occupato da %s." % [slot + 1, slots[slot].get_display_name()]
	if module.get_host() != null and not allow_move:
		return "%s è già nello slot di %s: toglilo prima." % [module.get_display_name(), module.get_host().get_display_name()]
	if module.has_modules():
		return "%s ha dei moduli inseriti: svuotala prima (niente moduli annidati)." % module.get_display_name()
	if get_host() != null:
		return "%s è a sua volta un modulo: non può ospitarne altri (niente moduli annidati)." % get_display_name()
	return ""


## Inserisce il modulo; restituisce "" oppure la ragione del rifiuto.
func insert(module: WeaponInstance, slot: int) -> String:
	var reason := can_insert(module, slot)
	if reason != "":
		return reason
	slots[slot] = module
	module._host = weakref(self)
	return ""


## Toglie il modulo dallo slot e lo restituisce (null se vuoto).
func remove(slot: int) -> WeaponInstance:
	if slot < 0 or slot >= slots.size() or slots[slot] == null:
		return null
	var module := slots[slot]
	slots[slot] = null
	module._host = null
	return module
