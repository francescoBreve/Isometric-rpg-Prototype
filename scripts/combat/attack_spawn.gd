class_name AttackSpawn
extends Resource
## Qualcosa generato da un attacco: proiettile, area persistente o esplosione.
##
## Il punto di partenza è un ANCORAGGIO astratto che ogni attacco sa risolvere,
## così una regola di un modulo non conosce mai la geometria dell'arma ospite:
##   PLAYER          piedi del giocatore, all'inizio della fase attiva (+ delay)
##   WEAPON_TIP      sotto il centro della hitbox dell'attacco, inizio fase attiva (+ delay)
##   IMPACT          dove un colpo dell'attacco ha raggiunto un bersaglio
##   PROJECTILE_END  dove finisce ogni proiettile dell'attacco (impatto, muro, gittata)
##   PROJECTILE_PATH lungo il volo di ogni proiettile, ogni repeat_interval secondi
##   AREA_END        alla fine di ogni area/esplosione dell'attacco
##   ON_KILL         dove muore un bersaglio ucciso da un colpo diretto dell'attacco
##   LAUNCH_END      dove atterra un bersaglio lanciato dall'attacco
## Se un attacco non ha proiettili (o aree), gli spawn PROJECTILE_* (o AREA_END)
## ripiegano su WEAPON_TIP.

enum Kind {
	PROJECTILE,
	HIT_AREA,
	EXPLOSION,
	CHAIN, ## Rimbalzo: salta sul nemico più vicino non ancora colpito.
	MINION, ## Evocazione alleata con un'IA minima.
}
enum Anchor { PLAYER, WEAPON_TIP, IMPACT, PROJECTILE_END, PROJECTILE_PATH, AREA_END, ON_KILL, LAUNCH_END }
enum AreaShape { CYLINDER, SPHERE, BOX }
enum VisualStyle { ORB, CRESCENT, BURST, RING, POOL, SPIKES, LINE }

@export var kind: Kind = Kind.PROJECTILE
## Scena personalizzata (null = quella di default del tipo, vedi AttackSpawner).
@export var scene: PackedScene
## Nome breve per descrizioni e debug.
@export var label: String = ""

@export_group("Quando e dove")
@export var anchor: Anchor = Anchor.PLAYER
## Ritardo dall'inizio della fase attiva (solo PLAYER / WEAPON_TIP).
@export_range(0.0, 2.0, 0.01, "suffix:s") var delay: float = 0.0
## Se > 0 si genera ogni N colpi andati a segno, invece che a tempo.
@export_range(0, 20, 1) var every_n_hits: int = 0
## Massimo numero di volte per attacco (0 = illimitato). Utile per IMPACT.
@export_range(0, 20, 1) var max_triggers: int = 0
## IMPACT: se l'attacco non colpisce nulla, si genera comunque a WEAPON_TIP a fine fase attiva.
@export var spawn_on_miss: bool = false
## IMPACT / every_n_hits: si genera solo sui colpi critici (zona critica).
@export var only_on_critical: bool = false
## PROJECTILE_PATH: intervallo tra una generazione e l'altra durante il volo.
@export_range(0.02, 2.0, 0.01, "suffix:s") var repeat_interval: float = 0.15
## Offset locale rispetto all'ancoraggio (-Z = direzione dell'attacco, y = altezza da terra).
@export var offset: Vector3 = Vector3.ZERO
@export_range(1, 12, 1) var count: int = 1
## Ampiezza totale del ventaglio quando count > 1.
@export_range(0.0, 360.0, 1.0, "suffix:°") var spread_degrees: float = 0.0
@export_range(-180.0, 180.0, 1.0, "suffix:°") var angle_offset_degrees: float = 0.0

@export_group("Danno")
@export var damage: float = 10.0
## Se impostato sostituisce damage (scalato sull'attacco ospite).
@export var damage_value: ScaledValue
@export var damage_type: DamageType.Type = DamageType.Type.PHYSICAL
@export var knockback: float = 3.0
@export var knockback_mode: AttackData.KnockbackMode = AttackData.KnockbackMode.FORWARD
@export_range(0.0, 0.3, 0.005, "suffix:s") var hitstop: float = 0.0
@export_range(0.0, 1.0, 0.01) var screen_shake: float = 0.0
@export var on_hit_effects: Array[HitEffect] = []
## I colpi di questo spawn portano anche gli effetti dell'attacco che lo ha generato.
@export var inherit_attack_effects: bool = true
## Attrazione o lancio dei bersagli colpiti (PULL_TO_POINT = verso il centro dello spawn).
## Si applica al primo colpo su ogni bersaglio.
@export var displacement: AttackData.Displacement = AttackData.Displacement.NONE
@export var displacement_strength: float = 0.0
## Danno se un bersaglio spinto da questo spawn sbatte contro un muro.
@export var wall_slam_damage: float = 0.0

