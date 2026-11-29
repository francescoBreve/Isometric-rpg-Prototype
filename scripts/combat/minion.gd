class_name Minion
extends SpawnCarrier
## Evocazione alleata con un'IA minima: cerca il nemico più vicino entro
## minion_search_radius (query fisica), lo raggiunge, gli si attacca e lo colpisce
## ogni hit_interval per minion_attach_duration, poi scompare. Scompare anche a
## fine minion_lifetime. Al massimo minion_max_alive evocazioni vive per tipo:
## oltre, si toglie la più vecchia. Ha un'area sul layer "allies" (6).

const GROUP_PREFIX := "minion_"
## Tutte le evocazioni vive, di ogni tipo (HUD di debug).
const ALL_GROUP := &"minions_all"

static var _spawn_counter: int = 0

@export_range(0.1, 2.0, 0.05, "suffix:m") var attach_distance: float = 0.7
@export_range(0.1, 2.0, 0.05, "suffix:s") var retarget_interval: float = 0.3

var target: Hurtbox
var attached: bool = false

var _life: float = 0.0
var _attach_time: float = 0.0
var _tick: float = 0.0
var _retarget: float = 0.0
var _visual: Node3D
var _dying: bool = false


func _on_setup() -> void:
	team = CombatTeam.Team.ALLY if run.team == CombatTeam.Team.PLAYER else run.team
	_spawn_counter += 1
	set_meta(&"order", _spawn_counter)
	_enforce_limit()
	add_to_group(get_group_name())
	add_to_group(ALL_GROUP)
	_build_body()


func get_group_name() -> StringName:
	return StringName(GROUP_PREFIX + str(spawn.minion_type))


func _physics_process(delta: float) -> void:
	if _dying or spawn == null:
		return
	_life += delta
	if _life >= spawn.minion_lifetime:
		_die()
		return
	if attached:
		if target == null or not is_instance_valid(target) or not target.can_be_hit():
			_die()
			return
		global_position = Vector3(target.global_position.x, global_position.y, target.global_position.z) + Vector3(0.3, 1.4, 0.0)
		_attach_time += delta
		_tick -= delta
		if _tick <= 0.0:
			_tick = maxf(spawn.hit_interval, 0.2)
			_deliver(target, Vector3.ZERO)
		if _attach_time >= spawn.minion_attach_duration:
			_die()
		return
	_retarget -= delta
	if target == null or not is_instance_valid(target) or not target.can_be_hit() or _retarget <= 0.0:
		_retarget = retarget_interval
		target = _find_target()
	if target == null:
		return
	var to_target := target.global_position - global_position
	to_target.y = 0.0
	var distance := to_target.length()
	if distance <= attach_distance:
		attached = true
		_tick = 0.0
		return
	var step := to_target / distance * minf(spawn.minion_speed * delta, distance)
	global_position += step
	global_rotation = Vector3(0.0, PlayerMovement.yaw_from_direction(to_target), 0.0)
	_visual.position.y = 0.25 + absf(sin(_life * 14.0)) * 0.12


func _find_target() -> Hurtbox:
	var best: Hurtbox = null
	var best_distance := INF
	for candidate: Hurtbox in _query_hurtboxes(global_position + Vector3.UP, spawn.minion_search_radius):
		var distance := candidate.global_position.distance_to(global_position)
		if distance < best_distance:
			best_distance = distance
			best = candidate
	return best


func _enforce_limit() -> void:
	var alive: Array[Minion] = []
	for node: Node in get_tree().get_nodes_in_group(get_group_name()):
		var other := node as Minion
		if other != null and not other._dying:
			alive.append(other)
	alive.sort_custom(func(a: Minion, b: Minion) -> bool: return int(a.get_meta(&"order")) < int(b.get_meta(&"order")))
	while alive.size() >= spawn.minion_max_alive:
		alive.pop_front()._die()


func _die() -> void:
	if _dying:
		return
	_dying = true
	remove_from_group(get_group_name())
	remove_from_group(ALL_GROUP)
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector3.ONE * 0.05, 0.15)
	tween.tween_callback(queue_free)


func _build_body() -> void:
	_visual = Node3D.new()
	_visual.position.y = 0.25
	add_child(_visual)
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.14
	capsule.height = 0.5
	body.mesh = capsule
	body.rotation = Vector3(deg_to_rad(90.0), 0.0, 0.0)
	body.material_override = make_material(spawn.color)
	_visual.add_child(body)
	for i in 3:
		var bump := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.08
		sphere.height = 0.16
		bump.mesh = sphere
		bump.position = Vector3(0.0, 0.1, -0.15 + i * 0.15)
		bump.material_override = make_material(spawn.color.lightened(0.3))
		_visual.add_child(bump)
	# Corpo sul layer "allies": ci si potranno appoggiare i nemici futuri.
	var ally_body := Area3D.new()
	ally_body.collision_layer = CombatTeam.ALLY_LAYER
	ally_body.collision_mask = 0
	ally_body.monitoring = false
	var shape := CollisionShape3D.new()
	var sphere_shape := SphereShape3D.new()
	sphere_shape.radius = 0.3
	shape.shape = sphere_shape
	ally_body.add_child(shape)
	add_child(ally_body)
