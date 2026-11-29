extends SceneTree
## Prova di fumo del gameplay: carica l'arena, raccoglie i pickup e prova tutte le
## coppie ospite/modulo sui manichini, simulando gli input.
## Esecuzione: godot --headless --path . --fixed-fps 60 -s tests/test_gameplay_smoke.gd
## Non sostituisce la prova a mano (feel, leggibilità): verifica che tutto giri
## senza errori e che gli effetti arrivino davvero ai bersagli.

var arena: Node
var player: Player
var arsenal: PlayerArsenal
var dummy: TrainingDummy
var _failures: int = 0
var _checks: int = 0
var _started: Array[StringName] = []
var _reactions: int = 0


func _initialize() -> void:
	arena = (load("res://scenes/main/test_arena.tscn") as PackedScene).instantiate()
	root.add_child(arena)
	current_scene = arena
	_run.call_deferred()


func _run() -> void:
	await _wait(0.2)
	player = arena.get_node("Player") as Player
	arsenal = player.arsenal
	dummy = arena.get_node("Dummies/Dummy1") as TrainingDummy
	player.combat.attack_started.connect(func(a: AttackData) -> void: _started.append(a.id))
	for node: Node in arena.get_node("Dummies").get_children():
		(node as TrainingDummy).status.status_consumed.connect(func(_id: StringName, _n: int) -> void: _reactions += 1)
	# Manichini immortali per la prova: si misura il danno senza che si rompano.
	for node: Node in arena.get_node("Dummies").get_children():
		(node as TrainingDummy).health.max_health = 100000.0
		(node as TrainingDummy).health.reset()

	print("== Interfaccia di debug")
	var hud := arena.get_node("DebugHUD") as DebugHud
	_check(not hud.is_panel_visible(), "nascosta all'avvio")
	_tap("toggle_debug_hud")
	await _wait(0.05)
	_check(hud.is_panel_visible(), "F2 la mostra")
	_tap("toggle_debug_hud")
	await _wait(0.05)
	_check(not hud.is_panel_visible(), "F2 di nuovo la nasconde")

	print("== Braccio-lama: combo come nel prototipo 01")
	await _combo(["attack_light", "attack_light", "attack_light"])
	_check(_started == [&"light_1", &"light_2", &"light_3"], "L-L-L -> %s" % str(_started))
	await _combo(["attack_light", "attack_light", "attack_heavy"])
	_check(_started == [&"light_1", &"light_2", &"light_light_heavy"], "L-L-H -> %s" % str(_started))
	await _combo(["attack_heavy", "attack_heavy"])
	_check(_started == [&"heavy_1", &"heavy_heavy"], "H-H -> %s" % str(_started))

	print("== Pickup")
	for pickup_name: String in ["FlameGlandPickup", "AcidSacPickup"]:
		var pickup := arena.get_node("Pickups/" + pickup_name) as Node3D
		player.global_position = pickup.global_position
		await _wait(0.2)
	_check(arsenal.inventory.size() == 3, "3 armi nell'inventario (%d)" % arsenal.inventory.size())
	var blade := _weapon(&"blade_arm")
	var gland := _weapon(&"flame_gland")
	var sac := _weapon(&"acid_sac")

	print("== Regole di gioco")
	_check(arsenal.insert_module(blade, 0, blade) != "", "un'arma non entra in se stessa")
	player.global_position = Vector3(8, 0, 12)
	await _wait(0.1)
	_tap("attack_heavy")
	await _wait(0.1)
	_check(arsenal.equip(gland) != "", "cambio arma vietato durante un attacco: \"%s\"" % arsenal.equip(gland))
	await _wait(1.0)

	var pairs := [[blade, gland], [blade, sac], [gland, blade], [gland, sac], [sac, blade], [sac, gland]]
	for pair: Array in pairs:
		var host: WeaponInstance = pair[0]
		var module: WeaponInstance = pair[1]
		print("== %s con %s" % [host.get_display_name(), module.get_display_name()])
		_clear_loadout()
		_check(arsenal.equip(host) == "" and arsenal.insert_module(host, 0, module) == "", "impugnata e modulo inserito")
		await _attack_all(host)

	print("== Fusioni firmate")
	_clear_loadout()
	arsenal.equip(blade)
	arsenal.insert_module(blade, 0, gland)
	await _combo(["attack_light", "attack_light", "attack_heavy"])
	_check(_started.has(&"incandescent_thrust"), "Lama Incandescente: L-L-H diventa %s" % str(_started))
	_check(_count_carriers() > 0, "la linea di fuoco è a terra (%d aree)" % _count_carriers())

	_clear_loadout()
	arsenal.equip(gland)
	arsenal.insert_module(gland, 0, sac)
	_reactions = 0
	await _combo(["attack_heavy"], 1.2)
	await _combo(["attack_heavy"], 1.2)
	_check(_reactions > 0, "Fiamma Corrosiva: la Corrosione viene consumata (%d reazioni)" % _reactions)

	print("== Due moduli")
	_clear_loadout()
	arsenal.equip(blade)
	arsenal.insert_module(blade, 0, gland)
	arsenal.insert_module(blade, 1, sac)
	dummy.status.clear_all()
	await _combo(["attack_light"])
	_check(dummy.status.has_status(&"burn") and dummy.status.has_status(&"corrosion"), "Bruciatura e Corrosione sul manichino")

	print("== Impugnare un modulo lo toglie dallo slot")
	_check(arsenal.equip(sac) == "" and blade.slots[1] == null and blade.slots[0] == gland, "l'ospite tiene l'altro modulo")

	print("== Morte per danno nel tempo con più status attivi")
	var victim := arena.get_node("Dummies/Dummy2") as TrainingDummy
	victim.health.max_health = 3.0
	victim.health.reset()
	for status_path: String in ["res://data/statuses/burn.tres", "res://data/statuses/bleed.tres", "res://data/statuses/corrosion.tres"]:
		var effect := ResolvedHitEffect.new()
		effect.status = load(status_path)
		effect.stacks = 3
		effect.duration = 3.0
		victim.status.apply(effect)
	var died := [false]
	victim.health.died.connect(func() -> void: died[0] = true)
	await _wait(1.5)
	_check(died[0], "il manichino muore per un tick con 3 status attivi (nessun errore atteso)")
	_check(not victim.status.has_status(&"corrosion"), "alla morte gli status vengono tolti")
	victim.health.max_health = 100000.0

	print("== Menu armi")
	_clear_loadout()
	arsenal.equip(blade)
	var menu := arena.get_node("WeaponMenu") as WeaponMenu
	menu._set_open(true)
	await process_frame
	_check(paused, "il gioco è in pausa con il menu aperto")
	menu._show_preview(gland)
	_check(menu._preview.text.contains("Lama Incandescente") and menu._preview.text.contains("Lama infuocata"), "l'anteprima mostra fusione firmata e regole risolte")
	menu._on_insert(0, gland)
	_check(blade.slots[0] == gland and menu._message.text.begins_with("Ghiandola"), "inserimento dal menu: \"%s\"" % menu._message.text)
	menu._on_insert(1, blade)
	_check(menu._message.text.begins_with("Rifiutato"), "rifiuto con ragione: \"%s\"" % menu._message.text)
	menu._on_remove(0)
	_check(blade.slots[0] == null, "modulo tolto dal menu")

	print("== Menu armi: drag & drop")
	var slot_1 := menu.get_slot_cell(0)
	var slot_2 := menu.get_slot_cell(1)
	_check(menu.get_hand_cell().weapon == blade and slot_1 != null and slot_2 != null, "caselle: in mano + 2 slot")
	_check(_drag(slot_1, gland) and blade.slots[0] == gland, "inventario → slot 1 inserisce il modulo")
	_check(_drag(menu.get_slot_cell(0), sac) and blade.slots[0] == sac and gland.get_host() == null, "rilascio su uno slot occupato: sostituisce, l'occupante torna libero")
	_check(_drag(menu.get_slot_cell(1), sac) and blade.slots[1] == sac and blade.slots[0] == null, "slot 1 → slot 2 sposta il modulo")
	var refused := menu.get_slot_cell(0)._can_drop_data(Vector2.ZERO, {WeaponSlotCell.DRAG_KEY: blade})
	_check(refused and menu._message.text.begins_with("Non qui"), "rifiuto mostrato durante il trascinamento: \"%s\"" % menu._message.text)
	_drag(menu.get_slot_cell(0), blade)
	_check(blade.slots[0] == null and menu._message.text.begins_with("Rifiutato"), "il rilascio non valido non cambia nulla")
	_check(_drag(menu.get_inventory_cell(sac), sac) and sac.get_host() == null, "slot → inventario toglie il modulo")
	_check(_drag(menu.get_hand_cell(), gland) and arsenal.equipped == gland, "inventario → In mano impugna l'arma")
	await process_frame
	_check(menu.get_slot_cell(0).weapon == null and menu.get_hand_cell().weapon == gland, "le caselle seguono l'arma impugnata")
	arsenal.equip(blade)
	menu._set_open(false)
	await process_frame
	_check(not paused, "chiuso il menu, il gioco riprende")

	print("\n%s: %d controlli, %d falliti" % ["PASS" if _failures == 0 else "FAIL", _checks, _failures])
	quit(1 if _failures > 0 else 0)


