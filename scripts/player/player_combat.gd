class_name PlayerCombat
extends Node
## Attacchi e combo, guidati interamente dai dati.
##
## - Gli attacchi iniziali vengono dall'arma impugnata (PlayerArsenal).
## - L'albero delle combo è nei dati (next_light / next_heavy, counter_light /
##   counter_heavy dopo una parata perfetta).
## - All'avvio di ogni attacco si costruisce il contesto con FusionResolver
##   (ResolvedAttack) e un AttackRun che gestisce spawn, colpi e behavior.
## - Gli input vengono memorizzati in un buffer e consumati appena è possibile
##   concatenare (vedi AttackData.get_chain_open_time()). Un attacco a pressione
##   prolungata in buffer parte solo se il tasto è ancora premuto.
## - La hitbox del braccio è accesa solo durante la fase attiva.
## - Velocità d'attacco: il tempo dell'attacco scorre più veloce (anticipazione,
##   colpo, recupero, combo_open_time), non la finestra di combo né il buffer.
## - CHARGE: fase CHARGING finché si tiene premuto; al rilascio la copia caricata
##   dell'attacco viene risolta di nuovo (la carica passa per le HostMetrics).
## - GUARD: fase GUARDING finché si tiene premuto; intercept_hit() blocca i colpi
##   frontali, e nei primi perfect_window secondi la parata è perfetta.
## Il Player decide QUANDO si può attaccare (es. non durante il dash) chiamando
## try_start_buffered(); questo componente decide COSA eseguire.

signal attack_started(attack: AttackData)
signal attack_hit(target: Node, attack: AttackData)
## Ogni colpo andato a segno (melee, proiettili, aree), con il suo payload.
signal hit_landed(target: Node, payload: HitPayload)
signal combo_reset
signal phase_changed(phase: Phase)
signal attack_finished(attack: AttackData)
signal perfect_parry(payload: HitPayload)
signal guard_blocked(payload: HitPayload)
signal charge_released(charge: float)

enum Phase { NONE, STARTUP, ACTIVE, RECOVERY, CHARGING, GUARDING }

@export var arsenal: PlayerArsenal
@export var hitbox: Hitbox
@export var spawner: AttackSpawner
@export var input_component: PlayerInput
## Status del giocatore (velocità d'attacco, Frenesia...).
@export var status: StatusEffectComponent
## Un input premuto fino a questo tempo prima che si possa concatenare viene eseguito appena possibile.
@export_range(0.0, 1.0, 0.01, "suffix:s") var input_buffer_time: float = 0.2
## Moltiplicatore globale dei danni (aggancio per i potenziamenti roguelike).
@export var damage_multiplier: float = 1.0
## Frazione dell'anticipazione in cui parte l'affondo (0 = da subito, 1 = solo nella fase attiva).
@export_range(0.0, 1.0, 0.05) var lunge_start_ratio: float = 0.4

## Nodo dell'albero delle combo dell'ospite (da qui vengono next_light/next_heavy).
var current_attack: AttackData
## Contesto risolto dell'attacco corrente (statistiche, tempi e aspetto effettivi).
var current_resolved: ResolvedAttack
var current_run: AttackRun
## L'ultimo contesto risolto (resta dopo la fine dell'attacco, per il debug).
var last_resolved: ResolvedAttack
var phase: Phase = Phase.NONE
var attack_time: float = 0.0
var attack_direction: Vector3 = Vector3.FORWARD
## Sequenza della combo in corso, es. [L, L, H] (per debug/UI).
var combo_chain: Array[AttackData.Kind] = []
## Moltiplicatore della velocità dell'attacco corrente.
var attack_speed: float = 1.0
## Carica dell'ultimo attacco caricato (0..1).
var last_charge: float = 0.0

## Attacco da cui proseguire la combo dopo che è finito (durante la finestra).
var _last_attack: AttackData
var _window_remaining: float = 0.0
var _buffered: bool = false
var _buffered_kind: AttackData.Kind = AttackData.Kind.LIGHT
var _buffer_age: float = 0.0
var _kind: AttackData.Kind = AttackData.Kind.LIGHT
var _aim_point: Vector3 = Vector3.ZERO
var _charge_time: float = 0.0
var _force_full_charge: bool = false
var _guard_time: float = 0.0
var _counter_source: AttackData
var _counter_remaining: float = 0.0
var _leap_from: Vector3
var _leap_to: Vector3
## Parata durante la carica (impostata da un FusionBehavior, es. Pugno Bastione).
var _charge_guard_active: bool = false
var _charge_guard_arc: float = 120.0
var _charge_guard_reduction: float = 0.7
var _charge_guard_perfect: float = 0.15

