class_name DebugHud
extends CanvasLayer
## Interfaccia di debug: stato del giocatore, arma e moduli, contesto di fusione
## dell'attacco corrente (forma, tag, regole e override applicati), combo, buffer, dash.
## Nascosta di default: F2 (azione toggle_debug_hud) la mostra/nasconde.
## F1 (azione toggle_hitbox_debug) mostra/nasconde hitbox e hurtbox.
## La riga dei comandi in basso resta sempre visibile.
## F3 (o il pulsante nel pannello) accende/spegne i manichini attivi.

@export var player: Player
## Pannello di debug visibile all'avvio.
@export var show_on_start: bool = false

@onready var _panel: Control = $Panel
var _dummies_button: CheckButton
@onready var _label: Label = $Panel/Margin/Label
@onready var _controls: Label = $Controls


func _ready() -> void:
	# Resta aggiornato anche quando il menu armi mette in pausa il gioco.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_controls.text = "WASD muovi · Mouse mira · Sx leggero · Dx pesante · Spazio/Shift dash · E raccogli · Tab armi · F1 hitbox · F2 debug"
	_panel.visible = show_on_start
	# Il pannello contiene il testo e l'interruttore dei manichini attivi.
	var margin := $Panel/Margin as MarginContainer
	var column := VBoxContainer.new()
	margin.remove_child(_label)
	column.add_child(_label)
	_dummies_button = CheckButton.new()
	_dummies_button.text = "Manichini attivi (F3)"
	_dummies_button.focus_mode = Control.FOCUS_NONE
	_dummies_button.toggled.connect(_set_active_dummies)
	column.add_child(_dummies_button)
	margin.add_child(column)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_hitbox_debug"):
		Hitbox.debug_visible = not Hitbox.debug_visible
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("toggle_active_dummies") and not HordeRoom.active:
		_set_active_dummies(not ActiveDummy.enabled)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("toggle_debug_hud"):
		_panel.visible = not _panel.visible
		get_viewport().set_input_as_handled()


func _set_active_dummies(active: bool) -> void:
	ActiveDummy.enabled = active
	_dummies_button.set_pressed_no_signal(active)


func is_panel_visible() -> bool:
	return _panel.visible


func _process(_delta: float) -> void:
	if not _panel.visible or player == null or not player.is_node_ready():
		return
	var combat := player.combat
	var dash := player.dash
	var lines: PackedStringArray = []
	lines.append("STATO: %s" % Player.State.keys()[player.state])
	lines.append_array(_player_lines())
	lines.append_array(_horde_lines())
	lines.append_array(_weapon_lines())

	if combat.current_attack != null:
		var attack := combat.get_effective_attack()
		lines.append("Attacco: %s (%s)  fase: %s  %.2f / %.2f s" % [
			attack.display_name, attack.id,
			PlayerCombat.Phase.keys()[combat.phase],
			combat.attack_time, attack.get_total_time()])
		lines.append_array(_resolved_lines(combat.current_resolved))
	else:
		lines.append("Attacco: -")
		if combat.last_resolved != null:
			lines.append("Ultimo attacco: %s" % combat.last_resolved.attack.display_name)
			lines.append_array(_resolved_lines(combat.last_resolved))

	var chain := _format_chain(combat.combo_chain)
	if combat.get_window_remaining() > 0.0:
		lines.append("Combo: %s   finestra: %.2f s" % [chain, combat.get_window_remaining()])
	else:
		lines.append("Combo: %s" % chain)

	if combat.has_buffered_input():
		lines.append("Buffer: %s (%.2f s fa)" % [_kind_name(combat.get_buffered_kind()), combat.get_buffer_age()])
	else:
		lines.append("Buffer: vuoto")

	var dash_line := "Dash: cariche %d/%d" % [dash.charges, dash.dash_charges]
	if dash.get_cooldown_remaining() > 0.0:
		dash_line += "   ricarica %.2f s" % dash.get_cooldown_remaining()
	else:
		dash_line += "   PRONTO"
	if player.is_invulnerable:
		dash_line += "   [INVULNERABILE]"
	lines.append(dash_line)

	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	lines.append("Velocità: %.1f m/s   FPS: %d" % [speed, Engine.get_frames_per_second()])
	lines.append("Hitbox (F1): %s" % ("ON" if Hitbox.debug_visible else "OFF"))
	_label.text = "\n".join(lines)


