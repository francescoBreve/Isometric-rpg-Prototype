class_name PlayerVisuals
extends Node3D
## Feedback visivi provvisori della biomassa (solo mesh primitive):
## - il braccio cambia forma per ogni attacco (lama, massa, spuntone);
## - il braccio carica, colpisce e torna a riposo seguendo le fasi dell'attacco;
## - un arco del fendente compare e svanisce nella fase attiva;
## - immagini residue (afterimage) durante il dash;
## - colore e forma a riposo dell'arma impugnata, escrescenza sull'avambraccio;
## - un'escrescenza per ogni modulo inserito; il modulo nello slot 2 aggiunge
##   anche particelle del suo colore (dettaglio secondario);
## - particelle continue per gli attacchi con stream_particles (CHANNEL).
## È puramente reattivo: ascolta i segnali di PlayerCombat, PlayerDash e PlayerArsenal.

@export var combat: PlayerCombat
@export var dash: PlayerDash
@export var arsenal: PlayerArsenal

@export_group("Braccio")
## Scala a riposo se nessuna arma la specifica.
@export var arm_rest_scale: Vector3 = Vector3(1.0, 1.0, 0.55)
@export var arm_rest_rotation_degrees: Vector3 = Vector3(-25.0, -10.0, 0.0)
## Angolo di caricamento/colpo dei fendenti orizzontali.
@export_range(0.0, 150.0, 1.0, "suffix:°") var swing_angle_degrees: float = 75.0
@export_range(0.01, 0.5, 0.01, "suffix:s") var cancel_return_time: float = 0.08

@export_group("Fendente")
@export_range(0.0, 1.0, 0.01, "suffix:s") var slash_linger_time: float = 0.12
@export_range(0.0, 0.95, 0.05) var slash_inner_ratio: float = 0.55

@export_group("Afterimage")
@export_range(0.005, 0.2, 0.005, "suffix:s") var afterimage_interval: float = 0.03
@export_range(0.05, 1.0, 0.01, "suffix:s") var afterimage_lifetime: float = 0.25
@export var afterimage_color: Color = Color(0.85, 0.15, 0.25, 0.45)
## Allungamento del corpo durante il dash.
@export var dash_stretch: Vector3 = Vector3(0.8, 0.9, 1.35)

@export_group("Escrescenze")
## Posizioni (nel perno del braccio) della sacca dell'arma e dei moduli negli slot 1 e 2.
@export var attachment_position: Vector3 = Vector3(0.0, 0.1, -0.32)
@export var growth_positions: Array[Vector3] = [Vector3(0.1, 0.07, -0.5), Vector3(-0.1, 0.07, -0.68)]
@export_range(0.0, 0.5, 0.01) var attachment_pulse_amount: float = 0.15
@export_range(0.1, 3.0, 0.05, "suffix:s") var attachment_pulse_time: float = 0.6

@export_group("Particelle")
@export_range(0.05, 1.0, 0.01, "suffix:s") var stream_lifetime: float = 0.35
@export_range(4, 200, 1) var stream_amount: int = 60

var _attack: AttackData
var _arm_tween: Tween
var _slash_tween: Tween
var _body_tween: Tween
var _afterimage_timer: float = 0.0
var _slash_material: StandardMaterial3D
var _arm_material: StandardMaterial3D
var _rest_form: AttackData.ArmForm = AttackData.ArmForm.BLADE
var _rest_scale: Vector3 = Vector3.ONE
var _attachment: MeshInstance3D
var _growths: Array[MeshInstance3D] = []
var _pulse_tween: Tween
var _module_particles: CPUParticles3D
var _stream_particles: CPUParticles3D
## Tutte le forme del braccio, indicizzate per AttackData.ArmForm.
var _arm_forms: Array[Node3D] = []
var _glow_material: StandardMaterial3D
var _shield: MeshInstance3D
var _shield_material: StandardMaterial3D
var _hurt_tween: Tween

