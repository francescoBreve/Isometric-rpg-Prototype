class_name HordeDirector
extends Node
## Direttore dell'orda: livello che sale col tempo, budget che si accumula e si
## spende per far comparire nemici (tipi scelti per peso, con limiti di vivi e
## quote), ondate periodiche seguite da una pausa, scelta dei punti di comparsa.
## Tutti i numeri sono nella HordeConfig. Casualità: CombatRng con il seed della
## config, quindi la stessa partita produce le stesse comparse.

signal level_changed(level: int)
signal wave_warning(index: int)
signal wave_started(index: int)
signal enemy_spawned(enemy: Enemy, point_index: int)
signal enemy_killed(enemy: Enemy, killer_payload: HitPayload)
## Solo per stanze a ondate finite (config.infinite = false).
signal finished

const DIRECTOR_GROUP := &"horde_director"

@export var config: HordeConfig
## Dove vengono aggiunti i nemici.
@export var enemies_root: Node3D
## Gruppo dei Marker3D dei punti di comparsa.
@export var spawn_point_group: StringName = &"horde_spawn_points"

var player: Node3D
var running: bool = false
var paused: bool = false
var time: float = 0.0
var level: int = 1
var max_level: int = 1
var budget: float = 0.0
var kills: int = 0
var wave_index: int = 0
var next_wave_time: float = 0.0
var alive: Array[Enemy] = []
## Storico delle comparse [id, indice del punto] (test di riproducibilità).
var spawn_log: Array = []

var _level_offset: int = 0
var _pause_left: float = 0.0
var _wave_warned: bool = false
var _wave_active_left: float = 0.0
var _last_point: int = -1


func _ready() -> void:
	add_to_group(DIRECTOR_GROUP)


## Nuova partita da zero.
func start() -> void:
	clear()
	CombatRng.set_seed(config.rng_seed)
	time = 0.0
	_level_offset = 0
	level = config.debug_start_level
	max_level = level
	budget = config.starting_budget
	kills = 0
	wave_index = 0
	next_wave_time = config.wave_interval if config.wave_interval > 0.0 else INF
	_pause_left = 0.0
	_wave_warned = false
	_wave_active_left = 0.0
	_last_point = -1
	spawn_log.clear()
	paused = false
	running = true


func stop() -> void:
	running = false


## Rimuove tutti i nemici (uscita, "Riprova").
func clear() -> void:
	for enemy: Enemy in alive:
		if is_instance_valid(enemy):
			enemy.queue_free()
	alive.clear()


func _physics_process(delta: float) -> void:
	tick(delta)


## Avanza il direttore di delta secondi (pubblico per i test).
func tick(delta: float) -> void:
	if not running or paused:
		return
	time += delta
	_update_level()
	if config.wave_interval > 0.0:
		if not _wave_warned and time >= next_wave_time - config.wave_warning_time:
			_wave_warned = true
			wave_warning.emit(wave_index + 1)
		if time >= next_wave_time:
			_start_wave()
	if _pause_left > 0.0:
		_pause_left -= delta
		return
	budget += config.get_budget_rate(level) * delta
	_spend_budget()


func _update_level() -> void:
	var new_level := config.debug_start_level + _level_offset + floori(time / config.level_interval)
	if new_level != level:
		level = new_level
		max_level = maxi(max_level, level)
		level_changed.emit(level)


func get_max_alive() -> int:
	return config.get_max_alive(level) + (config.wave_extra_alive if _wave_active_left > 0.0 else 0)


## Pesi correnti per tipo (per il debug HUD).
func get_weights() -> Dictionary:
	var weights := {}
	for data: EnemyData in config.enemies:
		weights[data.id] = data.get_weight(level)
	return weights


func count_alive(data: EnemyData) -> int:
	var count := 0
	for enemy: Enemy in alive:
		if is_instance_valid(enemy) and enemy.data == data:
			count += 1
	return count


# --- Comandi di debug ----------------------------------------------------------

func debug_level_up() -> void:
	_level_offset += 1
	_update_level()


func debug_wave_now() -> void:
	next_wave_time = time
	_wave_warned = true
	tick(0.0)


