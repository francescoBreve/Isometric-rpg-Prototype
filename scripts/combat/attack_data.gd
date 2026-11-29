class_name AttackData
extends Resource
## Descrizione data-driven di un singolo attacco.
##
## L'albero delle combo è definito dai campi next_light / next_heavy:
## per aggiungere un ramo basta creare un nuovo .tres e collegarlo qui,
## senza toccare il codice.
##
## Forma e tag descrivono l'attacco al sistema di fusione: un modulo traduce il
## suo potere in una regola per ciascuna forma, più regole opzionali per tag.
##
## Linea temporale di un attacco:
##   [startup] -> [active] -> [recovery] -> (finestra di combo, giocatore libero)
##                                ^ combo_open_time: da qui si può già concatenare

enum Kind { LIGHT, HEAVY }
## Vocabolario fisso e piccolo delle forme d'attacco (vedi il sistema di fusione).
enum Form {
	MELEE, ## Colpo ravvicinato con la hitbox del braccio.
	PROJECTILE, ## Genera uno o più proiettili.
	AREA, ## Genera una zona (istantanea o persistente).
	CHANNEL, ## Colpi continui a intervalli.
}
enum HitboxShape { BOX, SPHERE }
enum KnockbackMode {
	FORWARD, ## Spinge nella direzione dell'attacco.
	RADIAL, ## Spinge lontano dal centro dell'attaccante (per gli attacchi ad area).
}
enum ArmForm {
	BLADE, ## Lama sottile e lunga.
	MASS, ## Lama massiccia, per i pesanti.
	SPIKE, ## Spuntone che esce dal braccio.
	TUBE, ## Canna/ghiandola da cui escono i proiettili.
	WHIP, ## Catena di segmenti (coda frusta).
	CLAWS, ## Tre uncini (artigli).
	FIST, ## Sfera gonfia (pugno tumorale).
	ORB, ## Globo luminoso (organo bioelettrico).
	QUILLS, ## Spine sull'avambraccio (lanciaspine).
	TENTACLES, ## Più cilindri sottili (massa tentacolare).
	PLATE, ## Piastra piatta (carapace).
	POD, ## Baccello con sfere (nido parassita).
}
## Spostamento impresso al bersaglio oltre alla spinta (knockback).
enum Displacement {
	NONE, ## Solo la spinta (FORWARD/RADIAL), come prima.
	PULL_TO_SOURCE, ## Attira verso chi colpisce.
	PULL_TO_POINT, ## Attira verso il centro dell'area/hitbox che colpisce.
	LAUNCH, ## Lancia il bersaglio, che diventa un proiettile contro gli altri.
}
enum MovementMode {
	LUNGE, ## Affondo in avanti (lunge_distance), come prima.
	LEAP_TO_AIM, ## Balzo verso il punto mirato.
}
enum HoldMode {
	NONE, ## Attacco normale.
	CHARGE, ## Si carica tenendo premuto; la carica scala le statistiche.
	GUARD, ## Parata finché si tiene premuto; parata perfetta all'inizio.
}
enum SwingStyle {
	HORIZONTAL, ## Fendente orizzontale.
	RISING, ## Squarcio dal basso verso l'alto.
	OVERHEAD, ## Colpo dall'alto verso il basso / schianto.
	THRUST, ## Affondo dritto in avanti.
}

@export var id: StringName = &"attack"
@export var display_name: String = "Attacco"
@export var form: Form = Form.MELEE
## Tag liberi letti dalle regole dei moduli (finisher, opener, slash, thrust, ...).
@export var tags: Array[StringName] = []

@export_group("Danno")
@export var damage: float = 10.0
## Velocità impressa al bersaglio (m/s).
@export var knockback: float = 4.0
@export var knockback_mode: KnockbackMode = KnockbackMode.FORWARD
@export var damage_type: DamageType.Type = DamageType.Type.PHYSICAL
## Effetti di base applicati da ogni colpo dell'attacco (anche dai suoi spawn).
@export var on_hit_effects: Array[HitEffect] = []
## Attrazione o lancio dei bersagli colpiti dalla hitbox del braccio.
@export var displacement: Displacement = Displacement.NONE
## Attrazione: metri massimi; lancio: velocità (m/s).
@export var displacement_strength: float = 0.0
## Solo i primi N bersagli vengono spostati (0 = tutti). Es. aggancio = 1.
@export_range(0, 10, 1) var displacement_max_targets: int = 0
## Danno se un bersaglio spinto/lanciato da questo attacco sbatte contro un muro.
@export var wall_slam_damage: float = 0.0
## Danno del corpo lanciato contro i bersagli che urta.
@export var launch_hit_damage: float = 0.0
## Frazione del danno inflitto che cura il giocatore.
@export_range(0.0, 1.0, 0.01) var lifesteal: float = 0.0
## Durata del fermo-immagine all'impatto (secondi reali). 0 = disattivato.
@export_range(0.0, 0.3, 0.005, "suffix:s") var hitstop: float = 0.04
## Intensità del tremolio della camera (0-1).
@export_range(0.0, 1.0, 0.01) var screen_shake: float = 0.15

