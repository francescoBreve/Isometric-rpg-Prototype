class_name HordeConfig
extends Resource
## Tutti i numeri della stanza dell'orda. Per renderla più facile o più
## difficile basta cambiare questo .tres (vedi docs/prototype_04_horde_notes.md).

## Tipi di nemico che possono comparire (costo, peso e quota sono nei loro EnemyData).
@export var enemies: Array[EnemyData] = []
## Seed del CombatRng all'avvio di ogni partita: stessa partita, stesse comparse.
@export var rng_seed: int = 4242

@export_group("Livello")
## Ogni quanti secondi il livello sale di 1 (senza limite).
@export_range(1.0, 600.0, 1.0, "suffix:s") var level_interval: float = 30.0
## Livello di partenza (debug: per provare subito una difficoltà alta).
@export_range(1, 50, 1) var debug_start_level: int = 1

@export_group("Budget")
@export var starting_budget: float = 6.0
## Punti al secondo al livello 1.
@export var budget_base_rate: float = 1.2
## Punti al secondo in più per ogni livello.
@export var budget_rate_per_level: float = 0.45

@export_group("Limiti")
@export var max_alive_base: int = 5
@export var max_alive_per_level: float = 2.0
@export var max_alive_cap: int = 40

@export_group("Scalatura dei nemici")
## Moltiplicatori per livello oltre il primo (0.12 = +12% a livello).
@export var health_per_level: float = 0.12
@export var damage_per_level: float = 0.06
@export_range(1, 50, 1) var elite_start_level: int = 3
@export_range(0.0, 1.0, 0.01) var elite_chance_per_level: float = 0.04
@export_range(0.0, 1.0, 0.01) var elite_chance_max: float = 0.35

@export_group("Ondate")
## Ogni quanti secondi arriva un'ondata (0 = mai).
@export_range(0.0, 600.0, 1.0, "suffix:s") var wave_interval: float = 45.0
## Preavviso a schermo prima dell'ondata.
@export_range(0.0, 10.0, 0.1, "suffix:s") var wave_warning_time: float = 2.5
@export var wave_budget: float = 14.0
@export var wave_budget_per_level: float = 3.0
## Nemici vivi in più permessi durante un'ondata.
@export var wave_extra_alive: int = 6
## Pausa dopo l'ondata: niente budget e niente comparse.
@export_range(0.0, 30.0, 0.5, "suffix:s") var wave_pause: float = 5.0

@export_group("Comparse")
## Nessuna comparsa entro questa distanza dal giocatore.
@export var spawn_min_distance: float = 6.0
## Sfasamento casuale massimo attorno al punto di comparsa.
@export var spawn_jitter: float = 1.0
## Preferisce i punti fuori dallo schermo o ai margini.
@export var prefer_offscreen: bool = true

@export_group("Partita")
@export_range(0.0, 10.0, 0.5, "suffix:s") var countdown: float = 3.0
## false = stanza a ondate finite (total_waves), per una futura stanza con ricompensa.
@export var infinite: bool = true
@export var total_waves: int = 0


func get_budget_rate(level: int) -> float:
	return budget_base_rate + budget_rate_per_level * (level - 1)


func get_max_alive(level: int) -> int:
	return mini(max_alive_cap, max_alive_base + floori(max_alive_per_level * (level - 1)))


func get_health_multiplier(level: int) -> float:
	return 1.0 + health_per_level * (level - 1)


func get_damage_multiplier(level: int) -> float:
	return 1.0 + damage_per_level * (level - 1)


func get_elite_chance(level: int) -> float:
	if level < elite_start_level:
		return 0.0
	return minf(elite_chance_per_level * (level - elite_start_level + 1), elite_chance_max)
