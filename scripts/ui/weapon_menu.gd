class_name WeaponMenu
extends CanvasLayer
## Menu armi (Tab). Mette in pausa il gioco mentre è aperto.
##
## Si usa trascinando le icone:
##   inventario → "In mano"        impugna l'arma (se era in uno slot ne esce)
##   inventario → slot modulo      inserisce il modulo (sostituisce l'occupante;
##                                 tra i due slot li scambia)
##   slot modulo → inventario      toglie il modulo
## Scorciatoie: doppio clic su un'arma = impugna; tasto destro = togli dallo slot.
## Durante il trascinamento la casella sotto il cursore diventa verde o rossa e
## la ragione dell'eventuale rifiuto compare subito; il pannello a destra mostra
## l'anteprima di cosa farà il modulo sull'arma impugnata (descrizioni risolte
## e fusione firmata). Le regole restano tutte nel PlayerArsenal.

@export var player: Player
@export var inventory_columns: int = 5
@export var hand_cell_size: Vector2 = Vector2(128, 146)
@export var slot_cell_size: Vector2 = Vector2(100, 118)
@export var inventory_cell_size: Vector2 = Vector2(88, 106)
@export var preview_width: float = 420.0
@export var preview_height: float = 500.0
@export var preview_color: Color = Color(1.0, 0.85, 0.55)
@export var error_color: Color = Color(1.0, 0.45, 0.4)
@export var ok_color: Color = Color(0.6, 1.0, 0.6)
@export var hint_color: Color = Color(1, 1, 1, 0.55)

var _hand_cell: WeaponSlotCell
var _slot_cells: Array[WeaponSlotCell] = []
var _inventory_cells: Array[WeaponSlotCell] = []
var _slots_row: HBoxContainer
var _inventory_grid: GridContainer
var _fusions_label: Label
var _preview_title: Label
var _preview: Label
var _message: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	_build_shell()
	visible = false
	if player != null and player.is_node_ready():
		_connect_arsenal()
	elif player != null:
		player.ready.connect(_connect_arsenal)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_weapon_menu") or (visible and event.is_action_pressed("ui_cancel")):
		_set_open(not visible)
		get_viewport().set_input_as_handled()


func get_hand_cell() -> WeaponSlotCell:
	return _hand_cell


func get_slot_cell(slot: int) -> WeaponSlotCell:
	return _slot_cells[slot] if slot >= 0 and slot < _slot_cells.size() else null


func get_inventory_cell(weapon: WeaponInstance) -> WeaponSlotCell:
	for cell: WeaponSlotCell in _inventory_cells:
		if cell.weapon == weapon:
			return cell
	return null


func _connect_arsenal() -> void:
	var arsenal := player.arsenal
	arsenal.weapon_equipped.connect(func(_w: WeaponInstance) -> void: _refresh())
	arsenal.modules_changed.connect(func(_w: WeaponInstance) -> void: _refresh())
	arsenal.inventory_changed.connect(_refresh)


func _set_open(open: bool) -> void:
	visible = open
	get_tree().paused = open
	if open:
		_message.text = ""
		_refresh()
		_show_equipped_summary()


# --- Costruzione -----------------------------------------------------------

func _build_shell() -> void:
	var root := PanelContainer.new()
	root.set_anchors_preset(Control.PRESET_CENTER)
	root.grow_horizontal = Control.GROW_DIRECTION_BOTH
	root.grow_vertical = Control.GROW_DIRECTION_BOTH
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.03, 0.05, 0.95)
	style.border_color = Color(0.55, 0.12, 0.16)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(18)
	root.add_theme_stylebox_override("panel", style)
	add_child(root)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 12)
	root.add_child(outer)
	outer.add_child(_make_label("ARMI", 24))

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	outer.add_child(columns)

	# Colonna sinistra: mano, slot, inventario.
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 10)
	columns.add_child(left)
	var loadout := HBoxContainer.new()
	loadout.add_theme_constant_override("separation", 18)
	left.add_child(loadout)
	var hand_box := VBoxContainer.new()
	hand_box.add_child(_make_label("In mano", 15, hint_color))
	_hand_cell = _make_cell(WeaponSlotCell.Role.HAND, -1, hand_cell_size)
	_hand_cell.badge = "IN MANO"
	hand_box.add_child(_hand_cell)
	loadout.add_child(hand_box)
	var slots_box := VBoxContainer.new()
	slots_box.add_child(_make_label("Slot modulo", 15, hint_color))
	_slots_row = HBoxContainer.new()
	_slots_row.add_theme_constant_override("separation", 10)
	slots_box.add_child(_slots_row)
	_fusions_label = _make_label("", 14, preview_color)
	_fusions_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fusions_label.custom_minimum_size = Vector2(260.0, 0.0)
	slots_box.add_child(_fusions_label)
	loadout.add_child(slots_box)

	left.add_child(HSeparator.new())
	left.add_child(_make_label("Inventario", 15, hint_color))
	_inventory_grid = GridContainer.new()
	_inventory_grid.columns = inventory_columns
	_inventory_grid.add_theme_constant_override("h_separation", 8)
	_inventory_grid.add_theme_constant_override("v_separation", 8)
	left.add_child(_inventory_grid)

	# Colonna destra: anteprima.
	var right := VBoxContainer.new()
	# Altezza fissa: il pannello non "salta" cambiando anteprima.
	right.custom_minimum_size = Vector2(preview_width, preview_height)
	columns.add_child(right)
	_preview_title = _make_label("Anteprima", 17, preview_color)
	_preview_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview_title.custom_minimum_size = Vector2(preview_width, 0.0)
	right.add_child(_preview_title)
	_preview = _make_label("", 14, Color(1, 1, 1, 0.9))
	_preview.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview.custom_minimum_size = Vector2(preview_width, 0.0)
	right.add_child(_preview)

	outer.add_child(HSeparator.new())
	outer.add_child(_make_label("Trascina le icone: inventario → In mano per impugnare, → slot per inserire un modulo, slot → inventario per toglierlo.  Doppio clic: impugna · Tasto destro: togli dallo slot · Tab / Esc: chiudi", 13, hint_color))
	_message = _make_label("", 16)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	outer.add_child(_message)


