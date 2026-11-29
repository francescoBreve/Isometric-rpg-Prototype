class_name StatusStackVisuals
extends Node3D
## Mostra le cariche degli status che lo richiedono (StatusEffectData.stack_visual):
## aghi conficcati, larve attaccate, scintille, tentacoli avvolti.
## Una mesh per carica (fino a max_shown), disposte attorno al corpo.

@export var status: StatusEffectComponent
@export_range(1, 16, 1) var max_shown: int = 8
@export var body_radius: float = 0.45
@export var body_height: float = 1.6

var _nodes: Array[Node3D] = []


func _ready() -> void:
	if status != null:
		status.statuses_changed.connect(_rebuild)


func _rebuild() -> void:
	for node: Node3D in _nodes:
		node.queue_free()
	_nodes.clear()
	var ring_index := 0
	for active: StatusEffectComponent.ActiveStatus in status.get_active():
		var data := active.data
		if data.stack_visual == StatusEffectData.StackVisual.NONE:
			continue
		var count := mini(active.stacks, max_shown)
		for i in count:
			var angle := TAU * float(i) / float(count) + ring_index * 0.4
			var height := body_height * (0.35 + 0.15 * ring_index) + 0.1 * (i % 3)
			_add_piece(data, angle, height)
		ring_index += 1


func _add_piece(data: StatusEffectData, angle: float, height: float) -> void:
	var around := Vector3(cos(angle), 0.0, sin(angle))
	var color := data.stack_visual_color
	match data.stack_visual:
		StatusEffectData.StackVisual.SPARKS:
			var sparks := SpawnCarrier.make_particles(color, 6, 0.3, 0.035)
			sparks.position = around * body_radius + Vector3.UP * height
			sparks.initial_velocity_min = 0.5
			sparks.initial_velocity_max = 1.2
			sparks.gravity = Vector3.ZERO
			add_child(sparks)
			_nodes.append(sparks)
			return
	var piece := MeshInstance3D.new()
	piece.material_override = SpawnCarrier.make_material(color)
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	match data.stack_visual:
		StatusEffectData.StackVisual.NEEDLES:
			var needle := CylinderMesh.new()
			needle.top_radius = 0.0
			needle.bottom_radius = 0.03
			needle.height = 0.35
			piece.mesh = needle
			# Conficcato: la punta (asse +Y del cono) verso il corpo.
			var needle_basis := Basis.looking_at(-around, Vector3.UP) * Basis(Vector3.RIGHT, deg_to_rad(-90.0))
			piece.transform = Transform3D(needle_basis, around * (body_radius + 0.1) + Vector3.UP * height)
		StatusEffectData.StackVisual.LARVAE:
			var larva := CapsuleMesh.new()
			larva.radius = 0.06
			larva.height = 0.2
			piece.mesh = larva
			piece.position = around * (body_radius + 0.03) + Vector3.UP * height
		_:
			var ring := TorusMesh.new()
			ring.inner_radius = body_radius
			ring.outer_radius = body_radius + 0.06
			piece.mesh = ring
			piece.position = Vector3.UP * height
			piece.rotation = Vector3(0.15 * sin(angle), angle, 0.15 * cos(angle))
	add_child(piece)
	_nodes.append(piece)
