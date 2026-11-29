class_name KnockbackComponent
extends Node
## Spostamenti subiti da un CharacterBody3D (manichini, nemici futuri):
##   spinta (knockback del payload), attrazione verso chi colpisce
##   (PULL_TO_SOURCE) o verso un punto (PULL_TO_POINT), lancio (LAUNCH).
## Durante un lancio il corpo è un proiettile: colpisce una volta ogni altro
## bersaglio che urta, con un payload derivato da quello del lancio.
## Oltre wall_slam_min_speed, l'urto contro un muro (layer 1) infligge il
## wall_slam_damage del colpo che ha causato lo spostamento.
## Un bersaglio immobilizzato (status con roots) ignora spinte, attrazioni e lanci.
##
## Il proprietario chiama apply() quando riceve un colpo, step() prima di
## move_and_slide() e after_move() subito dopo.

signal wall_slammed(damage: float)
signal launch_ended(at: Vector3)

@export var body: CharacterBody3D
@export var health: HealthComponent
@export var status: StatusEffectComponent
## La hurtbox del corpo stesso (esclusa dai colpi del corpo lanciato).
@export var hurtbox: Hurtbox
## Moltiplicatore di tutte le spinte ricevute (0 = immobile).
@export_range(0.0, 3.0, 0.05) var knockback_scale: float = 1.0
@export_range(0.0, 200.0, 1.0, "suffix:m/s²") var friction: float = 28.0
@export_range(0.5, 40.0, 0.5, "suffix:m/s") var pull_speed: float = 16.0
## L'attrazione si ferma a questa distanza dal punto.
@export_range(0.0, 5.0, 0.05, "suffix:m") var pull_stop_distance: float = 1.3
@export_range(0.5, 40.0, 0.5, "suffix:m/s") var wall_slam_min_speed: float = 6.0
@export_range(0.05, 3.0, 0.05, "suffix:s") var launch_duration: float = 0.45
@export_range(0.1, 3.0, 0.05, "suffix:m") var launch_hit_radius: float = 0.9
@export_flags_3d_physics var wall_mask: int = 1

var velocity: Vector3 = Vector3.ZERO
var is_launched: bool = false

var _pull_point: Vector3
var _pull_remaining: float = 0.0
var _launch_time: float = 0.0
var _launch_payload: HitPayload
var _launch_hit: Array[Hurtbox] = []
var _slam_damage: float = 0.0
var _slam_done: bool = true
var _speed_before_move: float = 0.0


func _ready() -> void:
	if body == null:
		body = get_parent() as CharacterBody3D


func is_busy() -> bool:
	return is_launched or _pull_remaining > 0.0 or velocity.length_squared() > 0.01


func apply(payload: HitPayload) -> void:
	if status != null and status.is_rooted():
		return
	_slam_damage = payload.wall_slam_damage
	_slam_done = _slam_damage <= 0.0
	var push := Vector3(payload.knockback.x, 0.0, payload.knockback.z) * knockback_scale
	if status != null:
		push *= status.get_move_speed_multiplier()
	match payload.displacement:
		AttackData.Displacement.PULL_TO_SOURCE:
			var source := payload.source as Node3D
			_start_pull(source.global_position if source != null else payload.position, payload.displacement_strength)
		AttackData.Displacement.PULL_TO_POINT:
			_start_pull(payload.displacement_point, payload.displacement_strength)
		AttackData.Displacement.LAUNCH:
			_start_launch(payload)
		_:
			velocity += push


