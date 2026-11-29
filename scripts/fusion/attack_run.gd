class_name AttackRun
extends RefCounted
## Un attacco in esecuzione: possiede il ResolvedAttack, risolve gli ancoraggi,
## genera gli spawn a tempo, "all'impatto", sui critici e alle uccisioni,
## raccoglie i colpi di tutte le sorgenti dell'attacco (hitbox, proiettili, aree,
## catene, evocazioni, corpi lanciati) e notifica i FusionBehavior.
## Resta vivo finché qualcosa lo usa: un proiettile può colpire anche dopo la
## fine dell'attacco e i suoi colpi contano comunque.
## Lo usano il giocatore (squadra PLAYER) e i manichini attivi (squadra ENEMY).

signal hit_landed(target: Node, payload: HitPayload)

var resolved: ResolvedAttack
var source: Node3D
var spawner: AttackSpawner
var team: CombatTeam.Team = CombatTeam.Team.PLAYER
## Status e salute di chi attacca (Frenesia, furto di vita, consumi "propri").
var source_status: StatusEffectComponent
var source_health: HealthComponent
## Direzione bloccata all'inizio dell'attacco.
var direction: Vector3 = Vector3.FORWARD
## Moltiplicatore globale (potenziamenti del giocatore).
var damage_multiplier: float = 1.0
var primary_hits: int = 0
var finished: bool = false
var behaviors: Array[FusionBehavior] = []

var _timed_done: Dictionary = {}
var _trigger_counts: Dictionary = {}
var _displaced_targets: Array[Hurtbox] = []


func _init(resolved_attack: ResolvedAttack, attacker: Node3D, attack_spawner: AttackSpawner, attack_direction: Vector3, attack_team: CombatTeam.Team = CombatTeam.Team.PLAYER) -> void:
	resolved = resolved_attack
	source = attacker
	spawner = attack_spawner
	direction = attack_direction
	team = attack_team
	if attacker != null:
		source_status = attacker.get("status") as StatusEffectComponent
		source_health = attacker.get("health") as HealthComponent
	for entry: ResolvedAttack.BehaviorEntry in resolved.behaviors:
		var behavior := entry.behavior_script.new() as FusionBehavior
		if behavior == null:
			push_warning("[Fusione] %s: lo script non estende FusionBehavior." % entry.label)
			continue
		behavior.params = entry.params
		behaviors.append(behavior)


func start() -> void:
	for behavior: FusionBehavior in behaviors:
		behavior.on_attack_started(self)


## Da chiamare ogni frame con il tempo trascorso dall'inizio dell'attacco.
func update(attack_time: float) -> void:
	if finished:
		return
	var active_start := resolved.attack.startup_time
	for spawn: ResolvedSpawn in resolved.spawns:
		if not spawn.is_timed() or _timed_done.has(spawn):
			continue
		if attack_time >= active_start + spawn.delay:
			_timed_done[spawn] = true
			spawn_resolved(spawn, get_anchor_position(spawn.anchor), direction)


## Fine della fase attiva: gli spawn IMPACT con spawn_on_miss partono comunque
## (solo per gli attacchi con hitbox del braccio: i proiettili esplodono solo se colpiscono).
func on_active_end() -> void:
	if finished or not resolved.melee_enabled:
		return
	for spawn: ResolvedSpawn in resolved.spawns:
		if spawn.anchor == AttackSpawn.Anchor.IMPACT and spawn.spawn_on_miss and _get_count(spawn) == 0:
			_trigger_counts[spawn] = 1
			spawn_resolved(spawn, get_anchor_position(AttackSpawn.Anchor.WEAPON_TIP), direction)


func finish() -> void:
	if finished:
		return
	finished = true
	for behavior: FusionBehavior in behaviors:
		behavior.on_attack_finished(self)


