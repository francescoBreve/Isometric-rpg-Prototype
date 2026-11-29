class_name DamageNumber
extends Label3D
## Numero di danno fluttuante: sale, si ingrandisce un attimo e svanisce.

@export var rise_height: float = 1.3
@export var lifetime: float = 0.7
@export var spread: float = 0.4


## Crea un numero di danno nel mondo.
static func spawn(parent: Node, world_position: Vector3, amount: float, color: Color = Color(1.0, 0.85, 0.3)) -> DamageNumber:
	var label := DamageNumber.new()
	label.text = str(roundi(amount))
	label.modulate = color
	label.font_size = 56 if amount < 20.0 else 72
	parent.add_child(label)
	label.global_position = world_position
	label.play()
	return label


func _ready() -> void:
	billboard = BaseMaterial3D.BILLBOARD_ENABLED
	no_depth_test = true
	fixed_size = false
	pixel_size = 0.006
	outline_size = 14
	outline_modulate = Color(0.05, 0.0, 0.0, 1.0)
	render_priority = 10
	outline_render_priority = 9


## Avvia l'animazione (dopo aver impostato la posizione).
func play() -> void:
	var drift := Vector3(randf_range(-spread, spread), rise_height, randf_range(-spread, spread))
	scale = Vector3.ONE * 0.6
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "position", position + drift, lifetime) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector3.ONE, lifetime * 0.25) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, lifetime * 0.4).set_delay(lifetime * 0.6)
	tween.chain().tween_callback(queue_free)
