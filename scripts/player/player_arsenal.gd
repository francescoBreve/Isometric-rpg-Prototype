class_name PlayerArsenal
extends Node
## Inventario delle armi, arma impugnata e moduli. Possiede anche il registro
## delle fusioni firmate (FusionRegistry): non serve un autoload, perché solo
## il giocatore lo usa e i test/strumenti ne creano uno proprio.
##
## Tutte le operazioni restituiscono "" se riuscite, altrimenti la ragione del rifiuto.

signal weapon_equipped(weapon: WeaponInstance)
signal modules_changed(weapon: WeaponInstance)
signal inventory_changed

## Armi presenti all'avvio; la prima viene impugnata.
@export var starting_weapons: Array[WeaponData] = []
## Armi aggiunte all'avvio se debug_unlock_all è attivo.
@export var unlockable_weapons: Array[WeaponData] = []
## Per provare in fretta: mette tutte le armi nell'inventario all'avvio.
@export var debug_unlock_all: bool = false
@export_dir var fusions_directory: String = "res://data/fusions"
## Esegue FusionValidator all'avvio (solo nei build di debug).
@export var validate_on_start: bool = true
@export var combat: PlayerCombat
@export var dash: PlayerDash

var inventory: Array[WeaponInstance] = []
var equipped: WeaponInstance
var registry: FusionRegistry = FusionRegistry.new()


func _ready() -> void:
	registry.load_directory(fusions_directory)
	for weapon: WeaponData in starting_weapons:
		add_weapon(weapon)
	if debug_unlock_all:
		for weapon: WeaponData in unlockable_weapons:
			if find_by_data(weapon) == null:
				add_weapon(weapon)
	if not inventory.is_empty():
		_set_equipped(inventory[0])
	if validate_on_start and OS.is_debug_build():
		FusionValidator.validate(get_known_weapons(), registry, true)


func add_weapon(weapon: WeaponData) -> WeaponInstance:
	var instance := WeaponInstance.new(weapon)
	inventory.append(instance)
	inventory_changed.emit()
	if equipped == null:
		_set_equipped(instance)
	return instance


func find_by_data(weapon: WeaponData) -> WeaponInstance:
	for instance: WeaponInstance in inventory:
		if instance.data == weapon:
			return instance
	return null


## Ragione per cui ora non si può cambiare arma o moduli ("" = si può).
func get_lock_reason() -> String:
	if combat != null and combat.is_attacking():
		return "Non si può cambiare durante un attacco."
	if dash != null and dash.is_dashing:
		return "Non si può cambiare durante un dash."
	return ""


## Perché ora non si può impugnare weapon ("" = si può). Non cambia nulla.
func get_equip_reason(weapon: WeaponInstance) -> String:
	var reason := get_lock_reason()
	if reason != "":
		return reason
	if not inventory.has(weapon):
		return "Arma non presente nell'inventario."
	return ""


func equip(weapon: WeaponInstance) -> String:
	var reason := get_equip_reason(weapon)
	if reason != "":
		return reason
	if weapon == equipped:
		return ""
	# Impugnare un'arma che è in uno slot la toglie da lì; l'ospite tiene gli altri moduli.
	var host := weapon.get_host()
	if host != null:
		host.remove(host.find_slot(weapon))
	_set_equipped(weapon)
	if host != null:
		modules_changed.emit(host)
	return ""


func insert_module(host: WeaponInstance, slot: int, module: WeaponInstance) -> String:
	var reason := get_lock_reason()
	if reason != "":
		return reason
	if host == null or module == null:
		return "Arma o modulo mancante."
	if not inventory.has(host) or not inventory.has(module):
		return "Arma non presente nell'inventario."
	if module == equipped:
		return "%s è impugnata: impugna prima un'altra arma." % module.get_display_name()
	reason = host.insert(module, slot)
	if reason != "":
		return reason
	modules_changed.emit(host)
	return ""


## Perché ora non si può mettere module nello slot di host ("" = si può). Non cambia nulla.
## A differenza di insert_module ammette lo spostamento da un altro slot e la
## sostituzione dell'occupante (usato dal drag & drop del menu).
func get_place_reason(host: WeaponInstance, slot: int, module: WeaponInstance) -> String:
	var reason := get_lock_reason()
	if reason != "":
		return reason
	if host == null or module == null:
		return "Arma o modulo mancante."
	if not inventory.has(host) or not inventory.has(module):
		return "Arma non presente nell'inventario."
	if module == equipped:
		return "%s è impugnata: impugna prima un'altra arma." % module.get_display_name()
	if slot >= 0 and slot < host.slots.size() and host.slots[slot] == module:
		return ""
	return host.can_insert(module, slot, true, true)


## Mette module nello slot: se era in un altro slot lo sposta (tra due slot dello
## stesso ospite li scambia), se lo slot era occupato l'occupante torna libero.
func place_module(host: WeaponInstance, slot: int, module: WeaponInstance) -> String:
	var reason := get_place_reason(host, slot, module)
	if reason != "" or host.slots[slot] == module:
		return reason
	var old_host := module.get_host()
	var old_slot := old_host.find_slot(module) if old_host != null else -1
	var occupant := host.remove(slot)
	if old_host != null:
		old_host.remove(old_slot)
	host.insert(module, slot)
	if occupant != null and old_host == host:
		host.insert(occupant, old_slot)
	if old_host != null and old_host != host:
		modules_changed.emit(old_host)
	modules_changed.emit(host)
	return ""


## Perché ora non si può riportare weapon nell'inventario libero ("" = si può).
func get_free_reason(weapon: WeaponInstance) -> String:
	var reason := get_lock_reason()
	if reason != "":
		return reason
	if weapon == equipped:
		return "L'arma impugnata resta in mano: impugnane un'altra per liberarla."
	return ""


## Toglie weapon dallo slot in cui si trova (se è in uno slot).
func free_weapon(weapon: WeaponInstance) -> String:
	var reason := get_free_reason(weapon)
	if reason != "":
		return reason
	var host := weapon.get_host()
	if host == null:
		return ""
	return remove_module(host, host.find_slot(weapon))


func remove_module(host: WeaponInstance, slot: int) -> String:
	var reason := get_lock_reason()
	if reason != "":
		return reason
	if host == null or host.remove(slot) == null:
		return "Lo slot è già vuoto."
	modules_changed.emit(host)
	return ""


## Dove si trova un'arma (per l'interfaccia).
func describe_location(weapon: WeaponInstance) -> String:
	if weapon == equipped:
		return "impugnata"
	var host := weapon.get_host()
	if host != null:
		return "slot %d di %s" % [host.find_slot(weapon) + 1, host.get_display_name()]
	return "libera"


## Tutte le armi conosciute (inventario + sbloccabili), senza doppioni.
func get_known_weapons() -> Array[WeaponData]:
	var result: Array[WeaponData] = []
	for weapon: WeaponData in starting_weapons + unlockable_weapons:
		if weapon != null and not result.has(weapon):
			result.append(weapon)
	for instance: WeaponInstance in inventory:
		if not result.has(instance.data):
			result.append(instance.data)
	return result


func _set_equipped(weapon: WeaponInstance) -> void:
	equipped = weapon
	weapon_equipped.emit(weapon)
