class_name IsometricCamera
extends Camera3D
## Camera ortografica isometrica a angolo fisso (stile Hades).
## Segue il bersaglio con smorzamento e non ruota mai.

@export var target: Node3D
## Rotazione orizzontale della camera.
@export_range(-180.0, 180.0, 1.0, "suffix:°") var yaw_degrees: float = 45.0:
	set(value):
		yaw_degrees = value
		_apply_rotation()
## Inclinazione verso il basso.
@export_range(10.0, 89.0, 1.0, "suffix:°") var pitch_degrees: float = 55.0:
	set(value):
		pitch_degrees = value
		_apply_rotation()
## Ampiezza verticale inquadrata (proiezione ortografica).
@export_range(2.0, 60.0, 0.5, "suffix:m") var ortho_size: float = 17.0:
	set(value):
		ortho_size = value
		size = value
## Distanza dal punto inquadrato (in ortografica cambia solo il clipping).
@export_range(5.0, 200.0, 1.0, "suffix:m") var distance: float = 40.0
## Punto inquadrato rispetto all'origine del bersaglio.
@export var focus_offset: Vector3 = Vector3(0.0, 0.8, 0.0)
## Rapidità dell'inseguimento (più alto = più rigido).
@export_range(0.0, 50.0, 0.1) var follow_smoothing: float = 9.0

@export_group("Tremolio")
@export_range(0.0, 2.0, 0.01, "suffix:m") var shake_max_offset: float = 0.35
## Quanto trauma si smaltisce al secondo.
@export_range(0.0, 10.0, 0.1) var shake_decay: float = 3.0

var _focus: Vector3 = Vector3.ZERO
var _trauma: float = 0.0


func _ready() -> void:
	projection = PROJECTION_ORTHOGONAL
	size = ortho_size
	_apply_rotation()
	snap_to_target()


func _physics_process(delta: float) -> void:
	if target != null:
		var desired := target.global_position + focus_offset
		_focus = _focus.lerp(desired, 1.0 - exp(-follow_smoothing * delta))
	global_position = _focus + global_basis.z * distance
	_update_shake(delta)


func snap_to_target() -> void:
	if target != null:
		_focus = target.global_position + focus_offset
	global_position = _focus + global_basis.z * distance


## Aggiunge tremolio (0-1); l'intensità cresce col quadrato del trauma.
func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)


func _update_shake(delta: float) -> void:
	_trauma = maxf(_trauma - shake_decay * delta, 0.0)
	var intensity := _trauma * _trauma * shake_max_offset
	h_offset = randf_range(-1.0, 1.0) * intensity
	v_offset = randf_range(-1.0, 1.0) * intensity


func _apply_rotation() -> void:
	rotation = Vector3(deg_to_rad(-pitch_degrees), deg_to_rad(yaw_degrees), 0.0)