func debug_kill_all() -> void:
	for enemy: Enemy in alive.duplicate():
		if is_instance_valid(enemy) and not enemy.is_dying:
			enemy.health.take_damage(enemy.health.current_health + 1.0)


# --- Comparse -------------------------------------------------------------------

func _start_wave() -> void:
	wave_index += 1
	next_wave_time += config.wave_interval
	_wave_warned = false
	wave_started.emit(wave_index)
	budget += config.wave_budget + config.wave_budget_per_level * (level - 1)
	_wave_active_left = 1.0
	_spend_budget()
	_wave_active_left = 0.0
	_pause_left = config.wave_pause
	if not config.infinite and config.total_waves > 0 and wave_index >= config.total_waves:
		running = false
		finished.emit()


func _spend_budget() -> void:
	var guard := 0
	while guard < 64:
		guard += 1
		_prune_alive()
		if alive.size() >= get_max_alive():
			return
		var data := _pick_type()
		if data == null or budget < data.cost:
			return
		var point := _pick_point()
		if point < 0:
			return
		_spawn(data, point)


## Tipo scelto a caso per peso, tra quelli che rispettano la loro quota.
func _pick_type() -> EnemyData:
	var candidates: Array[EnemyData] = []
	var total := 0.0
	for data: EnemyData in config.enemies:
		var weight := data.get_weight(level)
		if weight <= 0.0:
			continue
		var quota := maxi(1, floori(data.max_share * config.get_max_alive(level))) if data.max_share < 1.0 else 1 << 30
		if count_alive(data) + 1 > quota:
			continue
		candidates.append(data)
		total += weight
	if candidates.is_empty() or total <= 0.0:
		return null
	var roll := CombatRng.next_float() * total
	for data: EnemyData in candidates:
		roll -= data.get_weight(level)
		if roll <= 0.0:
			return data
	return candidates.back()


## Punto di comparsa: mai vicino al giocatore, mai lo stesso due volte di fila,
## preferibilmente fuori dallo schermo.
func _pick_point() -> int:
	var points := get_tree().get_nodes_in_group(spawn_point_group)
	if points.is_empty():
		return -1
	var allowed: Array[int] = []
	var offscreen: Array[int] = []
	var camera := get_viewport().get_camera_3d()
	var screen := get_viewport().get_visible_rect()
	for i in points.size():
		if i == _last_point:
			continue
		var at := (points[i] as Node3D).global_position
		if player != null and _flat_distance(at, player.global_position) < config.spawn_min_distance + config.spawn_jitter:
			continue
		allowed.append(i)
		if camera != null and (camera.is_position_behind(at) or not screen.has_point(camera.unproject_position(at))):
			offscreen.append(i)
	var pool := offscreen if config.prefer_offscreen and not offscreen.is_empty() else allowed
	if pool.is_empty():
		return -1
	return pool[mini(floori(CombatRng.next_float() * pool.size()), pool.size() - 1)]


func _spawn(data: EnemyData, point_index: int) -> void:
	var point := get_tree().get_nodes_in_group(spawn_point_group)[point_index] as Node3D
	var enemy := data.scene.instantiate() as Enemy
	var elite := CombatRng.next_float() < config.get_elite_chance(level)
	enemy.setup(data, level, elite, config.get_health_multiplier(level), config.get_damage_multiplier(level))
	var angle := CombatRng.next_float() * TAU
	var offset := Vector3(cos(angle), 0.0, sin(angle)) * CombatRng.next_float() * config.spawn_jitter
	enemies_root.add_child(enemy)
	enemy.global_position = point.global_position + offset
	enemy.died.connect(_on_enemy_died)
	alive.append(enemy)
	budget -= data.cost
	_last_point = point_index
	spawn_log.append([str(data.id), point_index])
	enemy_spawned.emit(enemy, point_index)


func _on_enemy_died(enemy: Enemy, killer_payload: HitPayload) -> void:
	kills += 1
	alive.erase(enemy)
	enemy_killed.emit(enemy, killer_payload)


func _prune_alive() -> void:
	for i in range(alive.size() - 1, -1, -1):
		if not is_instance_valid(alive[i]):
			alive.remove_at(i)


static func _flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
