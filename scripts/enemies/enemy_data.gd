class_name EnemyData
extends Resource
## Tutto ciò che distingue un tipo di nemico: statistiche, distanze, poise,
## attacchi (AttackData con squadra nemica), aspetto, élite e voce per il
## HordeDirector (costo, peso). Un nuovo nemico = un EnemyData + una scena
## ereditata da enemy_base.tscn con il suo EnemyBrain.

enum BodyShape {
	WIDE, ## Basso e largo (Divoratore).
	TALL, ## Alto, con una sacca (Sputatore).
}

@export var id: StringName = &"enemy"
@export var display_name: String = "Nemico"
## Scena del nemico (ereditata da enemy_base.tscn). La usa il HordeDirector.
@export var scene: PackedScene

@export_group("Statistiche")
@export var max_health: float = 60.0
@export_range(0.5, 20.0, 0.1, "suffix:m/s") var move_speed: float = 4.9
## Moltiplicatore delle spinte ricevute (basso = difficile da spostare).
@export_range(0.0, 3.0, 0.05) var knockback_scale: float = 1.0

@export_group("Distanze")
## Fascia di distanza dal giocatore in cui il nemico vuole stare (0 = insegue).
@export var preferred_min_distance: float = 0.0
@export var preferred_max_distance: float = 0.0
## Sotto questa distanza indietreggia (0 = mai).
@export var retreat_distance: float = 0.0

@export_group("Poise")
## Danno da accumulare per interrompere il nemico (stagger).
@export var poise_threshold: float = 18.0
## Quanto poise si smaltisce al secondo.
@export var poise_decay: float = 30.0
@export_range(0.05, 3.0, 0.05, "suffix:s") var stagger_time: float = 0.5

@export_group("Attacchi")
## Attacco base. startup_time = preavviso, poi fase attiva e recupero.
@export var attack: AttackData
## Distanza massima per usare l'attacco base.
@export var attack_range: float = 2.0
@export_range(0.0, 10.0, 0.1, "suffix:s") var attack_cooldown: float = 0.6
## Attacco secondario (balzo, raffica): fascia di distanza, cooldown, livello minimo.
@export var alt_attack: AttackData
@export var alt_min_range: float = 3.0
@export var alt_max_range: float = 6.0
@export_range(0.0, 20.0, 0.1, "suffix:s") var alt_cooldown: float = 4.0
## Dal livello di difficoltà in cui l'attacco secondario si sblocca.
@export_range(1, 50, 1) var alt_min_level: int = 1
## Probabilità di scegliere l'attacco secondario quando entrambi sono pronti.
@export_range(0.0, 1.0, 0.05) var alt_chance: float = 1.0

@export_group("Tempi")
@export_range(0.1, 5.0, 0.05, "suffix:s") var spawn_time: float = 0.8
@export_range(0.05, 3.0, 0.05, "suffix:s") var death_time: float = 0.4
## Ricalcolo del percorso e controllo della linea di vista (sfalsati tra i nemici).
@export_range(0.05, 2.0, 0.05, "suffix:s") var path_update_interval: float = 0.3
@export_range(0.05, 2.0, 0.05, "suffix:s") var sight_check_interval: float = 0.2

@export_group("Aspetto")
@export var body_shape: BodyShape = BodyShape.WIDE
@export var body_size: Vector3 = Vector3(1.2, 0.9, 1.2)
@export var body_color: Color = Color(0.5, 0.15, 0.15)
@export var accent_color: Color = Color(0.9, 0.4, 0.3)
@export var telegraph_color: Color = Color(1.0, 0.15, 0.1, 0.55)

@export_group("Élite")
@export var elite_scale: float = 1.3
@export var elite_health_multiplier: float = 2.5
@export var elite_damage_multiplier: float = 1.4
@export var elite_color: Color = Color(1.0, 0.85, 0.2)

@export_group("Direttore dell'orda")
## Punti di budget spesi per farlo comparire.
@export var cost: float = 4.0
@export var base_weight: float = 1.0
## Peso aggiunto per ogni livello oltre min_level.
@export var weight_per_level: float = 0.0
## Livello da cui può comparire.
@export_range(1, 50, 1) var min_level: int = 1
## Quota massima sul numero massimo di nemici vivi (1 = nessun limite).
@export_range(0.0, 1.0, 0.05) var max_share: float = 1.0


## Peso per il direttore a un certo livello (0 = non può comparire).
func get_weight(level: int) -> float:
	if level < min_level:
		return 0.0
	return maxf(base_weight + weight_per_level * (level - min_level), 0.0)