func _make_cell(role: WeaponSlotCell.Role, slot: int, cell_size: Vector2) -> WeaponSlotCell:
	var cell := WeaponSlotCell.new()
	cell.role = role
	cell.slot_index = slot
	cell.custom_minimum_size = cell_size
	cell.drop_check = _drop_reason
	cell.drop_requested.connect(_on_cell_drop)
	cell.hovered.connect(_on_cell_hovered)
	cell.activated.connect(_on_cell_activated)
	cell.secondary_activated.connect(_on_cell_secondary)
	return cell


func _make_label(text: String, font_size: int, color: Color = Color.WHITE) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _refresh() -> void:
	if not visible or player == null:
		return
	var arsenal := player.arsenal
	var equipped := arsenal.equipped
	_hand_cell.set_weapon(equipped)

	# Slot dell'arma impugnata (il numero dipende dall'arma).
	while _slot_cells.size() < equipped.slots.size():
		var cell := _make_cell(WeaponSlotCell.Role.MODULE_SLOT, _slot_cells.size(), slot_cell_size)
		cell.badge = "SLOT %d" % (_slot_cells.size() + 1)
		_slots_row.add_child(cell)
		_slot_cells.append(cell)
	for i in _slot_cells.size():
		var cell := _slot_cells[i]
		cell.visible = i < equipped.slots.size()
		cell.set_weapon(equipped.slots[i] if cell.visible else null)
	var fusions := _active_fusions(equipped)
	_fusions_label.text = ("★ " + ", ".join(fusions)) if not fusions.is_empty() else ""

	# Inventario: una casella per arma (attenuata se impugnata o in uno slot).
	for cell: WeaponSlotCell in _inventory_cells:
		cell.queue_free()
	_inventory_cells.clear()
	for weapon: WeaponInstance in arsenal.inventory:
		var cell := _make_cell(WeaponSlotCell.Role.INVENTORY, -1, inventory_cell_size)
		cell.set_weapon(weapon)
		cell.dimmed = weapon == equipped or weapon.get_host() != null
		if weapon == equipped:
			cell.badge = "IN MANO"
		elif weapon.get_host() != null:
			cell.badge = "SLOT %d" % (weapon.get_host().find_slot(weapon) + 1)
		cell.tooltip_text = "%s (%s)" % [weapon.get_display_name(), arsenal.describe_location(weapon)]
		_inventory_grid.add_child(cell)
		_inventory_cells.append(cell)


# --- Trascinamento e azioni ---------------------------------------------------

## Ragione per cui weapon non può essere rilasciata su cell ("" = valido).
func _drop_reason(cell: WeaponSlotCell, weapon: WeaponInstance) -> String:
	var arsenal := player.arsenal
	match cell.role:
		WeaponSlotCell.Role.HAND:
			return arsenal.get_equip_reason(weapon)
		WeaponSlotCell.Role.MODULE_SLOT:
			return arsenal.get_place_reason(arsenal.equipped, cell.slot_index, weapon)
	return arsenal.get_free_reason(weapon)


func _on_cell_drop(cell: WeaponSlotCell, weapon: WeaponInstance) -> void:
	var arsenal := player.arsenal
	match cell.role:
		WeaponSlotCell.Role.HAND:
			_report(arsenal.equip(weapon), "Impugnata: %s." % weapon.get_display_name())
		WeaponSlotCell.Role.MODULE_SLOT:
			_report(arsenal.place_module(arsenal.equipped, cell.slot_index, weapon),
				"%s nello slot %d di %s." % [weapon.get_display_name(), cell.slot_index + 1, arsenal.equipped.get_display_name()])
		_:
			var was_module := weapon.get_host() != null
			_report(arsenal.free_weapon(weapon), "%s tolta dallo slot." % weapon.get_display_name() if was_module else "")
	_show_equipped_summary()


