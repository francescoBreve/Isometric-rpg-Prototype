extends FusionBehavior
## Fusione firmata "Pugno Bastione" (Carapace -> Pugno tumorale).
## Durante la carica di un attacco CHARGE il giocatore blocca frontalmente; una
## parata perfetta durante la carica la porta subito al 100%.
## Usa solo l'interfaccia pubblica di PlayerCombat (enable_charge_guard,
## perfect_parry, force_full_charge): il sistema non sa nulla di questa fusione.
##
## Parametri (behavior_params del FusionOverride):
##   guard_arc        ampiezza dell'arco protetto (gradi)
##   damage_reduction riduzione del danno dei colpi bloccati (0..1)
##   perfect_window   secondi iniziali della carica in cui la parata è perfetta

var _combat: PlayerCombat


func on_attack_started(run: AttackRun) -> void:
	var player := run.source as Player
	# La copia caricata, risolta al rilascio, non ha più hold_mode: si agisce solo all'inizio della carica.
	if player == null or run.resolved.attack.hold_mode != AttackData.HoldMode.CHARGE:
		return
	_combat = player.combat
	_combat.enable_charge_guard(get_param_float("guard_arc", 140.0), get_param_float("damage_reduction", 0.8),
		get_param_float("perfect_window", 0.2))
	_combat.perfect_parry.connect(_on_perfect_parry)


func on_attack_finished(_run: AttackRun) -> void:
	if _combat != null and _combat.perfect_parry.is_connected(_on_perfect_parry):
		_combat.perfect_parry.disconnect(_on_perfect_parry)
	_combat = null


func _on_perfect_parry(_payload: HitPayload) -> void:
	if _combat != null:
		_combat.force_full_charge()