@export_group("Tempi")
@export_range(0.0, 1.0, 0.005, "suffix:s") var startup_time: float = 0.08
@export_range(0.01, 1.0, 0.005, "suffix:s") var active_time: float = 0.08
@export_range(0.0, 1.5, 0.005, "suffix:s") var recovery_time: float = 0.2
## Secondi dall'inizio del recupero dopo i quali un input di combo può già
## interrompere il recupero e avviare l'attacco successivo.
## Se >= recovery_time si concatena solo a fine attacco.
@export_range(0.0, 1.5, 0.005, "suffix:s") var combo_open_time: float = 0.1
## Finestra, dopo la fine dell'attacco, in cui un nuovo input prosegue la combo.
## Scaduta questa, la combo torna all'attacco iniziale.
@export_range(0.0, 1.5, 0.005, "suffix:s") var combo_window: float = 0.35

@export_group("Movimento")
## Spostamento in avanti durante l'anticipazione e il colpo.
@export_range(0.0, 6.0, 0.05, "suffix:m") var lunge_distance: float = 0.6
## Frazione della velocità di movimento ancora disponibile durante l'attacco.
@export_range(0.0, 1.0, 0.05) var move_speed_multiplier: float = 0.2

@export_group("Hitbox")
## false per gli attacchi che colpiscono solo con i loro spawn (es. palla di fuoco).
@export var melee_hitbox_enabled: bool = true
## Se > 0 la hitbox colpisce di nuovo lo stesso bersaglio ogni hit_interval secondi (CHANNEL).
@export_range(0.0, 1.0, 0.01, "suffix:s") var hit_interval: float = 0.0
@export var hitbox_shape: HitboxShape = HitboxShape.BOX
## BOX: larghezza (x), altezza (y), profondità (z). SPHERE: x = raggio.
@export var hitbox_size: Vector3 = Vector3(1.8, 1.2, 1.4)
## Offset locale rispetto ai piedi del personaggio (-Z = avanti).
@export var hitbox_offset: Vector3 = Vector3(0.0, 0.9, -1.0)

@export_group("Spawn")
## Proiettili, aree ed esplosioni generati dall'attacco.
@export var spawns: Array[AttackSpawn] = []

@export_group("Zona critica")
## Frazione finale della portata (o della gittata dei proiettili) che fa danno critico (0 = nessuna).
@export_range(0.0, 0.9, 0.01) var sweet_spot_fraction: float = 0.0
@export var sweet_spot_multiplier: float = 1.0

@export_group("Movimento speciale")
@export var movement_mode: MovementMode = MovementMode.LUNGE
## LEAP_TO_AIM: distanza massima del balzo (durante l'anticipazione).
@export_range(0.0, 20.0, 0.1, "suffix:m") var leap_max_distance: float = 6.0
@export_range(0.0, 5.0, 0.05, "suffix:m") var leap_height: float = 1.2
@export var leap_invulnerable: bool = false

@export_group("Pressione prolungata")
@export var hold_mode: HoldMode = HoldMode.NONE
## CHARGE: sotto questo tempo parte la versione debole.
@export_range(0.0, 3.0, 0.01, "suffix:s") var charge_min_time: float = 0.2
## CHARGE: a questo tempo la carica è al 100% e l'attacco parte da solo.
@export_range(0.05, 5.0, 0.01, "suffix:s") var charge_max_time: float = 1.2
## Moltiplicatore delle statistiche a carica 0 (a carica 1 valgono i valori dell'attacco).
@export_range(0.0, 1.0, 0.05) var charge_weak_multiplier: float = 0.4
@export var charge_scales_damage: bool = true
@export var charge_scales_spawn_radius: bool = true
@export var charge_scales_knockback: bool = true
## Velocità di movimento mentre si carica o si para.
@export_range(0.0, 1.0, 0.05) var hold_move_multiplier: float = 0.35
## GUARD: ampiezza dell'arco frontale protetto.
@export_range(0.0, 360.0, 1.0, "suffix:°") var guard_arc_degrees: float = 120.0
## GUARD: riduzione del danno di un colpo bloccato (1 = nessun danno).
@export_range(0.0, 1.0, 0.05) var guard_damage_reduction: float = 0.7
## GUARD: secondi iniziali in cui la parata è perfetta.
@export_range(0.0, 1.0, 0.01, "suffix:s") var perfect_window: float = 0.15
## GUARD: status applicato all'aggressore melee con una parata perfetta.
@export var parry_stun_status: StatusEffectData
## GUARD: per quanto restano disponibili i contrattacchi dopo una parata perfetta.
@export_range(0.0, 3.0, 0.05, "suffix:s") var counter_window: float = 0.8

