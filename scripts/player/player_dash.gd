class_name PlayerDash
extends Node
## Scatto: distanza fissa in un tempo breve, con curva di velocità, cariche
## multiple che si ricaricano una alla volta e invulnerabilità (i-frames).
##
## Il dash restituisce una velocità che il Player passa a move_and_slide(),
## quindi rispetta sempre le collisioni (non è un teletrasporto).

signal dash_started(direction: Vector3)
signal dash_ended
## Emesso ogni volta che si ricarica una carica.
signal dash_ready

@export_range(0.1, 20.0, 0.1, "suffix:m") var dash_distance: float = 4.5
@export_range(0.05, 1.0, 0.005, "suffix:s") var dash_duration: float = 0.17
## Velocità relativa nel tempo (x: 0..1 = avanzamento del dash, y: velocità).
## Viene normalizzata: la distanza percorsa resta sempre dash_distance.
@export var speed_curve: Curve
## Tempo per ricaricare UNA carica.
@export_range(0.0, 5.0, 0.01, "suffix:s") var dash_cooldown: float = 0.8
@export_range(1, 5, 1) var dash_charges: int = 1:
	set(value):
		dash_charges = maxi(value, 1)
		charges = mini(charges, dash_charges)
## Frazione della velocità massima di corsa mantenuta all'uscita dal dash.
@export_range(0.0, 2.0, 0.05) var exit_speed_ratio: float = 0.7
## Il personaggio è invulnerabile per tutta la durata del dash.
@export var invulnerable_while_dashing: bool = true

@export_group("Interruzione degli attacchi")
## Il dash può interrompere la fase di recupero (sempre vero in stile Hades).
@export var cancels_attack_recovery: bool = true
## Il dash può interrompere anche la fase attiva (il colpo).
@export var cancels_attack_active: bool = false
## Il dash può interrompere anche l'anticipazione.
@export var cancels_attack_startup: bool = false

var charges: int = 1
var is_dashing: bool = false
var is_invulnerable: bool = false
var direction: Vector3 = Vector3.FORWARD

var _time: float = 0.0
var _recharge_timer: float = 0.0
## Tabella cumulativa della curva: _cumulative[i] = frazione di distanza percorsa.
var _cumulative: PackedFloat32Array = PackedFloat32Array()

const CURVE_SAMPLES := 64


func _ready() -> void:
	charges = dash_charges
	_rebuild_curve_table()
	if speed_curve != null:
		speed_curve.changed.connect(_rebuild_curve_table)


func can_dash() -> bool:
	return not is_dashing and charges > 0


func start(dash_direction: Vector3) -> void:
	direction = Vector3(dash_direction.x, 0.0, dash_direction.z).normalized()
	if direction == Vector3.ZERO:
		direction = Vector3.FORWARD
	charges -= 1
	_time = 0.0
	is_dashing = true
	is_invulnerable = invulnerable_while_dashing
	dash_started.emit(direction)


## Interrompe il dash (es. colpito da un effetto in futuro).
func stop() -> void:
	if not is_dashing:
		return
	is_dashing = false
	is_invulnerable = false
	dash_ended.emit()


## Ricarica delle cariche: da chiamare ogni frame fisico.
func update_recharge(delta: float) -> void:
	if is_dashing or charges >= dash_charges:
		_recharge_timer = 0.0
		return
	_recharge_timer += delta
	if _recharge_timer >= dash_cooldown:
		_recharge_timer = 0.0
		charges += 1
		dash_ready.emit()


## Avanza il dash e restituisce la velocità orizzontale per questo frame.
func process_dash(delta: float) -> Vector3:
	if not is_dashing or delta <= 0.0:
		return Vector3.ZERO
	var t0 := _time / dash_duration
	_time = minf(_time + delta, dash_duration)
	var t1 := _time / dash_duration
	# Spostamento esatto lungo la curva in questo intervallo, convertito in velocità.
	var step := (_sample_cumulative(t1) - _sample_cumulative(t0)) * dash_distance
	var dash_velocity := direction * (step / delta)
	if _time >= dash_duration:
		stop()
	return dash_velocity


func get_cooldown_remaining() -> float:
	if charges >= dash_charges:
		return 0.0
	return maxf(dash_cooldown - _recharge_timer, 0.0)


func get_progress() -> float:
	return _time / dash_duration if is_dashing else 0.0


func _rebuild_curve_table() -> void:
	_cumulative.resize(CURVE_SAMPLES + 1)
	_cumulative[0] = 0.0
	var total := 0.0
	for i in CURVE_SAMPLES:
		var x := (float(i) + 0.5) / CURVE_SAMPLES
		var y := speed_curve.sample_baked(x) if speed_curve != null else 1.0
		total += maxf(y, 0.0)
		_cumulative[i + 1] = total
	if total <= 0.0:
		# Curva tutta a zero: si ripiega su velocità costante.
		for i in CURVE_SAMPLES + 1:
			_cumulative[i] = float(i) / CURVE_SAMPLES
		return
	for i in CURVE_SAMPLES + 1:
		_cumulative[i] /= total


func _sample_cumulative(t: float) -> float:
	var f := clampf(t, 0.0, 1.0) * CURVE_SAMPLES
	var i := mini(int(f), CURVE_SAMPLES - 1)
	return lerpf(_cumulative[i], _cumulative[i + 1], f - float(i))