## Ogni colpo andato a segno dell'attacco passa da qui.
func report_hit(hurtbox: Hurtbox, payload: HitPayload) -> void:
	if payload.primary and not payload.is_reaction:
		primary_hits += 1
		var impact := _ground(hurtbox.global_position)
		for spawn: ResolvedSpawn in resolved.spawns:
			if spawn.anchor == AttackSpawn.Anchor.ON_KILL:
				if payload.killed and _can_trigger(spawn) and (not spawn.only_on_critical or payload.is_critical):
					_trigger(spawn, impact, hurtbox)
				continue
			if not spawn.is_on_hit() or not _can_trigger(spawn):
				continue
			if spawn.only_on_critical and not payload.is_critical:
				continue
			if spawn.every_n_hits > 0 and primary_hits % spawn.every_n_hits != 0:
				continue
			var at := impact if spawn.anchor == AttackSpawn.Anchor.IMPACT else get_anchor_position(spawn.anchor)
			_trigger(spawn, at, hurtbox)
	for behavior: FusionBehavior in behaviors:
		behavior.on_hit(self, hurtbox, payload)
	hit_landed.emit(hurtbox.target, payload)


## Payload del colpo della hitbox del braccio.
func make_melee_payload(hurtbox: Hurtbox, knockback_direction: Vector3, hitbox_center: Vector3) -> HitPayload:
	var payload := _base_payload()
	payload.damage = resolved.damage * damage_multiplier
	payload.damage_type = resolved.damage_type
	payload.knockback = knockback_direction * resolved.knockback
	payload.effects = _effects_for_this_hit(resolved.on_hit_effects)
	payload.hitstop = resolved.hitstop
	payload.screen_shake = resolved.screen_shake
	payload.position = hurtbox.global_position
	payload.primary = true
	payload.lifesteal = resolved.lifesteal
	payload.wall_slam_damage = resolved.wall_slam_damage
	payload.launch_hit_damage = resolved.launch_hit_damage
	# Zona critica: l'ultima frazione della portata lungo la direzione dell'attacco.
	if resolved.sweet_spot_fraction > 0.0 and is_instance_valid(source):
		var along := (hurtbox.global_position - source.global_position).dot(direction)
		if along >= resolved.get_melee_reach() * (1.0 - resolved.sweet_spot_fraction):
			payload.is_critical = true
			payload.damage *= resolved.sweet_spot_multiplier
	_apply_displacement(payload, hurtbox, resolved.displacement, resolved.displacement_strength, hitbox_center)
	return payload


## Payload del colpo di un proiettile, un'area, una catena o un'evocazione.
## progress = frazione di gittata percorsa (proiettili, per la zona critica).
func make_spawn_payload(spawn: ResolvedSpawn, hurtbox: Hurtbox, knockback_direction: Vector3, center: Vector3, progress: float = 0.0) -> HitPayload:
	var payload := _base_payload()
	payload.damage = spawn.damage * damage_multiplier
	payload.damage_type = spawn.damage_type
	payload.knockback = knockback_direction * spawn.knockback
	payload.effects = _effects_for_this_hit(spawn.effects)
	payload.hitstop = spawn.hitstop
	payload.screen_shake = spawn.screen_shake
	payload.position = hurtbox.global_position
	payload.primary = not spawn.secondary
	payload.is_reaction = spawn.is_reaction
	payload.lifesteal = spawn.lifesteal
	payload.wall_slam_damage = spawn.wall_slam_damage
	payload.launch_hit_damage = resolved.launch_hit_damage
	if spawn.sweet_spot_fraction > 0.0 and progress >= 1.0 - spawn.sweet_spot_fraction:
		payload.is_critical = true
		payload.damage *= spawn.sweet_spot_multiplier
	_apply_displacement(payload, hurtbox, spawn.displacement, spawn.displacement_strength, center)
	return payload


