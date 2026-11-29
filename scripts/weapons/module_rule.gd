class_name ModuleRule
extends Resource
## Una regola di un modulo: cosa cambia sugli attacchi dell'ospite che seleziona.
##
## description può contenere segnaposto compilati con i valori risolti sull'ospite:
##   {damage} danno aggiunto · {hitbox} % portata · {pierce} perforazione
##   {area} % raggio aree · {area_time} % durata aree · {knockback} % knockback
##   {bonus} danno bonus · {stacks} cariche · {status} nome status
##   {intensity} intensità · {effect_duration} durata status · {status_bonus} % danni subiti
##   {chance} % probabilità · {per_stack} danno per carica consumata · {heal} cura per carica
##   {range} % portata/gittata · {proj_speed} % velocità proiettili · {proj_radius} % raggio proiettili
##   {hit_rate} % colpi più frequenti · {attack_speed} % velocità d'attacco
##   {sweet_spot} % zona critica · {sweet_mult} moltiplicatore critico · {pull} forza attrazione/lancio
##   {wall_slam} danno contro i muri · {damage_reduction} % danno subito in meno durante l'attacco
##   {area_protection} % danno subito in meno dentro le proprie aree · {lifesteal} % furto di vita
##   {radius} raggio · {spawn_damage} danno · {duration} durata · {n} ogni N colpi
##   {count} copie · {jumps} salti della catena · {chain_factor} % danno per salto
##   {chain_radius} raggio della catena · {effect_n} ogni N colpi (del primo effetto)
##   (gli ultimi sette si riferiscono al primo extra_spawn)

@export var label: String = ""
@export_multiline var description: String = ""
## Usato solo per le regole per tag (le regole di forma selezionano già per forma).
@export var selector: AttackSelector

@export_group("Statistiche")
@export var damage_add: ScaledValue
@export var damage_multiplier: float = 1.0
@export var knockback_multiplier: float = 1.0
## Moltiplica dimensione e distanza della hitbox del braccio (portata).
@export var hitbox_scale: float = 1.0
@export_range(0, 10, 1) var pierce_add: int = 0
@export var area_radius_multiplier: float = 1.0
@export var area_duration_multiplier: float = 1.0

@export_group("Portata e ritmo")
## Gittata dei proiettili e portata dei CHANNEL.
@export var range_multiplier: float = 1.0
@export var projectile_speed_multiplier: float = 1.0
@export var projectile_radius_multiplier: float = 1.0
## Intervallo tra i colpi multipli (CHANNEL e aree): < 1 = colpi più fitti.
@export var hit_interval_multiplier: float = 1.0
@export var attack_speed_multiplier: float = 1.0

@export_group("Zona critica")
## Frazione di portata/gittata aggiunta alla zona critica (crea la zona se mancava).
@export_range(0.0, 0.9, 0.01) var sweet_spot_add: float = 0.0
## Moltiplicatore critico minimo da garantire (1 = nessun effetto).
@export var sweet_spot_multiplier: float = 1.0

@export_group("Spostamenti")
## Aggiunge un'attrazione o un lancio ai colpi che non ne hanno già uno
## (PULL_TO_POINT = verso il centro dell'area o della hitbox).
@export var displacement: AttackData.Displacement = AttackData.Displacement.NONE
@export var displacement_strength: ScaledValue
## Danno contro i muri per i bersagli spinti dai colpi dell'attacco.
@export var wall_slam_damage: ScaledValue

@export_group("Difesa e sostentamento")
@export var grants_super_armor: bool = false
## Moltiplicatore del danno subito durante l'attacco (< 1 = riduzione).
@export var damage_taken_multiplier_during_attack: float = 1.0
## Moltiplicatore del danno subito finché il giocatore è dentro un'area dell'attacco.
@export var source_damage_taken_multiplier_in_areas: float = 1.0
## Frazione del danno inflitto che cura il giocatore.
@export_range(0.0, 1.0, 0.01) var lifesteal: float = 0.0
## I proiettili dell'attacco distruggono i proiettili nemici.
@export var destroys_enemy_projectiles: bool = false

@export_group("Detonazioni")
## Modifica gli effetti dell'attacco che consumano uno status (detonazioni).
@export var override_detonation_damage_type: bool = false
@export var detonation_damage_type: DamageType.Type = DamageType.Type.PHYSICAL
## Status applicato per ogni carica consumata da una detonazione.
@export var detonation_status_per_stack: StatusEffectData

@export_group("Effetti")
@export var on_hit_effects: Array[HitEffect] = []
@export var extra_spawns: Array[AttackSpawn] = []

@export_group("Aspetto")
## Tinta di archi e spawn (alpha = forza; 0 = nessuna).
@export var tint: Color = Color(0, 0, 0, 0)