@export_group("Proiettile")
@export_range(0.0, 60.0, 0.5, "suffix:m/s") var speed: float = 16.0
@export_range(0.5, 60.0, 0.5, "suffix:m") var max_range: float = 12.0
## Bersagli in più che il proiettile attraversa prima di fermarsi.
@export_range(0, 10, 1) var pierce: int = 0
@export_range(0.05, 2.0, 0.05, "suffix:m") var projectile_radius: float = 0.3
## Il proiettile distrugge i proiettili nemici che incontra.
@export var destroys_enemy_projectiles: bool = false

@export_group("Area")
@export var area_shape: AreaShape = AreaShape.CYLINDER
@export_range(0.1, 10.0, 0.05, "suffix:m") var radius: float = 1.5
## Se impostato sostituisce radius.
@export var radius_value: ScaledValue
@export_range(0.1, 5.0, 0.05, "suffix:m") var height: float = 1.2
## Solo per AreaShape.BOX.
@export var box_size: Vector3 = Vector3(1.0, 0.6, 3.0)
@export_range(0.05, 20.0, 0.05, "suffix:s") var duration: float = 0.15
## Se impostato sostituisce duration.
@export var duration_value: ScaledValue
## Intervallo tra due colpi sullo stesso bersaglio (0 = un solo colpo).
@export_range(0.0, 5.0, 0.01, "suffix:s") var hit_interval: float = 0.0
## L'area segue il giocatore.
@export var follow_source: bool = false
## Moltiplicatore del danno subito dal giocatore finché è dentro l'area (1 = nessun effetto).
@export var source_damage_taken_multiplier: float = 1.0

@export_group("Catena")
## Numero di salti (bersagli) della catena.
@export_range(1, 20, 1) var chain_jumps: int = 2
## Distanza massima di un salto.
@export_range(0.5, 20.0, 0.1, "suffix:m") var chain_radius: float = 5.0
## Danno moltiplicato per questo fattore a ogni salto.
@export_range(0.1, 2.0, 0.05) var chain_damage_factor: float = 0.8
## Salta solo su bersagli ad almeno questa distanza dal punto di partenza (es. fuori da un'area).
@export_range(0.0, 10.0, 0.1, "suffix:m") var chain_min_distance: float = 0.0
## Se impostato sostituisce chain_min_distance.
@export var chain_min_distance_value: ScaledValue
## Salta solo su bersagli che hanno questo status (null = tutti).
@export var chain_requires_status: StatusEffectData

@export_group("Evocazione")
## Tipo dell'evocazione: per il limite di evocazioni vive (vuoto = label).
@export var minion_type: StringName = &""
@export_range(1, 20, 1) var minion_max_alive: int = 4
@export_range(0.5, 20.0, 0.1, "suffix:m/s") var minion_speed: float = 5.0
@export_range(1.0, 30.0, 0.5, "suffix:m") var minion_search_radius: float = 10.0
## Vita massima dell'evocazione (se non trova o finisce il bersaglio).
@export_range(0.5, 60.0, 0.5, "suffix:s") var minion_lifetime: float = 8.0
## Quanto resta attaccata al bersaglio (colpisce ogni hit_interval).
@export_range(0.1, 20.0, 0.1, "suffix:s") var minion_attach_duration: float = 3.0

@export_group("Seguito")
## Generati alla fine di questo spawn (esplosione all'impatto della palla di fuoco, ecc.).
## Contiene AttackSpawn. È Array[Resource] e non Array[AttackSpawn] perché un array
## tipizzato sulla propria classe fa trattenere lo script da Godot all'uscita (leak).
@export var end_spawns: Array[Resource] = []
## Solo proiettili: generati lungo il volo ogni repeat_interval (come PROJECTILE_PATH).
## Array[Resource] per lo stesso motivo di end_spawns.
@export var path_spawns: Array[Resource] = []

@export_group("Aspetto")
@export var color: Color = Color(1.0, 0.5, 0.15, 0.9)
@export var visual_style: VisualStyle = VisualStyle.ORB


func is_area() -> bool:
	return kind == Kind.HIT_AREA or kind == Kind.EXPLOSION


func get_display_label() -> String:
	if label != "":
		return label
	return ["proiettile", "area", "esplosione", "catena", "evocazione"][kind]
