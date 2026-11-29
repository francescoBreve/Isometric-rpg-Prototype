class_name HordePortal
extends Area3D
## Portale organico: si attiva con `interact` (E) quando il giocatore è vicino.
## Con hold_time > 0 bisogna tenere premuto E (uscita dalla stanza: niente uscite
## accidentali in mezzo alla mischia). Mostra il suggerimento e l'avanzamento.

signal activated

@export var prompt: String = "E: Entra nell'orda"
## 0 = basta premere; > 0 = secondi da tenere premuto.
@export_range(0.0, 5.0, 0.1, "suffix:s") var hold_time: float = 0.0
@export var color: Color = Color(0.9, 0.15, 0.3)

var enabled: bool = true
var player_inside: bool = false
var hold_progress: float = 0.0

var _label: Label3D
var _ring: MeshInstance3D
var _material: StandardMaterial3D


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_build_visual()


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		player_inside = true


func _on_body_exited(body: Node3D) -> void:
	if body is Player:
		player_inside = false
		hold_progress = 0.0


func set_enabled(value: bool) -> void:
	enabled = value
	hold_progress = 0.0
	_material.albedo_color = Color(color, 0.85 if enabled else 0.2)


func _unhandled_input(event: InputEvent) -> void:
	if enabled and player_inside and hold_time <= 0.0 and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		activated.emit()


func _process(delta: float) -> void:
	_ring.rotate_y(delta * 0.8)
	_label.visible = enabled and player_inside
	if not enabled or not player_inside or hold_time <= 0.0:
		_label.text = prompt
		return
	if Input.is_action_pressed("interact"):
		hold_progress += delta
		if hold_progress >= hold_time:
			hold_progress = 0.0
			activated.emit()
	else:
		hold_progress = 0.0
	var steps := roundi(hold_progress / hold_time * 10.0)
	_label.text = "%s [%s%s]" % [prompt, "|".repeat(steps), ".".repeat(10 - steps)]


func _build_visual() -> void:
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 1.6
	cylinder.height = 2.0
	shape.shape = cylinder
	shape.position = Vector3(0.0, 1.0, 0.0)
	add_child(shape)
	_material = SpawnCarrier.make_material(Color(color, 0.85))
	_material.emission_enabled = true
	_material.emission = color
	_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.9
	torus.outer_radius = 1.25
	_ring.mesh = torus
	_ring.material_override = _material
	_ring.position = Vector3(0.0, 1.3, 0.0)
	_ring.rotation = Vector3(deg_to_rad(90.0), 0.0, 0.0)
	add_child(_ring)
	var base := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 1.4
	disc.bottom_radius = 1.5
	disc.height = 0.08
	base.mesh = disc
	base.material_override = _material
	base.position = Vector3(0.0, 0.04, 0.0)
	add_child(base)
	_label = Label3D.new()
	_label.text = prompt
	_label.position = Vector3(0.0, 2.9, 0.0)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.font_size = 44
	_label.outline_size = 10
	_label.pixel_size = 0.005
	_label.visible = false
	add_child(_label)