@onready var _body: MeshInstance3D = $Body
@onready var _arm_pivot: Node3D = $ArmPivot
@onready var _arm_shape: Node3D = $ArmPivot/ArmShape
@onready var _arm_meshes: Array[MeshInstance3D] = [
	$ArmPivot/ArmShape/Blade as MeshInstance3D,
	$ArmPivot/ArmShape/Mass as MeshInstance3D,
	$ArmPivot/ArmShape/Spike as MeshInstance3D,
	$ArmPivot/ArmShape/Tube as MeshInstance3D,
]
@onready var _slash: MeshInstance3D = $SlashArc


func _ready() -> void:
	_slash_material = StandardMaterial3D.new()
	_slash_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_slash_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_slash_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_slash_material.vertex_color_use_as_albedo = true
	_slash.material_override = _slash_material
	_slash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_slash.visible = false
	_rest_scale = arm_rest_scale
	_build_growth_nodes()
	_arm_material = StandardMaterial3D.new()
	_arm_material.roughness = 0.3
	_arm_material.emission_enabled = true
	_build_arm_forms()
	_build_shield()
	_set_arm_form(_rest_form)
	_arm_shape.scale = _rest_scale
	_arm_pivot.rotation = _rest_rotation()
	if combat != null:
		combat.attack_started.connect(_on_attack_started)
		combat.phase_changed.connect(_on_phase_changed)
	if dash != null:
		dash.dash_started.connect(_on_dash_started)
		dash.dash_ended.connect(_on_dash_ended)
	if arsenal != null:
		arsenal.weapon_equipped.connect(_on_weapon_equipped)
		arsenal.modules_changed.connect(_on_modules_changed)
		if arsenal.equipped != null:
			_on_weapon_equipped(arsenal.equipped)
	var player := get_parent() as Player
	if player != null:
		player.hurt.connect(_on_player_hurt)
	if combat != null:
		combat.perfect_parry.connect(_on_perfect_parry)


func _process(delta: float) -> void:
	_update_hold_visuals()
	if dash == null or not dash.is_dashing:
		return
	_afterimage_timer -= delta
	if _afterimage_timer <= 0.0:
		_afterimage_timer = afterimage_interval
		_spawn_afterimage()


# --- Attacchi ---------------------------------------------------------------

func _on_attack_started(attack: AttackData) -> void:
	_attack = attack
	_set_arm_form(attack.arm_form)
	var rotations := _swing_rotations(attack)
	var windup_scale := attack.arm_scale
	if attack.swing_style == AttackData.SwingStyle.THRUST:
		windup_scale = Vector3(attack.arm_scale.x * 1.2, attack.arm_scale.y * 1.2, 0.3)
	var duration := maxf(attack.startup_time / _speed(), 0.03)
	_arm_tween = _restart(_arm_tween)
	_arm_tween.set_parallel(true)
	_arm_tween.tween_property(_arm_pivot, "rotation", rotations[0], duration) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_arm_tween.tween_property(_arm_shape, "scale", windup_scale, duration) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_stream_particles.emitting = false


func _on_phase_changed(phase: PlayerCombat.Phase) -> void:
	if _attack == null:
		return
	match phase:
		PlayerCombat.Phase.ACTIVE:
			var rotations := _swing_rotations(_attack)
			var duration := maxf(_attack.active_time / _speed(), 0.03)
			_arm_tween = _restart(_arm_tween)
			_arm_tween.set_parallel(true)
			_arm_tween.tween_property(_arm_pivot, "rotation", rotations[1], duration) \
				.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			_arm_tween.tween_property(_arm_shape, "scale", _attack.arm_scale, duration * 0.6) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_show_slash(_attack)
			_start_stream(_attack)
		PlayerCombat.Phase.RECOVERY:
			_stream_particles.emitting = false
			_return_to_rest(maxf(_attack.recovery_time / _speed(), 0.05))
		PlayerCombat.Phase.NONE:
			# Attacco interrotto (dash) o terminato: torna a riposo se non lo sta già facendo.
			if combat != null and not combat.is_attacking():
				_stream_particles.emitting = false
				_return_to_rest(cancel_return_time)
				_attack = null


