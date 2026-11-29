class_name Enemy
extends CharacterBody3D
## Corpo comune di tutti i nemici. È un bersaglio come i manichini: stessa
## Hurtbox (layer 4), HealthComponent, StatusEffectComponent, KnockbackComponent,
## quindi ogni arma, status e fusione funziona senza codice specifico.
## Il comportamento (quale attacco, dove stare) è nell'EnemyBrain figlio.
##
## Questo script si occupa di: comparsa e morte, poise e stagger, movimento con
## NavigationAgent3D (avoidance, percorso ricalcolato a intervalli sfalsati),
## linea di vista a intervalli, preavvisi visivi, barra della vita, élite.

signal died(enemy: Enemy, killer_payload: HitPayload)

const GROUP := &"enemies"

@export var data: EnemyData

var level: int = 1
var is_elite: bool = false
var damage_multiplier: float = 1.0
var is_spawning: bool = true
var is_dying: bool = false
var poise: float = 0.0
var hits_taken: int = 0
## Ultimo colpo subito (attribuzione dell'uccisione).
var last_payload: HitPayload
## Velocità desiderata impostata dal brain (orizzontale).
var desired_velocity: Vector3 = Vector3.ZERO

var _health_multiplier: float = 1.0
var _spawn_left: float = 0.0
var _safe_velocity: Vector3 = Vector3.ZERO
var _has_safe_velocity: bool = false
## Movimento diretto (fuga, passo laterale): senza un bersaglio di navigazione
## l'agente non calcola l'avoidance, quindi si usa la velocità desiderata.
var _direct_move: bool = false
var _path_timer: float = 0.0
var _sight_timer: float = 0.0
var _has_sight: bool = false
var _nav_target: Vector3 = Vector3.ZERO
var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
var _body_material: StandardMaterial3D
var _accent_material: StandardMaterial3D
var _telegraph_material: StandardMaterial3D
var _telegraph: MeshInstance3D
var _spawn_ring: MeshInstance3D
var _flash_tween: Tween
var _telegraph_strength: float = 0.0
var _player: Node3D

@onready var health: HealthComponent = $Health
@onready var status: StatusEffectComponent = $Status
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var knockback: KnockbackComponent = $Knockback
@onready var agent: NavigationAgent3D = $NavigationAgent3D
@onready var hitbox: Hitbox = $Hitbox
@onready var spawner: AttackSpawner = $Spawner
@onready var brain: EnemyBrain = $Brain
@onready var _visual: Node3D = $Visual
@onready var _hp_label: Label3D = $HpLabel
@onready var _status_label: Label3D = $StatusLabel


## Da chiamare prima di aggiungere il nemico alla scena.
func setup(enemy_data: EnemyData, enemy_level: int, elite: bool, health_multiplier: float, attack_multiplier: float) -> void:
	data = enemy_data
	level = enemy_level
	is_elite = elite
	_health_multiplier = health_multiplier * (enemy_data.elite_health_multiplier if elite else 1.0)
	damage_multiplier = attack_multiplier * (enemy_data.elite_damage_multiplier if elite else 1.0)


func _ready() -> void:
	add_to_group(GROUP)
	health.max_health = data.max_health * _health_multiplier
	health.reset()
	knockback.knockback_scale = data.knockback_scale
	hitbox.collision_mask = CombatTeam.hurtbox_mask(CombatTeam.Team.ENEMY)
	hurtbox.hit_received.connect(_on_hit_received)
	# Collegato qui: il _ready del Brain (figlio) parte prima delle @onready di questo nodo.
	hitbox.hit.connect(brain._on_hitbox_hit)
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)
	health.health_changed.connect(_update_health_label)
	status.statuses_changed.connect(_on_statuses_changed)
	agent.max_speed = data.move_speed
	agent.velocity_computed.connect(_on_velocity_computed)
	# Sfasamento casuale degli intervalli: le query costose non cadono tutte nello stesso frame.
	_path_timer = CombatRng.next_float() * data.path_update_interval
	_sight_timer = CombatRng.next_float() * data.sight_check_interval
	_build_visuals()
	_update_health_label(health.current_health, health.max_health)
	_start_spawning()


