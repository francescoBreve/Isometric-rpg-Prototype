class_name EnemyBrain
extends Node
## Macchina a stati comune dei nemici, guidata dai valori di EnemyData:
##   SPAWNING -> CHASE/POSITION -> WINDUP (preavviso = startup_time) -> ATTACK
##   (fase attiva) -> RECOVER (recupero, vulnerabile) -> CHASE/POSITION
##   STAGGER (poise superato), STUNNED (status che stordisce), DEAD.
## Le sottoclassi (DevourerBrain, SpitterBrain) decidono solo dove stare e quale
## attacco usare in _think(): la scelta è nel codice perché "inseguire" e "tenersi
## a distanza con linea di vista" sono logiche diverse, mentre i numeri (distanze,
## cooldown, attacchi) restano nei dati.
##
## Gli attacchi passano dallo stesso percorso del giocatore: FusionResolver (senza
## moduli) + AttackRun con squadra ENEMY, hitbox e AttackSpawner del nemico.

signal state_changed(from: State, to: State)
## Il colpo parte (fine del preavviso): per test e statistiche.
signal attack_executed(attack: AttackData)

enum State { SPAWNING, CHASE, POSITION, WINDUP, ATTACK, RECOVER, STAGGER, STUNNED, DEAD }

var state: State = State.SPAWNING
var state_time: float = 0.0
var current_attack: AttackData
var attack_direction: Vector3 = Vector3.FORWARD

var _cooldowns: Dictionary = {}
var _run: AttackRun

@onready var enemy: Enemy = get_parent() as Enemy


## Stato di movimento del tipo di nemico (CHASE o POSITION).
func _movement_state() -> State:
	return State.CHASE


## Da ridefinire: movimento e scelta dell'attacco. Chiamata negli stati di movimento.
func _think(_delta: float) -> void:
	pass


func physics_step(delta: float) -> void:
	state_time += delta
	for key: Variant in _cooldowns.keys():
		_cooldowns[key] = float(_cooldowns[key]) - delta
	if enemy.is_spawning:
		_set_state(State.SPAWNING)
		enemy.stop()
		return
	if enemy.status.is_stunned():
		if state == State.WINDUP or state == State.ATTACK:
			_cancel_attack()
		_set_state(State.STUNNED)
		enemy.stop()
		return
	match state:
		State.SPAWNING, State.STUNNED:
			_set_state(_movement_state())
		State.CHASE, State.POSITION:
			_think(delta)
		State.WINDUP:
			enemy.stop()
			enemy.set_telegraph_progress(clampf(state_time / maxf(current_attack.startup_time, 0.01), 0.0, 1.0))
			if state_time >= current_attack.startup_time:
				_execute()
		State.ATTACK:
			_run.update(current_attack.startup_time + state_time)
			if current_attack.lunge_distance > 0.0 and current_attack.active_time > 0.0:
				# Balzo/affondo: lunge_distance percorsa durante la fase attiva.
				enemy.desired_velocity = attack_direction * (current_attack.lunge_distance / current_attack.active_time)
			else:
				enemy.stop()
			if state_time >= current_attack.active_time:
				enemy.hitbox.deactivate()
				_run.on_active_end()
				enemy.stop()
				_set_state(State.RECOVER)
		State.RECOVER:
			enemy.stop()
			if state_time >= current_attack.recovery_time:
				_end_attack()
				_set_state(_movement_state())
		State.STAGGER:
			enemy.stop()
			if state_time >= enemy.data.stagger_time:
				_set_state(_movement_state())


func is_ready(attack: AttackData) -> bool:
	return attack != null and float(_cooldowns.get(attack, 0.0)) <= 0.0


## Inizia il preavviso di un attacco verso il giocatore.
func start_attack(attack: AttackData, cooldown: float) -> void:
	current_attack = attack
	_cooldowns[attack] = cooldown + attack.get_total_time()
	var direction := enemy.to_player()
	attack_direction = direction.normalized() if direction.length_squared() > 0.0001 else -enemy.global_basis.z
	enemy.show_telegraph(attack, attack_direction)
	_set_state(State.WINDUP)


## Poise superato: interrompe l'attacco in corso.
func stagger() -> void:
	if state == State.DEAD or state == State.SPAWNING:
		return
	_cancel_attack()
	_set_state(State.STAGGER)


func on_death() -> void:
	_cancel_attack()
	_set_state(State.DEAD)


func _execute() -> void:
	enemy.hide_telegraph()
	var resolved := FusionResolver.resolve(null, current_attack, AttackData.Kind.LIGHT, null)
	_run = AttackRun.new(resolved, enemy, enemy.spawner, attack_direction, CombatTeam.Team.ENEMY)
	_run.damage_multiplier = enemy.damage_multiplier
	_run.start()
	if resolved.melee_enabled:
		enemy.hitbox.configure_attack_shape(resolved.hitbox_shape, resolved.hitbox_size, resolved.hitbox_offset)
		enemy.hitbox.activate(resolved.hit_interval)
	attack_executed.emit(current_attack)
	_set_state(State.ATTACK)


func _cancel_attack() -> void:
	enemy.hitbox.deactivate()
	enemy.hide_telegraph()
	_end_attack()


func _end_attack() -> void:
	if _run != null:
		_run.finish()
		_run = null


func _on_hitbox_hit(hurtbox: Hurtbox) -> void:
	if _run == null or state != State.ATTACK:
		return
	var payload := _run.make_melee_payload(hurtbox, attack_direction, enemy.hitbox.get_shape_global_position())
	if hurtbox.receive_hit(payload):
		_run.report_hit(hurtbox, payload)


func _set_state(new_state: State) -> void:
	if new_state == state:
		return
	var previous := state
	state = new_state
	state_time = 0.0
	state_changed.emit(previous, new_state)