func _return_to_rest(duration: float) -> void:
	_arm_tween = _restart(_arm_tween)
	_arm_tween.set_parallel(true)
	_arm_tween.tween_property(_arm_pivot, "rotation", _rest_rotation(), duration) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_arm_tween.tween_property(_arm_shape, "scale", _rest_scale, duration) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_arm_tween.chain().tween_callback(_set_arm_form.bind(_rest_form))


## [rotazione di caricamento, rotazione a fine colpo] del perno del braccio.
func _swing_rotations(attack: AttackData) -> Array[Vector3]:
	var a := deg_to_rad(swing_angle_degrees)
	match attack.swing_style:
		AttackData.SwingStyle.RISING:
			return [Vector3(deg_to_rad(-70.0), -a * 0.5, 0.0), Vector3(deg_to_rad(70.0), a * 0.5, 0.0)]
		AttackData.SwingStyle.OVERHEAD:
			return [Vector3(deg_to_rad(110.0), 0.0, 0.0), Vector3(deg_to_rad(-55.0), 0.0, 0.0)]
		AttackData.SwingStyle.THRUST:
			return [Vector3(0.0, deg_to_rad(10.0), 0.0), Vector3(0.0, deg_to_rad(8.0), 0.0)]
	# Orizzontale. Ruotare il perno di +Y porta il braccio verso sinistra.
	var side := -1.0 if attack.swing_left_to_right else 1.0
	return [Vector3(deg_to_rad(-5.0), -side * a, 0.0), Vector3(deg_to_rad(-5.0), side * a, 0.0)]


func _rest_rotation() -> Vector3:
	return Vector3(
		deg_to_rad(arm_rest_rotation_degrees.x),
		deg_to_rad(arm_rest_rotation_degrees.y),
		deg_to_rad(arm_rest_rotation_degrees.z))


func _set_arm_form(form: AttackData.ArmForm) -> void:
	for i in _arm_forms.size():
		_arm_forms[i].visible = i == int(form)


# --- Arco del fendente ------------------------------------------------------

func _show_slash(attack: AttackData) -> void:
	if attack.slash_arc_degrees <= 0.0 or attack.slash_color.a <= 0.0:
		return
	_slash.mesh = _build_arc_mesh(attack, _current_slash_color(attack))
	_slash.position = Vector3(0.0, attack.slash_height, 0.0)
	_slash.rotation = Vector3(0.0, 0.0, deg_to_rad(attack.slash_tilt_degrees))
	_slash.scale = Vector3.ONE * 0.8
	_slash.visible = true
	_slash_material.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	var duration := maxf(attack.active_time / _speed(), 0.03) + slash_linger_time
	_slash_tween = _restart(_slash_tween)
	_slash_tween.set_parallel(true)
	_slash_tween.tween_property(_slash, "scale", Vector3.ONE * 1.05, duration * 0.5) \
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_slash_tween.tween_property(_slash_material, "albedo_color:a", 0.0, duration) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_slash_tween.chain().tween_callback(_slash.hide)


## Settore di corona circolare centrato sull'avanti (-Z), con alpha che sfuma
## verso l'inizio del movimento per suggerire la direzione del fendente.
func _build_arc_mesh(attack: AttackData, color: Color) -> ArrayMesh:
	var outer := attack.slash_radius
	var inner := outer * slash_inner_ratio
	var span := deg_to_rad(attack.slash_arc_degrees)
	var segments := maxi(4, int(attack.slash_arc_degrees / 6.0))
	var reverse := attack.swing_left_to_right
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segments:
		var t0 := float(i) / segments
		var t1 := float(i + 1) / segments
		var a0 := -span * 0.5 + span * t0
		var a1 := -span * 0.5 + span * t1
		# Il fendente va da destra (angolo negativo) a sinistra: la scia è più
		# intensa alla fine del movimento.
		var w0 := 1.0 - t0 if reverse else t0
		var w1 := 1.0 - t1 if reverse else t1
		var c0 := Color(color.r, color.g, color.b, color.a * (0.15 + 0.85 * w0))
		var c1 := Color(color.r, color.g, color.b, color.a * (0.15 + 0.85 * w1))
		var o0 := _arc_point(a0, outer)
		var o1 := _arc_point(a1, outer)
		var i0 := _arc_point(a0, inner)
		var i1 := _arc_point(a1, inner)
		_add_vertex(st, i0, c0)
		_add_vertex(st, o0, c0)
		_add_vertex(st, o1, c1)
		_add_vertex(st, i0, c0)
		_add_vertex(st, o1, c1)
		_add_vertex(st, i1, c1)
	return st.commit()


