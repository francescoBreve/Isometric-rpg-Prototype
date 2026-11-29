extends SceneTree
## Test della stanza dell'orda e dei primi due nemici (headless, seed fisso).
## Esecuzione: godot --headless --path . --fixed-fps 60 -s tests/test_horde.gd

var arena: Node
var player: Player
var arsenal: PlayerArsenal
var gateway: HordeGateway
var room: HordeRoom
var director: HordeDirector
var devourer_data: EnemyData
var spitter_data: EnemyData
var _failures: int = 0
var _checks: int = 0
var _hurts: int = 0


func _initialize() -> void:
	arena = (load("res://scenes/main/test_arena.tscn") as PackedScene).instantiate()
	root.add_child(arena)
	current_scene = arena
	devourer_data = load("res://data/enemies/horde/devourer.tres")
	spitter_data = load("res://data/enemies/horde/spitter.tres")
	_run.call_deferred()


func _run() -> void:
	await _wait(0.2)
	player = arena.get_node("Player") as Player
	arsenal = player.arsenal
	gateway = arena.get_node("HordeGateway") as HordeGateway
	player.hurt.connect(func(_payload: HitPayload) -> void: _hurts += 1)

	await _test_room_state()
	await _test_director()
	await _test_devourer()
	await _test_spitter()
	await _test_status_and_mechanics()
	await _test_death_and_retry()
	await _test_exit_cleanup()
	await _test_performance()

	print("\n%s: %d controlli, %d falliti" % ["PASS" if _failures == 0 else "FAIL", _checks, _failures])
	quit(1 if _failures > 0 else 0)


# --- Stanza -------------------------------------------------------------------

func _test_room_state() -> void:
	_section("Ingresso: lo stato del giocatore si conserva")
	var gland := arsenal.add_weapon(load("res://data/weapons/flame_gland.tres"))
	var blade := arsenal.equipped
	arsenal.insert_module(blade, 0, gland)
	var inventory_before := arsenal.inventory.size()
	player.health.take_damage(40.0)
	gateway.enter()
	await _wait(0.2)
	room = gateway.room
	director = room.director
	_check(room != null and HordeRoom.active, "la stanza è aperta")
	_check(arsenal.equipped == blade and blade.slots[0] == gland and arsenal.inventory.size() == inventory_before,
		"arma, moduli e inventario conservati")
	_check(is_equal_approx(player.health.current_health, player.health.max_health), "salute ripristinata all'ingresso")
	_check(player.global_position.distance_to(room.get_entry_position()) < 1.0, "il giocatore è all'ingresso della stanza")
	_check(not gateway.entry_portal.enabled, "il portale d'ingresso è chiuso")
	_check(room.navigation.navigation_mesh.get_polygon_count() > 0, "navmesh cotta (%d poligoni)" % room.navigation.navigation_mesh.get_polygon_count())
	await _wait(3.3)
	_check(director.running, "dopo il conto alla rovescia il direttore parte")


# --- Direttore -------------------------------------------------------------------