@onready var _body: Node3D = get_parent() as Node3D


func _ready() -> void:
	if hitbox != null:
		hitbox.hit.connect(_on_hitbox_hit)
	if arsenal != null:
		arsenal.weapon_equipped.connect(_on_loadout_changed)
		arsenal.modules_changed.connect(_on_loadout_changed)


func is_attacking() -> bool:
	return current_attack != null


func is_charging() -> bool:
	return phase == Phase.CHARGING


func is_guarding() -> bool:
	return phase == Phase.GUARDING


## Durante carica e parata il giocatore può ancora girarsi verso il cursore.
func is_aiming_phase() -> bool:
	return phase == Phase.CHARGING or phase == Phase.GUARDING


## L'AttackData con cui si sta attaccando davvero (sostituto REPLACE o copia caricata).
func get_effective_attack() -> AttackData:
	return current_resolved.attack if current_resolved != null else current_attack


func get_attack_speed() -> float:
	return attack_speed if is_attacking() else 1.0


## Carica in corso (0..1) durante CHARGING.
func get_charge_progress() -> float:
	if phase != Phase.CHARGING or current_attack == null:
		return 0.0
	if _force_full_charge:
		return 1.0
	return _charge_fraction(current_attack, _charge_time)


func get_counter_remaining() -> float:
	return _counter_remaining if _counter_source != null else 0.0


func get_guard_time() -> float:
	return _guard_time


func buffer_input(kind: AttackData.Kind) -> void:
	_buffered = true
	_buffered_kind = kind
	_buffer_age = 0.0


func has_buffered_input() -> bool:
	return _buffered


func get_buffered_kind() -> AttackData.Kind:
	return _buffered_kind


func get_buffer_age() -> float:
	return _buffer_age


func get_window_remaining() -> float:
	return _window_remaining


## Da chiamare ogni frame prima di update(): mira corrente.
func update_aim(aim_direction: Vector3, aim_point: Vector3) -> void:
	_aim_point = aim_point
	if is_aiming_phase() and aim_direction.length_squared() > 0.0001:
		attack_direction = aim_direction.normalized()


## Avanza i timer di attacco, buffer, finestra di combo, carica e parata.
func update(delta: float) -> void:
	if _buffered:
		_buffer_age += delta
		if _buffer_age > input_buffer_time:
			_buffered = false
	if _counter_remaining > 0.0:
		_counter_remaining -= delta
		if _counter_remaining <= 0.0:
			_counter_source = null
	if current_attack != null:
		match phase:
			Phase.CHARGING:
				_charge_time += delta
				if _force_full_charge or not _is_held(_kind) or _charge_time >= current_attack.charge_max_time:
					_release_charge()
			Phase.GUARDING:
				_guard_time += delta
				if not _is_held(_kind):
					_end_guard()
			_:
				attack_time += delta * attack_speed
				_update_phase()
		if current_run != null and current_attack != null and not is_aiming_phase():
			current_run.update(attack_time)
	elif _last_attack != null:
		_window_remaining -= delta
		if _window_remaining <= 0.0:
			reset_combo()


## Prova a eseguire l'input nel buffer. Ritorna true se è partito un attacco.
func try_start_buffered(aim_direction: Vector3, aim_point: Vector3 = Vector3.ZERO) -> bool:
	if not _buffered:
		return false
	var next := _resolve_next(_buffered_kind)
	if next == null:
		return false
	_buffered = false
	if next.hold_mode != AttackData.HoldMode.NONE and not _is_held(_buffered_kind):
		# Un attacco a pressione prolungata parte solo se il tasto è ancora premuto.
		return false
	_start_attack(next, _buffered_kind, aim_direction, aim_point)
	return true


## Interrompe l'attacco corrente (dash, colpo subito) e azzera la combo.
func cancel() -> void:
	if current_attack == null:
		return
	if hitbox != null:
		hitbox.deactivate()
	_end_run()
	current_attack = null
	current_resolved = null
	_charge_guard_active = false
	_set_phase(Phase.NONE)
	reset_combo()