func _arc_point(angle: float, radius: float) -> Vector3:
	# angle = 0 -> avanti (-Z); angle positivo -> verso sinistra (-X).
	return Vector3(-sin(angle) * radius, 0.0, -cos(angle) * radius)


func _add_vertex(st: SurfaceTool, point: Vector3, color: Color) -> void:
	st.set_color(color)
	st.add_vertex(point)


# --- Dash -------------------------------------------------------------------

func _on_dash_started(_direction: Vector3) -> void:
	_afterimage_timer = 0.0
	_body_tween = _restart(_body_tween)
	_body_tween.tween_property(_body, "scale", dash_stretch, 0.05)


func _on_dash_ended() -> void:
	_body_tween = _restart(_body_tween)
	_body_tween.tween_property(_body, "scale", Vector3.ONE, 0.18) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _spawn_afterimage() -> void:
	var parent := get_tree().current_scene
	if parent == null:
		return
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = afterimage_color
	# Contenitore fuori dal giocatore, così le immagini restano ferme nel mondo.
	var container := Node3D.new()
	container.name = "Afterimage"
	parent.add_child(container)
	var sources: Array[MeshInstance3D] = [_body]
	for form: Node3D in _arm_forms:
		if form.visible:
			for node: Node in form.find_children("*", "MeshInstance3D", true, false):
				sources.append(node as MeshInstance3D)
			if form is MeshInstance3D:
				sources.append(form as MeshInstance3D)
	for source: MeshInstance3D in sources:
		var ghost := MeshInstance3D.new()
		ghost.mesh = source.mesh
		ghost.material_override = mat
		ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		container.add_child(ghost)
		ghost.global_transform = source.global_transform
	var tween := container.create_tween()
	tween.tween_property(mat, "albedo_color:a", 0.0, afterimage_lifetime)
	tween.tween_callback(container.queue_free)


func _restart(tween: Tween) -> Tween:
	if tween != null and tween.is_valid():
		tween.kill()
	return create_tween()


# --- Arma impugnata e moduli -------------------------------------------------

func _on_weapon_equipped(weapon: WeaponInstance) -> void:
	var data := weapon.data
	_arm_material.albedo_color = data.arm_color
	_arm_material.emission = data.arm_emission
	_arm_material.emission_energy_multiplier = data.arm_emission_energy
	_rest_form = data.rest_form
	_rest_scale = data.rest_scale
	if combat == null or not combat.is_attacking():
		_set_arm_form(_rest_form)
		_arm_shape.scale = _rest_scale
	_set_growth(_attachment, data.attachment_shape, data.attachment_color)
	if _pulse_tween != null and _pulse_tween.is_valid():
		_pulse_tween.kill()
	_attachment.scale = Vector3.ONE
	if data.attachment_pulse and data.attachment_shape != WeaponData.GrowthShape.NONE:
		_pulse_tween = create_tween().set_loops()
		_pulse_tween.tween_property(_attachment, "scale", Vector3.ONE * (1.0 + attachment_pulse_amount), attachment_pulse_time * 0.5) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_pulse_tween.tween_property(_attachment, "scale", Vector3.ONE, attachment_pulse_time * 0.5) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_on_modules_changed(weapon)


func _on_modules_changed(weapon: WeaponInstance) -> void:
	if arsenal == null or weapon != arsenal.equipped:
		return
	var modules := weapon.get_modules()
	for i in _growths.size():
		if i < modules.size():
			_set_growth(_growths[i], modules[i].data.growth_shape, modules[i].data.growth_color)
		else:
			_set_growth(_growths[i], WeaponData.GrowthShape.NONE, Color.WHITE)
	# Dettaglio secondario: particelle del colore del modulo nello slot 2.
	_module_particles.emitting = modules.size() >= 2
	if modules.size() >= 2:
		_module_particles.color = modules[1].data.growth_color