func _test_director() -> void:
	_section("Direttore")
	player.debug_god_mode = true
	var config := director.config
	_check(config.get_budget_rate(5) > config.get_budget_rate(1), "il budget al secondo cresce con il livello")
	# Riproducibilità: stesse comparse con lo stesso seed (giocatore fermo, tick manuali).
	director.stop()
	var log_a := _simulate_spawns(40.0)
	var log_b := _simulate_spawns(40.0)
	_check(log_a.size() > 3 and log_a == log_b, "stesso seed, stessa sequenza di comparse (%d)" % log_a.size())
	# Distanza minima, livello, ondata.
	var too_close := [0]
	var wave_times: Array[float] = []
	var check_distance := func(enemy: Enemy, _point: int) -> void:
		var flat := Vector2(enemy.global_position.x - player.global_position.x, enemy.global_position.z - player.global_position.z)
		if flat.length() < config.spawn_min_distance:
			too_close[0] += 1
	var record_wave := func(_index: int) -> void: wave_times.append(director.time)
	director.enemy_spawned.connect(check_distance)
	director.wave_started.connect(record_wave)
	director.start()
	director.stop()
	var max_seen := 0
	var quota_broken := false
	for i in 200:
		director.running = true
		director.tick(0.25)
		director.running = false
		max_seen = maxi(max_seen, director.alive.size())
		# Durante un'ondata il limite sale di wave_extra_alive (scelta voluta).
		if director.alive.size() > config.get_max_alive(director.level) + config.wave_extra_alive:
			quota_broken = true
		var spitters := director.count_alive(spitter_data)
		if spitters > maxi(1, floori(spitter_data.max_share * config.get_max_alive(director.level))):
			quota_broken = true
	_check(director.level >= 2, "dopo 50 s il livello è salito (%d)" % director.level)
	_check(not wave_times.is_empty() and absf(wave_times[0] - config.wave_interval) <= 0.26, "l'ondata parte a %.2f s (attesa %.0f s)" % [wave_times[0] if not wave_times.is_empty() else -1.0, config.wave_interval])
	_check(not quota_broken, "massimo di nemici vivi e quota di Sputatori rispettati (max visto %d)" % max_seen)
	_check(too_close[0] == 0, "nessuna comparsa entro %.0f m dal giocatore" % config.spawn_min_distance)
	director.enemy_spawned.disconnect(check_distance)
	director.wave_started.disconnect(record_wave)
	director.debug_level_up()
	_check(director.level >= 3, "F4: +1 livello (%d)" % director.level)
	director.clear()
	await _wait(0.1)


func _simulate_spawns(seconds: float) -> Array:
	director.start()
	director.stop()
	for i in int(seconds * 4.0):
		director.running = true
		director.tick(0.25)
		director.running = false
	var result := director.spawn_log.duplicate(true)
	director.clear()
	return result


# --- Divoratore ------------------------------------------------------------------

func _test_devourer() -> void:
	_section("Divoratore")
	director.stop()
	var devourer := _spawn(devourer_data, Vector3(0, 0, -6))
	var brain := devourer.brain
	var executed_after_windup := [true, 0]
	brain.attack_executed.connect(func(attack: AttackData) -> void:
		executed_after_windup[1] += 1
		if brain.state != EnemyBrain.State.WINDUP or brain.state_time < attack.startup_time - 0.02:
			executed_after_windup[0] = false)
	_hurts = 0
	_place_player(Vector3(0, 0, 4))
	await _wait(6.0)
	_check(_hurts > 0, "raggiunge e colpisce il giocatore (%d colpi, god mode)" % _hurts)
	_check(executed_after_windup[1] > 0 and executed_after_windup[0], "il preavviso precede sempre il colpo (%d attacchi)" % executed_after_windup[1])
	# Poise: un colpo leggero non lo interrompe, un finisher sì.
	devourer.status.clear_all()
	await _wait(1.0)
	brain._set_state(EnemyBrain.State.CHASE)
	devourer.poise = 0.0
	_hit(devourer, 10.0)
	_check(brain.state != EnemyBrain.State.STAGGER, "colpo leggero (10): nessuno stagger")
	devourer.poise = 0.0
	_hit(devourer, 25.0)
	_check(brain.state == EnemyBrain.State.STAGGER, "finisher (25): stagger")
	devourer.queue_free()
	await _wait(0.3)


# --- Sputatore -------------------------------------------------------------------