func get_player() -> Node3D:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"player") as Node3D
	return _player


func to_player() -> Vector3:
	var player := get_player()
	if player == null:
		return Vector3.ZERO
	var flat := player.global_position - global_position
	flat.y = 0.0
	return flat


func distance_to_player() -> float:
	return to_player().length()


## true se il nemico può agire (non compare, non muore, non è stordito).
func can_act() -> bool:
	return not is_spawning and not is_dying and not status.is_stunned()


## Linea di vista verso il giocatore (raycast sul layer 1), aggiornata a intervalli.
func has_line_of_sight() -> bool:
	return _has_sight


## Movimento verso un punto con la navigazione (percorso ricalcolato a intervalli).
func navigate_to(point: Vector3, speed: float) -> void:
	_nav_target = point
	_direct_move = false
	if _path_timer <= 0.0:
		_path_timer = data.path_update_interval
		agent.target_position = point
	var next := agent.get_next_path_position()
	var direction := next - global_position
	direction.y = 0.0
	if direction.length_squared() < 0.0025 or agent.is_navigation_finished():
		# Nessun percorso (es. arena senza navmesh): si va in linea retta.
		direction = point - global_position
		direction.y = 0.0
	desired_velocity = direction.normalized() * speed if direction.length_squared() > 0.0025 else Vector3.ZERO


## Movimento diretto (fuga, spostamento laterale).
func move_direction(direction: Vector3, speed: float) -> void:
	var flat := Vector3(direction.x, 0.0, direction.z)
	_direct_move = true
	desired_velocity = flat.normalized() * speed if flat.length_squared() > 0.0001 else Vector3.ZERO


func stop() -> void:
	desired_velocity = Vector3.ZERO


## true se c'è un muro entro distance nella direzione indicata.
func is_blocked(direction: Vector3, distance: float) -> bool:
	var from := global_position + Vector3.UP * 0.8
	var query := PhysicsRayQueryParameters3D.create(from, from + direction.normalized() * distance, CombatTeam.WORLD_LAYER)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func face(direction: Vector3) -> void:
	if direction.length_squared() > 0.0001:
		global_rotation = Vector3(0.0, PlayerMovement.yaw_from_direction(direction), 0.0)


func _physics_process(delta: float) -> void:
	poise = maxf(poise - data.poise_decay * delta, 0.0)
	_path_timer -= delta
	_sight_timer -= delta
	if _sight_timer <= 0.0:
		_sight_timer = data.sight_check_interval
		_has_sight = _check_line_of_sight()
	if is_spawning:
		_spawn_left -= delta
		if _spawn_left <= 0.0:
			_finish_spawning()
	if not is_dying:
		brain.physics_step(delta)
	var horizontal := knockback.step(delta)
	if not knockback.is_busy():
		var wish := desired_velocity * status.get_move_speed_multiplier()
		if status.is_rooted() or not can_act():
			wish = Vector3.ZERO
		agent.velocity = wish
		horizontal = _safe_velocity if _has_safe_velocity and not _direct_move else wish
		if wish == Vector3.ZERO:
			horizontal = Vector3.ZERO
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	velocity.y = 0.0 if is_on_floor() else velocity.y - _gravity * delta
	knockback.before_move(horizontal)
	move_and_slide()
	knockback.after_move()


func _process(_delta: float) -> void:
	_status_label.text = status.get_display_text()


# --- Comparsa, colpi, morte --------------------------------------------------

func _start_spawning() -> void:
	is_spawning = true
	_spawn_left = data.spawn_time
	hurtbox.monitorable = false
	_visual.scale = Vector3(1.0, 0.05, 1.0) * _visual_scale()
	_spawn_ring.visible = true
	var tween := create_tween()
	tween.tween_property(_spawn_ring, "scale", Vector3.ONE, data.spawn_time * 0.6).from(Vector3.ONE * 0.2)
	tween.tween_property(_visual, "scale", Vector3.ONE * _visual_scale(), data.spawn_time * 0.4) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _finish_spawning() -> void:
	is_spawning = false
	_spawn_ring.visible = false
	hurtbox.monitorable = true