## Velocità orizzontale da usare in questo frame.
func step(delta: float) -> Vector3:
	if status != null and status.is_rooted():
		velocity = Vector3.ZERO
		_pull_remaining = 0.0
		if is_launched:
			_end_launch()
	if is_launched:
		_launch_time -= delta
		_hit_while_launched()
		if _launch_time <= 0.0:
			_end_launch()
		return velocity
	if _pull_remaining > 0.0:
		var to_point := _pull_point - body.global_position
		to_point.y = 0.0
		var distance := to_point.length()
		if distance <= pull_stop_distance:
			_pull_remaining = 0.0
			return Vector3.ZERO
		var step_length := minf(pull_speed * delta, minf(_pull_remaining, distance - pull_stop_distance))
		_pull_remaining -= step_length
		return to_point / distance * (step_length / delta)
	velocity = velocity.move_toward(Vector3.ZERO, friction * delta)
	return velocity


## Da chiamare subito prima di move_and_slide() con la velocità che si userà.
func before_move(horizontal: Vector3) -> void:
	_speed_before_move = horizontal.length()


## Da chiamare subito dopo move_and_slide(): urti contro i muri.
func after_move() -> void:
	if _slam_done or _speed_before_move < wall_slam_min_speed:
		return
	for i in body.get_slide_collision_count():
		var collider := body.get_slide_collision(i).get_collider() as CollisionObject3D
		if collider != null and collider.collision_layer & wall_mask:
			_slam_done = true
			if health != null:
				health.take_damage(_slam_damage, DamageType.Type.PHYSICAL)
			wall_slammed.emit(_slam_damage)
			velocity = -velocity * 0.25
			if is_launched:
				_end_launch()
			return


func _start_pull(point: Vector3, strength: float) -> void:
	_pull_point = point
	_pull_remaining = maxf(strength, 0.0)
	velocity = Vector3.ZERO


func _start_launch(payload: HitPayload) -> void:
	var direction := Vector3(payload.knockback.x, 0.0, payload.knockback.z)
	if direction.length_squared() < 0.0001:
		var source := payload.source as Node3D
		direction = body.global_position - (source.global_position if source != null else payload.position)
		direction.y = 0.0
	direction = direction.normalized()
	velocity = direction * payload.displacement_strength
	is_launched = true
	_launch_time = launch_duration
	_launch_payload = payload
	_launch_hit.clear()
	if hurtbox != null:
		_launch_hit.append(hurtbox)


## Il corpo lanciato colpisce una volta ciascun bersaglio che urta (query fisica sul layer 4).
func _hit_while_launched() -> void:
	if _launch_payload == null or _launch_payload.launch_hit_damage <= 0.0:
		return
	var shape := SphereShape3D.new()
	shape.radius = launch_hit_radius
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, body.global_position + Vector3(0.0, 0.9, 0.0))
	query.collide_with_areas = true
	query.collide_with_bodies = false
	query.collision_mask = CombatTeam.hurtbox_mask(_launch_payload.team)
	for hit: Dictionary in body.get_world_3d().direct_space_state.intersect_shape(query, 16):
		var other := hit["collider"] as Hurtbox
		if other == null or _launch_hit.has(other) or not other.can_be_hit():
			continue
		_launch_hit.append(other)
		var derived := HitPayload.new()
		derived.damage = _launch_payload.launch_hit_damage
		derived.damage_type = DamageType.Type.PHYSICAL
		derived.knockback = velocity.normalized() * 6.0
		derived.source = _launch_payload.source
		derived.source_status = _launch_payload.source_status
		derived.source_health = _launch_payload.source_health
		derived.team = _launch_payload.team
		derived.resolved = _launch_payload.resolved
		derived.run = _launch_payload.run
		derived.position = other.global_position
		derived.primary = false
		derived.hitstop = 0.03
		derived.screen_shake = 0.15
		if other.receive_hit(derived) and derived.run != null:
			derived.run.report_hit(other, derived)


func _end_launch() -> void:
	is_launched = false
	velocity *= 0.2
	var at := body.global_position
	launch_ended.emit(at)
	if _launch_payload != null and _launch_payload.run != null:
		for spawn: ResolvedSpawn in _launch_payload.launch_end_spawns:
			_launch_payload.run.spawn_resolved(spawn, at, _launch_payload.run.direction)
	_launch_payload = null