func _test_spitter() -> void:
	_section("Sputatore")
	# Zona libera da pilastri (il pilastro centrale è in (0, 2)).
	_place_player(Vector3(10, 0, -12))
	var spitter := _spawn(spitter_data, Vector3(10, 0, -9))
	await _wait(5.0)
	var distance := spitter.distance_to_player()
	_check(distance >= 5.0 and distance <= 11.0, "si tiene nella fascia di distanza (%.1f m)" % distance)
	spitter.queue_free()
	await _wait(0.2)
	# Senza linea di vista non spara: il pilastro (-6, -5) sta tra i due; immobilizzato per non aggirarlo.
	_place_player(Vector3(-6, 0, 1))
	var hidden := _spawn(spitter_data, Vector3(-6, 0, -11))
	await _wait(1.0)
	_root(hidden, 6.0)
	var shots := [0]
	hidden.brain.attack_executed.connect(func(_attack: AttackData) -> void: shots[0] += 1)
	await _wait(3.0)
	_check(not hidden.has_line_of_sight() and shots[0] == 0, "senza linea di vista non spara")
	_place_player(Vector3(-2, 0, -4))
	await _wait(3.0)
	_check(hidden.has_line_of_sight() and shots[0] > 0, "con la linea di vista libera spara (%d)" % shots[0])
	hidden.queue_free()
	await _wait(0.3)
	# Proiettile: colpisce chi sta fermo, manca chi fa un dash di lato.
	var camera := arena.get_node("IsometricCamera") as Camera3D
	var screen_up := Vector3(-camera.global_basis.z.x, 0, -camera.global_basis.z.z).normalized()
	var stand := _local(Vector3(0, 0, 4))
	_place_player(Vector3(0, 0, 4))
	var shooter := _spawn(spitter_data, Vector3.ZERO)
	shooter.global_position = stand + screen_up * 8.0
	await _wait(0.9)
	_root(shooter, 20.0)
	_hurts = 0
	var fired := [0]
	shooter.brain.attack_executed.connect(func(_attack: AttackData) -> void: fired[0] += 1)
	while fired[0] < 1:
		await physics_frame
	await _wait(1.8)
	_check(_hurts > 0, "colpisce il giocatore fermo")
	await _wait(1.0)
	_hurts = 0
	_place_player(Vector3(0, 0, 4))
	while fired[0] < 2:
		await physics_frame
	await _wait(0.6)
	Input.action_press("move_right")
	_tap("dash")
	await _wait(0.3)
	Input.action_release("move_right")
	await _wait(1.5)
	_check(_hurts == 0, "manca il giocatore che fa un dash di lato")
	shooter.queue_free()
	await _wait(0.3)


# --- Status e meccaniche ---------------------------------------------------------