## Esegue tutti i rami della combo dell'arma impugnata vicino al manichino.
func _attack_all(host: WeaponInstance) -> void:
	var hp_before := dummy.health.current_health
	var paths: Array = []
	for entry: WeaponData.AttackEntry in host.data.get_attack_entries():
		if not entry.attack.has_followups():
			var actions: Array = []
			for part: String in entry.path.split("-"):
				actions.append("attack_light" if part == "L" else "attack_heavy")
			paths.append(actions)
	for actions: Array in paths:
		await _combo(actions)
	_check(dummy.health.current_health < hp_before, "%d rami di combo, il manichino subisce danni (%.0f)" % [paths.size(), hp_before - dummy.health.current_health])


func _combo(actions: Array, settle: float = 0.8) -> void:
	await _place_near_dummy()
	_started.clear()
	for i in actions.size():
		var started_before := _started.size()
		_tap(actions[i])
		# Il buffer tiene un solo input: si aspetta che l'attacco parta prima del successivo.
		for frame in 90:
			if _started.size() > started_before:
				break
			await physics_frame
		var combat := player.combat
		if i < actions.size() - 1 and combat.current_attack != null:
			var effective := combat.get_effective_attack()
			# Il prossimo input arriva un po' prima dell'apertura: prova anche il buffer.
			await _wait(maxf(effective.get_chain_open_time() - combat.attack_time - 0.05, 0.0))
	await _wait(settle)


