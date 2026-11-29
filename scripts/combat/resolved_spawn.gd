class_name ResolvedSpawn
extends RefCounted
## AttackSpawn con i valori già calcolati sull'ospite e con le modifiche dei moduli.
## È un oggetto di runtime: l'AttackSpawn originale (data) non viene mai modificato.

var data: AttackSpawn
var kind: AttackSpawn.Kind = AttackSpawn.Kind.PROJECTILE
var anchor: AttackSpawn.Anchor = AttackSpawn.Anchor.PLAYER
var delay: float = 0.0
var every_n_hits: int = 0
var max_triggers: int = 0
var spawn_on_miss: bool = false
var only_on_critical: bool = false
var repeat_interval: float = 0.15
var offset: Vector3 = Vector3.ZERO
var count: int = 1
var spread_degrees: float = 0.0
var angle_offset_degrees: float = 0.0

var damage: float = 0.0
var damage_type: DamageType.Type = DamageType.Type.PHYSICAL
var knockback: float = 0.0
var knockback_mode: AttackData.KnockbackMode = AttackData.KnockbackMode.FORWARD
var hitstop: float = 0.0
var screen_shake: float = 0.0
var effects: Array[ResolvedHitEffect] = []
var displacement: AttackData.Displacement = AttackData.Displacement.NONE
var displacement_strength: float = 0.0
var wall_slam_damage: float = 0.0
var lifesteal: float = 0.0

var speed: float = 0.0
var max_range: float = 0.0
var pierce: int = 0
var projectile_radius: float = 0.3
var destroys_enemy_projectiles: bool = false
## Zona critica dei proiettili (frazione finale della gittata).
var sweet_spot_fraction: float = 0.0
var sweet_spot_multiplier: float = 1.0

var area_shape: AttackSpawn.AreaShape = AttackSpawn.AreaShape.CYLINDER
var radius: float = 1.0
var height: float = 1.0
var box_size: Vector3 = Vector3.ONE
var duration: float = 0.15
var hit_interval: float = 0.0
var follow_source: bool = false
var source_damage_taken_multiplier: float = 1.0

var chain_jumps: int = 1
var chain_radius: float = 5.0
var chain_damage_factor: float = 0.8
var chain_min_distance: float = 0.0
var chain_requires_status: StatusEffectData

var minion_type: StringName = &""
var minion_max_alive: int = 4
var minion_speed: float = 5.0
var minion_search_radius: float = 10.0
var minion_lifetime: float = 8.0
var minion_attach_duration: float = 3.0

var end_spawns: Array[ResolvedSpawn] = []
## Spawn lungo il volo (solo proiettili).
var path_spawns: Array[ResolvedSpawn] = []
var color: Color = Color.WHITE
var visual_style: AttackSpawn.VisualStyle = AttackSpawn.VisualStyle.ORB
## true se aggiunto da un modulo (i suoi colpi non attivano altri spawn all'impatto).
var secondary: bool = false
## true se generato da una reazione di un FusionBehavior.
var is_reaction: bool = false
## Chi lo ha aggiunto (per il debug): "base" o il nome della regola.
var origin_label: String = "base"