func _test_status_and_mechanics() -> void:
	_section("Status e meccaniche sui nemici")
	_place_player(Vector3(0, 0, 6))
	var stunned := _spawn(devourer_data, Vector3(0, 0, 4.5))
	await _wait(1.0)
	var stun := ResolvedHitEffect.new()
	stun.status = load("res://data/statuses/stun.tres")
	stun.duration = 2.0
	stunned.status.apply(stun)
	var attacks := [0]
	stunned.brain.attack_executed.connect(func(_attack: AttackData) -> void: attacks[0] += 1)
	await _wait(1.5)
	_check(attacks[0] == 0 and stunned.brain.state == EnemyBrain.State.STUNNED, "stordito non attacca")
	stunned.queue_free()
	var rooted := _spawn(devourer_data, Vector3(0, 0, -6))
	await _wait(1.0)
	_root(rooted, 2.0)
	var before := rooted.global_position
	await _wait(1.0)
	_check(rooted.global_position.distance_to(before) < 0.05, "immobilizzato non si muove")
	rooted.status.clear_all()
	# Attrazione verso la sorgente (linea libera da pilastri lungo x = 10).
	_place_player(Vector3(10, 0, 10))
	var pulled := _spawn(devourer_data, Vector3(10, 0, 2.6))
	await _wait(1.0)
	_root(pulled, 0.0)
	pulled.status.clear_all()
	var stand_still := ResolvedHitEffect.new()
	stand_still.status = stun.status
	stand_still.duration = 3.0
	pulled.status.apply(stand_still)
	var start_distance := pulled.distance_to_player()
	var pull := HitPayload.new()
	pull.source = player
	pull.displacement = AttackData.Displacement.PULL_TO_SOURCE
	pull.displacement_strength = 4.0
	pulled.hurtbox.receive_hit(pull)
	await _wait(0.6)
	_check(pulled.distance_to_player() < start_distance - 2.0, "attrazione: %.1f -> %.1f m" % [start_distance, pulled.distance_to_player()])
	# Lancio contro un secondo nemico e impatto contro un muro.
	var second := _spawn(devourer_data, Vector3(0, 0, -6))
	await _wait(1.0)
	second.status.apply(stand_still)
	second.health.max_health = 1000.0
	second.health.reset()
	var launch := HitPayload.new()
	launch.source = player
	launch.knockback = Vector3(0, 0, -1)
	launch.displacement = AttackData.Displacement.LAUNCH
	launch.displacement_strength = 14.0
	launch.launch_hit_damage = 12.0
	pulled.global_position = _local(Vector3(0, 0, -3))
	await _wait(0.1)
	pulled.hurtbox.receive_hit(launch)
	await _wait(0.8)
	_check(second.health.current_health < second.health.max_health, "il nemico lanciato colpisce un altro nemico")
	var slams := [0]
	second.knockback.wall_slammed.connect(func(_damage: float) -> void: slams[0] += 1)
	second.global_position = _local(Vector3(12.5, 0, 0))
	var slam := HitPayload.new()
	slam.source = player
	slam.knockback = Vector3(14, 0, 0)
	slam.wall_slam_damage = 10.0
	second.hurtbox.receive_hit(slam)
	await _wait(0.6)
	_check(slams[0] > 0, "impatto contro il muro")
	pulled.queue_free()
	second.queue_free()
	# Uccisione: ON_KILL e conteggio del direttore.
	await _wait(0.2)
	director.start()
	director.stop()
	var kills_before := director.kills
	director._spawn(devourer_data, 0)
	var victim: Enemy = director.alive.back()
	await _wait(1.0)
	var nest := arsenal.add_weapon(load("res://data/weapons/parasite_nest.tres"))
	var host := WeaponInstance.new(load("res://data/weapons/blade_arm.tres"))
	host.insert(nest, 0)
	var attack := host.data.root_light
	var resolved := FusionResolver.resolve(host, attack, AttackData.Kind.LIGHT, arsenal.registry)
	var run := AttackRun.new(resolved, player, player.get_node("Spawner") as AttackSpawner, Vector3.FORWARD)
	var minions_before := player.count_minions()
	var payload := run.make_melee_payload(victim.hurtbox, Vector3.FORWARD, victim.global_position)
	payload.damage = 10000.0
	if victim.hurtbox.receive_hit(payload):
		run.report_hit(victim.hurtbox, payload)
	await _wait(0.1)
	_check(director.kills == kills_before + 1, "il direttore conta l'uccisione")
	_check(player.count_minions() > minions_before, "l'uccisione attiva ON_KILL (larva alleata)")
	gateway.clear_spawned()
	await _wait(0.2)


# --- Morte, Riprova, uscita ------------------------------------------------------

func _test_death_and_retry() -> void:
	_section("Morte e Riprova")
	director.start()
	await _wait(0.5)
	player.debug_god_mode = false
	player.health.invulnerable = false
	player.health.take_damage(10000.0)
	await process_frame
	_check(room.hud.is_game_over_visible() and paused, "la morte mostra il pannello (in pausa)")
	gateway.retry()
	await _wait(0.2)
	_check(not room.hud.is_game_over_visible() and not paused, "Riprova chiude il pannello")
	_check(director.alive.is_empty() and director.kills == 0 and player.health.current_health == player.health.max_health,
		"Riprova riparte da zero")
	await _wait(3.5)
	_check(director.running and director.time < 1.0, "dopo il conto alla rovescia il direttore riparte da 0 s")
	player.debug_god_mode = true


