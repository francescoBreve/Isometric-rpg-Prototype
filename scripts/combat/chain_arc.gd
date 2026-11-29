class_name ChainArc
extends SpawnCarrier
## Catena (rimbalzo): parte da un punto, o da un bersaglio che esclude, e salta
## sul nemico più vicino non ancora colpito entro chain_radius, per chain_jumps
## salti; il danno si moltiplica per chain_damage_factor a ogni salto.
## Trova i bersagli con una query fisica sul layer delle hurtbox avversarie.
## L'aspetto è una linea spezzata che svanisce.

@export_range(0.05, 2.0, 0.01, "suffix:s") var fade_time: float = 0.3
@export var bolt_height: float = 1.0
@export var bolt_thickness: float = 0.06
## Ampiezza delle "spezzature" della linea.
@export var jitter: float = 0.25

## Bersagli colpiti da questa catena, nell'ordine (letti anche dai test).
var hit_targets: Array[Hurtbox] = []

var _material: StandardMaterial3D


func _on_setup() -> void:
	var start := global_position
	var current := start
	if origin_target != null and is_instance_valid(origin_target):
		hit_targets.append(origin_target)
		current = Vector3(origin_target.global_position.x, start.y, origin_target.global_position.z)
	var points: Array[Vector3] = [current + Vector3.UP * bolt_height]
	var factor := 1.0
	for i in spawn.chain_jumps:
		var next := _find_next(current, start)
		if next == null:
			break
		hit_targets.append(next)
		var payload := run.make_spawn_payload(spawn, next, _radial_from(current, next.global_position), current)
		payload.damage *= factor
		payload.carrier = self
		payload.team = team
		if next.receive_hit(payload):
			run.report_hit(next, payload)
		current = Vector3(next.global_position.x, start.y, next.global_position.z)
		points.append(current + Vector3.UP * bolt_height)
		factor *= spawn.chain_damage_factor
	_build_visual(points)


func _find_next(from: Vector3, start: Vector3) -> Hurtbox:
	var best: Hurtbox = null
	var best_distance := INF
	for candidate: Hurtbox in _query_hurtboxes(from + Vector3.UP * bolt_height, spawn.chain_radius):
		if hit_targets.has(candidate):
			continue
		var flat := Vector3(candidate.global_position.x, start.y, candidate.global_position.z)
		if spawn.chain_min_distance > 0.0 and flat.distance_to(start) < spawn.chain_min_distance:
			continue
		if spawn.chain_requires_status != null and (candidate.status == null or not candidate.status.has_status(spawn.chain_requires_status.id)):
			continue
		var distance := flat.distance_to(from)
		if distance < best_distance:
			best_distance = distance
			best = candidate
	return best


func _build_visual(points: Array[Vector3]) -> void:
	_material = make_material(spawn.color)
	_material.emission_enabled = true
	_material.emission = spawn.color
	for i in range(1, points.size()):
		var a := points[i - 1]
		var b := points[i]
		# Tre tratti spezzati per segmento (zig-zag deterministico).
		var side := (b - a).cross(Vector3.UP).normalized()
		var mid_1 := a.lerp(b, 0.33) + side * jitter * sin(float(i) * 2.1)
		var mid_2 := a.lerp(b, 0.66) - side * jitter * cos(float(i) * 1.7)
		for pair: Array in [[a, mid_1], [mid_1, mid_2], [mid_2, b]]:
			_add_segment(pair[0], pair[1])
	if points.size() <= 1:
		# Nessun bersaglio: una piccola scintilla sul posto.
		_add_segment(points[0], points[0] + Vector3(0.0, 0.4, 0.0))
	var tween := create_tween()
	tween.tween_property(_material, "albedo_color:a", 0.0, fade_time)
	tween.tween_callback(queue_free)


func _add_segment(from: Vector3, to: Vector3) -> void:
	var length := from.distance_to(to)
	if length < 0.01:
		return
	var segment := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(bolt_thickness, bolt_thickness, length)
	segment.mesh = box
	segment.material_override = _material
	segment.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(segment)
	segment.global_position = (from + to) * 0.5
	segment.look_at(to, Vector3.UP if absf((to - from).normalized().y) < 0.99 else Vector3.RIGHT)
