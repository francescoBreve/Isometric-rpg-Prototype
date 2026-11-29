class_name Projectile
extends SpawnCarrier
## Proiettile: vola dritto, colpisce i bersagli della squadra avversaria
## (perforazione), si ferma contro i muri (layer 1) o a fine gittata, e allora
## genera i suoi end_spawns (ancoraggio PROJECTILE_END). Durante il volo genera
## i path_spawns (PROJECTILE_PATH). Può essere riflesso (cambia squadra e
## direzione) e distrutto da un proiettile con destroys_enemy_projectiles.

const GROUP := &"projectiles"

@export_flags_3d_physics var wall_mask: int = 1
@export_range(0.0, 1.0, 0.01, "suffix:s") var fade_time: float = 0.08

var _traveled: float = 0.0
var _hits: int = 0
var _done: bool = false
## ResolvedSpawn -> secondi al prossimo spawn lungo il percorso.
var _path_timers: Dictionary = {}
var _mesh_material: StandardMaterial3D
var _last_hit: Hurtbox


func _on_setup() -> void:
	add_to_group(GROUP)
	hitbox.configure_sphere(spawn.projectile_radius)
	hitbox.activate(0.0)
	for path_spawn: ResolvedSpawn in spawn.path_spawns:
		_path_timers[path_spawn] = path_spawn.repeat_interval * 0.5
	_build_visual()


func _physics_process(delta: float) -> void:
	if _done or spawn == null:
		return
	var step := direction * spawn.speed * delta
	var from := global_position
	var query := PhysicsRayQueryParameters3D.create(from, from + step, wall_mask)
	var wall := get_world_3d().direct_space_state.intersect_ray(query)
	if not wall.is_empty():
		global_position = wall["position"]
		_end()
		return
	global_position = from + step
	_traveled += step.length()
	for path_spawn: ResolvedSpawn in _path_timers.keys():
		var remaining := float(_path_timers[path_spawn]) - delta
		if remaining <= 0.0:
			remaining += path_spawn.repeat_interval
			run.spawn_resolved(path_spawn, Vector3(global_position.x, _ground_y(), global_position.z), direction)
		_path_timers[path_spawn] = remaining
	if spawn.destroys_enemy_projectiles:
		_destroy_enemy_projectiles()
	if _traveled >= spawn.max_range:
		_end()


func _on_hitbox_hit(hurtbox: Hurtbox) -> void:
	if _done:
		return
	var knock := direction
	if spawn.knockback_mode == AttackData.KnockbackMode.RADIAL:
		knock = _radial_from(global_position, hurtbox.global_position)
	var progress := _traveled / spawn.max_range if spawn.max_range > 0.0 else 0.0
	if _deliver(hurtbox, knock, progress):
		_hits += 1
		_last_hit = hurtbox
		if _hits > spawn.pierce:
			_end()


## Riflesso (parata perfetta): passa alla squadra indicata e riparte verso new_direction.
func reflect(new_team: CombatTeam.Team, new_direction: Vector3, new_source: Node3D) -> void:
	team = new_team
	direction = Vector3(new_direction.x, 0.0, new_direction.z).normalized()
	_traveled = 0.0
	_hits = 0
	global_rotation = Vector3(0.0, PlayerMovement.yaw_from_direction(direction), 0.0)
	hitbox.collision_mask = CombatTeam.hurtbox_mask(team)
	hitbox.activate(0.0)
	if run != null:
		# Un nuovo AttackRun con la stessa risoluzione: i colpi riflessi contano per chi riflette.
		run = AttackRun.new(run.resolved, new_source, run.spawner, direction, new_team)
	if _mesh_material != null:
		_mesh_material.albedo_color = Color(1.0, 1.0, 1.0, 0.95)


## Distrutto da un altro proiettile.
func destroy() -> void:
	if _done:
		return
	_done = true
	hitbox.deactivate()
	queue_free()


func _destroy_enemy_projectiles() -> void:
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		var other := node as Projectile
		if other == null or other == self or other._done or not CombatTeam.are_hostile(team, other.team):
			continue
		if other.global_position.distance_to(global_position) <= spawn.projectile_radius + other.spawn.projectile_radius:
			other.destroy()


func _end() -> void:
	if _done:
		return
	_done = true
	hitbox.deactivate()
	_spawn_end_spawns(global_position, _last_hit)
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector3.ONE * 0.1, fade_time)
	tween.tween_callback(queue_free)


func _build_visual() -> void:
	var mesh_instance := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = spawn.projectile_radius
	sphere.height = spawn.projectile_radius * 2.0
	mesh_instance.mesh = sphere
	_mesh_material = make_material(spawn.color)
	mesh_instance.material_override = _mesh_material
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if spawn.visual_style == AttackSpawn.VisualStyle.CRESCENT:
		# Fendente volante: un'ellisse piatta e larga.
		mesh_instance.scale = Vector3(2.6, 0.25, 0.9)
	elif spawn.visual_style == AttackSpawn.VisualStyle.LINE:
		# Ago/spina: allungato nella direzione di volo.
		mesh_instance.scale = Vector3(0.45, 0.45, 2.4)
	add_child(mesh_instance)
	var trail := make_particles(spawn.color, 24, 0.3, spawn.projectile_radius * 0.45)
	trail.local_coords = false
	trail.gravity = Vector3.ZERO
	trail.initial_velocity_min = 0.2
	trail.initial_velocity_max = 0.8
	trail.spread = 180.0
	add_child(trail)