func _test_exit_cleanup() -> void:
	_section("Uscita: stanza pulita, stato conservato")
	var blade := arsenal.equipped
	var module := blade.slots[0]
	await _wait(6.0)
	var spitter := _spawn(spitter_data, Vector3(0, 0, -2))
	await _wait(1.0)
	spitter.brain.start_attack(spitter_data.attack, 0.0)
	await _wait(1.0)
	gateway.exit()
	await _wait(0.2)
	var leftovers := 0
	for child: Node in arena.get_children():
		if child is SpawnCarrier:
			leftovers += 1
	_check(gateway.room == null and get_nodes_in_group_count(Enemy.GROUP) == 0 and leftovers == 0,
		"nessun nemico, proiettile o area residua (%d nemici, %d spawn)" % [get_nodes_in_group_count(Enemy.GROUP), leftovers])
	_check(arsenal.equipped == blade and blade.slots[0] == module, "uscendo arma e moduli sono conservati")
	_check(gateway.entry_portal.enabled and not HordeRoom.active, "il portale d'ingresso si riapre")


# --- Prestazioni -----------------------------------------------------------------

func _test_performance() -> void:
	_section("Prestazioni con 40 nemici")
	gateway.enter()
	await _wait(0.3)
	room = gateway.room
	director = room.director
	room.countdown_left = 0.0
	director.start()
	director.stop()
	var points := get_nodes_in_group_count(&"horde_spawn_points")
	for i in 40:
		var data := spitter_data if i % 3 == 0 else devourer_data
		director._spawn(data, i % points)
		director._last_point = -1
	await _wait(1.5)
	# Tempo reale tra un frame fisico e l'altro (con --fixed-fps il monitor
	# TIME_PHYSICS_PROCESS include l'attesa e non è affidabile: segna ~20 ms anche a stanza vuota).
	var total := 0.0
	var frames := 0
	var worst := 0.0
	for i in 180:
		var started := Time.get_ticks_usec()
		await physics_frame
		var ms := (Time.get_ticks_usec() - started) / 1000.0
		total += ms
		worst = maxf(worst, ms)
		frames += 1
	var alive := director.alive.size()
	print("  MISURA  frame medio %.2f ms (peggiore %.2f ms) su %d frame con %d nemici vivi (headless)" % [total / frames, worst, frames, alive])
	_check(alive >= 35, "%d nemici vivi durante la misura" % alive)
	gateway.exit()
	await _wait(0.2)


# --- Supporto -------------------------------------------------------------------

func _local(at: Vector3) -> Vector3:
	return room.global_position + at


func _place_player(at: Vector3) -> void:
	player.global_position = _local(at)
	player.velocity = Vector3.ZERO
	player._move_velocity = Vector3.ZERO


func _spawn(data: EnemyData, at: Vector3) -> Enemy:
	var enemy := data.scene.instantiate() as Enemy
	enemy.setup(data, 5, false, 1.0, 1.0)
	room.get_node("Enemies").add_child(enemy)
	enemy.global_position = _local(at)
	return enemy


func _root(enemy: Enemy, seconds: float) -> void:
	if seconds <= 0.0:
		return
	var pin := ResolvedHitEffect.new()
	pin.status = load("res://data/statuses/pinned.tres")
	pin.duration = seconds
	enemy.status.apply(pin)


func _hit(enemy: Enemy, damage: float) -> void:
	var payload := HitPayload.new()
	payload.damage = damage
	payload.source = player
	enemy.hurtbox.receive_hit(payload)


func get_nodes_in_group_count(group: StringName) -> int:
	var count := 0
	for node: Node in _nodes_in_group(group):
		if not node.is_queued_for_deletion():
			count += 1
	return count


func _nodes_in_group(group: StringName) -> Array[Node]:
	return root.get_tree().get_nodes_in_group(group)


func _tap(action: String) -> void:
	var press := InputEventAction.new()
	press.action = action
	press.pressed = true
	Input.parse_input_event(press)
	var release := InputEventAction.new()
	release.action = action
	release.pressed = false
	Input.parse_input_event(release)


func _wait(seconds: float) -> void:
	for i in maxi(1, int(round(seconds * 60.0))):
		await physics_frame


func _section(title: String) -> void:
	print("\n== " + title)


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if condition:
		print("  OK    " + message)
	else:
		_failures += 1
		print("  FAIL  " + message)