static func from_data(spawn: AttackSpawn, host: HostMetrics, depth: int = 0) -> ResolvedSpawn:
	var r := ResolvedSpawn.new()
	r.data = spawn
	r.kind = spawn.kind
	r.anchor = spawn.anchor
	r.delay = spawn.delay
	r.every_n_hits = spawn.every_n_hits
	r.max_triggers = spawn.max_triggers
	r.spawn_on_miss = spawn.spawn_on_miss
	r.only_on_critical = spawn.only_on_critical
	r.repeat_interval = spawn.repeat_interval
	r.offset = spawn.offset
	r.count = spawn.count
	r.spread_degrees = spawn.spread_degrees
	r.angle_offset_degrees = spawn.angle_offset_degrees
	r.damage = ScaledValue.resolve_or(spawn.damage_value, host, spawn.damage)
	r.damage_type = spawn.damage_type
	r.knockback = spawn.knockback
	r.knockback_mode = spawn.knockback_mode
	r.hitstop = spawn.hitstop
	r.screen_shake = spawn.screen_shake
	for effect: HitEffect in spawn.on_hit_effects:
		r.effects.append(ResolvedHitEffect.from_effect(effect, host))
	r.displacement = spawn.displacement
	r.displacement_strength = spawn.displacement_strength
	r.wall_slam_damage = spawn.wall_slam_damage
	r.speed = spawn.speed
	r.max_range = spawn.max_range
	r.pierce = spawn.pierce
	r.projectile_radius = spawn.projectile_radius
	r.destroys_enemy_projectiles = spawn.destroys_enemy_projectiles
	r.area_shape = spawn.area_shape
	r.radius = ScaledValue.resolve_or(spawn.radius_value, host, spawn.radius)
	r.height = spawn.height
	r.box_size = spawn.box_size
	r.duration = ScaledValue.resolve_or(spawn.duration_value, host, spawn.duration)
	r.hit_interval = spawn.hit_interval
	r.follow_source = spawn.follow_source
	r.source_damage_taken_multiplier = spawn.source_damage_taken_multiplier
	r.chain_jumps = spawn.chain_jumps
	r.chain_radius = spawn.chain_radius
	r.chain_damage_factor = spawn.chain_damage_factor
	r.chain_min_distance = ScaledValue.resolve_or(spawn.chain_min_distance_value, host, spawn.chain_min_distance)
	r.chain_requires_status = spawn.chain_requires_status
	r.minion_type = spawn.minion_type if spawn.minion_type != &"" else StringName(spawn.get_display_label())
	r.minion_max_alive = spawn.minion_max_alive
	r.minion_speed = spawn.minion_speed
	r.minion_search_radius = spawn.minion_search_radius
	r.minion_lifetime = spawn.minion_lifetime
	r.minion_attach_duration = spawn.minion_attach_duration
	r.color = spawn.color
	r.visual_style = spawn.visual_style
	# Limite di profondità: protegge da catene di spawn configurate per errore.
	if depth < 3:
		for child: Resource in spawn.end_spawns:
			var child_spawn := child as AttackSpawn
			if child_spawn != null:
				r.end_spawns.append(ResolvedSpawn.from_data(child_spawn, host, depth + 1))
		for child: Resource in spawn.path_spawns:
			var path_spawn := child as AttackSpawn
			if path_spawn != null:
				r.path_spawns.append(ResolvedSpawn.from_data(path_spawn, host, depth + 1))
	return r


func is_area() -> bool:
	return kind == AttackSpawn.Kind.HIT_AREA or kind == AttackSpawn.Kind.EXPLOSION


## Si genera a tempo (PLAYER / WEAPON_TIP) all'inizio della fase attiva.
func is_timed() -> bool:
	return every_n_hits <= 0 and not only_on_critical \
		and (anchor == AttackSpawn.Anchor.PLAYER or anchor == AttackSpawn.Anchor.WEAPON_TIP)


## Si genera in risposta ai colpi andati a segno (IMPACT, ogni N colpi, solo critici).
func is_on_hit() -> bool:
	return every_n_hits > 0 or anchor == AttackSpawn.Anchor.IMPACT \
		or (only_on_critical and anchor != AttackSpawn.Anchor.ON_KILL)


func get_label() -> String:
	return data.get_display_label() if data != null else "spawn"


## Impronta testuale (test e matrice): cambia se cambia qualunque valore rilevante.
func fingerprint() -> String:
	var parts: PackedStringArray = [
		"%s@%d" % [get_label(), anchor], "k%d" % kind, "n%d" % count, "d%s" % FusionText.num(damage),
		"t%d" % damage_type, "r%s" % FusionText.num(radius), "p%d" % pierce,
		"dur%s" % FusionText.num(duration), "c%s" % color.to_html(),
		"spd%s" % FusionText.num(speed), "rng%s" % FusionText.num(max_range), "pr%s" % FusionText.num(projectile_radius),
		"hi%s" % FusionText.num(hit_interval), "kb%s" % FusionText.num(knockback),
		"disp%d:%s" % [displacement, FusionText.num(displacement_strength)], "ws%s" % FusionText.num(wall_slam_damage),
		"ss%s:%s" % [FusionText.num(sweet_spot_fraction), FusionText.num(sweet_spot_multiplier)],
		"dp%s" % str(destroys_enemy_projectiles), "fol%s" % str(follow_source),
		"prot%s" % FusionText.num(source_damage_taken_multiplier), "ls%s" % FusionText.num(lifesteal),
		"ch%d:%s:%s:%s" % [chain_jumps, FusionText.num(chain_radius), FusionText.num(chain_damage_factor), FusionText.num(chain_min_distance)],
		"crit%s" % str(only_on_critical)]
	for effect: ResolvedHitEffect in effects:
		parts.append("e[%s]" % effect.describe())
	for child: ResolvedSpawn in end_spawns:
		parts.append("end{%s}" % child.fingerprint())
	for child: ResolvedSpawn in path_spawns:
		parts.append("path{%s}" % child.fingerprint())
	return " ".join(parts)
