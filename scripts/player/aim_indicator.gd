class_name AimIndicator
extends Node3D
## Indicatore di mira: un anello a terra sotto il cursore e una freccia attorno
## al personaggio che punta sempre verso il punto mirato.

@export var input_component: PlayerInput
## Altezza sopra il piano di mira per evitare lo z-fighting col pavimento.
@export var ground_offset: float = 0.03

@onready var _marker: Node3D = $Marker
@onready var _arrow: Node3D = $Arrow


func _ready() -> void:
	# Il marker vive nello spazio del mondo, non segue la rotazione del giocatore.
	_marker.top_level = true


func _process(_delta: float) -> void:
	if input_component == null or not input_component.has_aim:
		_marker.visible = false
		return
	_marker.visible = true
	_marker.global_position = input_component.aim_point + Vector3(0.0, ground_offset, 0.0)
	var dir := input_component.get_aim_direction(global_position)
	if dir != Vector3.ZERO:
		_arrow.global_rotation = Vector3(0.0, PlayerMovement.yaw_from_direction(dir), 0.0)