func reset_combo() -> void:
	var had_combo := _last_attack != null or not combo_chain.is_empty()
	_last_attack = null
	_window_remaining = 0.0
	combo_chain.clear()
	if status != null:
		status.clear_combo_statuses()
	if had_combo:
		combo_reset.emit()


## Velocità di movimento dovuta all'attacco (affondo o balzo), già scalata dalla velocità d'attacco.
func get_lunge_velocity() -> Vector3:
	var attack := get_effective_attack()
	if attack == null or is_aiming_phase():
		return Vector3.ZERO
	if attack.movement_mode == AttackData.MovementMode.LEAP_TO_AIM:
		if attack_time >= attack.startup_time or attack.startup_time <= 0.0:
			return Vector3.ZERO
		return (_leap_to - _leap_from) / attack.startup_time * attack_speed
	if attack.lunge_distance <= 0.0:
		return Vector3.ZERO
	var lunge_start := attack.startup_time * lunge_start_ratio
	var lunge_end := attack.startup_time + attack.active_time
	var duration := lunge_end - lunge_start
	if duration <= 0.0 or attack_time < lunge_start or attack_time >= lunge_end:
		return Vector3.ZERO
	return attack_direction * (attack.lunge_distance / duration) * attack_speed


## Altezza visiva del balzo (arco) in questo istante.
func get_leap_height() -> float:
	var attack := get_effective_attack()
	if attack == null or attack.movement_mode != AttackData.MovementMode.LEAP_TO_AIM or is_aiming_phase():
		return 0.0
	if attack.startup_time <= 0.0 or attack_time >= attack.startup_time:
		return 0.0
	return sin(PI * attack_time / attack.startup_time) * attack.leap_height


func is_leap_invulnerable() -> bool:
	var attack := get_effective_attack()
	return attack != null and attack.leap_invulnerable and attack.movement_mode == AttackData.MovementMode.LEAP_TO_AIM \
		and phase == Phase.STARTUP


func get_move_speed_multiplier() -> float:
	var attack := get_effective_attack()
	if attack == null:
		return 1.0
	if is_aiming_phase():
		return attack.hold_move_multiplier
	return attack.move_speed_multiplier


func has_super_armor() -> bool:
	return is_attacking() and current_resolved != null and current_resolved.super_armor


func get_damage_taken_multiplier() -> float:
	return current_resolved.damage_taken_multiplier if is_attacking() and current_resolved != null else 1.0


## Usata da un FusionBehavior (es. Pugno Bastione): parata frontale durante la carica.
func enable_charge_guard(arc_degrees: float, damage_reduction: float, perfect_window: float) -> void:
	_charge_guard_active = true
	_charge_guard_arc = arc_degrees
	_charge_guard_reduction = damage_reduction
	_charge_guard_perfect = perfect_window


func disable_charge_guard() -> void:
	_charge_guard_active = false


## Porta subito la carica al 100% (rilasciata al prossimo aggiornamento).
func force_full_charge() -> void:
	if phase == Phase.CHARGING:
		_force_full_charge = true


## Chiamata dalla Hurtbox del giocatore prima del danno. false = colpo annullato
## (parata perfetta); true = colpo subito, eventualmente ridotto (blocco).
func intercept_hit(payload: HitPayload) -> bool:
	var guarding := phase == Phase.GUARDING or (phase == Phase.CHARGING and _charge_guard_active)
	if not guarding or current_attack == null:
		return true
	var attack := get_effective_attack()
	var arc := attack.guard_arc_degrees
	var reduction := attack.guard_damage_reduction
	var perfect := attack.perfect_window
	var held_time := _guard_time
	if phase == Phase.CHARGING:
		arc = _charge_guard_arc
		reduction = _charge_guard_reduction
		perfect = _charge_guard_perfect
		held_time = _charge_time
	var attacker := payload.carrier as Node3D
	if attacker == null:
		attacker = payload.source as Node3D
	if attacker != null and is_instance_valid(attacker):
		var to_attacker := attacker.global_position - _body.global_position
		to_attacker.y = 0.0
		if to_attacker.length_squared() > 0.0001 and rad_to_deg(attack_direction.angle_to(to_attacker.normalized())) > arc * 0.5:
			return true
	if held_time <= perfect:
		_on_perfect_parry(payload, attack)
		return false
	payload.damage *= 1.0 - reduction
	payload.knockback *= 0.2
	payload.blocked = true
	guard_blocked.emit(payload)
	return true