func _format_chain(chain: Array[AttackData.Kind]) -> String:
	if chain.is_empty():
		return "-"
	var parts: PackedStringArray = []
	for kind: AttackData.Kind in chain:
		parts.append("L" if kind == AttackData.Kind.LIGHT else "H")
	return " > ".join(parts)


func _kind_name(kind: AttackData.Kind) -> String:
	return "LEGGERO" if kind == AttackData.Kind.LIGHT else "PESANTE"


func _weapon_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	var arsenal := player.arsenal
	if arsenal == null or arsenal.equipped == null:
		return lines
	var equipped := arsenal.equipped
	var slots: PackedStringArray = []
	for module: WeaponInstance in equipped.slots:
		slots.append(module.get_display_name() if module != null else "—")
	lines.append("Arma: %s   moduli: [%s]" % [equipped.get_display_name(), " | ".join(slots)])
	return lines


func _resolved_lines(resolved: ResolvedAttack) -> PackedStringArray:
	var lines: PackedStringArray = []
	if resolved == null:
		return lines
	var attack := resolved.attack
	lines.append("  forma: %s   tag: %s   danno: %.1f %s" % [AttackData.get_form_name(attack.form),
		FusionText.join(attack.tags, ", ") if not attack.tags.is_empty() else "-", resolved.damage, DamageType.get_display_name(resolved.damage_type)])
	if not resolved.fusion_names.is_empty():
		lines.append("  FUSIONE: %s" % ", ".join(resolved.fusion_names))
	for override: String in resolved.overrides_applied:
		lines.append("  override: %s" % override)
	for applied: String in resolved.applied:
		lines.append("  regola: %s" % applied)
	return lines


## Vita, velocità d'attacco, carica, parata, status e larve del giocatore.
func _player_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	var health := player.health
	var filled := roundi(health.get_ratio() * 20.0)
	lines.append("Vita: [%s%s] %d / %d%s%s" % ["#".repeat(filled), ".".repeat(20 - filled), ceili(health.current_health),
		roundi(health.max_health), "  GOD" if player.debug_god_mode else "",
		"  i-frame %.2fs" % player.get_iframes_remaining() if player.get_iframes_remaining() > 0.0 else ""])
	var combat := player.combat
	var extra: PackedStringArray = ["vel. attacco x%.2f" % combat.get_attack_speed()]
	if combat.is_charging():
		extra.append("CARICA %d%%" % roundi(combat.get_charge_progress() * 100.0))
	elif combat.last_charge > 0.0:
		extra.append("ultima carica %d%%" % roundi(combat.last_charge * 100.0))
	if combat.is_guarding():
		var perfect := combat.get_guard_time() <= combat.get_effective_attack().perfect_window
		extra.append("PARATA%s" % (" PERFETTA" if perfect else ""))
	if combat.get_counter_remaining() > 0.0:
		extra.append("CONTRATTACCO %.2fs" % combat.get_counter_remaining())
	if combat.has_super_armor():
		extra.append("SUPER ARMOR")
	lines.append("  " + "   ".join(extra))
	var statuses := player.status.get_display_text().replace("\n", ", ")
	lines.append("  status: %s   larve alleate: %d   manichini attivi: %s" % [statuses if statuses != "" else "-",
		player.count_minions(), "ON" if ActiveDummy.enabled else "OFF"])
	return lines


var _physics_samples: PackedFloat32Array = []


## Direttore dell'orda (solo nella stanza): budget, prossima ondata, pesi, frame fisico medio.
func _horde_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	_physics_samples.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
	if _physics_samples.size() > 60:
		_physics_samples.remove_at(0)
	var director := get_tree().get_first_node_in_group(HordeDirector.DIRECTOR_GROUP) as HordeDirector
	if director == null or not HordeRoom.active:
		return lines
	var average := 0.0
	for sample: float in _physics_samples:
		average += sample
	average /= maxf(_physics_samples.size(), 1.0)
	var weights: PackedStringArray = []
	var current := director.get_weights()
	for key: Variant in current:
		weights.append("%s %.1f" % [str(key), float(current[key])])
	lines.append("Orda: budget %.1f   vivi %d/%d   prossima ondata %.0fs%s" % [director.budget, director.alive.size(),
		director.get_max_alive(), maxf(director.next_wave_time - director.time, 0.0), "   [PAUSA F3]" if director.paused else ""])
	lines.append("  pesi: %s   frame fisico medio %.2f ms" % [", ".join(weights), average])
	return lines