@export_group("Difesa durante l'attacco")
## Il giocatore non viene interrotto dai colpi durante l'attacco.
@export var super_armor: bool = false
## Moltiplicatore del danno subito durante l'attacco (1 = normale).
@export var damage_taken_multiplier: float = 1.0

@export_group("Combo")
## Attacco successivo se si preme l'attacco leggero (null = fine combo).
@export var next_light: AttackData
## Attacco successivo se si preme l'attacco pesante (null = fine combo).
@export var next_heavy: AttackData
## Contrattacchi disponibili solo dopo una parata perfetta (GUARD).
@export var counter_light: AttackData
@export var counter_heavy: AttackData

@export_group("Aspetto")
@export var arm_form: ArmForm = ArmForm.BLADE
## Scala del braccio durante l'attacco (z = lunghezza).
@export var arm_scale: Vector3 = Vector3(1.0, 1.0, 1.6)
@export var swing_style: SwingStyle = SwingStyle.HORIZONTAL
## Per i fendenti orizzontali: true = da sinistra a destra.
@export var swing_left_to_right: bool = false
@export_range(0.0, 360.0, 1.0, "suffix:°") var slash_arc_degrees: float = 130.0
@export_range(0.1, 6.0, 0.05, "suffix:m") var slash_radius: float = 1.9
## Rotazione dell'arco attorno all'asse in avanti (0 = orizzontale, 90 = verticale).
@export_range(-90.0, 90.0, 1.0, "suffix:°") var slash_tilt_degrees: float = 0.0
@export_range(0.0, 3.0, 0.05, "suffix:m") var slash_height: float = 0.9
@export var slash_color: Color = Color(1.0, 0.25, 0.2, 0.85)
## Particelle continue durante la fase attiva (fiammate, getti).
@export var stream_particles: bool = false


func get_total_time() -> float:
	return startup_time + active_time + recovery_time


## Tempo dall'inizio dell'attacco a cui si apre la possibilità di concatenare.
func get_chain_open_time() -> float:
	return startup_time + active_time + minf(combo_open_time, recovery_time)


func get_next(kind: Kind) -> AttackData:
	return next_light if kind == Kind.LIGHT else next_heavy


func has_followups() -> bool:
	return next_light != null or next_heavy != null


func has_tag(tag: StringName) -> bool:
	return tags.has(tag)


static func get_form_name(attack_form: Form) -> String:
	return Form.keys()[attack_form]


func get_counter(kind: Kind) -> AttackData:
	return counter_light if kind == Kind.LIGHT else counter_heavy


## Distanza dal giocatore al bordo più lontano della hitbox (per la zona critica).
func get_melee_reach() -> float:
	if hitbox_shape == HitboxShape.SPHERE:
		return absf(hitbox_offset.z) + hitbox_size.x
	return absf(hitbox_offset.z) + hitbox_size.z * 0.5


## Copia di runtime con le statistiche scalate dalla carica (0..1). Il .tres non cambia.
## La carica passa così anche per le HostMetrics: i moduli che scalano sull'ospite
## scalano anche con la carica.
func make_charged_copy(charge: float) -> AttackData:
	var copy := duplicate() as AttackData
	var multiplier := lerpf(charge_weak_multiplier, 1.0, clampf(charge, 0.0, 1.0))
	if charge_scales_damage:
		copy.damage *= multiplier
	if charge_scales_knockback:
		copy.knockback *= multiplier
	var spawns_copy: Array[AttackSpawn] = []
	for spawn: AttackSpawn in spawns:
		var spawn_copy := spawn.duplicate() as AttackSpawn
		if charge_scales_damage:
			spawn_copy.damage *= multiplier
		if charge_scales_spawn_radius:
			spawn_copy.radius *= multiplier
			spawn_copy.box_size.z *= multiplier
		if charge_scales_knockback:
			spawn_copy.knockback *= multiplier
		spawns_copy.append(spawn_copy)
	copy.spawns = spawns_copy
	copy.hold_mode = HoldMode.NONE
	return copy