func _on_perfect_parry(payload: HitPayload, guard_attack: AttackData) -> void:
	var projectile := payload.carrier as Projectile
	if projectile != null:
		var back := _aim_point - _body.global_position
		back.y = 0.0
		projectile.reflect(CombatTeam.Team.PLAYER, back if back.length_squared() > 0.01 else attack_direction, _body)
	elif payload.source_status != null and guard_attack.parry_stun_status != null:
		payload.source_status.apply_status(guard_attack.parry_stun_status, 1, guard_attack.parry_stun_status.duration, 1.0, _body)
	if current_attack != null and (current_attack.counter_light != null or current_attack.counter_heavy != null):
		_counter_source = current_attack
		_counter_remaining = current_attack.counter_window
	perfect_parry.emit(payload)


func _get_root(kind: AttackData.Kind) -> AttackData:
	if arsenal == null or arsenal.equipped == null:
		return null
	var weapon := arsenal.equipped.data
	return weapon.root_light if kind == AttackData.Kind.LIGHT else weapon.root_heavy


## Quale attacco eseguire per un input di tipo kind, oppure null se ora non si può.
func _resolve_next(kind: AttackData.Kind) -> AttackData:
	# Dopo una parata perfetta i contrattacchi hanno la precedenza (anche durante la parata).
	if _counter_source != null and _counter_remaining > 0.0:
		var counter := _counter_source.get_counter(kind)
		if counter != null:
			return counter
	if current_attack != null:
		if is_aiming_phase():
			return null
		# Durante un attacco si concatena solo dopo l'apertura e solo se esiste il ramo.
		if attack_time < get_effective_attack().get_chain_open_time():
			return null
		return current_attack.get_next(kind)
	if _last_attack != null:
		var next := _last_attack.get_next(kind)
		if next != null:
			return next
		# Ramo inesistente: si riparte da capo.
		reset_combo()
	return _get_root(kind)


func _resolve(attack: AttackData, kind: AttackData.Kind, charged: AttackData = null) -> ResolvedAttack:
	var weapon: WeaponInstance = arsenal.equipped if arsenal != null else null
	var registry: FusionRegistry = arsenal.registry if arsenal != null else null
	return FusionResolver.resolve(weapon, attack, kind, registry, charged)


func _start_attack(attack: AttackData, kind: AttackData.Kind, aim_direction: Vector3, aim_point: Vector3) -> void:
	_end_run()
	if _counter_source != null and _counter_source.get_counter(kind) == attack:
		_counter_source = null
		_counter_remaining = 0.0
	_charge_guard_active = false
	_force_full_charge = false
	var is_root := current_attack == null and _last_attack == null
	if is_root:
		combo_chain.clear()
	combo_chain.append(kind)
	current_attack = attack
	_kind = kind
	_last_attack = null
	_window_remaining = 0.0
	attack_time = 0.0
	_charge_time = 0.0
	_guard_time = 0.0
	if aim_direction.length_squared() > 0.0001:
		attack_direction = aim_direction.normalized()
	elif _body != null:
		attack_direction = -_body.global_basis.z
	_aim_point = aim_point
	_apply_resolution(_resolve(attack, kind))
	attack_started.emit(current_resolved.attack)
	match attack.hold_mode:
		AttackData.HoldMode.CHARGE:
			_set_phase(Phase.CHARGING)
		AttackData.HoldMode.GUARD:
			_set_phase(Phase.GUARDING)
		_:
			_set_phase(Phase.STARTUP)


## Imposta il contesto risolto: hitbox, velocità d'attacco, balzo, AttackRun.
func _apply_resolution(resolved: ResolvedAttack) -> void:
	_end_run()
	current_resolved = resolved
	last_resolved = resolved
	if hitbox != null:
		hitbox.deactivate()
		hitbox.configure_attack_shape(resolved.hitbox_shape, resolved.hitbox_size, resolved.hitbox_offset)
	attack_speed = resolved.attack_speed_multiplier * (status.get_attack_speed_multiplier() if status != null else 1.0)
	attack_speed = maxf(attack_speed, 0.1)
	var attack := resolved.attack
	if attack.movement_mode == AttackData.MovementMode.LEAP_TO_AIM and _body != null:
		_leap_from = _body.global_position
		var to_target := _aim_point - _leap_from
		to_target.y = 0.0
		if to_target.length_squared() < 0.01:
			to_target = attack_direction * attack.leap_max_distance
		to_target = to_target.limit_length(attack.leap_max_distance)
		_leap_to = _leap_from + to_target
		if to_target.length_squared() > 0.01:
			attack_direction = to_target.normalized()
	current_run = AttackRun.new(resolved, _body, spawner, attack_direction, CombatTeam.Team.PLAYER)
	current_run.damage_multiplier = damage_multiplier
	current_run.hit_landed.connect(_on_run_hit_landed)
	current_run.start()


