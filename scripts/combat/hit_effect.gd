class_name HitEffect
extends Resource
## Effetto aggiunto a un colpo: danno bonus, status, consumo/detonazione di uno
## status, condizioni. I numeri sono ScaledValue: si risolvono sull'attacco ospite
## con ResolvedHitEffect.from_effect() (qui solo dati, nessuna logica).

## Danno bonus (null = nessuno).
@export var bonus_damage: ScaledValue
@export var bonus_damage_type: DamageType.Type = DamageType.Type.PHYSICAL
@export var status: StatusEffectData
@export_range(1, 10, 1) var stacks: int = 1
## Moltiplicatore del danno nel tempo dello status (null = 1).
@export var intensity: ScaledValue
## Durata dello status (null = quella dello StatusEffectData).
@export var duration: ScaledValue
## Lo status va a chi colpisce invece che al bersaglio (Frenesia, Corazza).
@export var apply_to_source: bool = false

@export_group("Condizioni")
## Probabilità che l'effetto si applichi (1 = sempre). Usa CombatRng (seed fissabile).
@export_range(0.0, 1.0, 0.01) var chance: float = 1.0
## Si applica solo a un colpo ogni N dell'attacco (0 = a ogni colpo).
@export_range(0, 20, 1) var every_n_hits: int = 0
## Se il bersaglio ha questo status, il danno del colpo viene moltiplicato.
@export var bonus_vs_status: StatusEffectData
@export var bonus_vs_status_multiplier: float = 1.0

@export_group("Consumo e detonazione")
## Status consumato dal colpo (tutte le sue cariche).
@export var consume_status: StatusEffectData
## Consuma lo status di chi colpisce invece che del bersaglio (es. Frenesia).
@export var consume_from_source: bool = false
## Danno al bersaglio per carica consumata.
@export var damage_per_consumed_stack: ScaledValue
@export var consumed_damage_type: DamageType.Type = DamageType.Type.PHYSICAL
## Cura di chi colpisce per carica consumata.
@export var heal_source_per_consumed_stack: ScaledValue
## Status applicato al bersaglio, una carica per ogni carica consumata.
@export var status_per_consumed_stack: StatusEffectData
## AttackSpawn generato sul bersaglio dopo il consumo. È Resource e non AttackSpawn
## per evitare un riferimento ciclico tra script (AttackSpawn contiene HitEffect).
@export var consume_spawn: Resource
## Lo spawn viene ripetuto una volta per carica consumata.
@export var consume_spawn_per_stack: bool = false
