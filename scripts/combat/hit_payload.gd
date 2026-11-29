class_name HitPayload
extends RefCounted
## Tutto ciò che un colpo porta con sé. Unico percorso dei danni per melee,
## proiettili, aree, catene, evocazioni, corpi lanciati e reazioni.

var damage: float = 0.0
var damage_type: DamageType.Type = DamageType.Type.PHYSICAL
var knockback: Vector3 = Vector3.ZERO
var source: Node
## Status e salute di chi colpisce (Frenesia, furto di vita, consumi "propri").
var source_status: StatusEffectComponent
var source_health: HealthComponent
var team: CombatTeam.Team = CombatTeam.Team.PLAYER
var effects: Array[ResolvedHitEffect] = []
var hitstop: float = 0.0
var screen_shake: float = 0.0
## Attacco risolto da cui proviene il colpo (null per colpi ambientali).
var resolved: ResolvedAttack
## L'esecuzione dell'attacco (per generare spawn da chi riceve il colpo).
var run: AttackRun
## Il proiettile/area che ha portato il colpo (null per il melee).
var carrier: Node
## Punto del colpo nel mondo.
var position: Vector3 = Vector3.ZERO
## true se il colpo viene dall'attacco stesso (hitbox o spawn di base); false per
## gli spawn aggiunti dai moduli. Solo i colpi primari attivano gli spawn "all'impatto",
## così un'esplosione non genera altre esplosioni all'infinito.
var primary: bool = true
## true per i colpi generati da una reazione di un FusionBehavior.
var is_reaction: bool = false
## Colpo nella zona critica (danno già moltiplicato).
var is_critical: bool = false

## Spostamento oltre alla spinta (attrazione, lancio).
var displacement: AttackData.Displacement = AttackData.Displacement.NONE
## Punto di attrazione per PULL_TO_POINT.
var displacement_point: Vector3 = Vector3.ZERO
## Attrazione: metri massimi; lancio: velocità (m/s).
var displacement_strength: float = 0.0
## Danno se il bersaglio sbatte contro un muro per effetto di questo colpo.
var wall_slam_damage: float = 0.0
## Danno del corpo lanciato contro i bersagli che urta.
var launch_hit_damage: float = 0.0
## Spawn generati dove atterra un corpo lanciato.
var launch_end_spawns: Array[ResolvedSpawn] = []
## Frazione del danno inflitto che cura chi colpisce.
var lifesteal: float = 0.0

## Scritti da Hurtbox.receive_hit().
var killed: bool = false
var blocked: bool = false
var damage_dealt: float = 0.0


func has_status(status_id: StringName) -> bool:
	for effect: ResolvedHitEffect in effects:
		if effect.status != null and effect.status.id == status_id:
			return true
	return false
