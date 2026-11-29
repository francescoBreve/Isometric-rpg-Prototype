class_name Player
extends CharacterBody3D
## Coordinatore del giocatore.
##
## MACCHINA A STATI: enum (IDLE, MOVE, DASH, ATTACK, STAGGER) dentro questo script.
## Motivazione: gli stati sono pochi, condividono quasi tutti gli stessi dati
## (velocità, direzione, componenti) e le transizioni sono semplici; con un enum
## tutta la logica delle transizioni si legge in un unico punto (_physics_process).
## La logica "pesante" è già nei componenti (PlayerMovement, PlayerDash,
## PlayerCombat), quindi ogni stato qui è solo qualche riga di coordinamento.
## Se in futuro gli stati crescessero (presa, abilità speciali...) si potrà
## passare a stati come nodi figli senza toccare i componenti.
##
## Componenti (nodi figli):
##   Input      -> PlayerInput    (tastiera/mouse, mira su piano matematico)
##   Movement   -> PlayerMovement (accelerazione, gravità, rotazione)
##   Dash       -> PlayerDash     (scatto, cariche, i-frames)
##   Combat     -> PlayerCombat   (attacchi, combo, buffer, contesto di fusione)
##   Arsenal    -> PlayerArsenal  (inventario, arma impugnata, moduli)
##   Spawner    -> AttackSpawner  (proiettili, aree, catene, evocazioni)
##   Hitbox     -> Hitbox         (area offensiva del braccio)
##   Health, Status, Hurtbox      (danni dai nemici, status sul giocatore)

signal state_changed(from: State, to: State)
signal hurt(payload: HitPayload)

enum State { IDLE, MOVE, DASH, ATTACK, STAGGER }

## Per quanto tempo un dash premuto quando non è possibile resta in attesa.
@export_range(0.0, 0.5, 0.01, "suffix:s") var dash_input_buffer: float = 0.15
@export_group("Feedback dei colpi")
## Velocità del tempo durante il fermo-immagine dei colpi.
@export_range(0.0, 1.0, 0.01) var hitstop_time_scale: float = 0.05
## Moltiplicatore globale del tremolio camera.
@export_range(0.0, 3.0, 0.05) var screen_shake_multiplier: float = 1.0
@export_group("Colpi subiti")
## Durata della reazione al colpo (interrompe l'attacco, salvo super armor).
@export_range(0.0, 1.0, 0.01, "suffix:s") var stagger_time: float = 0.3
## Invulnerabilità dopo un colpo subito.
@export_range(0.0, 2.0, 0.05, "suffix:s") var hit_iframes: float = 0.6
## Spinta subita quando si viene colpiti.
@export_range(0.0, 2.0, 0.05) var hurt_knockback_scale: float = 0.6
## Per provare: i colpi arrivano (reazione, parate) ma la salute non scende.
@export var debug_god_mode: bool = false
## Durante il dash si passa attraverso nemici e manichini (layer 3), come in Hades:
## fuori dal dash i nemici bloccano, ma non si resta incastrati in mezzo all'orda.
@export var dash_through_enemies: bool = true

var state: State = State.IDLE
## Letto dal sistema dei danni: true durante gli i-frames del dash, del balzo e dopo un colpo.
var is_invulnerable: bool:
	get:
		return dash.is_invulnerable or _iframes > 0.0 or combat.is_leap_invulnerable()

var _move_velocity: Vector3 = Vector3.ZERO
var _dash_buffer: float = 0.0
var _hitstop_id: int = 0
var _iframes: float = 0.0
var _stagger: float = 0.0

@onready var input_component: PlayerInput = $Input
@onready var movement: PlayerMovement = $Movement
@onready var dash: PlayerDash = $Dash
@onready var combat: PlayerCombat = $Combat
@onready var arsenal: PlayerArsenal = $Arsenal
@onready var health: HealthComponent = $Health
@onready var status: StatusEffectComponent = $Status
@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	add_to_group(&"player")
	input_component.attack_pressed.connect(_on_attack_pressed)
	input_component.dash_pressed.connect(_on_dash_pressed)
	dash.dash_ended.connect(_on_dash_ended)
	combat.hit_landed.connect(_on_hit_landed)
	hurtbox.interceptor = combat.intercept_hit
	hurtbox.hit_received.connect(_on_hurt)