func _current_slash_color(attack: AttackData) -> Color:
	if combat != null and combat.current_resolved != null and combat.current_resolved.attack == attack:
		return combat.current_resolved.slash_color
	return attack.slash_color


func _start_stream(attack: AttackData) -> void:
	if not attack.stream_particles:
		return
	var color := _current_slash_color(attack)
	_stream_particles.color = Color(color.r, color.g, color.b, 1.0)
	_stream_particles.spread = maxf(attack.slash_arc_degrees * 0.5, 4.0)
	_stream_particles.initial_velocity_min = attack.slash_radius / stream_lifetime * 0.7
	_stream_particles.initial_velocity_max = attack.slash_radius / stream_lifetime
	_stream_particles.emitting = true


func _build_growth_nodes() -> void:
	_attachment = _make_growth_node(attachment_position)
	for at: Vector3 in growth_positions:
		_growths.append(_make_growth_node(at))
	_module_particles = SpawnCarrier.make_particles(Color.WHITE, 14, 0.6, 0.04)
	_module_particles.position = Vector3(0.0, 0.1, -0.6)
	_module_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_module_particles.emission_sphere_radius = 0.2
	_module_particles.direction = Vector3.UP
	_module_particles.gravity = Vector3(0.0, 0.5, 0.0)
	_module_particles.initial_velocity_min = 0.2
	_module_particles.initial_velocity_max = 0.6
	_module_particles.local_coords = false
	_module_particles.emitting = false
	_arm_pivot.add_child(_module_particles)
	_stream_particles = SpawnCarrier.make_particles(Color.WHITE, stream_amount, stream_lifetime, 0.09)
	_stream_particles.position = Vector3(0.42, 1.1, -0.7)
	_stream_particles.direction = Vector3(0.0, 0.0, -1.0)
	_stream_particles.gravity = Vector3(0.0, 1.0, 0.0)
	_stream_particles.scale_amount_min = 0.6
	_stream_particles.scale_amount_max = 1.6
	_stream_particles.emitting = false
	add_child(_stream_particles)


