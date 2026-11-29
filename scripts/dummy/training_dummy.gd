class_name TrainingDummy
extends CharacterBody3D
## Manichino di allenamento: lampeggia, subisce spinte/attrazioni/lanci
## (KnockbackComponent), mostra il danno (colorato per tipo, più grande se
## critico), mostra gli status attivi (etichetta e tinta), si "rompe" a zero HP
## e poi si rigenera. Torna lentamente alla posizione iniziale.

@export_group("Movimento")
## Velocità con cui torna alla posizione iniziale (ridotta dagli status che rallentano).
@export_range(0.0, 10.0, 0.1, "suffix:m/s") var return_home_speed: float = 1.5
## Inclinazione della reazione ai colpi.
@export_range(0.0, 60.0, 1.0, "suffix:°") var hit_tilt_degrees: float = 18.0

@export_group("Feedback")
@export var base_color: Color = Color(0.55, 0.5, 0.42)
@export var flash_color: Color = Color(1.0, 1.0, 1.0)
@export_range(0.01, 0.5, 0.01, "suffix:s") var flash_duration: float = 0.12
## Quanto il colore degli status tinge il manichino.
@export_range(0.0, 1.0, 0.05) var status_tint_strength: float = 0.45
## Danni sotto questa soglia (tick degli status) usano numeri più piccoli.
@export var small_number_threshold: float = 5.0

@export_group("Rigenerazione")
## Secondi a terra prima di rialzarsi dopo essere stato "distrutto".
@export_range(0.1, 10.0, 0.1, "suffix:s") var respawn_time: float = 1.5

var _home: Vector3
var _material: StandardMaterial3D
var _flash_tween: Tween
var _tilt_tween: Tween
var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))

@onready var health: HealthComponent = $Health
@onready var status: StatusEffectComponent = $Status
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var knockback: KnockbackComponent = $Knockback
@onready var _visual: Node3D = $Visual
@onready var _body_mesh: MeshInstance3D = $Visual/Body
@onready var _hp_label: Label3D = $HpLabel
@onready var _status_label: Label3D = $StatusLabel


func _ready() -> void:
	_home = global_position
	# Materiale unico per istanza, così il lampeggio non coinvolge gli altri manichini.
	_material = StandardMaterial3D.new()
	_material.albedo_color = base_color
	_material.roughness = 0.8
	_body_mesh.material_override = _material
	hurtbox.hit_received.connect(_on_hit_received)
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)
	health.health_changed.connect(_on_health_changed)
	status.statuses_changed.connect(_on_statuses_changed)
	knockback.wall_slammed.connect(_on_wall_slammed)
	_on_health_changed(health.current_health, health.max_health)
	_on_statuses_changed()


## Sposta il manichino e la sua "casa" (test, arena).
func set_home(at: Vector3) -> void:
	global_position = at
	_home = at


func _process(_delta: float) -> void:
	# Il testo degli status mostra anche il tempo rimasto: si aggiorna ogni frame.
	_status_label.text = status.get_display_text()


func _physics_process(delta: float) -> void:
	var horizontal := knockback.step(delta)
	if not knockback.is_busy() and not status.is_rooted():
		var to_home := _home - global_position
		to_home.y = 0.0
		if to_home.length() > 0.05:
			horizontal = to_home.limit_length(return_home_speed * status.get_move_speed_multiplier())
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravity * delta
	knockback.before_move(horizontal)
	move_and_slide()
	knockback.after_move()


func _on_hit_received(payload: HitPayload) -> void:
	knockback.apply(payload)
	_flash()
	_tilt_away(payload.knockback)


func _on_damaged(amount: float, _current: float, damage_type: DamageType.Type, is_critical: bool) -> void:
	var color := DamageType.CRITICAL_COLOR if is_critical else DamageType.get_color(damage_type)
	var number := DamageNumber.spawn(get_tree().current_scene, global_position + Vector3(0.0, 2.2, 0.0), amount, color)
	if is_critical:
		number.font_size = 96
		number.text += "!"
	elif amount < small_number_threshold:
		number.font_size = 36


func _on_wall_slammed(_damage: float) -> void:
	_flash()


func _flash() -> void:
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_material.albedo_color = flash_color
	_material.emission_enabled = true
	_material.emission = flash_color
	_material.emission_energy_multiplier = 2.0
	_flash_tween = create_tween()
	_flash_tween.set_parallel(true)
	_flash_tween.tween_property(_material, "albedo_color", _current_base_color(), flash_duration)
	_flash_tween.tween_property(_material, "emission_energy_multiplier", 0.0, flash_duration)


func _tilt_away(push: Vector3) -> void:
	if health.is_dead:
		return
	var dir := Vector3(push.x, 0.0, push.z).normalized()
	if dir == Vector3.ZERO:
		return
	# Ruota la cima del manichino nella direzione del colpo.
	var tilt := Vector3(dir.z, 0.0, -dir.x) * deg_to_rad(hit_tilt_degrees)
	if _tilt_tween != null and _tilt_tween.is_valid():
		_tilt_tween.kill()
	_tilt_tween = create_tween()
	_tilt_tween.tween_property(_visual, "rotation", tilt, 0.05).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tilt_tween.tween_property(_visual, "rotation", Vector3.ZERO, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _on_died() -> void:
	hurtbox.set_deferred("monitorable", false)
	status.clear_all()
	if _tilt_tween != null and _tilt_tween.is_valid():
		_tilt_tween.kill()
	_tilt_tween = create_tween()
	_tilt_tween.set_parallel(true)
	_tilt_tween.tween_property(_visual, "scale", Vector3(1.3, 0.25, 1.3), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tilt_tween.tween_property(_visual, "rotation", Vector3.ZERO, 0.1)
	_tilt_tween.chain().tween_interval(respawn_time)
	_tilt_tween.chain().tween_callback(_respawn)


func _respawn() -> void:
	health.reset()
	hurtbox.monitorable = true
	_material.albedo_color = _current_base_color()
	_tilt_tween = create_tween()
	_tilt_tween.tween_property(_visual, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _on_health_changed(current: float, maximum: float) -> void:
	_hp_label.text = "%d / %d" % [ceili(current), roundi(maximum)]
	_hp_label.modulate = Color(1.0, 0.35, 0.3).lerp(Color(0.6, 1.0, 0.6), health.get_ratio())


func _on_statuses_changed() -> void:
	var tint := status.get_tint()
	_status_label.modulate = Color(tint.r, tint.g, tint.b, 1.0) if tint.a > 0.0 else Color.WHITE
	if _flash_tween == null or not _flash_tween.is_running():
		_material.albedo_color = _current_base_color()


func _current_base_color() -> Color:
	var color := base_color.darkened(0.5) if health.is_dead else base_color
	var tint := status.get_tint()
	if tint.a > 0.0:
		color = color.lerp(Color(tint.r, tint.g, tint.b), status_tint_strength)
	return color
