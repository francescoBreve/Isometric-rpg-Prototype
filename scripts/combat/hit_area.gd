class_name HitArea
extends SpawnCarrier
## Area di danno: esplosione istantanea (EXPLOSION, un colpo per bersaglio) o
## zona persistente (HIT_AREA, colpi a intervalli). Alla fine genera i suoi
## end_spawns (ancoraggio AREA_END). L'aspetto dipende da visual_style.
## Con follow_source segue il giocatore; con source_damage_taken_multiplier < 1
## protegge il giocatore finché ci sta dentro (vedi Player).

const PROTECTIVE_GROUP := &"protective_areas"

@export_range(0.0, 2.0, 0.01, "suffix:s") var fade_time: float = 0.25

var _time: float = 0.0
var _ended: bool = false
var _visual: Node3D
var _material: StandardMaterial3D


func _on_setup() -> void:
	match spawn.area_shape:
		AttackSpawn.AreaShape.SPHERE:
			hitbox.configure_sphere(spawn.radius, Vector3(0.0, spawn.height * 0.5, 0.0))
		AttackSpawn.AreaShape.BOX:
			hitbox.configure_box(spawn.box_size, Vector3(0.0, spawn.box_size.y * 0.5, -spawn.box_size.z * 0.5))
		_:
			hitbox.configure_cylinder(spawn.radius, spawn.height, Vector3(0.0, spawn.height * 0.5, 0.0))
	var interval := spawn.hit_interval if spawn.kind == AttackSpawn.Kind.HIT_AREA else 0.0
	hitbox.activate(interval)
	if spawn.source_damage_taken_multiplier < 1.0:
		add_to_group(PROTECTIVE_GROUP)
	_build_visual()


## true se il punto (a terra) è dentro l'area (per le aree protettive).
func contains_point(point: Vector3) -> bool:
	var flat := Vector3(point.x - global_position.x, 0.0, point.z - global_position.z)
	if spawn.area_shape == AttackSpawn.AreaShape.BOX:
		var local := global_basis.inverse() * flat
		return absf(local.x) <= spawn.box_size.x * 0.5 and local.z <= 0.0 and local.z >= -spawn.box_size.z
	return flat.length() <= spawn.radius


func _physics_process(delta: float) -> void:
	if _ended or spawn == null:
		return
	_time += delta
	if spawn.follow_source and run != null and is_instance_valid(run.source):
		var at := run.source.global_position
		global_position = Vector3(at.x, global_position.y, at.z)
	if _time >= spawn.duration:
		_end()


func _on_hitbox_hit(hurtbox: Hurtbox) -> void:
	var knock := direction
	if spawn.knockback_mode == AttackData.KnockbackMode.RADIAL:
		knock = _radial_from(global_position, hurtbox.global_position)
	_deliver(hurtbox, knock)


func _end() -> void:
	_ended = true
	remove_from_group(PROTECTIVE_GROUP)
	hitbox.deactivate()
	_spawn_end_spawns(global_position)
	var tween := create_tween()
	tween.tween_property(_material, "albedo_color:a", 0.0, fade_time)
	tween.tween_callback(queue_free)


func _build_visual() -> void:
	_material = make_material(spawn.color)
	_visual = Node3D.new()
	add_child(_visual)
	var r := spawn.radius
	var appear := minf(spawn.duration, 0.12)
	match spawn.visual_style:
		AttackSpawn.VisualStyle.RING:
			var ring := TorusMesh.new()
			ring.inner_radius = r * 0.78
			ring.outer_radius = r
			_add_mesh(ring, Vector3(0.0, 0.15, 0.0), Vector3(1.0, 0.12, 1.0))
			_pop(Vector3.ONE * 0.3, Vector3.ONE, appear)
		AttackSpawn.VisualStyle.POOL:
			var disc := CylinderMesh.new()
			disc.top_radius = r
			disc.bottom_radius = r
			disc.height = 0.04
			_add_mesh(disc, Vector3(0.0, 0.03, 0.0), Vector3.ONE)
			_pop(Vector3(0.2, 1.0, 0.2), Vector3.ONE, 0.2)
			var bubbles := make_particles(spawn.color, 16, 0.8, 0.07)
			bubbles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
			bubbles.emission_sphere_radius = r * 0.8
			bubbles.direction = Vector3.UP
			bubbles.gravity = Vector3.ZERO
			bubbles.initial_velocity_min = 0.3
			bubbles.initial_velocity_max = 0.9
			bubbles.scale = Vector3(1.0, 0.1, 1.0)
			_visual.add_child(bubbles)
		AttackSpawn.VisualStyle.SPIKES:
			var spikes := 7
			for i in spikes:
				var cone := CylinderMesh.new()
				cone.top_radius = 0.0
				cone.bottom_radius = 0.18
				cone.height = 1.1
				var angle := TAU * float(i) / spikes
				var at := Vector3(cos(angle), 0.0, sin(angle)) * r * 0.6
				_add_mesh(cone, at + Vector3(0.0, 0.55, 0.0), Vector3.ONE)
			_pop(Vector3(1.0, 0.05, 1.0), Vector3.ONE, appear)
		AttackSpawn.VisualStyle.LINE:
			var strip := BoxMesh.new()
			strip.size = Vector3(spawn.box_size.x, 0.05, spawn.box_size.z)
			_add_mesh(strip, Vector3(0.0, 0.03, -spawn.box_size.z * 0.5), Vector3.ONE)
			var flames := make_particles(spawn.color, 30, 0.6, 0.1)
			flames.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			flames.emission_box_extents = Vector3(spawn.box_size.x * 0.5, 0.05, spawn.box_size.z * 0.5)
			flames.position = Vector3(0.0, 0.1, -spawn.box_size.z * 0.5)
			flames.direction = Vector3.UP
			flames.gravity = Vector3(0.0, 1.5, 0.0)
			flames.initial_velocity_min = 0.4
			flames.initial_velocity_max = 1.2
			_visual.add_child(flames)
		_:
			# BURST (e ORB/CRESCENT usati per un'area): sfera che si espande.
			var sphere := SphereMesh.new()
			sphere.radius = r
			sphere.height = r * 2.0
			_add_mesh(sphere, Vector3(0.0, spawn.height * 0.5, 0.0), Vector3.ONE)
			_pop(Vector3.ONE * 0.25, Vector3.ONE, appear)


func _add_mesh(mesh: Mesh, at: Vector3, mesh_scale: Vector3) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = _material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.position = at
	instance.scale = mesh_scale
	_visual.add_child(instance)


func _pop(from: Vector3, to: Vector3, time: float) -> void:
	_visual.scale = from
	var tween := create_tween()
	tween.tween_property(_visual, "scale", to, maxf(time, 0.01)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
