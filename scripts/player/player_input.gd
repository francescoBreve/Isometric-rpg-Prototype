class_name PlayerInput
extends Node
## Unico punto in cui il giocatore legge l'input.
##
## Espone al resto del codice solo dati astratti:
##   - move_direction: direzione di movimento nel mondo, già relativa alla camera;
##   - aim_point / aim_direction: dove si sta mirando;
##   - i segnali attack_pressed / dash_pressed.
## Per aggiungere il gamepad basta aggiungere gli eventi nell'Input Map (il
## movimento usa già Input.get_vector) e un'altra sorgente di mira in
## _update_aim() (es. stick destro -> aim_direction): nessun altro script cambia.

signal attack_pressed(kind: AttackData.Kind)
## Rilascio del tasto d'attacco (attacchi a pressione prolungata).
signal attack_released(kind: AttackData.Kind)
signal dash_pressed

## Altezza del piano di mira rispetto ai piedi del personaggio.
@export var aim_plane_offset: float = 0.0

## Direzione di movimento (piano XZ, lunghezza 0..1).
var move_direction: Vector3 = Vector3.ZERO
## Input grezzo in coordinate schermo (x destra, y giù), già normalizzato in diagonale.
var move_vector: Vector2 = Vector2.ZERO
var aim_point: Vector3 = Vector3.ZERO
var has_aim: bool = false
## Per test e strumenti (e un domani per una mira assistita): se attivo, la mira
## usa aim_override_point invece del mouse.
var use_aim_override: bool = false
var aim_override_point: Vector3 = Vector3.ZERO


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack_light"):
		attack_pressed.emit(AttackData.Kind.LIGHT)
	elif event.is_action_pressed("attack_heavy"):
		attack_pressed.emit(AttackData.Kind.HEAVY)
	elif event.is_action_pressed("dash"):
		dash_pressed.emit()
	elif event.is_action_released("attack_light"):
		attack_released.emit(AttackData.Kind.LIGHT)
	elif event.is_action_released("attack_heavy"):
		attack_released.emit(AttackData.Kind.HEAVY)


## true se il tasto d'attacco di quel tipo è tenuto premuto.
func is_attack_held(kind: AttackData.Kind) -> bool:
	return Input.is_action_pressed("attack_light" if kind == AttackData.Kind.LIGHT else "attack_heavy")


## Da chiamare una volta per frame fisico, prima di leggere i dati.
func update(origin: Vector3) -> void:
	var camera := get_viewport().get_camera_3d()
	# get_vector limita la lunghezza a 1: in diagonale non si va più veloci.
	move_vector = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	move_direction = _screen_to_world(move_vector, camera)
	_update_aim(origin, camera)


## Direzione di mira sul piano XZ; ZERO se il cursore è esattamente sul personaggio.
func get_aim_direction(origin: Vector3) -> Vector3:
	if not has_aim:
		return Vector3.ZERO
	var dir := aim_point - origin
	dir.y = 0.0
	return dir.normalized() if dir.length_squared() > 0.0001 else Vector3.ZERO


func _screen_to_world(input: Vector2, camera: Camera3D) -> Vector3:
	if input == Vector2.ZERO:
		return Vector3.ZERO
	if camera == null:
		return Vector3(input.x, 0.0, input.y)
	var basis := camera.global_basis
	var forward := Vector3(-basis.z.x, 0.0, -basis.z.z).normalized()
	var right := Vector3(basis.x.x, 0.0, basis.x.z).normalized()
	# "su" sullo schermo (input.y negativo) = avanti della camera sul piano.
	return right * input.x - forward * input.y


func _update_aim(origin: Vector3, camera: Camera3D) -> void:
	if use_aim_override:
		has_aim = true
		aim_point = Vector3(aim_override_point.x, origin.y + aim_plane_offset, aim_override_point.z)
		return
	if camera == null:
		has_aim = false
		return
	# Piano matematico all'altezza del personaggio: funziona anche sopra buchi
	# e ostacoli, a differenza di un raycast fisico.
	var mouse := get_viewport().get_mouse_position()
	var plane := Plane(Vector3.UP, origin.y + aim_plane_offset)
	var hit: Variant = plane.intersects_ray(camera.project_ray_origin(mouse), camera.project_ray_normal(mouse))
	has_aim = hit != null
	if has_aim:
		aim_point = hit