func _charge_fraction(attack: AttackData, held: float) -> float:
	if held < attack.charge_min_time:
		return 0.0
	var span := maxf(attack.charge_max_time - attack.charge_min_time, 0.001)
	return clampf((held - attack.charge_min_time) / span, 0.0, 1.0)


## Rilascio della carica: la copia caricata viene risolta di nuovo e l'attacco parte.
func _release_charge() -> void:
	var charge := 1.0 if _force_full_charge else _charge_fraction(current_attack, _charge_time)
	last_charge = charge
	_force_full_charge = false
	_charge_guard_active = false
	var source_attack := current_attack
	_apply_resolution(_resolve(source_attack, _kind, source_attack.make_charged_copy(charge)))
	attack_time = 0.0
	charge_released.emit(charge)
	_set_phase(Phase.STARTUP)


## Fine della parata (tasto rilasciato): si passa al recupero.
func _end_guard() -> void:
	var attack := get_effective_attack()
	attack_time = attack.startup_time + attack.active_time
	_set_phase(Phase.RECOVERY)


## Una sola transizione per frame: la fase attiva dura sempre almeno un frame fisico.
func _update_phase() -> void:
	var attack := get_effective_attack()
	match phase:
		Phase.STARTUP:
			if attack_time >= attack.startup_time:
				_set_phase(Phase.ACTIVE)
				if hitbox != null and current_resolved.melee_enabled:
					hitbox.activate(current_resolved.hit_interval)
		Phase.ACTIVE:
			if attack_time >= attack.startup_time + attack.active_time:
				if hitbox != null:
					hitbox.deactivate()
				if current_run != null:
					current_run.on_active_end()
				_set_phase(Phase.RECOVERY)
		Phase.RECOVERY:
			if attack_time >= attack.get_total_time():
				_finish_attack()


func _finish_attack() -> void:
	var finished := current_attack
	var effective := get_effective_attack()
	_end_run()
	current_attack = null
	current_resolved = null
	_set_phase(Phase.NONE)
	attack_finished.emit(effective)
	if finished.has_followups():
		_last_attack = finished
		_window_remaining = effective.combo_window
		if _window_remaining <= 0.0:
			reset_combo()
	else:
		reset_combo()


## Chiude l'AttackRun corrente (i suoi proiettili in volo restano validi).
func _end_run() -> void:
	if current_run != null:
		current_run.finish()
		current_run = null


func _set_phase(new_phase: Phase) -> void:
	if phase == new_phase:
		return
	phase = new_phase
	phase_changed.emit(phase)


func _is_held(kind: AttackData.Kind) -> bool:
	return input_component != null and input_component.is_attack_held(kind)


func _on_hitbox_hit(hurtbox: Hurtbox) -> void:
	if current_run == null or current_resolved == null:
		return
	var knockback_dir := attack_direction
	if current_resolved.knockback_mode == AttackData.KnockbackMode.RADIAL and _body != null:
		var away := hurtbox.global_position - _body.global_position
		away.y = 0.0
		if away.length_squared() > 0.0001:
			knockback_dir = away.normalized()
	var payload := current_run.make_melee_payload(hurtbox, knockback_dir, hitbox.get_shape_global_position())
	if hurtbox.receive_hit(payload):
		current_run.report_hit(hurtbox, payload)


func _on_run_hit_landed(target: Node, payload: HitPayload) -> void:
	hit_landed.emit(target, payload)
	attack_hit.emit(target, payload.resolved.attack if payload.resolved != null else null)


## Cambiare arma o moduli azzera la combo (il cambio è vietato durante attacco/dash).
func _on_loadout_changed(_weapon: WeaponInstance) -> void:
	_buffered = false
	last_resolved = null
	reset_combo()