func _place_near_dummy() -> void:
	player.combat.cancel()
	await _wait(0.05)
	var aim := player.input_component.get_aim_direction(player.global_position)
	if aim == Vector3.ZERO:
		aim = Vector3.FORWARD
	player.global_position = dummy.global_position - aim * 1.6
	player.velocity = Vector3.ZERO
	await _wait(0.05)
	aim = player.input_component.get_aim_direction(player.global_position)
	player.global_position = dummy.global_position - aim * 1.6
	await _wait(0.02)


func _clear_loadout() -> void:
	player.combat.cancel()
	for weapon: WeaponInstance in arsenal.inventory:
		for slot in weapon.slots.size():
			if weapon.slots[slot] != null:
				arsenal.remove_module(weapon, slot)


func _weapon(id: StringName) -> WeaponInstance:
	for weapon: WeaponInstance in arsenal.inventory:
		if weapon.data.id == id:
			return weapon
	return null


func _count_carriers() -> int:
	var count := 0
	for child: Node in arena.get_children():
		if child is SpawnCarrier:
			count += 1
	return count


## Simula il trascinamento di weapon fino a cell (stesse chiamate che fa Godot).
func _drag(cell: WeaponSlotCell, weapon: WeaponInstance) -> bool:
	if cell == null:
		return false
	var data := {WeaponSlotCell.DRAG_KEY: weapon}
	if not cell._can_drop_data(Vector2.ZERO, data):
		return false
	cell._drop_data(Vector2.ZERO, data)
	return true


func _tap(action: String) -> void:
	var press := InputEventAction.new()
	press.action = action
	press.pressed = true
	Input.parse_input_event(press)
	var release := InputEventAction.new()
	release.action = action
	release.pressed = false
	Input.parse_input_event(release)


func _wait(seconds: float) -> void:
	for i in maxi(1, int(round(seconds * 60.0))):
		await physics_frame


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if condition:
		print("  OK    " + message)
	else:
		_failures += 1
		print("  FAIL  " + message)