func _on_hit_received(payload: HitPayload) -> void:
	last_payload = payload
	hits_taken += 1
	knockback.apply(payload)
	_flash()
	_update_health_label(health.current_health, health.max_health)
	poise += payload.damage_dealt
	if poise >= data.poise_threshold and not is_dying:
		poise = 0.0
		brain.stagger()


func _on_damaged(amount: float, _current: float, damage_type: DamageType.Type, is_critical: bool) -> void:
	var color := DamageType.CRITICAL_COLOR if is_critical else DamageType.get_color(damage_type)
	var number := DamageNumber.spawn(get_tree().current_scene, global_position + Vector3(0.0, _top_height() + 0.4, 0.0), amount, color)
	if is_critical:
		number.font_size = 96
	elif amount < 5.0:
		number.font_size = 36


func _on_died() -> void:
	is_dying = true
	brain.on_death()
	hide_telegraph()
	hurtbox.set_deferred("monitorable", false)
	set_deferred("collision_layer", 0)
	status.clear_all()
	died.emit(self, last_payload if last_payload != null and last_payload.killed else null)
	# Dissolvimento breve.
	_body_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(_body_material, "albedo_color:a", 0.0, data.death_time)
	tween.tween_property(_visual, "scale", Vector3(1.4, 0.1, 1.4) * _visual_scale(), data.death_time)
	tween.chain().tween_callback(queue_free)


func _on_velocity_computed(safe_velocity: Vector3) -> void:
	_safe_velocity = Vector3(safe_velocity.x, 0.0, safe_velocity.z)
	_has_safe_velocity = true


func _check_line_of_sight() -> bool:
	var player := get_player()
	if player == null:
		return false
	var from := global_position + Vector3.UP * 1.2
	var to := player.global_position + Vector3.UP * 1.0
	var query := PhysicsRayQueryParameters3D.create(from, to, CombatTeam.WORLD_LAYER)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


# --- Preavvisi ---------------------------------------------------------------

## Mostra il preavviso di un attacco: zona a terra (melee) o linea di mira (proiettili).
func show_telegraph(attack: AttackData, direction: Vector3) -> void:
	face(direction)
	_telegraph.visible = true
	if attack.melee_hitbox_enabled:
		var reach := attack.get_melee_reach() + attack.lunge_distance
		var box := BoxMesh.new()
		box.size = Vector3(attack.hitbox_size.x, 0.04, reach)
		_telegraph.mesh = box
		_telegraph.position = Vector3(0.0, 0.03, -reach * 0.5)
	else:
		var line := BoxMesh.new()
		var length := clampf(distance_to_player(), 2.0, 14.0)
		line.size = Vector3(0.15, 0.04, length)
		_telegraph.mesh = line
		_telegraph.position = Vector3(0.0, 0.05, -length * 0.5)
	set_telegraph_progress(0.0)


## progress 0..1: la zona si riempie e il corpo si arrossa.
func set_telegraph_progress(progress: float) -> void:
	_telegraph_strength = progress
	_telegraph_material.albedo_color = Color(data.telegraph_color, 0.2 + 0.6 * progress)
	_body_material.emission_enabled = true
	_body_material.emission = Color(1.0, 0.1, 0.05)
	_body_material.emission_energy_multiplier = 2.5 * progress
	_visual.scale = Vector3.ONE * _visual_scale() * (1.0 + 0.12 * progress)


func hide_telegraph() -> void:
	_telegraph.visible = false
	_telegraph_strength = 0.0
	_body_material.emission_energy_multiplier = 1.2 if is_elite else 0.0
	if is_elite:
		_body_material.emission = data.elite_color
	if not is_spawning and not is_dying:
		_visual.scale = Vector3.ONE * _visual_scale()


# --- Aspetto -----------------------------------------------------------------

func _visual_scale() -> float:
	return data.elite_scale if is_elite else 1.0


func _top_height() -> float:
	return data.body_size.y * _visual_scale() + (0.6 if data.body_shape == EnemyData.BodyShape.TALL else 0.2)