func _physics_process(delta: float) -> void:
	input_component.update(global_position)
	var wish := input_component.move_direction
	var aim_dir := input_component.get_aim_direction(global_position)

	_iframes = maxf(_iframes - delta, 0.0)
	health.invulnerable = is_invulnerable
	hurtbox.external_damage_multiplier = combat.get_damage_taken_multiplier() * _protective_area_multiplier()
	dash.update_recharge(delta)
	combat.update_aim(aim_dir, input_component.aim_point)
	combat.update(delta)
	_dash_buffer = maxf(_dash_buffer - delta, 0.0)

	# --- Transizioni ---
	if state == State.STAGGER:
		_stagger -= delta
		if _stagger <= 0.0:
			_set_state(_locomotion_state(wish))
	if state == State.ATTACK and not combat.is_attacking():
		_set_state(_locomotion_state(wish))
	if _dash_buffer > 0.0 and _can_start_dash():
		_start_dash(wish)
	if state != State.DASH and state != State.STAGGER and combat.try_start_buffered(aim_dir, input_component.aim_point):
		_set_state(State.ATTACK)
		# All'inizio dell'attacco ci si gira subito verso la direzione bloccata.
		rotation.y = PlayerMovement.yaw_from_direction(combat.attack_direction)

	# --- Comportamento dello stato corrente ---
	var horizontal := Vector3.ZERO
	var speed_multiplier := status.get_move_speed_multiplier()
	match state:
		State.IDLE, State.MOVE:
			_move_velocity = movement.compute_velocity(_move_velocity, wish, speed_multiplier, delta)
			horizontal = _move_velocity
			if aim_dir != Vector3.ZERO:
				movement.rotate_toward(self, aim_dir, delta)
			_set_state(_locomotion_state(wish))
		State.DASH:
			horizontal = dash.process_dash(delta)
			rotation.y = PlayerMovement.yaw_from_direction(dash.direction)
		State.ATTACK:
			_move_velocity = movement.compute_velocity(_move_velocity, wish, combat.get_move_speed_multiplier() * speed_multiplier, delta)
			horizontal = _move_velocity + combat.get_lunge_velocity()
			rotation.y = PlayerMovement.yaw_from_direction(combat.attack_direction)
		State.STAGGER:
			_move_velocity = movement.compute_velocity(_move_velocity, Vector3.ZERO, 0.0, delta)
			horizontal = _move_velocity

	velocity = Vector3(horizontal.x, movement.compute_vertical(velocity.y, is_on_floor(), delta), horizontal.z)
	move_and_slide()

	if state == State.IDLE or state == State.MOVE or state == State.STAGGER:
		# Contro un muro la velocità "accumulata" segue quella reale dopo lo scivolamento.
		_move_velocity = Vector3(velocity.x, 0.0, velocity.z)


func get_facing_direction() -> Vector3:
	return -global_basis.z


func get_iframes_remaining() -> float:
	return _iframes


## Evocazioni alleate vive (per l'HUD di debug).
func count_minions() -> int:
	var total := 0
	for node: Node in get_tree().get_nodes_in_group(Minion.ALL_GROUP):
		if is_instance_valid(node):
			total += 1
	return total


func _locomotion_state(wish: Vector3) -> State:
	return State.MOVE if wish.length_squared() > 0.0001 else State.IDLE


func _can_start_dash() -> bool:
	if not dash.can_dash() or state == State.STAGGER:
		return false
	if state != State.ATTACK:
		return true
	match combat.phase:
		PlayerCombat.Phase.RECOVERY:
			return dash.cancels_attack_recovery
		PlayerCombat.Phase.ACTIVE:
			return dash.cancels_attack_active
		PlayerCombat.Phase.STARTUP:
			return dash.cancels_attack_startup
		PlayerCombat.Phase.CHARGING, PlayerCombat.Phase.GUARDING:
			# Il dash annulla sempre carica e parata.
			return true
	return true


func _start_dash(wish: Vector3) -> void:
	_dash_buffer = 0.0
	if state == State.ATTACK:
		combat.cancel()
	var dir := wish if wish.length_squared() > 0.0001 else get_facing_direction()
	_set_state(State.DASH)
	if dash_through_enemies:
		collision_mask &= ~CombatTeam.ENEMY_BODY_LAYER
	dash.start(dir)


func _set_state(new_state: State) -> void:
	if new_state == state:
		return
	var previous := state
	state = new_state
	state_changed.emit(previous, new_state)


func _on_attack_pressed(kind: AttackData.Kind) -> void:
	combat.buffer_input(kind)


func _on_dash_pressed() -> void:
	_dash_buffer = dash_input_buffer


func _on_dash_ended() -> void:
	if dash_through_enemies:
		collision_mask |= CombatTeam.ENEMY_BODY_LAYER
	_move_velocity = dash.direction * movement.max_speed * dash.exit_speed_ratio
	if state == State.DASH:
		_set_state(_locomotion_state(input_component.move_direction))


## Colpo subito (dopo la parata, se c'era): i-frame, reazione salvo super armor.
func _on_hurt(payload: HitPayload) -> void:
	if debug_god_mode:
		health.reset()
	hurt.emit(payload)
	if payload.blocked:
		return
	_iframes = hit_iframes
	_move_velocity += Vector3(payload.knockback.x, 0.0, payload.knockback.z) * hurt_knockback_scale
	if combat.has_super_armor() or state == State.DASH:
		return
	combat.cancel()
	_stagger = stagger_time
	_set_state(State.STAGGER)


## Danno subito ridotto finché si è dentro una propria area protettiva.
func _protective_area_multiplier() -> float:
	var multiplier := 1.0
	for node: Node in get_tree().get_nodes_in_group(HitArea.PROTECTIVE_GROUP):
		var area := node as HitArea
		if area != null and area.run != null and area.run.source == self and area.contains_point(global_position):
			multiplier = minf(multiplier, area.spawn.source_damage_taken_multiplier)
	return multiplier


## Hitstop e tremolio vengono dal payload: ogni sorgente (melee, proiettile, area) ha i suoi.
func _on_hit_landed(_target: Node, payload: HitPayload) -> void:
	var camera := get_viewport().get_camera_3d() as IsometricCamera
	if camera != null and payload.screen_shake > 0.0:
		camera.add_trauma(payload.screen_shake * screen_shake_multiplier)
	_apply_hitstop(payload.hitstop)


func _apply_hitstop(duration: float) -> void:
	if duration <= 0.0:
		return
	_hitstop_id += 1
	var id := _hitstop_id
	Engine.time_scale = hitstop_time_scale
	# Timer in tempo reale (ignora time_scale).
	await get_tree().create_timer(duration, true, false, true).timeout
	if id == _hitstop_id:
		Engine.time_scale = 1.0
