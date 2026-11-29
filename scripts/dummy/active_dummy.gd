class_name ActiveDummy
extends Node3D
## Comportamento minimo di un manichino attivo (figlio di un TrainingDummy), senza IA vera:
##   TURRET     ogni fire_interval secondi, dopo un preavviso visivo, spara il
##              proiettile di `attack` verso il giocatore;
##   AGGRESSOR  se il giocatore è entro trigger_range fa il colpo melee di `attack`
##              dopo un'anticipazione ben visibile. Non si muove.
## Si ferma se il manichino è stordito o distrutto. Tutti i manichini attivi si
## accendono/spengono insieme (ActiveDummy.enabled) dall'HUD di debug.
## I colpi passano dallo stesso percorso del giocatore (FusionResolver, AttackRun,
## squadra ENEMY), quindi si possono parare, riflettere e bloccare.

enum Mode { TURRET, AGGRESSOR }

## Interruttore condiviso (HUD di debug, F3).
static var enabled: bool = false

@export var mode: Mode = Mode.TURRET
@export var attack: AttackData
@export_range(0.5, 20.0, 0.1, "suffix:s") var fire_interval: float = 2.5
## Durata del preavviso prima di sparare o colpire.
@export_range(0.1, 3.0, 0.05, "suffix:s") var windup_time: float = 0.7
@export_range(0.5, 10.0, 0.1, "suffix:m") var trigger_range: float = 2.5
@export_range(0.0, 10.0, 0.1, "suffix:s") var cooldown: float = 1.2
@export var telegraph_color: Color = Color(1.0, 0.2, 0.15, 0.6)

var _timer: float = 1.0
var _windup: float = -1.0
var _active_left: float = 0.0
var _direction: Vector3 = Vector3.FORWARD
var _run: AttackRun
var _telegraph: MeshInstance3D
var _telegraph_material: StandardMaterial3D

@onready var dummy: TrainingDummy = get_parent() as TrainingDummy
@onready var spawner: AttackSpawner = $Spawner
@onready var hitbox: Hitbox = $Hitbox


func _ready() -> void:
	_build_telegraph()
	hitbox.collision_mask = CombatTeam.hurtbox_mask(CombatTeam.Team.ENEMY)
	hitbox.hit.connect(_on_hitbox_hit)


func is_winding_up() -> bool:
	return _windup >= 0.0


func _physics_process(delta: float) -> void:
	if _active_left > 0.0:
		_active_left -= delta
		if _active_left <= 0.0:
			hitbox.deactivate()
	if not enabled or attack == null or dummy.health.is_dead or dummy.status.is_stunned():
		_cancel_windup()
		return
	var player := get_tree().get_first_node_in_group(&"player") as Node3D
	if player == null:
		return
	var to_player := player.global_position - dummy.global_position
	to_player.y = 0.0
	_timer -= delta
	if _windup >= 0.0:
		_windup -= delta
		_update_telegraph(to_player)
		if _windup < 0.0:
			_fire(to_player)
		return
	match mode:
		Mode.TURRET:
			if _timer <= 0.0:
				_start_windup(to_player)
		Mode.AGGRESSOR:
			if _timer <= 0.0 and to_player.length() <= trigger_range:
				_start_windup(to_player)


func _start_windup(to_player: Vector3) -> void:
	_windup = windup_time
	_direction = to_player.normalized() if to_player.length_squared() > 0.01 else Vector3.FORWARD
	_telegraph.visible = true
	_update_telegraph(to_player)


func _cancel_windup() -> void:
	if _windup >= 0.0:
		_windup = -1.0
		_timer = cooldown
	_telegraph.visible = false


func _fire(to_player: Vector3) -> void:
	_telegraph.visible = false
	if to_player.length_squared() > 0.01:
		_direction = to_player.normalized()
	var resolved := FusionResolver.resolve(null, attack, AttackData.Kind.LIGHT, null)
	_run = AttackRun.new(resolved, dummy, spawner, _direction, CombatTeam.Team.ENEMY)
	_run.start()
	if mode == Mode.TURRET:
		_timer = fire_interval
		for spawn: ResolvedSpawn in resolved.spawns:
			_run.spawn_resolved(spawn, _run.get_anchor_position(spawn.anchor), _direction)
	else:
		_timer = cooldown
		global_rotation = Vector3(0.0, PlayerMovement.yaw_from_direction(_direction), 0.0)
		hitbox.configure_attack_shape(resolved.hitbox_shape, resolved.hitbox_size, resolved.hitbox_offset)
		hitbox.activate(0.0)
		_active_left = maxf(attack.active_time, 0.1)


func _on_hitbox_hit(hurtbox: Hurtbox) -> void:
	if _run == null:
		return
	var payload := _run.make_melee_payload(hurtbox, _direction, hitbox.get_shape_global_position())
	if hurtbox.receive_hit(payload):
		_run.report_hit(hurtbox, payload)


func _build_telegraph() -> void:
	_telegraph = MeshInstance3D.new()
	_telegraph_material = SpawnCarrier.make_material(telegraph_color)
	_telegraph.material_override = _telegraph_material
	_telegraph.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_telegraph.visible = false
	if mode == Mode.TURRET:
		var line := BoxMesh.new()
		line.size = Vector3(0.12, 0.05, 1.0)
		_telegraph.mesh = line
	else:
		var ring := TorusMesh.new()
		ring.inner_radius = trigger_range * 0.85
		ring.outer_radius = trigger_range
		_telegraph.mesh = ring
	add_child(_telegraph)
	_telegraph.top_level = true


## Preavviso: linea verso il giocatore che si riempie (torretta) o anello che si stringe (aggressore).
func _update_telegraph(to_player: Vector3) -> void:
	var progress := 1.0 - clampf(_windup / windup_time, 0.0, 1.0)
	_telegraph_material.albedo_color = Color(telegraph_color, 0.25 + 0.6 * progress)
	if mode == Mode.TURRET:
		var length := clampf(to_player.length(), 1.0, 20.0)
		var dir := to_player.normalized() if to_player.length_squared() > 0.01 else _direction
		_telegraph.global_position = dummy.global_position + dir * length * 0.5 + Vector3(0.0, 0.05, 0.0)
		_telegraph.global_rotation = Vector3(0.0, PlayerMovement.yaw_from_direction(dir), 0.0)
		_telegraph.scale = Vector3(1.0, 1.0, length * progress)
	else:
		_telegraph.global_position = dummy.global_position + Vector3(0.0, 0.05, 0.0)
		_telegraph.scale = Vector3.ONE * lerpf(1.3, 1.0, progress) * Vector3(1.0, 0.1, 1.0)
		dummy.get_node("Visual").rotation.x = -0.35 * progress
