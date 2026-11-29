class_name WeaponSlotCell
extends Control
## Una casella del menu armi: la mano (arma impugnata), uno slot modulo o una
## casella dell'inventario. Mostra l'icona dell'arma, si trascina e accetta
## i rilasci. Non decide nulla: chiede al menu se un rilascio è valido
## (`drop_check`) e gli notifica cosa è successo con i segnali.

signal drop_requested(cell: WeaponSlotCell, weapon: WeaponInstance)
signal hovered(cell: WeaponSlotCell, weapon: WeaponInstance, drop_reason: String, is_drag: bool)
signal unhovered(cell: WeaponSlotCell)
## Doppio clic.
signal activated(cell: WeaponSlotCell)
## Clic destro.
signal secondary_activated(cell: WeaponSlotCell)

enum Role { HAND, MODULE_SLOT, INVENTORY }
enum DropState { NONE, VALID, INVALID }

const DRAG_KEY := "weapon_instance"

@export var role: Role = Role.INVENTORY
@export var slot_index: int = -1
@export var caption: String = ""
## Testo sotto l'icona quando la casella è vuota.
@export var empty_caption: String = "vuoto"
@export var frame_color: Color = Color(0.55, 0.12, 0.16)
@export var valid_color: Color = Color(0.45, 1.0, 0.5)
@export var invalid_color: Color = Color(1.0, 0.35, 0.3)
@export var hover_color: Color = Color(1.0, 0.85, 0.55)

var weapon: WeaponInstance
## Callable(cell, weapon) -> String: "" se il rilascio è valido, altrimenti la ragione.
var drop_check: Callable
## Arma in uno slot o impugnata: la casella dell'inventario la mostra attenuata.
var dimmed: bool = false
## Etichetta piccola in alto (es. "IN MANO", "slot 1").
var badge: String = ""
## Nome sotto l'icona (spento per l'anteprima del trascinamento).
var show_caption: bool = true

var _drop_state: DropState = DropState.NONE
var _hover: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)


func set_weapon(new_weapon: WeaponInstance) -> void:
	weapon = new_weapon
	tooltip_text = weapon.get_display_name() if weapon != null else ""
	queue_redraw()


func _get_drag_data(_at_position: Vector2) -> Variant:
	if weapon == null:
		return null
	var preview := WeaponSlotCell.new()
	preview.set_weapon(weapon)
	preview.show_caption = false
	preview.size = Vector2(72, 72)
	preview.position = -preview.size * 0.5
	preview.modulate = Color(1, 1, 1, 0.85)
	var holder := Control.new()
	holder.add_child(preview)
	set_drag_preview(holder)
	return {DRAG_KEY: weapon, "from": self}


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	var dragged := get_dragged_weapon(data)
	if dragged == null:
		return false
	var reason := str(drop_check.call(self, dragged)) if drop_check.is_valid() else ""
	_drop_state = DropState.VALID if reason == "" else DropState.INVALID
	hovered.emit(self, dragged, reason, true)
	queue_redraw()
	# Si accetta comunque il rilascio: se non è valido il menu mostra la ragione.
	return true


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	_drop_state = DropState.NONE
	queue_redraw()
	var dragged := get_dragged_weapon(data)
	if dragged != null:
		drop_requested.emit(self, dragged)


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed:
		return
	if click.button_index == MOUSE_BUTTON_LEFT and click.double_click:
		activated.emit(self)
		accept_event()
	elif click.button_index == MOUSE_BUTTON_RIGHT:
		secondary_activated.emit(self)
		accept_event()


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		_drop_state = DropState.NONE
		queue_redraw()


static func get_dragged_weapon(data: Variant) -> WeaponInstance:
	if data is Dictionary and (data as Dictionary).has(DRAG_KEY):
		return (data as Dictionary)[DRAG_KEY] as WeaponInstance
	return null


func _on_mouse_entered() -> void:
	_hover = true
	queue_redraw()
	if not get_viewport().gui_is_dragging():
		hovered.emit(self, weapon, "", false)


func _on_mouse_exited() -> void:
	_hover = false
	_drop_state = DropState.NONE
	queue_redraw()
	unhovered.emit(self)


func _draw() -> void:
	var font := get_theme_default_font()
	var caption_height := 18.0 if show_caption else 0.0
	var box := Rect2(Vector2.ZERO, size - Vector2(0.0, caption_height))
	var border := frame_color
	match _drop_state:
		DropState.VALID:
			border = valid_color
		DropState.INVALID:
			border = invalid_color
		_:
			if _hover:
				border = hover_color
	draw_rect(box, Color(0.08, 0.06, 0.09, 0.95))
	draw_rect(box, border, false, 3.0 if _drop_state != DropState.NONE else 2.0)
	var icon_rect := box.grow(-box.size.x * 0.14)
	if weapon != null:
		WeaponIcon.draw(self, weapon.data, icon_rect, dimmed)
		# Pallini dei moduli inseriti, del loro colore.
		var modules := weapon.get_modules()
		for i in modules.size():
			var at := Vector2(box.end.x - 9.0 - i * 13.0, box.end.y - 9.0)
			draw_circle(at, 5.0, modules[i].data.growth_color)
			draw_arc(at, 5.0, 0.0, TAU, 16, Color.BLACK, 1.0, true)
	else:
		# Casella vuota: un "+" tenue che invita al rilascio.
		var c := box.get_center()
		var arm := box.size.x * 0.12
		var faint := Color(border, 0.5)
		draw_line(c - Vector2(arm, 0), c + Vector2(arm, 0), faint, 2.0)
		draw_line(c - Vector2(0, arm), c + Vector2(0, arm), faint, 2.0)
	if badge != "":
		draw_string(font, Vector2(5.0, 15.0), badge, HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 10.0, 11, hover_color)
	if caption_height > 0.0:
		var text := caption
		if text == "":
			text = weapon.get_display_name() if weapon != null else empty_caption
		_draw_fitted(font, text, Vector2(0.0, size.y - 4.0), size.x, Color(1, 1, 1, 0.85))


## Scrive il testo rimpicciolendolo fino a farlo stare; se non basta, lo accorcia con "…".
func _draw_fitted(font: Font, text: String, at: Vector2, width: float, color: Color) -> void:
	var font_size := 12
	while font_size > 9 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width - 4.0:
		font_size -= 1
	var shown := text
	while shown.length() > 3 and font.get_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > width - 4.0:
		shown = shown.substr(0, shown.length() - 2) + "…"
	draw_string(font, at, shown, HORIZONTAL_ALIGNMENT_CENTER, width, font_size, color)