## Punto a terra di un ancoraggio "fisso" (PLAYER o WEAPON_TIP).
func get_anchor_position(anchor: AttackSpawn.Anchor) -> Vector3:
	var base := source.global_position if is_instance_valid(source) else Vector3.ZERO
	if anchor == AttackSpawn.Anchor.PLAYER:
		return base
	var basis := Basis(Vector3.UP, PlayerMovement.yaw_from_direction(direction))
	var tip := base + basis * resolved.hitbox_offset
	tip.y = base.y
	return tip


func get_ground_y() -> float:
	return source.global_position.y if is_instance_valid(source) else 0.0


## origin_target: il bersaglio da cui parte una catena (escluso dai salti).
func spawn_resolved(spawn: ResolvedSpawn, ground_position: Vector3, forward: Vector3, origin_target: Hurtbox = null) -> void:
	if spawner == null or not is_instance_valid(spawner):
		return
	spawner.spawn(self, spawn, ground_position, forward, origin_target)


## Genera uno spawn non previsto dai dati dell'attacco (behavior, consumi).
## È secondario; is_reaction lo esclude anche dai behavior che reagiscono ai colpi.
func spawn_extra(spawn: AttackSpawn, ground_position: Vector3, forward: Vector3, damage_override: float = -1.0, is_reaction: bool = true) -> void:
	var resolved_spawn := ResolvedSpawn.from_data(spawn, resolved.host_metrics)
	if damage_override >= 0.0:
		resolved_spawn.damage = damage_override
	resolved_spawn.secondary = true
	resolved_spawn.is_reaction = is_reaction
	resolved_spawn.origin_label = "reazione" if is_reaction else "consumo"
	spawn_resolved(resolved_spawn, ground_position, forward)


func notify_spawn_created(node: Node3D) -> void:
	for behavior: FusionBehavior in behaviors:
		behavior.on_spawn_created(self, node)


func _base_payload() -> HitPayload:
	var payload := HitPayload.new()
	payload.source = source
	payload.source_status = source_status
	payload.source_health = source_health
	payload.team = team
	payload.resolved = resolved
	payload.run = self
	for spawn: ResolvedSpawn in resolved.spawns:
		if spawn.anchor == AttackSpawn.Anchor.LAUNCH_END:
			payload.launch_end_spawns.append(spawn)
	return payload


## Attrazione/lancio, limitati ai primi displacement_max_targets bersagli.
func _apply_displacement(payload: HitPayload, hurtbox: Hurtbox, mode: AttackData.Displacement, strength: float, center: Vector3) -> void:
	if mode == AttackData.Displacement.NONE:
		return
	if not _displaced_targets.has(hurtbox):
		if resolved.displacement_max_targets > 0 and _displaced_targets.size() >= resolved.displacement_max_targets:
			return
		_displaced_targets.append(hurtbox)
	payload.displacement = mode
	payload.displacement_strength = strength
	payload.displacement_point = center


## Toglie gli effetti con every_n_hits che non toccano a questo colpo.
func _effects_for_this_hit(effects: Array[ResolvedHitEffect]) -> Array[ResolvedHitEffect]:
	var next_hit := primary_hits + 1
	var result: Array[ResolvedHitEffect] = []
	for effect: ResolvedHitEffect in effects:
		if effect.every_n_hits <= 0 or next_hit % effect.every_n_hits == 0:
			result.append(effect)
	return result


func _can_trigger(spawn: ResolvedSpawn) -> bool:
	return spawn.max_triggers <= 0 or _get_count(spawn) < spawn.max_triggers


func _trigger(spawn: ResolvedSpawn, at: Vector3, hurtbox: Hurtbox) -> void:
	_trigger_counts[spawn] = _get_count(spawn) + 1
	spawn_resolved(spawn, at, direction, hurtbox)


func _get_count(spawn: ResolvedSpawn) -> int:
	return int(_trigger_counts.get(spawn, 0))


func _ground(point: Vector3) -> Vector3:
	return Vector3(point.x, get_ground_y(), point.z)
