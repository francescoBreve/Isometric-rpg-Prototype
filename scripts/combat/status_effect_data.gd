class_name StatusEffectData
extends Resource
## Definizione di uno status (Bruciatura, Corrosione, Shock, Frenesia, ...).
## Un solo script copre tutti gli status: cambia solo la combinazione di campi.
## Tutti i campi aggiunti nel prototipo 03 hanno un default neutro.

enum StackMode {
	REFRESH, ## Una nuova applicazione rinnova la durata; cariche = massimo tra vecchie e nuove.
	STACK, ## Ogni applicazione aggiunge cariche (fino a max_stacks) e rinnova la durata.
}
## Come si vedono le cariche sul bersaglio.
enum StackVisual { NONE, NEEDLES, LARVAE, SPARKS, TENDRILS }

@export var id: StringName = &"status"
@export var display_name: String = "Status"
@export var color: Color = Color.WHITE
@export_range(0.1, 30.0, 0.1, "suffix:s") var duration: float = 3.0
@export var stack_mode: StackMode = StackMode.REFRESH
@export_range(1, 20, 1) var max_stacks: int = 1

@export_group("Danno nel tempo")
## Ogni quanto infligge danno (0 = nessun danno nel tempo).
@export_range(0.0, 5.0, 0.05, "suffix:s") var tick_interval: float = 0.0
## Danno per tick, per carica, moltiplicato per l'intensità dell'applicazione.
@export var tick_damage: float = 0.0
@export var tick_damage_type: DamageType.Type = DamageType.Type.PHYSICAL

@export_group("Modificatori sul bersaglio")
## Danno subito in più per carica (0.12 = +12%; negativo = riduzione, es. Corazza).
@export_range(-1.0, 2.0, 0.01) var damage_taken_bonus: float = 0.0
## Moltiplicatore della velocità del bersaglio (1 = nessun rallentamento).
@export_range(0.0, 1.0, 0.05) var move_speed_multiplier: float = 1.0
## Velocità d'attacco in più per carica (0.08 = +8%), per chi ha lo status (es. Frenesia).
@export_range(0.0, 1.0, 0.01) var attack_speed_bonus: float = 0.0
## Il bersaglio non agisce (niente attacchi; i manichini attivi si fermano).
@export var stuns: bool = false
## Il bersaglio non si sposta: ignora spinte, attrazioni e lanci.
@export var roots: bool = false
## Lo status si toglie quando la combo di chi lo porta si azzera (es. Frenesia).
@export var clears_on_combo_reset: bool = false

@export_group("Trabocco")
## A queste cariche lo status "trabocca" (0 = mai): applica overflow_status.
@export_range(0, 20, 1) var overflow_at_stacks: int = 0
@export var overflow_status: StatusEffectData
## Al trabocco questo status si consuma.
@export var consume_on_overflow: bool = true

@export_group("Aspetto delle cariche")
@export var stack_visual: StackVisual = StackVisual.NONE
@export var stack_visual_color: Color = Color.WHITE
