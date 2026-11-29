class_name PlayerMovement
extends Node
## Locomozione: accelerazione, frenata, gravità e rotazione verso un bersaglio.
## Non muove nulla da solo: calcola velocità e rotazioni che il Player applica.

@export_range(0.0, 30.0, 0.1, "suffix:m/s") var max_speed: float = 7.0
## Quanto velocemente si raggiunge la velocità massima.
@export_range(0.0, 300.0, 1.0, "suffix:m/s²") var acceleration: float = 70.0
## Quanto velocemente ci si ferma senza input.
@export_range(0.0, 300.0, 1.0, "suffix:m/s²") var deceleration: float = 55.0
## Accelerazione quando si inverte la direzione (più alta = cambi di direzione più secchi).
@export_range(0.0, 400.0, 1.0, "suffix:m/s²") var turn_acceleration: float = 110.0
## Rapidità della rotazione verso il cursore (più alto = quasi istantaneo).
@export_range(0.0, 100.0, 0.5) var turn_speed: float = 28.0
@export_range(0.0, 5.0, 0.05) var gravity_multiplier: float = 1.0

var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))


## Nuova velocità orizzontale data la direzione desiderata.
func compute_velocity(current: Vector3, wish_direction: Vector3, speed_multiplier: float, delta: float) -> Vector3:
	var horizontal := Vector3(current.x, 0.0, current.z)
	var target := wish_direction * max_speed * speed_multiplier
	var rate := deceleration
	if wish_direction.length_squared() > 0.0001:
		# Se la direzione desiderata è opposta a quella attuale si usa turn_acceleration.
		var opposing := horizontal.length_squared() > 0.01 and horizontal.dot(target) < 0.0
		rate = turn_acceleration if opposing else acceleration
	return horizontal.move_toward(target, rate * delta)


func compute_vertical(current_y: float, on_floor: bool, delta: float) -> float:
	if on_floor:
		return 0.0
	return current_y - _gravity * gravity_multiplier * delta


## Ruota gradualmente body (attorno a Y) verso direction.
func rotate_toward(body: Node3D, direction: Vector3, delta: float) -> void:
	if direction.length_squared() < 0.0001:
		return
	var weight := 1.0 - exp(-turn_speed * delta)
	body.rotation.y = lerp_angle(body.rotation.y, yaw_from_direction(direction), weight)


## Angolo Y per cui il -Z del nodo punta verso direction.
static func yaw_from_direction(direction: Vector3) -> float:
	return atan2(-direction.x, -direction.z)
