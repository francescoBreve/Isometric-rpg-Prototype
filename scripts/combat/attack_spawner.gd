class_name AttackSpawner
extends Node
## Istanzia proiettili, aree, catene ed evocazioni nel mondo (ventaglio e copie incluse).
## Le scene di default per tipo si scelgono qui; un AttackSpawn può indicarne una propria.

@export var projectile_scene: PackedScene
@export var hit_area_scene: PackedScene
@export var explosion_scene: PackedScene
@export var chain_scene: PackedScene
@export var minion_scene: PackedScene


func spawn(run: AttackRun, resolved_spawn: ResolvedSpawn, ground_position: Vector3, forward: Vector3, origin_target: Hurtbox = null) -> void:
	var scene := _scene_for(resolved_spawn)
	if scene == null:
		push_warning("AttackSpawner: nessuna scena per lo spawn %s." % resolved_spawn.get_label())
		return
	var parent := get_tree().current_scene if get_tree().current_scene != null else get_tree().root
	var count := maxi(resolved_spawn.count, 1)
	for i in count:
		var angle := resolved_spawn.angle_offset_degrees
		if count > 1:
			var spread := resolved_spawn.spread_degrees
			# A 360° il ventaglio si chiude: copie equidistanti senza sovrapporre la prima e l'ultima.
			var last := float(count) if spread >= 359.0 else float(count - 1)
			angle += lerpf(-spread * 0.5, spread * 0.5, float(i) / last)
		var dir := forward.rotated(Vector3.UP, deg_to_rad(angle))
		var basis := Basis(Vector3.UP, PlayerMovement.yaw_from_direction(dir))
		var carrier := scene.instantiate() as SpawnCarrier
		if carrier == null:
			push_warning("AttackSpawner: la scena di %s non è uno SpawnCarrier." % resolved_spawn.get_label())
			return
		parent.add_child(carrier)
		carrier.setup(run, resolved_spawn, ground_position + basis * resolved_spawn.offset, dir, origin_target)
		run.notify_spawn_created(carrier)


func _scene_for(resolved_spawn: ResolvedSpawn) -> PackedScene:
	if resolved_spawn.data != null and resolved_spawn.data.scene != null:
		return resolved_spawn.data.scene
	match resolved_spawn.kind:
		AttackSpawn.Kind.HIT_AREA:
			return hit_area_scene
		AttackSpawn.Kind.EXPLOSION:
			return explosion_scene
		AttackSpawn.Kind.CHAIN:
			return chain_scene
		AttackSpawn.Kind.MINION:
			return minion_scene
	return projectile_scene