func _on_cell_hovered(cell: WeaponSlotCell, weapon: WeaponInstance, drop_reason: String, is_drag: bool) -> void:
	if is_drag:
		# Rifiuto visibile subito, prima ancora di rilasciare.
		if drop_reason != "":
			_set_message("Non qui: " + drop_reason, error_color)
		else:
			_set_message(_describe_drop(cell, weapon), ok_color)
	if weapon == null:
		return
	if cell.role == WeaponSlotCell.Role.HAND and is_drag:
		_show_moveset(weapon, "Impugnare: ")
	elif weapon == player.arsenal.equipped:
		_show_equipped_summary()
	else:
		_show_preview(weapon)


func _on_cell_activated(cell: WeaponSlotCell) -> void:
	if cell.weapon != null and cell.role == WeaponSlotCell.Role.INVENTORY:
		_on_equip(cell.weapon)


func _on_cell_secondary(cell: WeaponSlotCell) -> void:
	if cell.weapon == null:
		return
	if cell.role == WeaponSlotCell.Role.MODULE_SLOT:
		_on_remove(cell.slot_index)
	elif cell.role == WeaponSlotCell.Role.INVENTORY and cell.weapon.get_host() != null:
		_report(player.arsenal.free_weapon(cell.weapon), "%s tolta dallo slot." % cell.weapon.get_display_name())


func _describe_drop(cell: WeaponSlotCell, weapon: WeaponInstance) -> String:
	match cell.role:
		WeaponSlotCell.Role.HAND:
			return "Rilascia per impugnare %s." % weapon.get_display_name()
		WeaponSlotCell.Role.MODULE_SLOT:
			var occupant := cell.weapon
			if occupant != null and occupant != weapon:
				return "Rilascia per inserire %s (sostituisce %s)." % [weapon.get_display_name(), occupant.get_display_name()]
			return "Rilascia per inserire %s nello slot %d." % [weapon.get_display_name(), cell.slot_index + 1]
	if weapon.get_host() != null:
		return "Rilascia per togliere %s dallo slot." % weapon.get_display_name()
	return ""


func _on_equip(weapon: WeaponInstance) -> void:
	_report(player.arsenal.equip(weapon), "Impugnata: %s." % weapon.get_display_name())


func _on_insert(slot: int, module: WeaponInstance) -> void:
	var host := player.arsenal.equipped
	_report(player.arsenal.place_module(host, slot, module), "%s inserita nello slot %d di %s." % [module.get_display_name(), slot + 1, host.get_display_name()])


func _on_remove(slot: int) -> void:
	_report(player.arsenal.remove_module(player.arsenal.equipped, slot), "Modulo tolto dallo slot %d." % (slot + 1))


func _report(reason: String, success: String) -> void:
	if reason == "":
		_set_message(success, ok_color)
	else:
		_set_message("Rifiutato: " + reason, error_color)
	_refresh()


func _set_message(text: String, color: Color) -> void:
	_message.text = text
	_message.add_theme_color_override("font_color", color)


# --- Anteprima ---------------------------------------------------------------

## Cosa farà weapon come modulo dell'arma impugnata.
func _show_preview(weapon: WeaponInstance) -> void:
	var equipped := player.arsenal.equipped
	if weapon == null or weapon == equipped:
		_show_equipped_summary()
		return
	var effect := weapon.data.module_effect
	_preview_title.text = "%s come modulo di %s — \"%s\"" % [weapon.get_display_name(), equipped.get_display_name(), effect.display_name if effect != null else "?"]
	_preview.text = "\n".join(FusionResolver.describe_module_on_host(weapon.data, equipped.data, player.arsenal.registry))


func _show_equipped_summary() -> void:
	var equipped := player.arsenal.equipped
	_show_moveset(equipped, "In mano: ")
	var fusions := _active_fusions(equipped)
	if not fusions.is_empty():
		_preview.text += "\n\nFusioni firmate attive: " + ", ".join(fusions)
	_preview.text += "\n\nPassa sopra a un'arma per vedere cosa farebbe come modulo."


func _show_moveset(weapon: WeaponInstance, prefix: String) -> void:
	_preview_title.text = prefix + weapon.get_display_name()
	var lines: PackedStringArray = []
	if weapon.data.description != "":
		lines.append(weapon.data.description)
	for entry: WeaponData.AttackEntry in weapon.data.get_attack_entries():
		lines.append("%s  %s [%s]" % [entry.path, entry.attack.display_name, AttackData.get_form_name(entry.attack.form)])
	_preview.text = "\n".join(lines)


func _active_fusions(weapon: WeaponInstance) -> PackedStringArray:
	var names: PackedStringArray = []
	for module: WeaponInstance in weapon.get_modules():
		for fusion: String in FusionResolver.get_fusion_names(module.data, weapon.data, player.arsenal.registry):
			names.append("%s (%s)" % [fusion, module.get_display_name()])
	return names
