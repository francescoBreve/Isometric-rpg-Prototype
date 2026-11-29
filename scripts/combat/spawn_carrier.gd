class_name SpawnCarrier
extends Node3D
## Base comune di proiettili, aree, catene ed evocazioni: riceve uno
## ResolvedSpawn, colpisce le hurtbox della squadra avversaria e riporta ogni
## colpo all'AttackRun che lo ha generato.

var run: AttackRun
var spawn: ResolvedSpawn
var direction: Vector3 = Vector3.FORWARD
var team: CombatTeam.Team = CombatTeam.Team.PLAYER
## Bersaglio da cui parte lo spawn (es. la catena lo esclude dai salti).
var origin_target: Hurtbox

## Non tutti i portatori hanno una Hitbox (la catena usa query fisiche).
@onready var hitbox: Hitbox = get_node_or_null("Hitbox") as Hitbox


## Chiamato dall'AttackSpawner subito dopo l'aggiunta alla scena.
func setup(attack_run: AttackRun, resolved_spawn: ResolvedSpawn, world_position: Vector3, forward: Vector3, from_target: Hurtbox = null) -> void:
	run = attack_run
	spawn = resolved_spawn
	team = attack_run.team
	origin_target = from_target
	direction = Vector3(forward.x, 0.0, forward.z).normalized()
	if direction == Vector3.ZERO:
		direction = Vector3.FORWARD
	global_position = world_position
	global_rotation = Vector3(0.0, PlayerMovement.yaw_from_direction(direction), 0.0)
	if hitbox != null:
		hitbox.collision_mask = CombatTeam.hurtbox_mask(team)
		hitbox.hit.connect(_on_hitbox_hit)
	_on_setup()


## Da ridefinire: forma della hitbox, aspetto, attivazione.
func _on_setup() -> void:
	pass


func _on_hitbox_hit(_hurtbox: Hurtbox) -> void:
	pass


## Consegna il colpo e lo riporta all'attacco. Ritorna true se è andato a segno.
func _deliver(hurtbox: Hurtbox, knockback_direction: Vector3, progress: float = 0.0) -> bool:
	if run == null:
		return false
	var payload := run.make_spawn_payload(spawn, hurtbox, knockback_direction, global_position, progress)
	payload.carrier = self
	payload.team = team
	if not hurtbox.receive_hit(payload):
		return false
	run.report_hit(hurtbox, payload)
	return true


func _radial_from(center: Vector3, target: Vector3) -> Vector3:
	var away := target - center
	away.y = 0.0
	return away.normalized() if away.length_squared() > 0.0001 else direction


## Genera gli spawn "di seguito" (end_spawns) nel punto indicato; from_target è
## il bersaglio colpito per ultimo (una catena parte da lì e lo esclude).
func _spawn_end_spawns(at: Vector3, from_target: Hurtbox = null) -> void:
	if run == null:
		return
	var ground := Vector3(at.x, _ground_y(), at.z)
	for child: ResolvedSpawn in spawn.end_spawns:
		run.spawn_resolved(child, ground, direction, from_target)


func _ground_y() -> float:
	if run != null and is_instance_valid(run.source):
		return run.source.global_position.y
	return 0.0


## Hurtbox avversarie entro radius da center (query fisica, non scansione dei nodi).
func _query_hurtboxes(center: Vector3, radius: float) -> Array[Hurtbox]:
	var shape := SphereShape3D.new()
	shape.radius = radius
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, center)
	query.collide_with_areas = true
	query.collide_with_bodies = false
	query.collision_mask = CombatTeam.hurtbox_mask(team)
	var result: Array[Hurtbox] = []
	for hit: Dictionary in get_world_3d().direct_space_state.intersect_shape(query, 32):
		var hurtbox := hit["collider"] as Hurtbox
		if hurtbox != null and hurtbox.can_be_hit() and not result.has(hurtbox):
			result.append(hurtbox)
	return result


static func make_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = color
	return mat


## Particelle semplici (scintille, bolle, fiamme) del colore indicato.
static func make_particles(color: Color, amount: int, lifetime: float, size: float) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = size
	mesh.height = size * 2.0
	mesh.radial_segments = 6
	mesh.rings = 3
	var mat := make_material(color)
	mat.vertex_color_use_as_albedo = true
	mesh.material = mat
	particles.mesh = mesh
	particles.amount = amount
	particles.lifetime = lifetime
	particles.color = color
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 1))
	ramp.set_color(1, Color(1, 1, 1, 0))
	particles.color_ramp = ramp
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return particles