## Sagoma da primitive: il Divoratore basso e largo, lo Sputatore alto con una sacca.
func _build_visuals() -> void:
	_body_material = StandardMaterial3D.new()
	_body_material.albedo_color = data.body_color
	_body_material.roughness = 0.6
	_accent_material = StandardMaterial3D.new()
	_accent_material.albedo_color = data.accent_color
	_accent_material.emission_enabled = true
	_accent_material.emission = data.accent_color
	_accent_material.emission_energy_multiplier = 0.6
	var size := data.body_size
	var body := MeshInstance3D.new()
	if data.body_shape == EnemyData.BodyShape.WIDE:
		var blob := SphereMesh.new()
		blob.radius = 0.5
		blob.height = 1.0
		body.mesh = blob
		body.scale = size
		body.position = Vector3(0.0, size.y * 0.5, 0.0)
		var jaw := MeshInstance3D.new()
		var jaw_mesh := BoxMesh.new()
		jaw_mesh.size = Vector3(size.x * 0.7, size.y * 0.25, 0.3)
		jaw.mesh = jaw_mesh
		jaw.position = Vector3(0.0, size.y * 0.35, -size.z * 0.45)
		jaw.material_override = _accent_material
		_visual.add_child(jaw)
	else:
		var stalk := CapsuleMesh.new()
		stalk.radius = size.x * 0.3
		stalk.height = size.y
		body.mesh = stalk
		body.position = Vector3(0.0, size.y * 0.5, 0.0)
		var sac := MeshInstance3D.new()
		var sac_mesh := SphereMesh.new()
		sac_mesh.radius = size.x * 0.45
		sac_mesh.height = size.x * 0.9
		sac.mesh = sac_mesh
		sac.position = Vector3(0.0, size.y * 0.85, 0.15)
		sac.material_override = _accent_material
		_visual.add_child(sac)
	body.material_override = _body_material
	_visual.add_child(body)
	_visual.scale = Vector3.ONE * _visual_scale()
	if is_elite:
		_body_material.emission_enabled = true
		_body_material.emission = data.elite_color
		_body_material.emission_energy_multiplier = 1.2
	_telegraph_material = SpawnCarrier.make_material(data.telegraph_color)
	_telegraph = MeshInstance3D.new()
	_telegraph.material_override = _telegraph_material
	_telegraph.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_telegraph.visible = false
	add_child(_telegraph)
	_spawn_ring = MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = size.x * 0.7
	ring.outer_radius = size.x * 0.9
	_spawn_ring.mesh = ring
	_spawn_ring.material_override = SpawnCarrier.make_material(Color(data.telegraph_color, 0.7))
	_spawn_ring.position = Vector3(0.0, 0.05, 0.0)
	_spawn_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_spawn_ring)
	_hp_label.position.y = _top_height() + 0.15
	_status_label.position.y = _top_height() + 0.45


func _flash() -> void:
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_body_material.albedo_color = Color.WHITE
	_flash_tween = create_tween()
	_flash_tween.tween_property(_body_material, "albedo_color", _base_color(), 0.12)


func _base_color() -> Color:
	var tint := status.get_tint()
	var color := data.body_color
	if tint.a > 0.0:
		color = color.lerp(Color(tint.r, tint.g, tint.b), 0.45)
	return color


func _on_statuses_changed() -> void:
	if _flash_tween == null or not _flash_tween.is_running():
		_body_material.albedo_color = _base_color()
	var tint := status.get_tint()
	_status_label.modulate = Color(tint.r, tint.g, tint.b, 1.0) if tint.a > 0.0 else Color.WHITE


## Barra della vita: compare dopo il primo colpo (sempre, per gli élite).
func _update_health_label(current: float, maximum: float) -> void:
	_hp_label.visible = (hits_taken > 0 or is_elite) and not is_dying
	var filled := clampi(roundi(current / maximum * 10.0), 0, 10)
	_hp_label.text = "[" + "|".repeat(filled) + ".".repeat(10 - filled) + "]"
	_hp_label.modulate = data.elite_color if is_elite else Color(1.0, 0.35, 0.3)
