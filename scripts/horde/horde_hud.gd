class_name HordeHud
extends CanvasLayer
## HUD della stanza dell'orda: tempo, livello, uccisioni, nemici vivi, record,
## conto alla rovescia e avviso di ondata. Contiene anche il pannello di fine
## partita (in pausa) con "Riprova" e "Torna all'arena". Costruito in codice.

signal retry_pressed
signal return_pressed

@export var warning_color: Color = Color(1.0, 0.35, 0.25)

var _stats: Label
var _center: Label
var _game_over: PanelContainer
var _game_over_text: Label
var _center_left: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 5
	_stats = Label.new()
	_stats.position = Vector2(-20.0, 16.0)
	_stats.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_stats.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_stats.add_theme_font_size_override("font_size", 22)
	_stats.add_theme_constant_override("outline_size", 6)
	add_child(_stats)
	_center = Label.new()
	_center.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_center.position.y = 120.0
	_center.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_center.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_center.add_theme_font_size_override("font_size", 48)
	_center.add_theme_color_override("font_color", warning_color)
	_center.add_theme_constant_override("outline_size", 10)
	add_child(_center)
	_build_game_over()


func update_stats(time: float, level: int, kills: int, alive: int, records: Dictionary) -> void:
	_stats.text = "Tempo %s   Livello %d\nUccisioni %d   Nemici %d\nRecord: %s, %d uccisioni" % [
		format_time(time), level, kills, alive, format_time(float(records["best_time"])), int(records["best_kills"])]


func show_center(text: String, seconds: float) -> void:
	_center.text = text
	_center_left = seconds
	_center.visible = true


func _process(delta: float) -> void:
	if _center_left > 0.0:
		_center_left -= delta
		if _center_left <= 0.0:
			_center.visible = false


func show_game_over(time: float, kills: int, level: int, records: Dictionary, new_record: bool) -> void:
	_game_over_text.text = "SEI MORTO\n\nSopravvissuto: %s\nUccisioni: %d\nLivello massimo: %d\n\nRecord: %s · %d uccisioni · livello %d%s" % [
		format_time(time), kills, level, format_time(float(records["best_time"])), int(records["best_kills"]),
		int(records["best_level"]), "\nNUOVO RECORD!" if new_record else ""]
	_game_over.visible = true


func hide_game_over() -> void:
	_game_over.visible = false


func is_game_over_visible() -> bool:
	return _game_over.visible


static func format_time(seconds: float) -> String:
	var total := floori(seconds)
	return "%d:%02d" % [floori(total / 60.0), total % 60]


func _build_game_over() -> void:
	_game_over = PanelContainer.new()
	_game_over.set_anchors_preset(Control.PRESET_CENTER)
	_game_over.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_game_over.grow_vertical = Control.GROW_DIRECTION_BOTH
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.02, 0.03, 0.95)
	style.border_color = warning_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(24)
	_game_over.add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	_game_over_text = Label.new()
	_game_over_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_game_over_text.add_theme_font_size_override("font_size", 22)
	column.add_child(_game_over_text)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 20)
	var retry := Button.new()
	retry.text = "Riprova"
	retry.pressed.connect(func() -> void: retry_pressed.emit())
	var back := Button.new()
	back.text = "Torna all'arena"
	back.pressed.connect(func() -> void: return_pressed.emit())
	buttons.add_child(retry)
	buttons.add_child(back)
	column.add_child(buttons)
	_game_over.add_child(column)
	_game_over.visible = false
	add_child(_game_over)
