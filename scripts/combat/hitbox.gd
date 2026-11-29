class_name Hitbox
extends Area3D
## Area offensiva riutilizzabile (braccio del giocatore, proiettili, aree).
##
## Resta spenta finché non viene chiamato activate(); mentre è attiva controlla
## ogni frame fisico le Hurtbox sovrapposte. Senza hit_interval colpisce ogni
## bersaglio UNA volta per attivazione; con hit_interval > 0 lo ricolpisce
## a intervalli (colpi multipli dei CHANNEL e delle aree persistenti).

signal hit(hurtbox: Hurtbox)

## Visualizzazione di debug condivisa da tutte le hitbox/hurtbox (F1).
static var debug_visible: bool = false

@export var debug_color: Color = Color(1.0, 0.1, 0.1, 0.35)

var is_active: bool = false
var hit_interval: float = 0.0

## Hurtbox -> secondi prima di poterla colpire di nuovo (INF = mai più).
var _cooldowns: Dictionary = {}
var _collision: CollisionShape3D
var _box_shape: BoxShape3D = BoxShape3D.new()
var _sphere_shape: SphereShape3D = SphereShape3D.new()
var _cylinder_shape: CylinderShape3D = CylinderShape3D.new()
var _debug_mesh: MeshInstance3D


func _ready() -> void:
	monitorable = false
	monitoring = false
	_ensure_collision()


func _ensure_collision() -> void:
	if _collision != null:
		return
	_collision = CollisionShape3D.new()
	_collision.shape = _box_shape
	add_child(_collision)
	_debug_mesh = MeshInstance3D.new()
	_debug_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_debug_mesh.material_override = make_debug_material(debug_color)
	_debug_mesh.visible = false
	_collision.add_child(_debug_mesh)


## Forma della hitbox del braccio (shape dell'AttackData).
func configure_attack_shape(shape: AttackData.HitboxShape, size: Vector3, offset: Vector3) -> void:
	if shape == AttackData.HitboxShape.SPHERE:
		configure_sphere(size.x, offset)
	else:
		configure_box(size, offset)


func configure_box(size: Vector3, offset: Vector3 = Vector3.ZERO) -> void:
	_box_shape.size = size.max(Vector3.ONE * 0.01)
	_set_shape(_box_shape, offset)


func configure_sphere(radius: float, offset: Vector3 = Vector3.ZERO) -> void:
	_sphere_shape.radius = maxf(radius, 0.01)
	_set_shape(_sphere_shape, offset)


func configure_cylinder(radius: float, height: float, offset: Vector3 = Vector3.ZERO) -> void:
	_cylinder_shape.radius = maxf(radius, 0.01)
	_cylinder_shape.height = maxf(height, 0.01)
	_set_shape(_cylinder_shape, offset)


## Centro della forma nel mondo.
func get_shape_global_position() -> Vector3:
	_ensure_collision()
	return _collision.global_position


func activate(interval: float = 0.0) -> void:
	_cooldowns.clear()
	hit_interval = interval
	is_active = true
	monitoring = true


func deactivate() -> void:
	is_active = false
	monitoring = false


func _set_shape(shape: Shape3D, offset: Vector3) -> void:
	_ensure_collision()
	_collision.shape = shape
	_collision.position = offset
	_debug_mesh.mesh = make_debug_mesh(shape)


func _physics_process(delta: float) -> void:
	_debug_mesh.visible = debug_visible and is_active
	if not is_active:
		return
	for key: Variant in _cooldowns.keys():
		_cooldowns[key] = float(_cooldowns[key]) - delta
	for area: Area3D in get_overlapping_areas():
		var hurtbox := area as Hurtbox
		if hurtbox == null or not hurtbox.can_be_hit():
			continue
		if _cooldowns.has(hurtbox) and float(_cooldowns[hurtbox]) > 0.0:
			continue
		_cooldowns[hurtbox] = hit_interval if hit_interval > 0.0 else INF
		hit.emit(hurtbox)
		if not is_active:
			# Il destinatario del segnale ha spento la hitbox (es. proiettile esaurito).
			return


static func make_debug_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = true
	mat.albedo_color = color
	return mat


## Mesh semplice con la stessa forma della shape, per la visualizzazione di debug.
static func make_debug_mesh(shape: Shape3D) -> Mesh:
	if shape is BoxShape3D:
		var box := BoxMesh.new()
		box.size = (shape as BoxShape3D).size
		return box
	if shape is SphereShape3D:
		var sphere := SphereMesh.new()
		sphere.radius = (shape as SphereShape3D).radius
		sphere.height = sphere.radius * 2.0
		return sphere
	if shape is CapsuleShape3D:
		var capsule := CapsuleMesh.new()
		capsule.radius = (shape as CapsuleShape3D).radius
		capsule.height = (shape as CapsuleShape3D).height
		return capsule
	if shape is CylinderShape3D:
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = (shape as CylinderShape3D).radius
		cylinder.bottom_radius = cylinder.top_radius
		cylinder.height = (shape as CylinderShape3D).height
		return cylinder
	return shape.get_debug_mesh()
