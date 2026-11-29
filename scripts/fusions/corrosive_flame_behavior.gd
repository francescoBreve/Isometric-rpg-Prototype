extends FusionBehavior
## Fusione firmata "Fiamma Corrosiva" (Sacca acida -> Ghiandola lanciafiamme).
## Reazione: un bersaglio che aveva già Corrosione, colpito dal fuoco, esplode;
## l'esplosione consuma la Corrosione e infligge danni per ogni carica consumata.
##
## Parametri (behavior_params del FusionOverride):
##   burst            AttackSpawn dell'esplosione
##   min_stacks       cariche di Corrosione necessarie PRIMA del colpo
##   damage_per_stack danno dell'esplosione per carica consumata
##   cooldown         secondi minimi tra due reazioni sullo stesso bersaglio

const CORROSION := &"corrosion"
const BURN := &"burn"
const COOLDOWN_META := &"corrosive_flame_ready_at"


func on_hit(run: AttackRun, hurtbox: Hurtbox, payload: HitPayload) -> void:
	if payload.is_reaction or hurtbox.status == null or not _is_fire(payload):
		return
	var target := hurtbox.status
	# Cariche presenti prima di questo colpo (il colpo stesso può averne aggiunte).
	var stacks_before := target.get_stacks(CORROSION) - _stacks_applied(payload, CORROSION)
	if stacks_before < int(get_param_float("min_stacks", 2.0)):
		return
	# Tempo di gioco (frame fisici): rispetta pausa e hitstop, a differenza del tempo reale.
	var now := Engine.get_physics_frames() / float(Engine.physics_ticks_per_second)
	if float(target.get_meta(COOLDOWN_META, 0.0)) > now:
		return
	target.set_meta(COOLDOWN_META, now + get_param_float("cooldown", 1.0))
	var consumed := target.consume(CORROSION)
	var burst := params.get("burst") as AttackSpawn
	if burst == null or consumed <= 0:
		return
	var at := hurtbox.global_position
	at.y = run.source.global_position.y if is_instance_valid(run.source) else at.y
	run.spawn_extra(burst, at, run.direction, consumed * get_param_float("damage_per_stack", 8.0))


func _is_fire(payload: HitPayload) -> bool:
	if payload.damage_type == DamageType.Type.FIRE:
		return true
	for effect: ResolvedHitEffect in payload.effects:
		if effect.bonus_damage > 0.0 and effect.bonus_damage_type == DamageType.Type.FIRE:
			return true
		if effect.status != null and effect.status.id == BURN:
			return true
	return false


func _stacks_applied(payload: HitPayload, status_id: StringName) -> int:
	var total := 0
	for effect: ResolvedHitEffect in payload.effects:
		if effect.status != null and effect.status.id == status_id:
			total += effect.stacks
	return total