func _make_growth_node(at: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.position = at
	node.visible = false
	node.material_override = StandardMaterial3D.new()
	_arm_pivot.add_child(node)
	return node


func _set_growth(node: MeshInstance3D, shape: WeaponData.GrowthShape, color: Color) -> void:
	node.visible = shape != WeaponData.GrowthShape.NONE
	if not node.visible:
		return
	var mat := node.material_override as StandardMaterial3D
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 0.8
	mat.roughness = 0.4
	node.rotation = Vector3.ZERO
	match shape:
		WeaponData.GrowthShape.SPIKE:
			var cone := CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = 0.07
			cone.height = 0.35
			node.mesh = cone
			node.rotation = Vector3(deg_to_rad(-35.0), 0.0, 0.0)
		WeaponData.GrowthShape.QUILL, WeaponData.GrowthShape.HOOK:
			var quill := CylinderMesh.new()
			quill.top_radius = 0.0
			quill.bottom_radius = 0.05
			quill.height = 0.3
			node.mesh = quill
			node.rotation = Vector3(deg_to_rad(-60.0), 0.0, deg_to_rad(20.0))
		WeaponData.GrowthShape.PLATE:
			var plate := BoxMesh.new()
			plate.size = Vector3(0.28, 0.05, 0.22)
			node.mesh = plate
		WeaponData.GrowthShape.CHAIN, WeaponData.GrowthShape.TENDRIL:
			var tendril := CylinderMesh.new()
			tendril.top_radius = 0.02
			tendril.bottom_radius = 0.05
			tendril.height = 0.4
			node.mesh = tendril
			node.rotation = Vector3(deg_to_rad(70.0), 0.0, deg_to_rad(30.0))
		WeaponData.GrowthShape.SAC:
			var capsule := CapsuleMesh.new()
			capsule.radius = 0.12
			capsule.height = 0.42
			node.mesh = capsule
			node.rotation = Vector3(deg_to_rad(90.0), 0.0, 0.0)
		_:
			var blob := SphereMesh.new()
			blob.radius = 0.13
			blob.height = 0.24
			node.mesh = blob


# --- Prototipo 03: forme del braccio, carica, parata, balzo, colpi subiti -------

func _speed() -> float:
	return combat.get_attack_speed() if combat != null else 1.0


## Le 4 forme della scena più le 8 composte in codice (una per ArmForm).
func _build_arm_forms() -> void:
	_glow_material = StandardMaterial3D.new()
	_glow_material.emission_enabled = true
	_glow_material.emission_energy_multiplier = 2.5
	for arm: MeshInstance3D in _arm_meshes:
		arm.material_override = _arm_material
		_arm_forms.append(arm)
	_arm_forms.append(_compose_whip())
	_arm_forms.append(_compose_claws())
	_arm_forms.append(_compose_fist())
	_arm_forms.append(_compose_orb())
	_arm_forms.append(_compose_quills())
	_arm_forms.append(_compose_tentacles())
	_arm_forms.append(_compose_plate())
	_arm_forms.append(_compose_pod())


func _new_form() -> Node3D:
	var form := Node3D.new()
	form.visible = false
	_arm_shape.add_child(form)
	return form


func _part(form: Node3D, mesh: Mesh, at: Vector3, rot_degrees: Vector3 = Vector3.ZERO, glow: bool = false) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.rotation_degrees = rot_degrees
	part.material_override = _glow_material if glow else _arm_material
	form.add_child(part)
	return part


func _box(size: Vector3) -> BoxMesh:
	var box := BoxMesh.new()
	box.size = size
	return box


func _sphere(radius: float) -> SphereMesh:
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	return sphere


func _cylinder(top: float, bottom: float, length: float) -> CylinderMesh:
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = top
	cylinder.bottom_radius = bottom
	cylinder.height = length
	cylinder.radial_segments = 8
	cylinder.rings = 1
	return cylinder


func _compose_whip() -> Node3D:
	var form := _new_form()
	for i in 7:
		_part(form, _sphere(0.07 - i * 0.005), Vector3(0.0, 0.0, -0.14 * (i + 1)))
	return form


func _compose_claws() -> Node3D:
	var form := _new_form()
	_part(form, _box(Vector3(0.18, 0.1, 0.35)), Vector3(0.0, 0.0, -0.17))
	for i in 3:
		var x := (i - 1) * 0.07
		_part(form, _cylinder(0.0, 0.03, 0.7), Vector3(x, 0.02, -0.65), Vector3(-90.0 + 12.0, (i - 1) * 8.0, 0.0))
	return form


func _compose_fist() -> Node3D:
	var form := _new_form()
	_part(form, _cylinder(0.1, 0.12, 0.6), Vector3(0.0, 0.0, -0.3), Vector3(-90.0, 0.0, 0.0))
	_part(form, _sphere(0.28), Vector3(0.0, 0.0, -0.78))
	_part(form, _sphere(0.12), Vector3(0.12, 0.14, -0.6))
	return form


func _compose_orb() -> Node3D:
	var form := _new_form()
	_part(form, _cylinder(0.08, 0.1, 0.55), Vector3(0.0, 0.0, -0.27), Vector3(-90.0, 0.0, 0.0))
	_part(form, _sphere(0.2), Vector3(0.0, 0.0, -0.72), Vector3.ZERO, true)
	var sparks := SpawnCarrier.make_particles(Color(0.6, 0.9, 1.0), 12, 0.25, 0.03)
	sparks.position = Vector3(0.0, 0.0, -0.72)
	sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	sparks.emission_sphere_radius = 0.22
	sparks.initial_velocity_min = 0.5
	sparks.initial_velocity_max = 1.5
	sparks.gravity = Vector3.ZERO
	form.add_child(sparks)
	return form


func _compose_quills() -> Node3D:
	var form := _new_form()
	_part(form, _box(Vector3(0.16, 0.12, 1.0)), Vector3(0.0, 0.0, -0.5))
	for i in 5:
		_part(form, _cylinder(0.0, 0.035, 0.4), Vector3(0.0, 0.18, -0.15 - i * 0.17), Vector3(-30.0, 0.0, 0.0))
	return form


func _compose_tentacles() -> Node3D:
	var form := _new_form()
	for i in 4:
		var offset := Vector3((i % 2) * 0.08 - 0.04, (0.08 if i >= 2 else 0.0) - 0.04, 0.0)
		_part(form, _cylinder(0.015, 0.04, 1.0), offset + Vector3(0.0, 0.0, -0.5), Vector3(-90.0 + (i - 1.5) * 5.0, (i - 1.5) * 6.0, 0.0))
	return form


func _compose_plate() -> Node3D:
	var form := _new_form()
	_part(form, _box(Vector3(0.12, 0.1, 0.5)), Vector3(0.0, 0.0, -0.25))
	_part(form, _box(Vector3(0.55, 0.06, 0.65)), Vector3(-0.05, 0.08, -0.5))
	return form


func _compose_pod() -> Node3D:
	var form := _new_form()
	var pod := CapsuleMesh.new()
	pod.radius = 0.15
	pod.height = 0.6
	_part(form, pod, Vector3(0.0, 0.0, -0.45), Vector3(-90.0, 0.0, 0.0))
	for i in 4:
		_part(form, _sphere(0.06), Vector3(0.12 * cos(i * 1.6), 0.12 * sin(i * 1.6), -0.3 - i * 0.1), Vector3.ZERO, true)
	return form


## Scudo semitrasparente davanti al giocatore durante la parata.
func _build_shield() -> void:
	_shield = MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.1
	mesh.bottom_radius = 1.1
	mesh.height = 1.4
	mesh.radial_segments = 24
	mesh.rings = 1
	mesh.cap_top = false
	mesh.cap_bottom = false
	_shield.mesh = mesh
	_shield_material = SpawnCarrier.make_material(Color(0.6, 0.85, 1.0, 0.18))
	_shield.material_override = _shield_material
	_shield.position = Vector3(0.0, 0.9, -0.15)
	_shield.scale = Vector3(1.0, 1.0, 0.45)
	_shield.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shield.visible = false
	add_child(_shield)


## Carica (il braccio si gonfia e si illumina), parata (scudo), balzo (arco in altezza).
func _update_hold_visuals() -> void:
	if combat == null:
		return
	position.y = combat.get_leap_height()
	_shield.visible = combat.is_guarding()
	if _shield.visible:
		var perfect := combat.get_guard_time() <= combat.get_effective_attack().perfect_window
		_shield_material.albedo_color = Color(1.0, 1.0, 0.7, 0.4) if perfect else Color(0.6, 0.85, 1.0, 0.18)
	if combat.is_charging():
		var charge := combat.get_charge_progress()
		var target := combat.get_effective_attack().arm_scale * (1.0 + 0.35 * charge)
		_arm_shape.scale = _arm_shape.scale.lerp(target, 0.25)
		_arm_material.emission_energy_multiplier = 0.6 + charge * 3.0
	elif arsenal != null and arsenal.equipped != null:
		_arm_material.emission_energy_multiplier = arsenal.equipped.data.arm_emission_energy


func _on_perfect_parry(_payload: HitPayload) -> void:
	_shield_material.albedo_color = Color(1.0, 1.0, 1.0, 0.8)


func _on_player_hurt(payload: HitPayload) -> void:
	if _hurt_tween != null and _hurt_tween.is_valid():
		_hurt_tween.kill()
	var mat := _body.get_active_material(0) as StandardMaterial3D
	if mat == null:
		return
	var flash := Color(0.4, 0.6, 1.0) if payload.blocked else Color(1.0, 0.15, 0.1)
	mat.emission_enabled = true
	mat.emission = flash
	mat.emission_energy_multiplier = 3.0
	_hurt_tween = create_tween()
	_hurt_tween.tween_property(mat, "emission_energy_multiplier", 0.0, 0.25)
